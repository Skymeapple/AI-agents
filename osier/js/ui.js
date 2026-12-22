'use strict';
/* Small DOM kit shared by the shell and the apps. Text always goes in as text nodes. */
const h = (sel, props, ...kids) => {
  if (props instanceof Node || typeof props !== 'object' || Array.isArray(props)) { kids.unshift(props); props = null; }
  const [tag, ...cls] = sel.split('.'), el = document.createElement(tag || 'div');
  if (cls.length) el.className = cls.join(' ');
  if (tag === 'button') el.type = 'button';
  for (const [k, v] of Object.entries(props || {})) {
    if (v === undefined || v === null || v === false) continue;
    if (k.startsWith('on')) el.addEventListener(k.slice(2), v);
    else if (k === 'value') el.value = v; else if (k === 'style') el.style.cssText = v;
    else el.setAttribute(k, v === true ? '' : v);
  }
  el.append(...kids.flat(3).filter(x => x !== null && x !== undefined && x !== false).map(x => x instanceof Node ? x : String(x)));
  return el;
};
const $ = s => document.querySelector(s);

const GLYPH = {
  phone: 'M5 4c0 9 7 16 15 16l1-5-5-2-2 2c-2-1-4-3-5-5l2-2-2-5z', chat: 'M4 5h16v11h-9l-5 4v-4H4zM8 9h8M8 12h5', camera: 'M3 8h4l2-3h6l2 3h4v11H3zM12 10a3.5 3.5 0 1 0 .01 0',
  image: 'M4 4h16v16H4zM4 17l5-6 4 4 3-3 4 4M15.5 8h.01', note: 'M6 3h9l4 4v14H6zM15 3v4h4M9 12h7M9 16h5', check: 'M4 6l1.500 1.500L8 5M4 13l1.500 1.500L8 12M11 6.500h9M11 13.500h9M4 19.500h16',
  cal: 'M4 6h16v14H4zM4 10h16M8 3v4M16 3v4M8 14h3v3H8z', clock: 'M12 3a9 9 0 1 0 .01 0M12 7v5l4 2', calc: 'M8 4v8M4 8h8M15 8h6M5 15l5 5M10 15l-5 5M15 15.500h6M15 19.500h6', cloud: 'M7 19a4 4 0 0 1-.5-8A6 6 0 0 1 18 12a3.500 3.500 0 0 1 0 7z',
  sun: 'M12 8a4 4 0 1 0 .01 0M12 2v2M12 20v2M2 12h2M20 12h2M5 5l1.500 1.500M17.500 17.500L19 19M5 19l1.500-1.500M17.500 6.500L19 5', rain: 'M7 15a4 4 0 0 1-.5-8A6 6 0 0 1 18 8a3.500 3.500 0 0 1 0 7zM8 18l-1 3M13 18l-1 3M18 18l-1 3',
  music: 'M8 18V6l11-2v12M5.500 15.500a2.500 2.500 0 1 0 .01 0M16.500 13.500a2.500 2.500 0 1 0 .01 0', folder: 'M3 6h7l2 3h9v11H3z', gear: 'M12 8.500a3.500 3.500 0 1 0 .01 0M12 2.500v3M12 18.500v3M2.500 12h3M18.500 12h3M5.300 5.300l2.100 2.100M16.600 16.600l2.100 2.100M5.300 18.700l2.100-2.100M16.600 7.400l2.100-2.100',
  term: 'M4 7l5 5-5 5M12 18h8', bag: 'M5 8h14l1 13H4zM8.500 10V7a3.500 3.500 0 0 1 7 0v3', reed: 'M12 21V9M12 9c-2-2-2-5 0-7 2 2 2 5 0 7M6 21c0-5-1-7-3-9M18 21c0-5 1-7 3-9', pen: 'M4 20l1-5L16 4l4 4L9 19zM13.500 6.500l4 4',
  wind: 'M3 9h11a3 3 0 1 0-3-3M3 13h16a3 3 0 1 1-3 3M3 17h7', search: 'M10.500 4a6.500 6.500 0 1 0 .01 0M15.500 15.500L21 21', plus: 'M12 5v14M5 12h14', back: 'M15 4l-8 8 8 8', x: 'M6 6l12 12M18 6L6 18', trash: 'M4 7h16M9 7V4h6v3M6 7l1 14h10l1-14',
  heart: 'M12 20C4 14 3 10 4.500 7 6 4 10 4 12 8c2-4 6-4 7.500-1C21 10 20 14 12 20z', play: 'M7 4l13 8-13 8z', pause: 'M8 5v14M16 5v14', next: 'M5 5l10 7-10 7zM19 5v14', prev: 'M19 5L9 12l10 7zM5 5v14',
  plane: 'M12 3l2 6 7 4v2l-7-2-.5 5 2.500 2v1L12 20l-4 1v-1l2.500-2-.5-5-7 2v-2l7-4z', moon: 'M20 14A8.500 8.500 0 1 1 10 4a7 7 0 0 0 10 10z', bell: 'M6 17V11a6 6 0 0 1 12 0v6l2 1H4zM10 21h4', lock: 'M5 11h14v10H5zM8 11V7a4 4 0 0 1 8 0v4',
  torch: 'M8 3h8v4l-2 4v10h-4V11L8 7zM8 7h8', dark: 'M12 3a9 9 0 1 0 .01 0M12 3v18M12 8h5M12 12h8M12 16h6', del: 'M9 5h12v14H9l-6-7zM12 9l5 6M17 9l-5 6', mic: 'M9 4h6v9H9zM5 11a7 7 0 0 0 14 0M12 18v3', mute: 'M9 4h6v9H9zM5 11a7 7 0 0 0 14 0M12 18v3M4 3l16 18',
  vol: 'M4 9h4l5-4v14l-5-4H4zM16 9c1.500 2 1.500 4 0 6M19 6c3 4 3 8 0 12', up: 'M12 20V4M5 11l7-7 7 7', person: 'M12 4a4 4 0 1 0 .01 0M4 21c0-9 16-9 16 0', flip: 'M4 9a8 8 0 0 1 15-1M20 4v5h-5M20 15a8 8 0 0 1-15 1M4 20v-5h5', chev: 'M9 5l7 7-7 7', undo: 'M8 5L4 9l4 4M4 9h10a5 5 0 0 1 0 10H9', grid: 'M4 4h6v6H4zM14 4h6v6h-6zM4 14h6v6H4zM14 14h6v6h-6z', file: 'M6 3h9l4 4v14H6zM15 3v4h4', paint: 'M12 3a9 9 0 1 0 0 18c2 0 1-2 1-3 0-3 8 0 8-6 0-5-4-9-9-9M8 9h.01M13 7h.01M17 10h.01M7 14h.01', cpu: 'M7 7h10v10H7zM10 3v4M14 3v4M10 17v4M14 17v4M3 10h4M3 14h4M17 10h4M17 14h4', info: 'M12 3a9 9 0 1 0 .01 0M12 11v6M12 7.500h.01', shield: 'M12 3l8 3c0 8-3 12-8 15-5-3-8-7-8-15z', hang: 'M3 13c4-6 14-6 18 0l-2 4-4-2v-3H9v3l-4 2z', star: 'M12 3l2.700 6 6.300.700-4.700 4.300 1.300 6.500L12 17l-5.600 3.500 1.300-6.500L3 9.700 9.300 9z', disk: 'M4 6h16v5H4zM4 13h16v5H4zM7 8.500h.01M7 15.500h.01',
};
const icon = (n, size = 24) => {
  const s = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
  s.setAttribute('viewBox', '0 0 24 24'); s.setAttribute('width', size); s.setAttribute('height', size); s.setAttribute('class', 'ic'); s.setAttribute('aria-hidden', 'true');
  const p = document.createElementNS(s.namespaceURI, 'path'); p.setAttribute('d', GLYPH[n] || GLYPH.info); s.append(p); return s;
};

