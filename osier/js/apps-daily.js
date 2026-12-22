'use strict';
/* Phone, Messages, Calendar, Notes, Tasks, Clock, Weather, Calculator */
OS.app({ id: 'phone', name: 'Phone', icon: 'phone', color: '#2f7d4f', system: true, shortcuts: [{ ic: 'grid', label: 'Keypad', arg: { tab: 2 } }], open(sys, root, arg) {
  let num = '';
  const dial = (name, phone) => Shell.call({ name, phone });
  const editor = async c => {
    const v = await UI.dialog({ title: c.id ? 'Edit contact' : 'New contact', ok: 'Save', extra: c.id && { label: 'Delete', value: 'del' }, fields: [{ id: 'name', label: 'Name', value: c.name, need: true }, { id: 'phone', label: 'Phone', value: c.phone, type: 'tel', need: true }, { id: 'note', label: 'Note', value: c.note }] });
    if (v === 'del') { People.del(c.id); tabs.nav.home(); } else if (v) { People.put({ id: c.id || uid(), ...v }); tabs.nav.redraw(); }
  };
  const card = id => ({ title: 'Contact', actions: () => UI.btn('Edit', () => editor(People.get(id)), 'quiet'), body(b) {
    const c = People.get(id); if (!c) return b.append(UI.empty('person', 'Contact removed', ''));
    b.append(h('div.hero', UI.avatar(c.name, 96), h('h2', c.name), h('p', c.phone), h('div.two', UI.btn('Call', () => dial(c.name, c.phone)), UI.btn('Message', () => sys.open('messages', { id }), 'quiet'))), c.note ? UI.list('Note', UI.row({ title: c.note })) : '');
  } });
  const tabs = UI.tabs(root, [
    { name: 'Contacts', ic: 'person', view: { title: 'Contacts', actions: () => UI.ib('plus', 'New contact', () => editor({})), body(b) { const l = People.all(); b.append(l.length ? UI.list('', l.map(c => UI.row({ lead: UI.avatar(c.name, 38), title: c.name, sub: c.phone, chev: true, onclick: () => tabs.nav.push(card(c.id)) }))) : UI.empty('person', 'No contacts', 'Add someone with the plus button.')); } } },
    { name: 'Recents', ic: 'clock', view: { title: 'Recents', actions: () => People.recents().length > 0 && UI.btn('Clear', () => People.clearRecents(), 'quiet'), body(b) { K.inbox.clear(n => n.app === 'phone'); const l = People.recents(); b.append(l.length ? UI.list('', l.map(r => UI.row({ lead: UI.avatar(r.name, 38), title: r.name, danger: r.kind === 'missed', sub: ({ in: 'Incoming', out: 'Outgoing', missed: 'Missed' })[r.kind] + (r.secs ? ', ' + durText(r.secs) : ''), right: agoText(r.at), onclick: () => dial(r.name, r.phone) }))) : UI.empty('phone', 'No recent calls', '')); } } },
    { name: 'Keypad', ic: 'grid', view: { title: 'Keypad', body(b, v) {
      const known = People.byPhone(num); b.append(h('div.dialer', h('output', num || ' '), h('small', known ? known.name : ' '), h('div.pad', '123456789*0#'.split('').map(k => h('button', { onclick() { if (num.length < 16) num += k; Shell.dtmf(k); v.draw(); } }, k))), h('div.two', h('button.cb.yes', { 'aria-label': 'Call', onclick() { if (num) dial(known?.name || num, num); } }, h('span', icon('phone', 28))), UI.ib('del', 'Delete digit', () => { num = num.slice(0, -1); v.draw(); }))));
    } } },
  ]);
  sys.watch('recents', () => tabs.nav.redraw()); sys.watch('contacts', () => tabs.nav.redraw());
  const go = a => { if (a?.tab !== undefined) tabs.go(a.tab); if (a?.contact) { tabs.go(0); tabs.nav.home(); tabs.nav.push(card(a.contact)); } }; go(arg); return { arg: go };
} });

