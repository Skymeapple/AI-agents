'use strict';
/* Data services shared by apps, search and widgets. Each one is a thin layer over a JSON file. */
const store = (path, dflt) => ({ all: () => K.fs.json(path, dflt), save: v => K.fs.save(path, v) });

const People = (() => {
  const s = store('/home/contacts.json', []), r = store('/apps/phone/data/recents.json', []);
  return { all: () => s.all().sort((a, b) => a.name.localeCompare(b.name)), get: id => s.all().find(c => c.id === id), put(c) { s.save([...s.all().filter(x => x.id !== c.id), c]); K.emit('contacts'); }, del(id) { s.save(s.all().filter(x => x.id !== id)); K.emit('contacts'); }, byPhone: p => s.all().find(c => c.phone.replace(/\D/g, '') === p.replace(/\D/g, '')),
    recents: r.all, log(x) { r.save([{ id: uid(), ...x }, ...r.all()].slice(0, 50)); K.emit('recents'); }, clearRecents() { r.save([]); K.emit('recents'); } };
})();

const Notes = (() => { const s = store('/apps/notes/data/notes.json', []); return { all: () => s.all().sort((a, b) => (b.pin || 0) - (a.pin || 0) || b.at - a.at), put(n) { s.save([...s.all().filter(x => x.id !== n.id), n]); }, del(id) { s.save(s.all().filter(x => x.id !== id)); } }; })();

const Tasks = (() => {
  const s = store('/apps/tasks/data/tasks.json', []);
  const put = t => { s.save(s.all().some(x => x.id === t.id) ? s.all().map(x => x.id === t.id ? t : x) : [...s.all(), t]); K.jobs.cancel('task-' + t.id); if (t.due && !t.done && t.due > Date.now()) K.jobs.add({ id: 'task-' + t.id, app: 'tasks', at: t.due, title: t.title, body: 'Task due now' }); };
  return { all: s.all, put, del(id) { s.save(s.all().filter(x => x.id !== id)); K.jobs.cancel('task-' + id); } };
})();

const Cal = (() => {
  const s = store('/apps/calendar/data/events.json', []);
  const at = e => { const d = fromYmd(e.date), [H, m] = (e.time || '09:00').split(':'); d.setHours(H, m); return +d; };
  const all = () => s.all().map(e => ({ ...e, at: at(e) })).sort((a, b) => a.at - b.at);
  return { all, on: d => all().filter(e => e.date === d), upcoming: n => all().filter(e => e.at > Date.now()).slice(0, n),
    put(e) { delete e.at; s.save([...s.all().filter(x => x.id !== e.id), e]); K.jobs.cancel('event-' + e.id); const t = at(e) - (+e.alert || 0) * 60000; if (e.alert !== 'none' && t > Date.now()) K.jobs.add({ id: 'event-' + e.id, app: 'calendar', at: t, title: e.title, body: +e.alert ? `In ${e.alert} minutes` : 'Starting now', arg: { date: e.date } }); },
    del(id) { s.save(s.all().filter(x => x.id !== id)); K.jobs.cancel('event-' + id); } };
})();

const Photos = (() => {
  const meta = store('/media/photos.json', {}), dir = '/media/photos/';
  return { all() { const m = meta.all(); return K.fs.ls('/media/photos').map(f => ({ name: f.name, path: f.path, at: f.mtime, size: f.size, ...m[f.name] })).sort((a, b) => b.at - a.at); }, src: n => K.fs.read(dir + n),
    add(src, cap = '', at = Date.now()) { const m = meta.all(); let i = Object.keys(m).length + 1, n; do n = `IMG_${String(i++).padStart(4, '0')}.jpg`; while (K.fs.exists(dir + n)); K.fs.write(dir + n, src); m[n] = { at, cap, fav: false }; meta.save(m); K.emit('photos'); return n; },
    set(n, p) { const m = meta.all(); m[n] = { ...m[n], ...p }; meta.save(m); }, del(n) { K.fs.rm(dir + n); const m = meta.all(); delete m[n]; meta.save(m); if (K.get('wallpaper') === dir + n) K.set('wallpaper', 'stems'); K.emit('photos'); } };
})();