/* dates */
const pad = n => String(n).padStart(2, '0');
const ymd = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
const fromYmd = s => { const [y, m, d] = s.split('-').map(Number); return new Date(y, m - 1, d); };
const clockText = (d = new Date()) => K.get('clock24') ? `${pad(d.getHours())}:${pad(d.getMinutes())}` : `${d.getHours() % 12 || 12}:${pad(d.getMinutes())}`;
const timeText = t => { const d = new Date(t); return clockText(d) + (K.get('clock24') ? '' : d.getHours() < 12 ? ' AM' : ' PM'); };
const dayText = (t, o = { weekday: 'short', month: 'short', day: 'numeric' }) => new Date(t).toLocaleDateString('en-US', o);
const agoText = t => { const s = (Date.now() - t) / 1000; return s < 60 ? 'now' : s < 3600 ? Math.floor(s / 60) + 'm' : s < 86400 ? Math.floor(s / 3600) + 'h' : dayText(t, { month: 'short', day: 'numeric' }); };
const durText = s => { s = Math.max(0, Math.round(s)); const H = Math.floor(s / 3600), m = Math.floor(s % 3600 / 60); return (H ? H + ':' + pad(m) : m) + ':' + pad(s % 60); };
const sizeText = n => n < 1024 ? n + ' B' : n < 1048576 ? (n / 1024).toFixed(1) + ' KB' : (n / 1048576).toFixed(1) + ' MB';
const uid = () => Date.now().toString(36) + Math.random().toString(36).slice(2, 7);