OS.app({ id: 'messages', name: 'Messages', icon: 'chat', color: '#0d7f79', system: true, open(sys, root, arg) {
  const nav = UI.nav(root); let cur = null; const drafts = {};
  const thread = id => ({ id, cls: 'chat', title: () => People.get(id)?.name || 'Unknown', leave() { cur = null; Msg.watch(null); },
    actions: () => People.get(id) && UI.ib('phone', 'Call', () => Shell.call(People.get(id))),
    body(b) {
      const t = Msg.all()[id] || { log: [] }; let day = '';
      if (!t.log.length) b.append(UI.empty('chat', 'New conversation', 'Replies here are simulated.'));
      t.log.forEach((m, i) => { const d = dayText(m.at); if (d !== day) b.append(h('p.when', day = d)); b.append(h('div.bub' + (m.me ? '.me' : ''), m.img ? h('img', { src: K.fs.exists('/media/photos/' + m.img) ? Photos.src(m.img) : '', alt: 'Photo ' + m.img }) : m.text)); if (m.me && i === t.log.length - 1) b.append(h('small.st', m.st + ' ' + timeText(m.at))); });
      if (Msg.typing.has(id)) b.append(h('div.bub.typing', { 'aria-label': 'Typing' }, h('i'), h('i'), h('i')));
    },
    foot(v) {
      const f = h('input', { id: 'msg-in', 'aria-label': 'Message', placeholder: 'Message', autocomplete: 'off', value: drafts[id] || '', oninput: e => { drafts[id] = e.target.value; } });
      return h('form.compose', { onsubmit(e) { e.preventDefault(); const x = f.value.trim(); if (!x) return; drafts[id] = ''; Msg.send(id, { text: x }); root.querySelector('#msg-in')?.focus(); } },
        UI.ib('image', 'Send a photo', () => pick(id)), f, h('button.ib.go', { type: 'submit', 'aria-label': 'Send', onclick(e) { e.preventDefault(); e.currentTarget.form.requestSubmit(); } }, icon('up')));
    } });
  const pick = id => nav.push({ title: 'Choose a photo', body(b) { b.append(h('div.gal', Photos.all().map(p => h('button', { 'aria-label': p.cap || p.name, onclick() { nav.pop(); Msg.send(id, { img: p.name }); } }, h('img', { src: Photos.src(p.name), alt: '' }))))); } });
  const show = id => { if (cur?.id === id) return; nav.home(); cur = thread(id); Msg.watch(id); Msg.seen(id); nav.push(cur); bottom(); };
  const bottom = () => { if (cur?.main) cur.main.scrollTop = 1e6; };
  nav.push({ title: 'Messages', actions: () => UI.ib('pen', 'New message', () => nav.push({ title: 'New message', body(b) { b.append(UI.list('To', People.all().map(c => UI.row({ lead: UI.avatar(c.name, 38), title: c.name, sub: c.phone, onclick: () => show(c.id) })))); } })),
    body(b) {
      const t = Msg.all(), l = Object.entries(t).filter(([, x]) => x.log.length).sort((a, c) => c[1].log.at(-1).at - a[1].log.at(-1).at);
      b.append(l.length ? UI.list('', l.map(([id, x]) => { const n = Msg.unread(x), m = x.log.at(-1), name = People.get(id)?.name || 'Unknown', r = UI.row({ lead: UI.avatar(name, 46), title: name, sub: Msg.typing.has(id) ? 'Typing…' : (m.me ? 'You: ' : '') + (m.text || 'Photo'), right: h('span', agoText(m.at), n > 0 && h('em.cnt', n)), onclick: () => show(id) }); r.addEventListener('contextmenu', e => { e.preventDefault(); UI.menu([{ ic: 'trash', label: 'Delete conversation', danger: true, run: () => Msg.del(id) }], name); }); return r; })) : UI.empty('chat', 'No conversations', 'Start one with the pen button.'), h('p.hint', 'Contacts and replies are simulated. Nothing leaves this device.'));
    } });
  sys.watch('msg', id => { const v = cur; if (!v) return nav.redraw(); if (id && id !== v.id) return; const had = root.querySelector('#msg-in') === document.activeElement; v.draw(); bottom(); if (had) root.querySelector('#msg-in')?.focus(); });
  if (arg?.id) show(arg.id);
  return { arg: a => a?.id && show(a.id), suspend: () => Msg.watch(null), resume: () => { if (cur) { Msg.watch(cur.id); Msg.seen(cur.id); cur.draw(); bottom(); } else nav.redraw(); } };
} });