/* Simulated climate: a pure function of city and date, so it is stable between visits. */
const Sky = (() => {
  const C = { Lisbon: [17, 6, .35, 'Europe/Lisbon'], Reykjavik: [5, 6, .6, 'Atlantic/Reykjavik'], Nairobi: [19, 2, .3, 'Africa/Nairobi'], Osaka: [17, 11, .4, 'Asia/Tokyo'], Quito: [15, 1, .5, 'America/Guayaquil'] };
  const day = (city, d) => { const [m, a, w] = C[city], n = Math.floor((d - new Date(d.getFullYear(), 0, 0)) / 864e5), r = Art.rng(n * 131 + d.getFullYear() + city.length * 977 + city.charCodeAt(0)), mean = m - a * Math.cos((n - 20) / 365 * 6.283) + (r() - .5) * 5, x = r(), wet = x < w; return { hi: Math.round(mean + 3 + r() * 3), lo: Math.round(mean - 3 - r() * 3), wet, wind: Math.round(5 + r() * 25), hum: Math.round(45 + r() * 25 + (wet ? 20 : 0)), ic: wet ? 'rain' : x < w + .25 ? 'cloud' : 'sun', label: wet ? 'Rain' : x < w + .25 ? 'Cloudy' : 'Clear', chance: Math.round(wet ? 55 + r() * 40 : r() * 25) }; };
  const local = city => new Date(new Date().toLocaleString('en-US', { timeZone: C[city][3] }));
  const at = (d, H) => Math.round((d.hi + d.lo) / 2 - (d.hi - d.lo) / 2 * Math.cos((H - 4) / 24 * 6.283));
  const now = (city = K.fs.json('/apps/weather/data/city.json', 'Lisbon')) => { const t = local(city), d = day(city, t); return { city, t, ...d, temp: at(d, t.getHours()) }; };
  return { cities: Object.keys(C), day, now, at };
})();

/* Message delivery and simulated replies, run by a background service process. */
const Msg = (() => {
  const s = store('/apps/messages/data/threads.json', {}); let svc, open = null;
  const say = (id, m) => { const t = s.all(); (t[id] ||= { read: Date.now(), log: [] }).log.push({ id: uid(), at: Date.now(), ...m }); s.save(t); K.emit('msg', id); };
  const typing = new Set();
  const answer = (c, q) => {
    q = q.toLowerCase(); const pick = l => l[Math.floor(Math.random() * l.length)];
    if (/\b(hi|hey|hello)\b/.test(q)) return pick(['Hey! How is it going?', 'Hi! Good timing.']);
    if (/thank/.test(q)) return pick(['Any time.', 'Happy to help!']);
    if (/when|time|tomorrow|today/.test(q)) return pick(['Around six works for me.', 'Let me check my calendar and tell you.']);
    if (/where/.test(q)) return 'The boathouse, by the east gate.';
    if (/\?/.test(q)) return pick(['Yes, I think so.', 'Not sure yet. Can I get back to you?', 'Sounds right to me.']);
    return pick(['Got it.', 'Nice, tell me more.', 'Ha, that is great.', 'Okay, noted.']);
  };
  function deliver(id, m) { const c = People.get(id); if (!c) return; svc.after(1100, () => { typing.add(id); K.emit('msg', id); svc.after(1700, () => { typing.delete(id); if (K.online()) receive(id, answer(c, m.text || 'photo')); else K.emit('msg', id); }); }); }
  function receive(id, text) { say(id, { me: false, text }); const c = People.get(id); if (open === id && Shell.front === 'messages' && !Shell.locked) seen(id); else K.notify({ app: 'messages', title: c?.name || 'Unknown', body: text, arg: { id } }); }
  function send(id, m) { const on = K.online(); say(id, { me: true, ...m, st: on ? 'Delivered' : 'Waiting for connection' }); if (on) deliver(id, m); }
  function seen(id) { const t = s.all(); if (t[id]) { t[id].read = Date.now(); s.save(t); } K.inbox.clear(n => n.app === 'messages' && n.arg?.id === id); }
  return { all: s.all, send, receive, seen, typing, unread: t => t.log.filter(m => !m.me && m.at > t.read).length, watch(id) { open = id; }, del(id) { const t = s.all(); delete t[id]; s.save(t); K.emit('msg', id); },
    start() { svc = K.spawn({ app: 'messages.service', name: 'message delivery', daemon: true }); K.on('setting:airplane', off => { if (off) return; const t = s.all(); for (const id in t) for (const m of t[id].log) if (m.st === 'Waiting for connection') { m.st = 'Delivered'; deliver(id, m); } s.save(t); K.emit('msg'); }); } };
})();