const UI = {
  btn: (label, onclick, cls = '') => h('button.btn' + (cls && '.' + cls), { onclick }, label),
  ib: (ic, label, onclick, cls = '') => h('button.ib' + (cls && '.' + cls), { onclick, 'aria-label': label, title: label }, icon(ic)),
  row({ ic, tint, lead, title, sub, right, onclick, danger, chev }) {
    return h((onclick ? 'button' : 'div') + '.row' + (danger ? '.danger' : ''), { onclick },
      lead, ic && h('span.ri', { style: tint && `background:${tint};color:#fff` }, icon(ic, 18)),
      h('span.rt', h('b', title), sub && h('small', sub)), right !== undefined && h('span.rr', right), chev && icon('chev', 16));
  },
  list: (title, ...rows) => h('section.list', title && h('h3', title), h('div.card', rows)),
  toggle(label, val, fn) { const b = h('button.tg', { role: 'switch', 'aria-checked': String(!!val), 'aria-label': label, onclick() { const v = b.getAttribute('aria-checked') !== 'true'; b.setAttribute('aria-checked', v); fn(v); } }, h('i')); return b; },
  slider: (label, val, fn, min = 0, max = 1, step = .01) => h('input', { type: 'range', 'aria-label': label, min, max, step, value: val, oninput: e => fn(+e.target.value) }),
  seg(opts, cur, fn) { const b = h('div.seg', { role: 'group' }, opts.map(([v, t]) => h('button', { 'aria-pressed': String(v === cur), onclick(e) { for (const x of b.children) x.setAttribute('aria-pressed', x === e.currentTarget); fn(v); } }, t))); return b; },
  empty: (ic, title, text) => h('div.empty', icon(ic, 44), h('b', title), h('p', text)),
  avatar: (name, size = 42) => { let n = 0; for (const c of name) n = n * 31 + c.charCodeAt(0) >>> 0; return h('span.av', { style: `width:${size}px;height:${size}px;font-size:${size * .38}px;background:${['#a8243a', '#0d7f79', '#5b3a86', '#b5561c', '#2f5fa8', '#7a6a12'][n % 6]}` }, name.split(' ').map(w => w[0]).join('').slice(0, 2)); },
  toast(t) { const e = h('div.toast', { role: 'status' }, t); $('#scr').append(e); setTimeout(() => e.remove(), 2200); },

  /* dialog({title,text,fields:[{id,label,type,value,options}],ok,cancel,danger}) resolves to values, true, or null */
  dialog({ title, text, fields = [], ok = 'OK', cancel = 'Cancel', danger, extra }) {
    return new Promise(res => {
      const prev = document.activeElement, inputs = {};
      const done = v => { box.remove(); prev?.focus?.({ preventScroll: true }); res(v); };
      const send = () => { const v = {}; for (const f of fields) { const e = inputs[f.id]; v[f.id] = f.type === 'check' ? e.getAttribute('aria-checked') === 'true' : e.value.trim(); if (f.need && !v[f.id]) { e.focus(); e.classList.add('bad'); return; } } done(fields.length ? v : true); };
      const form = h('form.dlg', { role: 'dialog', 'aria-modal': 'true', 'aria-label': title, onsubmit(e) { e.preventDefault(); send(); }, onkeydown(e) { if (e.key === 'Escape') { e.stopPropagation(); done(null); } } },
        h('h2', title), text && h('p', text),
        fields.map(f => {
          const e = inputs[f.id] = f.type === 'check' ? UI.toggle(f.label, f.value, () => {}) : f.type === 'select' ? h('select', { id: 'f-' + f.id }, f.options.map(([v, t]) => h('option', { value: v, selected: v === f.value }, t)))
            : f.type === 'area' ? h('textarea', { id: 'f-' + f.id, rows: 3, value: f.value || '' }) : h('input', { id: 'f-' + f.id, type: f.type || 'text', value: f.value ?? '', maxlength: 200, autocomplete: 'off' });
          return h('label', { class: f.type === 'check' ? 'chk' : '' }, h('span', f.label), e);
        }),
        h('div.acts', extra && UI.btn(extra.label, () => done(extra.value), 'bad'), cancel && UI.btn(cancel, () => done(null), 'quiet'), h('button.btn' + (danger ? '.bad' : ''), { onclick: send }, ok)));
      const box = h('div.shade', { onclick: e => { if (e.target === box && cancel) done(null); } }, form);
      $('#scr').append(box); (form.querySelector('input,textarea') || form.querySelector('.acts .btn:last-child')).focus();
    });
  },
  menu(items, title) {
    const close = () => box.remove();
    const m = h('div.dlg.menu', { role: 'menu', onkeydown: e => { if (e.key === 'Escape') { e.stopPropagation(); close(); } } }, title && h('h2', title), items.filter(Boolean).map(i => h('button.row' + (i.danger ? '.danger' : ''), { role: 'menuitem', onclick() { close(); i.run(); } }, i.ic && h('span.ri', icon(i.ic, 18)), h('span.rt', h('b', i.label)))));
    const box = h('div.shade', { onclick: e => { if (e.target === box) close(); } }, m); $('#scr').append(box); m.querySelector('button')?.focus();
  },

  /* stack of pages with a header; view = {title, actions:()=>[], body(el, view), foot} */
  nav(root) {
    const st = [];
    const nav = {
      get depth() { return st.length; },
      push(v) {
        v.el = h('section.pg' + (st.length ? '.sub' : '') + (v.cls ? '.' + v.cls : ''));
        v.draw = () => {
          const y = v.main?.scrollTop || 0; v.main = h('div.body');
          v.el.replaceChildren(h('header', v.root ? null : UI.ib('back', 'Back', () => nav.pop()), h('h1', typeof v.title === 'function' ? v.title() : v.title), h('span.ha', v.actions?.(v))), v.main);
          v.body(v.main, v); const f = v.foot?.(v); if (f) v.el.append(f); v.main.scrollTop = y;
        };
        v.root = !st.length;
        const last = st.at(-1); st.push(v); root.append(v.el); v.draw();
        if (last) { last.el.inert = true; Shell.anim(v.el, [{ transform: 'translateX(100%)' }, { transform: 'none' }], 240); }
        return v;
      },
      pop() {
        if (st.length < 2) return false;
        const v = st.pop(), p = st.at(-1); v.leave?.(); p.el.inert = false; p.draw();
        Shell.anim(v.el, [{ transform: 'none' }, { transform: 'translateX(100%)' }], 200).then(() => v.el.remove()); return true;
      },
      home() { while (st.length > 1) { const v = st.pop(); v.leave?.(); v.el.remove(); } st[0].el.inert = false; st[0].draw(); },
      redraw() { st.at(-1)?.draw(); },
    };
    /* swipe in from the left edge goes back */
    let x0 = null;
    root.addEventListener('pointerdown', e => { x0 = Shell.pt(e).x < 24 ? Shell.pt(e).x : null; });
    root.addEventListener('pointerup', e => { if (x0 !== null && Shell.pt(e).x - x0 > 70) nav.pop(); x0 = null; });
    return nav;
  },
  tabs(root, tabs) {
    const panes = tabs.map(() => h('div.pane')), navs = panes.map(p => UI.nav(p)); let cur = -1;
    const bar = h('nav.tabs', tabs.map((t, i) => h('button', { onclick: () => api.go(i) }, icon(t.ic, 22), h('span', t.name))));
    const api = {
      navs, get nav() { return navs[cur]; },
      go(i) {
        if (cur === i) return navs[i].home(); cur = i;
        panes.forEach((p, j) => p.hidden = j !== i); [...bar.children].forEach((b, j) => b.setAttribute('aria-current', j === i ? 'page' : 'false'));
        navs[i].depth ? navs[i].redraw() : navs[i].push(tabs[i].view); return navs[i];
      },
    };
    root.append(h('div.panes', panes), bar); root.classList.add('tabbed'); api.go(0); return api;
  },
};