OS.app({ id: 'calendar', name: 'Calendar', icon: 'cal', color: '#a8243a', system: true, shortcuts: [{ ic: 'plus', label: 'New event', arg: { add: 1 } }], open(sys, root, arg) {
  let sel = arg?.date || ymd(new Date()), mon = fromYmd(sel.slice(0, 7) + '-01'); const nav = UI.nav(root);
  const edit = async e => {
    const v = await UI.dialog({ title: e.id ? 'Edit event' : 'New event', ok: 'Save', extra: e.id && { label: 'Delete', value: 'del' }, fields: [{ id: 'title', label: 'Title', value: e.title, need: true }, { id: 'date', label: 'Date', type: 'date', value: e.date || sel, need: true }, { id: 'time', label: 'Time', type: 'time', value: e.time || '09:00', need: true }, { id: 'place', label: 'Place', value: e.place }, { id: 'alert', label: 'Alert', type: 'select', value: e.alert || '15', options: [['none', 'None'], ['0', 'At start'], ['5', '5 minutes before'], ['15', '15 minutes before'], ['60', '1 hour before']] }] });
    if (v === 'del') Cal.del(e.id); else if (v) { Cal.put({ id: e.id || uid(), ...v }); sel = v.date; mon = fromYmd(sel.slice(0, 7) + '-01'); } nav.redraw();
  };
  const step = d => { mon = new Date(mon.getFullYear(), mon.getMonth() + d, 1); sel = ymd(mon); nav.redraw(); };
  nav.push({ title: () => mon.toLocaleDateString('en-US', { month: 'long', year: 'numeric' }), actions: () => [UI.ib('back', 'Previous month', () => step(-1)), UI.ib('chev', 'Next month', () => step(1)), UI.ib('plus', 'New event', () => edit({}))], body(b) {
    const start = new Date(mon); start.setDate(1 - mon.getDay()); const has = new Set(Cal.all().map(e => e.date)), today = ymd(new Date()), cells = [];
    for (let i = 0; i < 42; i++) { const d = new Date(start); d.setDate(d.getDate() + i); const k = ymd(d); cells.push(h('button' + (k === today ? '.today' : '') + (d.getMonth() !== mon.getMonth() ? '.off' : '') + (has.has(k) ? '.has' : ''), { 'aria-pressed': String(k === sel), 'aria-label': dayText(d) + (has.has(k) ? ', has events' : ''), onclick() { sel = k; if (d.getMonth() !== mon.getMonth()) mon = new Date(d.getFullYear(), d.getMonth(), 1); nav.redraw(); } }, d.getDate())); }
    const l = Cal.on(sel); b.append(h('div.cal', ['S', 'M', 'T', 'W', 'T', 'F', 'S'].map(d => h('span', d)), cells), l.length ? UI.list(dayText(fromYmd(sel), { weekday: 'long', month: 'long', day: 'numeric' }), l.map(e => UI.row({ title: e.title, sub: e.place, right: timeText(e.at), onclick: () => edit(e) }))) : UI.list(dayText(fromYmd(sel), { weekday: 'long', month: 'long', day: 'numeric' }), UI.row({ title: 'Nothing planned', sub: 'Tap to add an event', onclick: () => edit({}) })));
    b.append(UI.btn('Go to today', () => { sel = today; mon = fromYmd(today.slice(0, 7) + '-01'); nav.redraw(); }, 'quiet'));
  } });
  const go = a => { if (a?.date) { sel = a.date; mon = fromYmd(sel.slice(0, 7) + '-01'); nav.redraw(); } if (a?.add) edit({}); }; if (arg?.add) sys.after(350, () => edit({})); return { arg: go, resume: () => nav.redraw() };
} });