/* Four original pieces, generated note by note from a seed and played with Web Audio. */
const Player = (() => {
  const T = [['Willow bank', 'stems', 84, 220, [0, 3, 5, 7, 10], 21, 'triangle'], ['Slow ferry', 'lake', 66, 196, [0, 2, 4, 7, 9], 5, 'sine'], ['Copper kites', 'dunes', 112, 247, [0, 2, 3, 7, 9], 33, 'triangle'], ['Cold lantern', 'peaks', 74, 185, [0, 2, 3, 5, 7, 10], 48, 'sine']].map(([name, art, bpm, root, scale, seed, wave], i) => ({ i, name, art, bpm, root, scale, seed, wave, steps: 256 }));
  const st = { track: null, playing: false, step: 0, loop: 'all' }; let proc, bus, next = 0, stop;
  const hz = (t, d) => t.root * 2 ** ((t.scale[((d % t.scale.length) + t.scale.length) % t.scale.length] + 12 * Math.floor(d / t.scale.length)) / 12), sec = t => 60 / t.bpm / 2;
  function note(t, n, at) {
    const bar = n >> 4, r = Art.rng(t.seed * 1000 + (bar % 4 === 3 ? 90 + (bar >> 2) : bar % 2) * 16 + n % 16), a = r(), root = [0, 3, 1, 4][bar % 4];
    if (n % 8 === 0) K.audio.tone(hz(t, root) / 2, sec(t) * 8, { type: 'sine', gain: .2, at, out: bus }); if (n % 16 === 0) for (const k of [0, 2, 4]) K.audio.tone(hz(t, root + k), sec(t) * 15, { type: 'sine', gain: .05, at, out: bus });
    if (n > 15 && a < .58) K.audio.tone(hz(t, root + Math.floor(r() * 7)) * 2, sec(t) * (2 + r() * 3), { type: t.wave, gain: .11, at, out: bus });
  }
  function halt() { stop?.(); stop = null; if (bus) { bus.gain.value = 0; bus = null; } st.playing = false; }
  function play(i = st.track?.i ?? 0, step) {
    const c = K.audio.ready(), t = T[i]; halt(); if (step === undefined) step = st.track === t ? st.step : 0; st.track = t; st.step = step; if (!c || !proc) return; bus = K.audio.bus(); next = c.currentTime + .08; st.playing = true;
    stop = proc.every(90, () => { if (c.state !== 'running') { next = c.currentTime + .08; return; } while (next < c.currentTime + .3) { note(t, st.step++, next); next += sec(t); if (st.step >= t.steps) { if (st.loop === 'one') st.step = 0; else return skip(1); } } }); K.emit('music');
  }
  const skip = d => play(((st.track?.i ?? 0) + d + T.length) % T.length, 0);
  return { tracks: T, state: st, sec, play, skip, toggle() { st.playing ? halt() : play(); K.emit('music'); }, seek(s) { st.playing ? play(st.track.i, s) : st.step = s; K.emit('music'); }, attach(p) { proc = p; p.exits.push(() => { halt(); proc = null; st.track = null; K.emit('music'); }); } };
})();

