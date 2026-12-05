/* leanpaper viewer.
   One state object holds the last conversion result.  The Lean pane is drawn
   by cutting the source at the boundaries of every block's code ranges, so
   each character belongs to at most one paper block; the paper pane is drawn
   from the same blocks.  Selecting on either side selects the block. */
(function () {
  "use strict";
  const $ = (id) => document.getElementById(id);
  const esc = (s) => s.replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c]));
  const isStatic = !!window.LEANPAPER_DATA;
  const state = { data: null, selected: null, leanMode: "view", paperMode: "view", order: [], llm: false };

  function inline(text) {
    return text.split(/(``\s?.+?\s?``|`[^`]+`|\$[^$]+\$)/).map((part) => {
      if (!part) return "";
      if (part.startsWith("``")) return "<code>" + esc(part.slice(2, -2).trim()) + "</code>";
      if (part.startsWith("`")) return "<code>" + esc(part.slice(1, -1)) + "</code>";
      if (part.startsWith("$")) {
        try { return katex.renderToString(part.slice(1, -1), { throwOnError: false }); }
        catch (e) { return "<code>" + esc(part) + "</code>"; }
      }
      return esc(part).replace(/\*\*(.+?)\*\*/g, "<strong>$1</strong>").replace(/\*(.+?)\*/g, "<em>$1</em>");
    }).join("");
  }

  function render() {
    const d = state.data;
    if (!d) return;
    const s = d.summary;
    $("summary").innerHTML =
      `<span class="pill verified">${s.verified} verified</span>` +
      (s.failed ? `<span class="pill failed">${s.failed} failed</span>` : "") +
      (s.unchecked ? `<span class="pill unchecked">${s.unchecked} unchecked</span>` : "") +
      `<span class="pill plain">${s.lean_ok ? "Lean accepted the file" : "Lean: " + s.lean_errors + " error(s)"}</span>` +
      `<span class="pill plain">${Object.values(d.timings || {}).reduce((a, b) => a + b, 0).toFixed(2)} s</span>`;
    renderLean(d);
    renderPaper(d);
    $("leanEdit").value = d.lean;
    if (state.paperMode !== "view") $("paperEdit").value = state.paperMode === "tex" ? d.latex : d.markdown;
    state.order = d.blocks.filter((b) => b.segs.length && ["statement", "step", "code"].includes(b.kind)).map((b) => b.id);
    if (state.selected && !d.blocks.some((b) => b.id === state.selected)) state.selected = null;
    select(state.selected, false);
  }

  function renderLean(d) {
    const src = d.lean;
    const cuts = [];
    for (const b of d.blocks) for (const [a, z] of b.segs) cuts.push([a, z, b.id, b.status, b.kind]);
    // Innermost wins: steps are listed after their declaration's blocks.
    const owner = new Array(src.length).fill(-1);
    cuts.forEach(([a, z], i) => { for (let k = a; k < z && k < src.length; k++) owner[k] = i; });
    const lineStatus = {};
    const rank = { failed: 3, unchecked: 2, verified: 1 };
    let html = "", line = 1, buf = "", cur = -2;
    const flush = () => {
      if (!buf) return;
      if (cur >= 0) {
        const [, , id, status] = cuts[cur];
        html += `<span class="seg ${status === "failed" ? "failed" : ""}" data-id="${esc(id)}">${esc(buf)}</span>`;
      } else html += esc(buf);
      buf = "";
    };
    const rows = [];
    for (let i = 0; i <= src.length; i++) {
      const ch = src[i];
      if (i === src.length || ch === "\n") {
        flush();
        rows.push(html); html = ""; line++;
        continue;
      }
      if (owner[i] !== cur) { flush(); cur = owner[i]; }
      if (cur >= 0 && ch.trim()) {
        const st = cuts[cur][3];
        if ((rank[st] || 0) > (rank[lineStatus[line]] || 0)) lineStatus[line] = st;
      }
      buf += ch;
    }
    $("leanView").innerHTML = rows.map((r, i) =>
      `<div class="ln"><span class="no">${i + 1}</span><span class="dot ${lineStatus[i + 1] || ""}"></span><span class="src">${r || " "}</span></div>`).join("");
  }

  function renderPaper(d) {
    let n = 0, html = "";
    for (const b of d.blocks) {
      const link = b.segs.length ? " link" : "";
      const st = b.status ? " s-" + b.status : "";
      const notes = b.status && b.status !== "verified"
        ? b.notes.map((t) => `<div class="note ${b.status}">${inline(t)}</div>`).join("") : "";
      const prov = b.provenance === "llm" ? '<span class="prov">Claude</span>' : "";
      const attrs = `data-id="${esc(b.id)}"`;
      if (b.kind === "title") html += `<h1 class="blk${link}" ${attrs}>${inline(b.text)}</h1>`;
      else if (b.kind === "prose") html += `<div class="blk prose${link}" ${attrs}>${b.text.split(/\n\s*\n/).map(inline).join("<br><br>")}</div>`;
      else if (b.kind === "decl") { n++; html += `<h3 ${attrs}>${esc(b.label || "Theorem")} ${n} <code>${esc(b.name || "")}</code></h3>`; }
      else if (b.kind === "statement") html += `<div class="blk${link}${st}" ${attrs}>${inline(b.text)}${prov}${notes}</div>`;
      else if (b.kind === "code") html += `<div class="blk${link}${st}" ${attrs}><pre>${esc(b.text)}</pre>${notes}</div>`;
      else if (b.kind === "proof") html += `<div class="blk" ${attrs}><span class="label">Proof.</span></div>`;
      else if (b.kind === "step") html += `<div class="blk${link}${st}" style="margin-left:${b.depth * 1.5}em" ${attrs}>${inline(b.text)}${prov}${notes}</div>`;
      else if (b.kind === "qed") html += `<div class="blk qed${st}" ${attrs}>${b.status === "verified" ? "∎" : "□"}${notes}</div>`;
    }
    $("paperView").innerHTML = html;
  }

  function nodes(id) {
    return document.querySelectorAll(`[data-id="${CSS.escape(id)}"]`);
  }

  function hover(id, on) {
    document.querySelectorAll(".hl").forEach((n) => n.classList.remove("hl"));
    if (on && id) nodes(id).forEach((n) => n.classList.add("hl"));
  }

  function select(id, scroll, from) {
    document.querySelectorAll(".sel").forEach((n) => n.classList.remove("sel"));
    state.selected = id;
    if (!id) return;
    const all = nodes(id);
    all.forEach((n) => n.classList.add("sel"));
    if (scroll) {
      const lean = $("leanView").querySelector(`[data-id="${CSS.escape(id)}"]`);
      const paper = $("paperView").querySelector(`[data-id="${CSS.escape(id)}"]`);
      if (lean && from !== "lean") lean.scrollIntoView({ block: "center", behavior: "smooth" });
      if (paper && from !== "paper") paper.scrollIntoView({ block: "center", behavior: "smooth" });
    }
    detail(id);
  }

  function goalHtml(g, prev) {
    const known = new Set((prev ? prev.hyps : []).map((h) => h.name + " : " + h.type));
    const hyps = g.hyps.map((h) => {
      const fresh = prev && !known.has(h.name + " : " + h.type) ? " new" : "";
      return `<div class="hyp${fresh}">${esc(h.name)} : ${esc(h.type)}</div>`;
    }).join("");
    const fresh = prev && prev.target !== g.target ? " new" : "";
    return `<div class="goal">${hyps}<div class="tgt${fresh}">⊢ ${esc(g.target)}</div></div>`;
  }

  function detail(id) {
    const d = state.data;
    const b = d.blocks.find((x) => x.id === id);
    if (!b) return;
    const step = b.step ? d.steps[b.step] : null;
    const decl = b.decl ? d.decls[b.decl] : null;
    const line = b.segs.length ? d.lean.slice(0, b.segs[0][0]).split("\n").length : null;
    let left = `<h4>${step ? "Proof step" : b.kind === "statement" ? "Statement" : b.kind === "code" ? "Definition" : "Block"}` +
      `${line ? " · Lean line " + line : ""}${b.paper_line ? " · paper line " + b.paper_line : ""}</h4>`;
    const code = step ? step.text : b.segs.map(([a, z]) => d.lean.slice(a, z)).join(" … ");
    if (code) left += `<div class="tactic">${esc(code.length > 400 ? code.slice(0, 400) + " …" : code)}</div>`;
    if (b.status) left += `<div class="small"><span class="status ${b.status}">${b.status}</span> · wording: ${
      { rule: "template", lean: "Lean output", llm: "Claude", author: "author" }[b.provenance] || b.provenance}</div>`;
    left += b.notes.map((t) => `<div class="small">${inline(t)}</div>`).join("");

    let mid = "<h4>Goal before → after</h4>";
    if (step) {
      const before = step.before, after = step.after;
      mid += before.length ? before.slice(0, 1).map((g) => goalHtml(g)).join("") : '<div class="small">Lean reported no goal here.</div>';
      if (step.rules.length) {
        for (const r of step.rules) {
          mid += `<div class="arrow">↓ rewrite ${esc(r.text)}</div>`;
          mid += r.after.length ? goalHtml(r.after[0], r.before[0]) : '<div class="small">goal closed</div>';
        }
      } else {
        const rest = Math.max(before.length - 1, 0);
        const fresh = after.slice(0, Math.max(after.length - rest, 0));
        mid += `<div class="arrow">↓ ${esc(step.text.split(/\s+/)[0])}</div>`;
        const assumed = /^sorry\b/.test(step.text);
        mid += fresh.length ? fresh.map((g) => goalHtml(g, before[0])).join("")
          : `<div class="small">${assumed ? "Lean was told to accept this goal without proof." : "This goal is closed."}</div>`;
        if (rest) mid += `<div class="small">${rest} other goal(s) still open.</div>`;
      }
    } else if (decl) {
      mid = "<h4>Lean statement</h4>" + `<div class="goal">${esc(decl.signature || decl.type)}</div>`;
      if (decl.axioms.length) mid += `<div class="small">Axioms used: ${esc(decl.axioms.join(", "))}</div>`;
      else if (decl.kind === "theorem") mid += '<div class="small">No axioms used.</div>';
    }

    const refs = step ? step.refs : decl ? decl.refs : [];
    const seen = new Set();
    const byName = {};
    Object.values(d.decls).forEach((x) => { byName[x.name] = x; });
    let right = "<h4>Uses</h4>";
    const items = refs.filter((r) => !seen.has(r.name) && seen.add(r.name));
    right += items.length ? items.map((r) => {
      const target = byName[r.name] && (!decl || byName[r.name].id !== decl.id || step);
      return `<div class="ref${target ? " jump" : ""}" data-jump="${target ? esc(byName[r.name].id) : ""}"><b>${esc(r.name)}</b><br><span class="ty">${esc(r.type)}</span></div>`;
    }).join("") : '<div class="small">No named lemmas or definitions.</div>';
    $("detail").innerHTML = `<div class="cols"><div>${left}</div><div>${mid}</div><div>${right}</div></div>`;
  }

  function show(pane, mode) {
    if (pane === "lean") {
      state.leanMode = mode;
      $("leanView").hidden = mode !== "view";
      $("leanEdit").hidden = mode === "view";
    } else {
      state.paperMode = mode;
      $("paperView").hidden = mode !== "view";
      $("paperEdit").hidden = mode === "view";
      if (mode !== "view" && state.data) $("paperEdit").value = mode === "tex" ? state.data.latex : state.data.markdown;
    }
    document.querySelectorAll(`#${pane}Tabs button`).forEach((b) => b.classList.toggle("on", b.dataset.mode === mode));
  }

  async function convert(kind, text) {
    $("error").hidden = true;
    $("busy").hidden = false;
    $("toPaper").disabled = $("toLean").disabled = true;
    try {
      const res = await fetch("api/convert", { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ kind, text }) });
      const data = await res.json();
      if (data.error) throw new Error(data.error);
      state.data = data;
      show("lean", "view");
      show("paper", "view");
      render();
    } catch (e) {
      $("error").textContent = String(e.message || e);
      $("error").hidden = false;
    } finally {
      $("busy").hidden = true;
      $("toPaper").disabled = $("toLean").disabled = false;
    }
  }

  async function openFile(name) {
    const res = await fetch("api/file?name=" + encodeURIComponent(name));
    const f = await res.json();
    if (f.error) return;
    state.selected = null;
    await convert(f.kind, f.text);
  }

  function wire() {
    for (const [pane, view] of [["lean", "leanView"], ["paper", "paperView"]]) {
      $(view).addEventListener("mouseover", (e) => { const n = e.target.closest("[data-id]"); hover(n && n.dataset.id, !!n); });
      $(view).addEventListener("mouseleave", () => hover(null, false));
      $(view).addEventListener("click", (e) => {
        const n = e.target.closest("[data-id]");
        if (n && state.data.blocks.some((b) => b.id === n.dataset.id && (b.segs.length || b.status))) select(n.dataset.id, true, pane);
      });
    }
    $("detail").addEventListener("click", (e) => {
      const n = e.target.closest("[data-jump]");
      if (!n || !n.dataset.jump) return;
      const id = n.dataset.jump;
      const target = state.data.blocks.find((b) => b.decl === id && b.segs.length && b.kind !== "prose");
      if (target) select(target.id, true);
    });
    document.querySelectorAll("#leanTabs button").forEach((b) => b.addEventListener("click", () => show("lean", b.dataset.mode)));
    document.querySelectorAll("#paperTabs button").forEach((b) => b.addEventListener("click", () => show("paper", b.dataset.mode)));
    $("toPaper").addEventListener("click", () => convert("lean", state.leanMode === "edit" ? $("leanEdit").value : state.data ? state.data.lean : ""));
    $("toLean").addEventListener("click", () => {
      const tex = state.paperMode === "tex";
      const text = state.paperMode === "view" ? (state.data ? state.data.markdown : "") : $("paperEdit").value;
      convert(tex ? "tex" : "md", text);
    });
    $("files").addEventListener("change", (e) => openFile(e.target.value));
    document.addEventListener("keydown", (e) => {
      if (e.target.tagName === "TEXTAREA" || e.target.tagName === "SELECT") return;
      if (e.key !== "ArrowDown" && e.key !== "ArrowUp") return;
      if (!state.order.length) return;
      e.preventDefault();
      let i = state.order.indexOf(state.selected);
      i = e.key === "ArrowDown" ? Math.min(i + 1, state.order.length - 1) : Math.max(i - 1, 0);
      select(state.order[i], true);
    });
  }

  async function start() {
    wire();
    if (isStatic) {
      document.body.classList.add("static");
      state.data = window.LEANPAPER_DATA;
      document.title = "leanpaper · " + (state.data.name || "");
      render();
      return;
    }
    const res = await fetch("api/files");
    const info = await res.json();
    state.llm = info.llm;
    $("files").innerHTML = info.files.map((f) => `<option value="${esc(f.name)}">${esc(f.name)}</option>`).join("") || "<option>(no files)</option>";
    if (info.files.length) openFile(info.files[0].name);
  }
  start();
})();