OS.app({ id: 'notes', name: 'Notes', icon: 'note', color: '#c98a12', system: true, shortcuts: [{ ic: 'plus', label: 'New note', arg: { add: 1 } }], open(sys, root, arg) {
  const nav = UI.nav(root); let q = '';
  const page = id => ({ title: 'Note', actions: v => { const n = Notes.all().find(x => x.id === id); return [UI.ib('star', n?.pin ? 'Unpin note' : 'Pin note', () => { const m = Notes.all().find(x => x.id === id); Notes.put({ ...m, pin: !m.pin }); v.draw(); }, n?.pin ? 'on' : ''), UI.ib('trash', 'Delete note', async () => { if (await UI.dialog({ title: 'Delete this note?', ok: 'Delete', danger: true })) { Notes.del(id); nav.pop(); } })]; },
    body(b) { const n = Notes.all().find(x => x.id === id), c = h('p.when', n.at ? `Edited ${dayText(n.at)}, ${timeText(n.at)}` : ''); b.append(c, h('textarea.paper', { id: 'note-text', 'aria-label': 'Note text', placeholder: 'Start writing', value: n.text, oninput(e) { Notes.put({ ...Notes.all().find(x => x.id === id), text: e.target.value, at: Date.now() }); c.textContent = 'Saved'; } })); },
    leave() { const n = Notes.all().find(x => x.id === id); if (n && !n.text.trim()) Notes.del(id); } });
  const add = () => { const id = uid(); Notes.put({ id, text: '', at: Date.now() }); nav.push(page(id)); root.querySelector('.pg:last-child textarea').focus(); };
  nav.push({ title: 'Notes', actions: () => UI.ib('plus', 'New note', add), body(b) {
    const out = h('div'), draw = () => { const l = Notes.all().filter(n => n.text.toLowerCase().includes(q.toLowerCase())); out.replaceChildren(l.length ? UI.list('', l.map(n => { const [t, ...r] = n.text.split('\n'); return UI.row({ ic: n.pin ? 'star' : 'note', tint: '#c98a12', title: t || 'New note', sub: r.join(' ').trim() || 'No more text', right: agoText(n.at), onclick: () => nav.push(page(n.id)) }); })) : UI.empty('note', q ? 'No matches' : 'No notes', q ? '' : 'Write one with the plus button.')); };
    b.append(h('input.find', { id: 'notes-q', type: 'search', 'aria-label': 'Search notes', placeholder: 'Search notes', value: q, oninput(e) { q = e.target.value; draw(); } }), out); draw();
  } });
  const go = a => { if (a?.add) add(); if (a?.id && Notes.all().some(n => n.id === a.id)) { nav.home(); nav.push(page(a.id)); } }; go(arg); return { arg: go };
} });

OS.app({ id: 'tasks', name: 'Tasks', icon: 'check', color: '#5b3a86', system: true, shortcuts: [{ ic: 'plus', label: 'New task', arg: { add: 1 } }], open(sys, root, arg) {
  const nav = UI.nav(root); let showDone = true; const loc = t => t ? `${ymd(new Date(t))}T${pad(new Date(t).getHours())}:${pad(new Date(t).getMinutes())}` : '';
  const edit = async t => { const v = await UI.dialog({ title: t.id ? 'Edit task' : 'New task', ok: 'Save', extra: t.id && { label: 'Delete', value: 'del' }, fields: [{ id: 'title', label: 'Task', value: t.title, need: true }, { id: 'due', label: 'Remind me at (optional)', type: 'datetime-local', value: loc(t.due) }] }); if (v === 'del') Tasks.del(t.id); else if (v) Tasks.put({ id: t.id || uid(), done: !!t.done, title: v.title, due: v.due ? +new Date(v.due) : 0 }); nav.redraw(); };
  nav.push({ title: 'Tasks', actions: () => UI.ib('plus', 'New task', () => edit({})), body(b) {
    const all = Tasks.all(), item = t => h('div.row.task' + (t.done ? '.done' : ''), h('button.ck', { role: 'checkbox', 'aria-checked': String(t.done), 'aria-label': t.title, onclick() { Tasks.put({ ...t, done: !t.done }); nav.redraw(); } }), h('button.rt', { onclick: () => edit(t) }, h('b', t.title), t.due > 0 && h('small' + (!t.done && t.due < Date.now() ? '.late' : ''), `${dayText(t.due)}, ${timeText(t.due)}`)));
    const todo = all.filter(t => !t.done).sort((a, c) => (a.due || 9e15) - (c.due || 9e15)), done = all.filter(t => t.done);
    b.append(h('div.meter', { 'aria-hidden': 'true' }, h('i', { style: `width:${all.length ? done.length / all.length * 100 : 0}%` })), h('p.hint', `${done.length} of ${all.length} done`), todo.length ? UI.list('To do', todo.map(item)) : UI.empty('check', 'All done', 'Add a task with the plus button.'));
    if (done.length) b.append(h('div.bar2', UI.btn(showDone ? 'Hide done' : 'Show done', () => { showDone = !showDone; nav.redraw(); }, 'quiet'), UI.btn('Clear done', () => { done.forEach(t => Tasks.del(t.id)); nav.redraw(); }, 'quiet')), showDone ? UI.list('Done', done.map(item)) : '');
  } });
  if (arg?.add) sys.after(350, () => edit({})); return { arg: a => a?.add && edit({}), resume: () => nav.redraw() };
} });