const Seed = { run() {
  const now = Date.now(), H = 36e5, day = n => { const d = new Date(); d.setDate(d.getDate() + n); return ymd(d); };
  const ppl = [['mara', 'Mara Voss', '555-0142', 'Runs the boathouse'], ['ilan', 'Ilan Reyes', '555-0117', 'Cycling club'], ['priya', 'Priya Nair', '555-0163', 'Studio, second floor'], ['tomas', 'Tomas Lind', '555-0128', ''], ['juno', 'Juno Abara', '555-0181', 'Prefers messages']].map(([id, name, phone, note]) => ({ id, name, phone, note }));
  K.fs.save('/home/contacts.json', ppl);
  const m = (me, text, ago) => ({ id: uid(), me, text, at: now - ago * H, ...(me && { st: 'Delivered' }) });
  K.fs.save('/apps/messages/data/threads.json', { mara: { read: now - H, log: [m(false, 'The new canoes arrived this morning', 3), m(true, 'Finally! What colour are they?', 2.8), m(false, 'Red, obviously. Come and see them on Saturday?', .3)] }, priya: { read: now, log: [m(true, 'Proofs look great, sending them to print', 26), m(false, 'Perfect, thank you!', 25.5)] }, ilan: { read: now, log: [m(false, 'Ride is moved to 7:30, bring lights', 50), m(true, 'Will do', 49)] } });
  K.fs.save('/apps/phone/data/recents.json', [{ id: 'r1', name: 'Mara Voss', phone: '555-0142', at: now - 4 * H, kind: 'in', secs: 312 }, { id: 'r2', name: 'Tomas Lind', phone: '555-0128', at: now - 28 * H, kind: 'missed', secs: 0 }]);
  [['Boathouse Saturday', 'Life jackets x4\nDry bag\nThermos\nAsk Mara about the red canoe', 5], ['Welcome to Notes', 'Type to edit. Everything saves as you go.\n\nThe first line becomes the title. Pin the notes you want on top.', 30], ['Bread, attempt 6', '500 g flour\n350 g water\n10 g salt\n100 g starter\n\nLonger second rise this time.', 60]].forEach(([t, b, ago], i) => Notes.put({ id: 'note' + i, text: t + '\n' + b, at: now - ago * H, pin: i === 0 }));
  [['Charge bike lights', now + 5 * H], ['Book the print room', 0], ['Return library books', now + 50 * H]].forEach(([title, due], i) => Tasks.put({ id: 'task' + i, title, due, done: false })); Tasks.put({ id: 'task9', title: 'Send proofs to Priya', due: 0, done: true });
  [['Design review', 1, '10:00', 'Studio, second floor'], ['Canoe trip', 4, '09:30', 'Boathouse, east gate'], ['Dinner with Juno', 2, '19:00', ''], ['Dentist', 9, '08:45', '']].forEach(([title, d, time, place], i) => Cal.put({ id: 'ev' + i, title, date: day(d), time, place, alert: '15' }));
  [['stems', 3, 'Osier bed at dusk'], ['lake', 9, 'First still morning'], ['peaks', 4, 'The high pass'], ['dunes', 14, 'Wind had dropped'], ['moss', 6, 'Moss ridge'], ['night', 8, 'Walking back late'], ['lake', 31, 'Evening ferry'], ['peaks', 22, 'Second camp']].forEach(([k, s, cap], i) => Photos.add(Art.jpeg(k, s), cap, now - (i * 31 + 6) * H));
  K.fs.write('/home/Documents/Read me.txt', 'Welcome to Osier.\n\nThis folder is yours. Files you import or write in Terminal live here.\n\nTry this in Terminal:\n  echo hello > /home/Documents/hello.txt\n  ls /home/Documents\n  ps'); K.fs.mkdir('/home/Downloads');
  K.notify({ app: 'calendar', title: 'Design review', body: 'Tomorrow at 10:00, Studio, second floor', arg: { date: day(1) } }); K.notify({ app: 'messages', title: 'Mara Voss', body: 'Red, obviously. Come and see them on Saturday?', arg: { id: 'mara' } });
} };
