'use strict';
/* The Osier shell: windows, home, lock, panels, switcher, search, calls and alarms. */
const APPS = {};
const OS = { app: m => { APPS[m.id] = m; } };
const Shell = (() => {
  const live = new Map(); // app id -> {proc, slot, win, api}
  let scale = 1, W = 390, H = 844, front = null, locked = true, switching = false, editing = false, home, order = [], busy = false;
  const scr = () => $('#scr');
  const pt = e => { const r = scr().getBoundingClientRect(); return { x: (e.clientX - r.left) / scale, y: (e.clientY - r.top) / scale }; };
  const still = () => matchMedia('(prefers-reduced-motion: reduce)').matches;
  const anim = (el, frames, ms = 260, easing = 'cubic-bezier(.2,.8,.25,1)') => still() || !el.animate ? Promise.resolve() : el.animate(frames, { duration: ms, easing }).finished.catch(() => {});

  /* ---------- layout and appearance ---------- */
  function fit() {
    const full = innerWidth < 640; document.body.classList.toggle('full', full);
    W = full ? innerWidth : 390; H = full ? innerHeight : 844; scale = full ? 1 : Math.min(1.05, (innerHeight - 56) / 868);
    const d = $('#dev'); d.style.cssText = full ? '' : `transform:scale(${scale});margin:${(868 * scale - 868) / 2}px ${(414 * scale - 414) / 2}px`;
    scr().style.setProperty('--w', W + 'px'); scr().style.setProperty('--h', H + 'px'); scr().classList.toggle('short', H < 740); paintWall();
  }
  const dark = () => { const m = K.get('mode'); if (m !== 'auto') return m === 'dark'; const t = document.documentElement.dataset.theme; return t ? t === 'dark' : matchMedia('(prefers-color-scheme: dark)').matches; };
  function paintWall() {
    const c = $('#wall'), k = K.get('wallpaper'); c.width = W * 2; c.height = H * 2; const x = c.getContext('2d');
    if (k.startsWith('/') && K.fs.exists(k)) { const im = new Image(); im.onload = () => { const s = Math.max(c.width / im.width, c.height / im.height); x.drawImage(im, (c.width - im.width * s) / 2, (c.height - im.height * s) / 2, im.width * s, im.height * s); }; im.src = K.fs.read(k); }
    else Art.scene(x, c.width, c.height, k === 'stems' && dark() ? 'night' : Art.kinds[k] ? k : 'stems', 11);
  }
  function look() {
    const s = scr(); s.dataset.mode = dark() ? 'dark' : 'light'; s.style.setProperty('--acc', K.get('accent')); s.style.setProperty('--ts', K.get('text'));
    $('#dim').style.opacity = (1 - K.get('brightness')) * .75;
  }
  const ctxt = () => { scr().dataset.ctx = locked ? 'lock' : switching ? 'switch' : front ? 'app' : 'home'; $('#home').inert = locked || switching || !!front; $('#wins').inert = locked; $('#lock').inert = !locked; };

  /* ---------- status bar ---------- */
  function status() {
    $('#stat-l').firstChild.textContent = clockText();
    $('#stat-r').replaceChildren(...[K.get('focus') && icon('moon', 15), K.get('airplane') ? icon('plane', 16) : h('span.sig', h('i'), h('i'), h('i'), h('i')), batt && h('span.bat', Math.round(batt.level * 100) + '%')].filter(Boolean));
    if (locked) lockFace(); $('#home .w-clock') && paintWidgets();
  }
  let batt = null;

  /* ---------- home ---------- */
  const DEFAULT_HOME = { dock: ['phone', 'messages', 'camera', 'music'], widgets: ['today', 'weather'], pages: [['calendar', 'photos', 'notes', 'tasks', 'clock', 'weather', 'settings', 'store', { folder: 'Tools', items: ['calculator', 'files', 'terminal'] }]] };
  const saveHome = () => { K.fs.save('/system/home.json', home); drawHome(); };
  const installed = id => APPS[id] && (!APPS[id].pkg || K.fs.exists(`/apps/${id}/manifest.json`));
  const appList = () => Object.values(APPS).filter(a => installed(a.id)).sort((a, b) => a.name.localeCompare(b.name));
  const tile = (id, size = 60) => h('span.tile', { style: `--c:${APPS[id].color};--s:${size}px` }, icon(APPS[id].icon, size * .52));
  function iconFor(item, where) {
    const f = typeof item === 'object', a = f ? null : APPS[item], n = f ? item.items.reduce((s, i) => s + K.inbox.count(i), 0) : K.inbox.count(item);
    const b = h('button.app-i', { 'aria-label': (f ? item.folder + ' folder' : a.name) + (n ? `, ${n} notifications` : ''), oncontextmenu: e => { e.preventDefault(); iconMenu(item, where, b); } },
      f ? h('span.tile.fold', item.items.slice(0, 4).map(i => tile(i, 22))) : tile(item), n > 0 && h('em.badge', n), editing && !f && a.pkg && h('em.rm', '×'), h('span.lab', f ? item.folder : a.name));
    b.item = item; b.where = where;
    holdable(b, () => iconMenu(item, where, b), () => {
      if (editing && !f && a.pkg) return uninstall(item);
      if (f) return openFolder(item); if (!editing) open(item, null, b);
    });
    return b;
  }
  /* tap, long-press and drag on one element */
  function holdable(b, hold, tap) {
    let s = null, t, moved, handled = false;
    b.addEventListener('pointerdown', e => { if (e.button) return; s = pt(e); moved = handled = false; clearTimeout(t); t = setTimeout(() => { if (s && !moved && !editing) { handled = true; s = null; hold(); } }, 480); });
    b.addEventListener('pointermove', e => { if (!s) return; const p = pt(e); if (!moved && Math.hypot(p.x - s.x, p.y - s.y) > 8) { moved = true; clearTimeout(t); if (editing) { handled = true; s = null; drag(b, e); } } });
    for (const ev of ['pointerup', 'pointercancel']) b.addEventListener(ev, () => { clearTimeout(t); s = null; });
    b.addEventListener('click', () => { if (!handled && !moved) tap(); handled = moved = false; });
  }
  function drag(b, e0) {
    const g = b.cloneNode(true); g.classList.add('ghost'); scr().append(g); b.classList.add('lift'); let over = null, edge = 0, last;
    const mv = e => {
      const p = last = pt(e); g.style.left = p.x - 38 + 'px'; g.style.top = p.y - 40 + 'px'; over?.classList.remove('into', 'before'); over = null;
      let best = 60; for (const o of scr().querySelectorAll('#home .app-i:not(.lift)')) { const r = o.getBoundingClientRect(), s = scr().getBoundingClientRect(), x = (r.left + r.width / 2 - s.left) / scale, y = (r.top + 30 * scale - s.top) / scale, d = Math.hypot(p.x - x, p.y - y); if (d < best) { best = d; over = o; } }
      if (over) over.classList.add(over.mode = best < 20 && over.where !== 'dock' && typeof b.item === 'string' ? 'into' : 'before');
    };
    const flip = setInterval(() => { if (!last) return; const d = last.x > W - 24 ? 1 : last.x < 24 ? -1 : 0; if (d && ++edge > 2) { edge = 0; $('#pages').scrollBy({ left: d * W, behavior: 'smooth' }); } }, 200);
    const up = () => {
      clearInterval(flip); removeEventListener('pointermove', mv); removeEventListener('pointerup', up); removeEventListener('pointercancel', up); g.remove();
      const arr = w => w === 'dock' ? home.dock : home.pages[w], it = b.item, from = arr(b.where);
      const toDock = over?.where === 'dock';
      if (over && !(toDock && b.where !== 'dock' && (home.dock.length >= 4 || typeof it === 'object'))) {
        from.splice(from.indexOf(it), 1); const to = arr(over.where), i = to.indexOf(over.item);
        if (over.mode === 'into') { if (typeof over.item === 'object') over.item.items.push(it); else to[i] = { folder: 'Folder', items: [over.item, it] }; } else to.splice(i, 0, it);
      } else if (!over && last) {
        const pg = last.y > H - 130 && home.dock.length < 4 && typeof it === 'string' ? home.dock : arr(pageNow()); if (pg) { from.splice(from.indexOf(it), 1); pg.push(it); }
      }
      saveHome();
    };
    addEventListener('pointermove', mv); addEventListener('pointerup', up); addEventListener('pointercancel', up); mv(e0);
  }
  const pageNow = () => Math.min(home.pages.length - 1, Math.round($('#pages').scrollLeft / W));
  function dropIcon(id) { home.dock = home.dock.filter(x => x !== id); home.pages = home.pages.map(p => p.filter(x => x !== id)); home.pages.flat().forEach(f => { if (f.items) f.items = f.items.filter(x => x !== id); }); home.pages = home.pages.map(p => p.filter(x => !x.items || x.items.length)); }
  function iconMenu(item, where, b) {
    if (typeof item === 'object') return UI.menu([{ ic: 'pen', label: 'Rename folder', run: () => renameFolder(item) }, { ic: 'grid', label: 'Edit home screen', run: () => edit(true) }], item.folder);
    const a = APPS[item], inFold = where === 'folder';
    UI.menu([...(a.shortcuts || []).map(s => ({ ic: s.ic, label: s.label, run: () => open(item, s.arg, b) })), { ic: 'info', label: 'App settings', run: () => open('settings', { app: item }) },
      inFold && { ic: 'folder', label: 'Move out of folder', run() { dropIcon(item); home.pages[pageNow()].push(item); closeFolder(); saveHome(); } },
      !inFold && { ic: 'grid', label: 'Edit home screen', run: () => edit(true) }, a.pkg && { ic: 'trash', label: 'Uninstall', danger: true, run: () => uninstall(item) }], a.name);
  }
  async function renameFolder(f) { const v = await UI.dialog({ title: 'Rename folder', fields: [{ id: 'n', label: 'Name', value: f.folder, need: true }], ok: 'Rename' }); if (v) { f.folder = v.n; closeFolder(); saveHome(); } }
  function openFolder(f) {
    const o = h('div.shade.fbox', { onclick: e => { if (e.target === o) o.remove(); } }, h('div.fin', h('button.fname', { onclick: () => renameFolder(f), 'aria-label': 'Rename folder ' + f.folder }, f.folder), h('div.grid', f.items.map(i => { const b = iconFor(i, 'folder'); b.addEventListener('click', () => { if (!editing) o.remove(); }); return b; })))); scr().append(o);
  }
  const closeFolder = () => scr().querySelectorAll('.fbox').forEach(x => x.remove());
  function edit(v) { editing = v; if (v) home.pages.push([]); else home.pages = home.pages.filter((p, i) => !i || p.length); saveHome(); }
  function drawHome() {
    const pg = $('#pages'), x = pg.scrollLeft;
    home.dock = home.dock.filter(installed); home.pages = home.pages.map(p => p.map(i => i.items ? (i.items = i.items.filter(installed), i) : i).filter(i => i.items ? i.items.length : installed(i)));
    pg.replaceChildren(...home.pages.map((p, i) => h('div.page', i === 0 && h('div.widgets'), h('div.grid', p.map(it => iconFor(it, i))))));
    $('#dock').replaceChildren(...home.dock.map(i => iconFor(i, 'dock'))); $('#home').classList.toggle('editing', editing); $('#done').hidden = !editing; pg.scrollLeft = x; dots(); paintWidgets();
  }
  function dots() { const n = pageNow(); $('#dots').replaceChildren(...(home.pages.length > 1 ? home.pages.map((_, i) => h('button', { 'aria-label': `Page ${i + 1}`, 'aria-current': String(i === n), onclick: () => $('#pages').scrollTo({ left: i * W, behavior: still() ? 'auto' : 'smooth' }) })) : [])); }
  const WIDGETS = {
    today: () => { const d = new Date(), n = Cal.upcoming(1)[0]; return ['calendar', 'w-clock', h('small', d.toLocaleDateString('en-US', { weekday: 'long' })), h('strong', d.getDate()), h('span', n ? `${n.title}, ${n.date === ymd(d) ? timeText(n.at) : dayText(n.at)}` : 'Nothing planned')]; },
    weather: () => { const w = Sky.now(); return ['weather', 'w-sky', h('small', w.city), h('strong', w.temp + '°'), h('span', w.label + ', simulated')]; },
    tasks: () => { const l = Tasks.all().filter(t => !t.done); return ['tasks', 'w-task', h('small', 'Tasks'), h('strong', l.length), h('span', l[0]?.title || 'All done')]; },
    storage: () => ['settings', 'w-disk', h('small', 'Storage'), h('strong', { style: 'font-size:30px' }, sizeText(K.fs.du('/'))), h('span', K.procs.size + ' processes')],
  };
  function paintWidgets() {
    const el = $('#home .widgets'); if (!el) return;
    el.replaceChildren(...home.widgets.map((k, i) => { const [app, cls, ...kids] = WIDGETS[k](); return h('button.wid.' + cls, { 'aria-label': editing ? `Change ${k} widget` : `Open ${APPS[app].name}`, onclick(e) { if (editing) { const ks = Object.keys(WIDGETS); home.widgets[i] = ks[(ks.indexOf(k) + 1) % ks.length]; saveHome(); } else open(app, null, e.currentTarget); } }, kids); }));
  }

  /* ---------- install and uninstall ---------- */
  function install(id) { K.fs.save(`/apps/${id}/manifest.json`, { id, name: APPS[id].name, version: APPS[id].version, installed: Date.now() }); let p = home.pages.find((q, i) => q.length < (i ? 20 : 12)); if (!p) home.pages.push(p = []); p.push(id); saveHome(); K.emit('apps'); }
  async function uninstall(id) {
    if (!await UI.dialog({ title: `Uninstall ${APPS[id].name}?`, text: 'The app and its data are deleted from this device.', ok: 'Uninstall', danger: true })) return;
    close(id); K.fs.rm('/apps/' + id); K.perm.clear(id); K.inbox.clear(n => n.app === id); K.jobs.list().filter(j => j.app === id).forEach(j => K.jobs.cancel(j.id)); dropIcon(id); saveHome(); K.emit('apps');
  }

  /* ---------- windows ---------- */
  function sysFor(id, proc) {
    const a = APPS[id], gate = async p => a.system || await K.perm.ask(id, p);
    return {
      id, pid: proc.pid, fs: K.fs.scoped(id), every: proc.every, after: proc.after, frame: proc.frame, onExit: f => proc.exits.push(f), ask: gate,
      notify: async n => (await gate('notifications')) && K.notify({ app: id, ...n }),
      schedule: async j => (await gate('notifications')) && K.jobs.add({ app: id, ...j }), cancel: K.jobs.cancel,
      savePhoto: async (src, cap) => (await gate('photos')) && Photos.add(src, cap), contacts: async () => (await gate('contacts')) ? People.all() : [],
      watch: (ev, f) => proc.exits.push(K.on(ev, f)), open: (x, arg) => open(x, arg), close: () => close(id),
    };
  }
  const rectOf = el => { if (!el?.isConnected) return null; const r = el.getBoundingClientRect(), s = scr().getBoundingClientRect(); return { x: (r.left - s.left) / scale, y: (r.top - s.top) / scale, w: r.width / scale, h: r.height / scale }; };
  const findIcon = id => [...scr().querySelectorAll('#home .app-i')].find(b => b.item === id)?.querySelector('.tile');
  const from = r => r ? `translate(${r.x}px,${r.y}px) scale(${r.w / W},${r.h / H})` : 'translateY(60px) scale(.92)';
  function open(id, arg = null, el = null) {
    if (!installed(id)) return UI.toast('That app is not installed');
    if (locked) return unlock(() => open(id, arg));
    closePanels(); closeSearch(); closeFolder(); if (editing) edit(false);
    let L = live.get(id); const was = front, sw = switching; if (sw) endSwitch();
    if (!L) {
      const a = APPS[id], proc = K.spawn({ app: id, name: a.name, bg: !!a.bg }), win = h('article.win', { 'aria-label': a.name });
      const slot = h('div.slot', win, h('div.cap', tile(id, 26), h('b', a.name), UI.ib('x', 'Close ' + a.name, () => { close(id); if (!live.size) goHome(); }))); slot.app = id;
      L = { proc, slot, win }; live.set(id, L); $('#wins').append(slot); cardGestures(slot);
      L.api = K.run(proc, a.open, sysFor(id, proc), win, arg) || {}; if (proc.state === 'dead') return;
    } else { K.resume(L.proc.pid); if (arg !== null) K.run(L.proc, () => L.api.arg?.(arg)); else K.run(L.proc, () => L.api.resume?.()); }
    if (was && was !== id) back2bg(was);
    front = id; order = [id, ...order.filter(x => x !== id)]; for (const [k, l] of live) { l.slot.classList.toggle('fg', k === id); l.win.inert = k !== id; }
    if (was !== id) anim(L.win, [{ transform: from(el ? rectOf(el.querySelector?.('.tile') || el) : null), opacity: .2, borderRadius: '60px' }, { transform: 'none', opacity: 1, borderRadius: '0' }], 330);
    ctxt();
  }
  const back2bg = id => { const l = live.get(id); if (!l) return; K.run(l.proc, () => l.api.suspend?.()); l.slot.classList.remove('fg'); l.win.inert = true; K.suspend(l.proc.pid); };
  function close(id) { const l = live.get(id); if (l) K.kill(l.proc.pid); }
  async function goHome() {
    if (locked) return; closePanels(); closeSearch(); closeFolder(); if (switching) { endSwitch(); front = null; ctxt(); return; }
    if (editing) return edit(false);
    if (!front) return $('#pages').scrollTo({ left: 0, behavior: still() ? 'auto' : 'smooth' });
    if (busy) return; const id = front, l = live.get(id); busy = true; document.activeElement?.blur();
    front = null; ctxt(); l.slot.classList.add('leaving'); await anim(l.win, [{ transform: 'none', opacity: 1 }, { transform: from(rectOf(findIcon(id))), opacity: 0 }], 260); l.slot.classList.remove('leaving'); busy = false;
    if (front !== id) back2bg(id); paintWidgets();
  }
  function switcher() {
    if (locked || switching) return; closePanels(); closeSearch(); closeFolder(); if (editing) edit(false); if (front) back2bg(front);
    if (!live.size) return UI.toast('No apps are open');
    switching = true; front = null; const w = $('#wins'); order.forEach(id => live.get(id) && w.append(live.get(id).slot)); w.classList.add('sw'); w.scrollLeft = 0; ctxt();
  }
  const endSwitch = () => { switching = false; $('#wins').classList.remove('sw'); };
  function cardGestures(slot) {
    let y0 = null, x0; slot.addEventListener('pointerdown', e => { if (switching) { y0 = pt(e).y; x0 = pt(e).x; } });
    slot.addEventListener('pointermove', e => { if (y0 !== null) { const d = pt(e).y - y0; if (d < -10) slot.style.transform = `translateY(${d}px)`; } });
    const end = e => { if (y0 === null) return; const d = pt(e).y - y0, dx = pt(e).x - x0; y0 = null; slot.style.transform = ''; if (e.type === 'pointercancel') return; if (d < -110) { close(slot.app); if (!live.size) goHome(); } else if (Math.hypot(d, dx) < 8 && !e.target.closest('.ib')) open(slot.app); };
    slot.addEventListener('pointerup', end); slot.addEventListener('pointercancel', end); slot.addEventListener('pointerleave', () => { if (y0 !== null) { y0 = null; slot.style.transform = ''; } });
  }
  function neighbour(d) { const l = order.filter(x => live.has(x)); if (!front || l.length < 2) return; const id = d > 0 ? l[1] : l.at(-1), o = order; open(id); if (d > 0) order = [...o.filter(x => x !== front && x !== o[0]), o[0]].filter(x => x !== id), order.unshift(id); }

  /* ---------- lock ---------- */
  function lockFace() {
    const d = new Date(); $('#lock-t').textContent = clockText(d); $('#lock-d').textContent = d.toLocaleDateString('en-US', { weekday: 'long', month: 'long', day: 'numeric' });
  }
  function lock() { if (locked) return; closePanels(); closeSearch(); closeFolder(); scr().querySelectorAll('.shade').forEach(x => x.remove()); if (switching) { endSwitch(); front = null; } if (front) K.suspend(live.get(front).proc.pid); if (editing) edit(false); locked = true; $('#lock').classList.remove('up'); $('#pin').hidden = true; lockFace(); drawNotes(); ctxt(); }
  const hash = s => { let a = 5381, b = 52711; for (const c of 'osier' + s) { a = Math.imul(a, 33) ^ c.charCodeAt(0); b = Math.imul(b, 31) + c.charCodeAt(0) | 0; } return (a >>> 0).toString(36) + (b >>> 0).toString(36); };
  let tries = 0, waitTill = 0, then = null;
  function unlock(next) {
    if (!locked) return next?.(); then = next || null; if (K.get('passcode')) return pinPad();
    locked = false; $('#lock').classList.add('up'); if (front) K.resume(live.get(front).proc.pid); ctxt(); const f = then; then = null; f?.();
  }
  function pinPad() {
    let v = ''; const pin = $('#pin'); pin.hidden = false;
    const draw = m => { msg.textContent = m || 'Enter passcode'; [...dotsEl.children].forEach((d, i) => d.classList.toggle('on', i < v.length)); };
    const key = k => {
      if (Date.now() < waitTill) return draw(`Try again in ${Math.ceil((waitTill - Date.now()) / 1000)} s`);
      if (k === 'del') v = v.slice(0, -1); else if (v.length < 4) v += k; draw();
      if (v.length === 4) { if (hash(v) === K.get('passcode')) { tries = 0; pin.hidden = true; locked = false; $('#lock').classList.add('up'); if (front) K.resume(live.get(front).proc.pid); ctxt(); const f = then; then = null; f?.(); } else { v = ''; if (++tries >= 5) { waitTill = Date.now() + 30000; tries = 0; } draw('Wrong passcode'); anim(dotsEl, [{ transform: 'translateX(-10px)' }, { transform: 'translateX(10px)' }, { transform: 'none' }], 200); } }
    };
    const msg = h('p', 'Enter passcode'), dotsEl = h('div.pd', [0, 1, 2, 3].map(() => h('i')));
    pin.replaceChildren(msg, dotsEl, h('div.pad', [1, 2, 3, 4, 5, 6, 7, 8, 9].map(n => h('button', { onclick: () => key(String(n)) }, n)), h('button.t', { onclick: () => { pin.hidden = true; then = null; } }, 'Cancel'), h('button', { onclick: () => key('0') }, 0), h('button.t', { onclick: () => key('del'), 'aria-label': 'Delete' }, icon('del'))));
    pin.onkeydown = e => { if (/^\d$/.test(e.key)) key(e.key); else if (e.key === 'Backspace') key('del'); }; pin.querySelector('.pad button').focus();
  }

  /* ---------- notifications and quick settings ---------- */
  const noteCard = n => h('div.note', h('button.nb', { onclick() { K.inbox.drop(n.id); open(n.app, n.arg); } }, tile(n.app, 34), h('span.rt', h('b', n.title), h('small', n.body)), h('time', agoText(n.at))), UI.ib('x', 'Dismiss ' + n.title, () => K.inbox.drop(n.id)));
  function drawNotes() {
    const l = K.inbox.list().filter(n => APPS[n.app]); $('#lock-n').replaceChildren(...l.slice(0, 3).map(noteCard), l.length > 3 ? h('p', `${l.length - 3} more in notifications`) : '');
    $('#panel-n').replaceChildren(h('div.ph', h('h2', 'Notifications'), l.length > 0 && UI.btn('Clear all', () => K.inbox.clear(), 'quiet')), h('div.pl', l.length ? l.map(noteCard) : UI.empty('bell', 'No notifications', 'New alerts from your apps collect here.')), h('button.shut', { onclick: closePanels }, 'Close'));
  }
  function drawQuick() {
    const t = (ic, label, k, on = K.get(k), fn = v => K.set(k, v)) => h('button.qt', { 'aria-pressed': String(!!on), onclick: () => { fn(!on); drawQuick(); } }, icon(ic, 26), h('span', label));
    const m = Player.state;
    $('#panel-q').replaceChildren(h('div.ph', h('h2', 'Quick settings')),
      h('div.qg', t('plane', 'Airplane', 'airplane'), t('moon', 'Focus', 'focus'), t('dark', 'Dark', 'mode', dark(), v => K.set('mode', v ? 'dark' : 'light')), t('torch', 'Torch', '', !$('#torch').hidden, v => { $('#torch').hidden = !v; if (v) closePanels(); })),
      h('label.qs', icon('sun'), UI.slider('Brightness', K.get('brightness'), v => K.set('brightness', v), .15)), h('label.qs', icon('vol'), UI.slider('Volume', K.get('volume'), v => K.set('volume', v))),
      m.track && h('div.now', h('span.rt', h('b', m.track.name), h('small', m.playing ? 'Playing' : 'Paused')), UI.ib('prev', 'Previous track', () => Player.skip(-1)), UI.ib(m.playing ? 'pause' : 'play', m.playing ? 'Pause' : 'Play', () => Player.toggle()), UI.ib('next', 'Next track', () => Player.skip(1))),
      h('div.qg', t('clock', 'Timer', '', false, () => open('clock', { tab: 2 })), t('calc', 'Calculator', '', false, () => open('calculator')), t('camera', 'Camera', '', false, () => open('camera')), t('lock', 'Lock', '', false, lock)), h('button.shut', { onclick: closePanels }, 'Close'));
  }
  function panel(id) { const o = $('#' + id), was = o.classList.contains('on'); closePanels(); if (was) return; id === 'panel-n' ? drawNotes() : drawQuick(); o.classList.add('on'); o.inert = false; }
  function closePanels() { for (const p of ['#panel-n', '#panel-q']) { $(p).classList.remove('on'); $(p).inert = true; } }
  let bt; function banner(n) {
    if (K.get('focus') || !APPS[n.app]) return; K.audio.chime(); if (locked) return;
    const b = $('#banner'); clearTimeout(bt); b.replaceChildren(noteCard(n)); b.classList.add('on'); bt = setTimeout(() => b.classList.remove('on'), 4500);
  }

  /* ---------- search ---------- */
  function search() { if (locked || editing) return; closePanels(); const s = $('#search'); s.hidden = false; const i = $('#q'); i.value = ''; results(''); i.focus({ preventScroll: true }); }
  const closeSearch = () => { $('#search').hidden = true; };
  function results(q) {
    q = q.trim().toLowerCase(); const out = [], add = (t, l) => l.length && out.push(UI.list(t, ...l.slice(0, 5))), has = s => String(s).toLowerCase().includes(q);
    if (/\d/.test(q) && /[-+*/^%×÷(]/.test(q)) { try { out.push(UI.list('Calculator', UI.row({ title: K.calc(q).toLocaleString('en-US', { maximumFractionDigits: 10 }), sub: q, onclick: () => open('calculator', { expr: q }) }))); } catch { /* not an expression */ } }
    const apps = appList().filter(a => !q || has(a.name)); if (apps.length) out.push(h('section.list', h('h3', q ? 'Apps' : 'All apps'), h('div.grid', apps.map(a => iconFor(a.id, 'search')))));
    if (q) {
      add('Contacts', People.all().filter(c => has(c.name) || has(c.phone)).map(c => UI.row({ lead: UI.avatar(c.name, 32), title: c.name, sub: c.phone, onclick: () => open('phone', { contact: c.id }) })));
      add('Notes', Notes.all().filter(n => has(n.text)).map(n => UI.row({ ic: 'note', title: n.text.split('\n')[0] || 'New note', onclick: () => open('notes', { id: n.id }) })));
      add('Tasks', Tasks.all().filter(n => has(n.title)).map(n => UI.row({ ic: 'check', title: n.title, sub: n.done ? 'Done' : 'To do', onclick: () => open('tasks') })));
      add('Events', Cal.all().filter(n => has(n.title)).map(n => UI.row({ ic: 'cal', title: n.title, sub: dayText(n.at), onclick: () => open('calendar', { date: n.date }) })));
      if (!out.length) out.push(UI.empty('search', 'No results', 'Try an app, a contact, a note or a sum such as 18 * 7.'));
    }
    $('#res').replaceChildren(...out);
  }

  /* ---------- calls (simulated) and alarms ---------- */
  function call(c, incoming = false) {
    if ($('#call').childElementCount) return; const el = $('#call'); let t0 = 0, loop, muted = false, spk = false, state = incoming ? 'incoming' : 'dialling', keys = false, timers = [], tones = '';
    const later = (ms, f) => timers.push(setTimeout(f, ms));
    const end = why => { timers.forEach(clearTimeout); clearInterval(loop); People.log({ name: c.name, phone: c.phone, at: Date.now(), kind: incoming ? (t0 ? 'in' : 'missed') : 'out', secs: t0 ? Math.round((Date.now() - t0) / 1000) : 0 }); if (incoming && !t0 && why !== 'declined') K.notify({ app: 'phone', title: 'Missed call', body: c.name, arg: { tab: 1 } }); state = why || 'Call ended'; el.replaceChildren(h('h2', c.name), h('p', why === 'declined' ? 'Declined' : why || 'Call ended')); setTimeout(() => { el.replaceChildren(); el.hidden = true; }, 900); };
    const answer = () => { K.audio.ready(); timers.forEach(clearTimeout); clearInterval(loop); state = 'live'; t0 = Date.now(); loop = setInterval(tick, 500); draw(); };
    const tick = () => { const s = $('#call-s'); if (s) s.textContent = durText((Date.now() - t0) / 1000); };
    const rb = (ic, label, on, f) => h('button.cb', { 'aria-pressed': String(on), onclick: f }, h('span', icon(ic, 28)), label);
    function draw() {
      el.hidden = false; el.replaceChildren(...[h('div.who', UI.avatar(c.name, 104), h('h2', c.name), h('p#call-s'.split('#')[0], { id: 'call-s' }, state === 'live' ? '0:00' : state === 'incoming' ? 'Incoming call' : 'Calling…'), h('small', 'Simulated call')),
        state === 'incoming' ? h('div.cg.two', h('button.cb.no', { onclick: () => end('declined') }, h('span', icon('hang', 30)), 'Decline'), h('button.cb.yes', { onclick: answer }, h('span', icon('phone', 30)), 'Answer'))
          : [keys ? h('div.keys', h('output', tones), h('div.pad', '123456789*0#'.split('').map(k => h('button', { onclick() { tones += k; dtmf(k); draw(); } }, k)))) : null, h('div.cg', rb(muted ? 'mute' : 'mic', 'Mute', muted, () => { muted = !muted; draw(); }), rb('grid', 'Keypad', keys, () => { keys = !keys; draw(); }), rb('vol', 'Speaker', spk, () => { spk = !spk; draw(); })), h('div.cg.two', h('button.cb.no', { onclick: () => end() }, h('span', icon('hang', 30)), 'End'))]].flat().filter(Boolean));
      if (state === 'live') tick();
    }
    K.audio.ready(); draw();
    if (incoming) { const ring = () => { if (!K.get('focus')) [660, 880, 660].forEach((f, i) => later(i * 160, () => K.audio.tone(f, .22, { type: 'triangle' }))); }; ring(); loop = setInterval(ring, 2000); later(20000, () => end('Missed call')); }
    else if (!K.online()) later(700, () => end('Airplane mode is on')); else { K.audio.tone(440, .9, { gain: .08 }); later(1600, () => K.audio.tone(440, .9, { gain: .08 })); later(3000, answer); }
  }
  const dtmf = k => { const i = '123456789*0#'.indexOf(k); if (i < 0) return; K.audio.ready(); K.audio.tone([697, 770, 852, 941][i / 3 | 0], .14, { gain: .1 }); K.audio.tone([1209, 1336, 1477][i % 3], .14, { gain: .1 }); };
  function ring(j) {
    const el = $('#ring'); K.audio.ready(); el.hidden = false; const beep = () => [0, .18, .36].forEach(d => { const c = K.audio.ready(); if (c) K.audio.tone(988, .14, { type: 'square', gain: .08, at: c.currentTime + d }); }); beep(); const t = setInterval(beep, 1100);
    const stop = () => { clearInterval(t); clearTimeout(auto); el.hidden = true; el.replaceChildren(); }; const auto = setTimeout(() => { stop(); K.notify({ app: j.app, title: 'Missed: ' + j.title, body: j.body }); }, 60000);
    el.replaceChildren(icon('bell', 64), h('h2', j.title), h('p', j.body), UI.btn('Snooze 5 minutes', () => { stop(); K.jobs.add({ ...j, id: j.id + '-snooze', at: Date.now() + 300000 }); }, 'quiet'), UI.btn('Stop', stop)); el.querySelector('.btn:last-child').focus();
  }

  /* ---------- gestures ---------- */
  function gestures() {
    const bar = $('#bar'); let s = null, hold, did = false;
    bar.addEventListener('pointerdown', e => { s = pt(e); did = false; bar.setPointerCapture(e.pointerId); });
    bar.addEventListener('pointermove', e => {
      if (!s) return; const p = pt(e), up = s.y - p.y, l = front && live.get(front);
      if (up > 12 && l) l.win.style.transform = `translateY(${-up * .5}px) scale(${Math.max(.6, 1 - up / 900)})`;
      clearTimeout(hold); if (up > 90) hold = setTimeout(() => { if (s) { s = null; did = true; if (l) l.win.style.transform = ''; switcher(); } }, 260);
    });
    const end = e => {
      clearTimeout(hold); if (!s) return; const p = pt(e), up = s.y - p.y, dx = p.x - s.x; s = null; const l = front && live.get(front); if (l) l.win.style.transform = '';
      if (e.type === 'pointercancel') return; if (up > 40) { did = true; locked ? unlock() : goHome(); } else if (Math.abs(dx) > 60) { did = true; neighbour(dx < 0 ? 1 : -1); }
    };
    bar.addEventListener('pointerup', end); bar.addEventListener('pointercancel', end); bar.addEventListener('click', () => { if (did) { did = false; return; } locked ? unlock() : goHome(); });
    for (const [id, p] of [['#stat-l', 'panel-n'], ['#stat-r', 'panel-q']]) $(id).addEventListener('click', () => panel(p));
    let y = null, id = null; const st = $('#stat'); st.addEventListener('pointerdown', e => { y = pt(e).y; id = pt(e).x < W / 2 ? 'panel-n' : 'panel-q'; });
    addEventListener('pointerup', e => { if (y !== null && pt(e).y - y > 50) panel(id); y = null; });
    for (const q of ['#panel-n', '#panel-q']) { let a = null; $(q).addEventListener('pointerdown', e => { a = e.target.matches('input') ? null : pt(e).y; }); $(q).addEventListener('pointerup', e => { if (a !== null && a - pt(e).y > 70) closePanels(); a = null; }); }
    /* lock: swipe up. home: swipe down for search, drag sideways with a mouse, long-press to edit */
    let ly = null; $('#lock').addEventListener('pointerdown', e => { ly = pt(e).y; }); $('#lock').addEventListener('pointerup', e => { if (ly !== null && ly - pt(e).y > 60 && $('#pin').hidden) unlock(); ly = null; });
    const pg = $('#pages'); let g = null, lp; pg.addEventListener('scroll', () => { const n = pageNow(); if ($('#dots').children[n]?.getAttribute('aria-current') !== 'true') dots(); }, { passive: true });
    const H0 = $('#home'); H0.addEventListener('pointerdown', e => { g = { ...pt(e), sl: pg.scrollLeft, mouse: e.pointerType === 'mouse' }; clearTimeout(lp); if (!e.target.closest('button')) lp = setTimeout(() => { if (g && !editing) edit(true); }, 600); });
    H0.addEventListener('pointermove', e => { if (!g) return; const p = pt(e); if (Math.hypot(p.x - g.x, p.y - g.y) > 8) clearTimeout(lp); if (g.mouse && !editing) { pg.style.scrollSnapType = 'none'; pg.scrollLeft = g.sl - (p.x - g.x); } });
    addEventListener('pointerup', e => { clearTimeout(lp); if (!g) return; const p = pt(e), q = g; g = null; if (q.mouse && !editing) { const d = q.x - p.x, n = Math.round(q.sl / W) + (Math.abs(d) > 50 ? Math.sign(d) : 0); pg.scrollTo({ left: n * W, behavior: still() ? 'auto' : 'smooth' }); setTimeout(() => { pg.style.scrollSnapType = ''; }, 350); } if (p.y - q.y > 70 && Math.abs(p.x - q.x) < 60 && q.y > 50) search(); });
    addEventListener('pointercancel', () => { g = null; clearTimeout(lp); });
    $('#q').addEventListener('input', e => results(e.target.value)); $('#q').addEventListener('keydown', e => { if (e.key === 'Enter') $('#res button')?.click(); }); $('#search-x').addEventListener('click', closeSearch); $('#find').addEventListener('click', search); $('#done').addEventListener('click', () => edit(false)); $('#torch').addEventListener('click', () => { $('#torch').hidden = true; });
    $('#wins').addEventListener('click', e => { if (switching && e.target.id === 'wins') goHome(); });
    addEventListener('keydown', e => { if (e.key !== 'Escape' || scr().querySelector('.shade')) return; if (!$('#search').hidden) closeSearch(); else if ($('.panel.on')) closePanels(); else goHome(); });
    addEventListener('pointerdown', () => K.audio.ready(), { once: true });
  }

  /* ---------- boot ---------- */
  async function boot() {
    await K.init(); home = K.fs.json('/system/home.json', null) || structuredClone(DEFAULT_HOME);
    if (!K.fs.exists('/system/seeded')) { Seed.run(); K.fs.write('/system/seeded', '1'); }
    K.perm.prompt = (app, p) => UI.dialog({ title: `Allow ${APPS[app].name} to use ${K.perm.names[p]}?`, text: 'You can change this later in Settings.', ok: 'Allow', cancel: 'Don’t allow' });
    K.on('setting', k => { look(); if (['wallpaper', 'mode'].includes(k)) paintWall(); status(); if ($('#panel-q').classList.contains('on') && !['brightness', 'volume'].includes(k)) drawQuick(); });
    K.on('notes', () => { drawNotes(); drawHome(); }); K.on('notify', banner); K.on('ring', ring); K.on('music', () => { if ($('#panel-q').classList.contains('on')) drawQuick(); });
    K.on('storage-error', () => UI.toast('Storage is full. Recent changes may not be kept.'));
    K.on('exit', ({ proc, why }) => { const l = live.get(proc.app); if (!l || l.proc !== proc) return; l.slot.remove(); live.delete(proc.app); order = order.filter(x => x !== proc.app); if (front === proc.app) { front = null; ctxt(); } if (why === 'crash') UI.toast(proc.name + ' stopped unexpectedly'); });
    navigator.getBattery?.().then(b => { batt = b; b.onlevelchange = status; status(); }).catch(() => {});
    K.spawn({ app: 'kernel', name: 'scheduler', daemon: true }).every(500, () => K.jobs.tick()); K.spawn({ app: 'shell', name: 'shell', daemon: true }).every(5000, status); Msg.start();
    look(); fit(); gestures(); drawHome(); drawNotes(); status(); closePanels(); ctxt(); addEventListener('resize', () => { fit(); drawHome(); });
    const auto = () => { look(); paintWall(); }; matchMedia('(prefers-color-scheme: dark)').addEventListener('change', auto); new MutationObserver(auto).observe(document.documentElement, { attributeFilter: ['data-theme'] });
    addEventListener('visibilitychange', () => K.flush()); const b = $('#boot'); await anim(b, [{ opacity: 1 }, { opacity: 1, offset: .6 }, { opacity: 0 }], 900); b.remove(); K.emit('ready');
  }
  async function reset() { if (await UI.dialog({ title: 'Erase everything?', text: 'All data, installed apps and settings on this device are deleted and the sample content is restored.', ok: 'Erase', danger: true })) { await K.wipe(); location.reload(); } }
  return { open, close, goHome, switcher, lock, unlock, panel, closePanels, search, results, install, uninstall, installed, appList, tile, call, dtmf, ring, anim, still, pt, hash, reset, edit, boot, dark, live, get front() { return front; }, get locked() { return locked; }, get scale() { return scale; } };
})();