OS.app({ id: 'clock', name: 'Clock', icon: 'clock', color: '#23262f', system: true, shortcuts: [{ ic: 'clock', label: 'Set a timer', arg: { tab: 2 } }], open(sys, root, arg) {
  const fs = sys.fs, DAYS = ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']; const alarms = () => fs.json('alarms.json', []), zones = () => fs.json('zones.json', ['Lisbon', 'Osaka', 'Nairobi']);
  const TZ = { Lisbon: 'Europe/Lisbon', Osaka: 'Asia/Tokyo', Nairobi: 'Africa/Nairobi', 'New York': 'America/New_York', London: 'Europe/London', Quito: 'America/Guayaquil', Sydney: 'Australia/Sydney', Mumbai: 'Asia/Kolkata', 'São Paulo': 'America/Sao_Paulo', Reykjavik: 'Atlantic/Reykjavik' };
  const put = a => { fs.save('alarms.json', [...alarms().filter(x => x.id !== a.id), a].sort((x, y) => x.time.localeCompare(y.time))); ClockJobs.arm(a); };
  const editAlarm = async a => { const v = await UI.dialog({ title: a.id ? 'Edit alarm' : 'New alarm', ok: 'Save', extra: a.id && { label: 'Delete', value: 'del' }, fields: [{ id: 'time', label: 'Time', type: 'time', value: a.time || '07:00', need: true }, { id: 'label', label: 'Label', value: a.label || 'Alarm', need: true }, { id: 'rep', label: 'Repeat', type: 'select', value: a.rep || 'once', options: [['once', 'Once'], ['daily', 'Every day'], ['week', 'Weekdays'], ['weekend', 'Weekends']] }] }); if (v === 'del') { fs.save('alarms.json', alarms().filter(x => x.id !== a.id)); K.jobs.cancel('alarm-' + a.id); } else if (v) put({ id: a.id || uid(), on: true, ...v }); tabs.nav.redraw(); };
  const sw = fs.json('stopwatch.json', { t0: 0, acc: 0, laps: [] }), saveSw = () => fs.save('stopwatch.json', sw), el = () => sw.acc + (sw.t0 ? Date.now() - sw.t0 : 0), cs = t => `${pad(Math.floor(t / 60000))}:${pad(Math.floor(t / 1000) % 60)}.${pad(Math.floor(t / 10) % 100)}`;
  const timer = () => K.jobs.list().find(j => j.id === 'timer'), tf = () => fs.json('timer.json', { len: 300, left: 0 }); let live = [];
  const tabs = UI.tabs(root, [
    { name: 'World', ic: 'sun', view: { title: 'World clock', actions: () => UI.ib('plus', 'Add city', () => UI.menu(Object.keys(TZ).filter(z => !zones().includes(z)).map(z => ({ ic: 'plus', label: z, run() { fs.save('zones.json', [...zones(), z]); tabs.nav.redraw(); } })), 'Add city')), body(b) {
      const d = new Date(), a = (n, l, w, c) => `<line x1="100" y1="100" x2="${100 + l * Math.sin(n * 6.2832)}" y2="${100 - l * Math.cos(n * 6.2832)}" stroke="${c}" stroke-width="${w}" stroke-linecap="round"/>`;
      const f = h('div.face'); f.innerHTML = '<svg viewBox="0 0 200 200" role="img" aria-label="Analogue clock"><circle cx="100" cy="100" r="96" fill="var(--card)"/>' + [...Array(12)].map((_, i) => `<line x1="100" y1="${i % 3 ? 14 : 12}" x2="100" y2="${i % 3 ? 20 : 26}" stroke="var(--ink)" stroke-width="${i % 3 ? 2 : 4}" transform="rotate(${i * 30} 100 100)"/>`).join('') + a((d.getHours() % 12 + d.getMinutes() / 60) / 12, 48, 7, 'var(--ink)') + a((d.getMinutes() + d.getSeconds() / 60) / 60, 72, 5, 'var(--ink)') + a(d.getSeconds() / 60, 78, 2, 'var(--acc)') + '<circle cx="100" cy="100" r="6" fill="var(--acc)"/></svg>';
      b.append(f, UI.list('', zones().map(z => h('div.row', h('span.rt', h('b', z), h('small', d.toLocaleDateString('en-US', { timeZone: TZ[z], weekday: 'long' }))), h('span.big', d.toLocaleTimeString('en-US', { timeZone: TZ[z], hour: 'numeric', minute: '2-digit', hour12: !K.get('clock24') })), UI.ib('x', 'Remove ' + z, () => { fs.save('zones.json', zones().filter(x => x !== z)); tabs.nav.redraw(); })))));
    } } },
    { name: 'Alarms', ic: 'bell', view: { title: 'Alarms', actions: () => UI.ib('plus', 'New alarm', () => editAlarm({})), body(b) { const l = alarms(); b.append(l.length ? UI.list('', l.map(a => h('div.row', h('button.rt', { onclick: () => editAlarm(a) }, h('b.big', timeText(+fromYmd(ymd(new Date())) + (+a.time.slice(0, 2) * 60 + +a.time.slice(3)) * 60000)), h('small', a.label + ', ' + ({ once: 'once', daily: 'every day', week: 'weekdays', weekend: 'weekends' })[a.rep])), UI.toggle(a.label, a.on, on => put({ ...a, on }))))) : UI.empty('bell', 'No alarms', 'Alarms ring while Osier is open.')); } } },
    { name: 'Timer', ic: 'undo', view: { title: 'Timer', body(b, v) {
      const j = timer(), s = tf(), o = h('output.huge'); live = [() => { const x = timer(); if (j && !x) return v.draw(); o.textContent = durText(x ? (x.at - Date.now()) / 1000 : s.left || s.len); }]; live[0]();
      const go = n => { fs.save('timer.json', { len: s.len, left: 0 }); K.jobs.add({ id: 'timer', app: 'clock', kind: 'alarm', at: Date.now() + n * 1000, title: 'Timer done', body: durText(s.len) }); v.draw(); };
      b.append(o); if (!j && !s.left) b.append(h('div.chips', [10, 60, 180, 300, 600, 1500].map(n => h('button', { 'aria-pressed': String(n === s.len), onclick() { fs.save('timer.json', { len: n, left: 0 }); v.draw(); } }, n < 60 ? n + ' s' : n / 60 + ' min'))), h('div.two', UI.btn('−1 min', () => { fs.save('timer.json', { len: Math.max(10, s.len - 60), left: 0 }); v.draw(); }, 'quiet'), UI.btn('+1 min', () => { fs.save('timer.json', { len: s.len + 60, left: 0 }); v.draw(); }, 'quiet')));
      b.append(h('div.two', (j || s.left > 0) && UI.btn('Cancel', () => { K.jobs.cancel('timer'); fs.save('timer.json', { len: s.len, left: 0 }); v.draw(); }, 'quiet'), j ? UI.btn('Pause', () => { fs.save('timer.json', { len: s.len, left: (j.at - Date.now()) / 1000 }); K.jobs.cancel('timer'); v.draw(); }) : UI.btn(s.left ? 'Resume' : 'Start', () => go(s.left || s.len))));
    } } },
    { name: 'Stopwatch', ic: 'play', view: { title: 'Stopwatch', body(b, v) {
      const o = h('output.huge'); live = [() => { o.textContent = cs(el()); }]; live[0]();
      b.append(o, h('div.two', UI.btn(sw.t0 ? 'Lap' : 'Reset', () => { if (sw.t0) sw.laps.unshift(el()); else Object.assign(sw, { acc: 0, laps: [] }); saveSw(); v.draw(); }, 'quiet'), UI.btn(sw.t0 ? 'Stop' : 'Start', () => { if (sw.t0) { sw.acc = el(); sw.t0 = 0; } else sw.t0 = Date.now(); saveSw(); v.draw(); })), sw.laps.length ? UI.list('Laps', sw.laps.map((t, i) => UI.row({ title: 'Lap ' + (sw.laps.length - i), sub: 'at ' + cs(t), right: cs(t - (sw.laps[i + 1] || 0)) }))) : '');
    } } },
  ]);
  let k = 0; sys.every(50, () => { const w = root.querySelector('.tabs [aria-current=page]').textContent; if (w === 'World') { if (++k % 20 === 0) tabs.nav.redraw(); } else if (w !== 'Alarms') live.forEach(f => f()); });
  if (arg?.tab) tabs.go(arg.tab); return { arg: a => a?.tab !== undefined && tabs.go(a.tab), resume: () => tabs.nav.redraw() };
} });
const ClockJobs = {
  next(a, from = new Date()) { for (let i = 0; i < 8; i++) { const d = new Date(from); d.setDate(d.getDate() + i); d.setHours(+a.time.slice(0, 2), +a.time.slice(3), 0, 0); const w = d.getDay(), end = w === 0 || w === 6; if (d > from && !(a.rep === 'week' && end) && !(a.rep === 'weekend' && !end)) return +d; } },
  arm(a) { K.jobs.cancel('alarm-' + a.id); if (a.on) K.jobs.add({ id: 'alarm-' + a.id, app: 'clock', kind: 'alarm', at: ClockJobs.next(a), title: a.label, body: 'Alarm', arg: { tab: 1 } }); },
};
K.on('job', j => { if (!j.id.startsWith('alarm-') || j.id.endsWith('-snooze')) return; const f = '/apps/clock/data/alarms.json', l = K.fs.json(f, []), a = l.find(x => 'alarm-' + x.id === j.id); if (!a) return; if (a.rep === 'once') { a.on = false; K.fs.save(f, l); } else ClockJobs.arm(a); });

OS.app({ id: 'weather', name: 'Weather', icon: 'cloud', color: '#2f5fa8', system: true, open(sys, root) {
  const nav = UI.nav(root); nav.push({ title: () => Sky.now().city, cls: 'sky', actions: () => UI.btn('City', () => UI.menu(Sky.cities.map(c => ({ ic: 'sun', label: c, run() { sys.fs.save('city.json', c); nav.redraw(); } })), 'Choose a city'), 'quiet'), body(b) {
    const w = Sky.now(), days = [...Array(7)].map((_, i) => { const d = new Date(w.t); d.setDate(d.getDate() + i); return [d, Sky.day(w.city, d)]; }), lo = Math.min(...days.map(d => d[1].lo)), hi = Math.max(...days.map(d => d[1].hi));
    b.append(h('div.hero', icon(w.ic, 88), h('strong.temp', w.temp + '°'), h('p', `${w.label}. High ${w.hi}°, low ${w.lo}°`)), h('div.hours', { tabindex: 0, 'aria-label': 'Next 12 hours' }, [...Array(12)].map((_, i) => { const d = new Date(+w.t + i * 36e5); return h('div', h('small', i ? (K.get('clock24') ? pad(d.getHours()) : (d.getHours() % 12 || 12) + (d.getHours() < 12 ? ' AM' : ' PM')) : 'Now'), icon(w.ic, 22), h('b', Sky.at(Sky.day(w.city, d), d.getHours()) + '°')); })),
      UI.list('Seven days', days.map(([d, x], i) => h('div.row.wx', h('b', i ? d.toLocaleDateString('en-US', { weekday: 'short' }) : 'Today'), icon(x.ic, 20), h('small', x.lo + '°'), h('span.range', h('i', { style: `left:${(x.lo - lo) / (hi - lo) * 100}%;right:${(hi - x.hi) / (hi - lo) * 100}%` })), h('small', x.hi + '°')))), UI.list('Details', UI.row({ title: 'Wind', right: w.wind + ' km/h' }), UI.row({ title: 'Humidity', right: w.hum + '%' }), UI.row({ title: 'Chance of rain', right: w.chance + '%' })), h('p.hint', 'Simulated forecast, generated on this device. Not real weather.'));
  } }); return { resume: () => nav.redraw() };
} });

OS.app({ id: 'calculator', name: 'Calculator', icon: 'calc', color: '#b5561c', system: true, open(sys, root, arg) {
  let ex = arg?.expr || '', done = false; const hist = () => sys.fs.json('history.json', []); const nav = UI.nav(root), show = v => (+v).toLocaleString('en-US', { maximumFractionDigits: 10 });
  const press = k => {
    if (k === 'C') ex = ''; else if (k === 'del') ex = done ? '' : ex.replace(/([a-z√π]+\(?|.)$/u, '');
    else if (k === '=') { try { const v = K.calc(ex); sys.fs.save('history.json', [{ ex, v }, ...hist()].slice(0, 40)); ex = String(v); done = true; draw(); return; } catch (e) { out.textContent = e.message === 'undefined' ? 'Undefined' : 'Check the sum'; return; } }
    else if (k === '( )') { const o = ex.split('(').length, c = ex.split(')').length; ex += o > c && /[\d)%π]$/.test(ex) ? ')' : '('; } else ex = (done && /[\d.√π]/.test(k) ? '' : ex) + k;
    done = false; draw();
  };
  let inp, out; const draw = () => { inp.textContent = ex || '0'; inp.scrollLeft = 1e6; try { out.textContent = ex && !done && !/^[\d.]+$/.test(ex) ? '= ' + show(K.calc(ex)) : ''; } catch { out.textContent = ''; } };
  nav.push({ title: 'Calculator', cls: 'calc', actions: () => UI.ib('clock', 'History', () => nav.push({ title: 'History', actions: v => UI.btn('Clear', () => { sys.fs.save('history.json', []); v.draw(); }, 'quiet'), body(b) { const l = hist(); b.append(l.length ? UI.list('', l.map(x => UI.row({ title: show(x.v), sub: x.ex, onclick() { ex = String(x.v); nav.pop(); } }))) : UI.empty('calc', 'No history', '')); } })),
    body(b) { b.append(h('div.scrn', inp = h('output'), out = h('small', { 'aria-live': 'polite' })), h('div.keys', ['C', '( )', '%', '÷', '√', '7', '8', '9', '×', '^', '4', '5', '6', '−', 'π', '1', '2', '3', '+', 'del', '0', '.', '='].map(k => h('button' + (/^[\d.]$/.test(k) ? '' : k === '=' ? '.eq' : '.op'), { 'aria-label': ({ del: 'Delete', C: 'Clear', '=': 'Equals' })[k], onclick: () => press(k) }, k === 'del' ? icon('del') : k)))); draw(); } });
  root.tabIndex = -1; root.addEventListener('keydown', e => { const k = ({ '*': '×', '/': '÷', '-': '−', Enter: '=', Backspace: 'del', '(': '(', ')': ')' })[e.key] || e.key; if (/^[\d.+%^=×÷−()]$/.test(k) || k === 'del') { e.preventDefault(); if (k === '(' || k === ')') { ex += k; draw(); } else press(k); } }); root.focus({ preventScroll: true });
  return { arg: a => { if (a?.expr) { ex = a.expr; done = false; nav.home(); } }, resume: () => root.focus({ preventScroll: true }) };
} });
