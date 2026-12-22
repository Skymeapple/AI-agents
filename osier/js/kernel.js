'use strict';
/* Osier kernel: event bus, file system, settings, processes, permissions,
   notifications, scheduled jobs, audio. No DOM access, so it also runs in Node. */
const K = (() => {
  /* ---------- event bus ---------- */
  const subs = {};
  const on = (ev, fn) => { (subs[ev] ||= new Set()).add(fn); return () => subs[ev].delete(fn); };
  const emit = (ev, data) => { for (const fn of [...(subs[ev] || [])]) { try { fn(data); } catch (e) { console.error(ev, e); } } };

  /* ---------- file system: held in memory, written through to IndexedDB ---------- */
  const nodes = new Map([['/', { k: 'd', m: 0 }]]);
  let db = null, dirty = new Set(), flushing = null;
  const TOP = ['/', '/system', '/apps', '/media', '/media/photos', '/home'];
  const norm = (p, cwd = '/') => {
    const out = [];
    for (const s of (p.startsWith('/') ? p : cwd + '/' + p).split('/')) {
      if (s === '..') out.pop(); else if (s && s !== '.') out.push(s);
    }
    return '/' + out.join('/');
  };
  const parent = p => norm(p + '/..');
  const base = p => p.slice(p.lastIndexOf('/') + 1);
  const touch = p => {
    dirty.add(p);
    if (db && !flushing) flushing = Promise.resolve().then(flush);
  };
  function flush() {
    flushing = null;
    if (!db || !dirty.size) return Promise.resolve();
    const batch = [...dirty]; dirty.clear();
    return new Promise(done => {
      const tx = db.transaction('f', 'readwrite'), st = tx.objectStore('f');
      for (const p of batch) nodes.has(p) ? st.put(nodes.get(p), p) : st.delete(p);
      tx.oncomplete = done;
      tx.onabort = tx.onerror = () => { emit('storage-error', tx.error); done(); };
    });
  }
  const fail = (code, p) => { const e = new Error(`${p}: ${code}`); e.code = code; throw e; };
  const fs = {
    norm, base, parent,
    exists: p => nodes.has(norm(p)),
    isDir: p => nodes.get(norm(p))?.k === 'd',
    stat(p) { p = norm(p); const n = nodes.get(p) || fail('no such file', p); return { path: p, dir: n.k === 'd', size: n.k === 'd' ? fs.du(p) : n.v.length, mtime: n.m }; },
    mkdir(p) {
      p = norm(p);
      if (nodes.has(p)) { if (nodes.get(p).k !== 'd') fail('not a directory', p); return p; }
      fs.mkdir(parent(p)); nodes.set(p, { k: 'd', m: Date.now() }); touch(p); emit('fs', p); return p;
    },
    write(p, v) {
      p = norm(p);
      if (nodes.get(p)?.k === 'd') fail('is a directory', p);
      fs.mkdir(parent(p)); nodes.set(p, { k: 'f', v: String(v), m: Date.now() }); touch(p); emit('fs', p); return p;
    },
    read(p) { p = norm(p); const n = nodes.get(p) || fail('no such file', p); if (n.k === 'd') fail('is a directory', p); return n.v; },
    ls(p) {
      p = norm(p); const n = nodes.get(p) || fail('no such file', p); if (n.k !== 'd') fail('not a directory', p);
      return [...nodes.keys()].filter(q => q !== '/' && parent(q) === p).sort().map(q => ({ name: base(q), ...fs.stat(q) }));
    },
    rm(p) {
      p = norm(p); nodes.has(p) || fail('no such file', p); if (TOP.includes(p)) fail('protected', p);
      for (const q of [...nodes.keys()]) if (q === p || q.startsWith(p + '/')) { nodes.delete(q); touch(q); }
      emit('fs', p);
    },
    mv(a, b) {
      a = norm(a); b = norm(b); nodes.has(a) || fail('no such file', a); if (TOP.includes(a)) fail('protected', a);
      if (fs.isDir(b)) b = norm(base(a), b);
      if (b === a) return b;
      if (b.startsWith(a + '/')) fail('cannot move into itself', a);
      if (nodes.has(b)) fail('already exists', b);
      fs.mkdir(parent(b));
      for (const q of [...nodes.keys()]) if (q === a || q.startsWith(a + '/')) {
        const t = b + q.slice(a.length); nodes.set(t, nodes.get(q)); nodes.delete(q); touch(q); touch(t);
      }
      emit('fs', b); return b;
    },
    cp(a, b) { const v = fs.read(a); if (fs.isDir(b)) b = norm(base(norm(a)), norm(b)); return fs.write(b, v); },
    du(p) { p = norm(p); let n = 0; for (const [q, x] of nodes) if (x.k === 'f' && (p === '/' || q === p || q.startsWith(p + '/'))) n += x.v.length; return n; },
    json(p, dflt) { try { return JSON.parse(fs.read(p)); } catch { return dflt; } },
    save: (p, v) => fs.write(p, JSON.stringify(v)),
    /* An app sees only its own directory; any path that climbs out is refused. */
    scoped(app) {
      const root = `/apps/${app}/data`;
      const at = p => { const q = norm(root + '/' + p); return q === root || q.startsWith(root + '/') ? q : fail('outside sandbox', p); };
      return { root, read: p => fs.read(at(p)), write: (p, v) => fs.write(at(p), v), json: (p, d) => fs.json(at(p), d), save: (p, v) => fs.save(at(p), v), rm: p => fs.rm(at(p)), exists: p => fs.exists(at(p)) };
    },
  };
  const openDB = () => new Promise(res => {
    if (typeof indexedDB === 'undefined') return res(null);
    const t = setTimeout(() => res(null), 2000);
    try {
      const r = indexedDB.open('osier', 1);
      r.onupgradeneeded = () => r.result.createObjectStore('f');
      r.onsuccess = () => { clearTimeout(t); res(r.result); };
      r.onerror = () => { clearTimeout(t); res(null); };
    } catch { clearTimeout(t); res(null); }
  });
  async function init() {
    db = await openDB();
    if (db) await new Promise(done => {
      const c = db.transaction('f').objectStore('f').openCursor();
      c.onsuccess = () => { const x = c.result; if (!x) return done(); nodes.set(x.key, x.value); x.continue(); };
      c.onerror = done;
    });
    for (const p of TOP) fs.mkdir(p);
    notes = fs.json('/system/notifications.json', []);
    jobList = fs.json('/system/jobs.json', []);
    conf = { ...DEFAULTS, ...fs.json('/system/settings.json', {}) };
    perms = fs.json('/system/permissions.json', {});
  }
  async function wipe() {
    for (const p of [...procs.values()]) kill(p.pid);
    nodes.clear(); dirty.clear();
    if (db) await new Promise(r => { const t = db.transaction('f', 'readwrite'); t.objectStore('f').clear(); t.oncomplete = t.onerror = r; });
  }

  /* ---------- settings ---------- */
  const DEFAULTS = { mode: 'auto', wallpaper: 'stems', accent: '#0d7f79', text: 1, brightness: 1, volume: .5, airplane: false, focus: false, sounds: true, clock24: false, passcode: '', muted: {} };
  let conf = { ...DEFAULTS };
  const get = k => conf[k];
  const set = (k, v) => { conf[k] = v; fs.save('/system/settings.json', conf); emit('setting', k); emit('setting:' + k, v); };
  const online = () => !conf.airplane;

  /* ---------- processes: each owns its timers, so it can really be suspended or killed ---------- */
  const procs = new Map();
  let nextPid = 1;
  function run(p, fn, ...a) {
    if (p.state === 'dead') return;
    const t = now();
    try { return fn(...a); }
    catch (e) { console.error(`[${p.app}]`, e); p.error = e; kill(p.pid, 'crash'); }
    finally { p.cpu += now() - t; }
  }
  const now = () => (typeof performance !== 'undefined' ? performance.now() : Date.now());
  function spawn({ app, name = app, bg = false, daemon = false }) {
    const p = { pid: nextPid++, app, name, bg, daemon, state: 'running', started: Date.now(), cpu: 0, timers: new Set(), exits: [] };
    const arm = t => {
      t.at = now();
      if (t.kind === 'every') t.h = setInterval(() => run(p, t.fn), t.ms);
      else if (t.kind === 'after') t.h = setTimeout(() => { p.timers.delete(t); run(p, t.fn); }, t.left);
      else t.h = requestAnimationFrame(function f(ts) { if (p.state !== 'running' || !p.timers.has(t)) return; t.h = requestAnimationFrame(f); run(p, t.fn, ts); });
    };
    const disarm = t => {
      if (t.kind === 'every') clearInterval(t.h);
      else if (t.kind === 'after') { clearTimeout(t.h); t.left = Math.max(0, t.left - (now() - t.at)); }
      else cancelAnimationFrame(t.h);
    };
    const add = t => { if (p.state === 'dead') return () => {}; p.timers.add(t); if (p.state === 'running') arm(t); return () => { disarm(t); p.timers.delete(t); }; };
    p.every = (ms, fn) => add({ kind: 'every', ms, fn });
    p.after = (ms, fn) => add({ kind: 'after', left: ms, fn });
    p.frame = fn => add({ kind: 'frame', fn });
    p.arm = arm; p.disarm = disarm;
    procs.set(p.pid, p); emit('proc', p); return p;
  }
  const suspend = pid => { const p = procs.get(pid); if (!p || p.state !== 'running' || p.bg || p.daemon) return; p.timers.forEach(p.disarm); p.state = 'suspended'; emit('proc', p); };
  const resume = pid => { const p = procs.get(pid); if (!p || p.state !== 'suspended') return; p.state = 'running'; p.timers.forEach(p.arm); emit('proc', p); };
  function kill(pid, why = 'exit') {
    const p = procs.get(pid); if (!p) return false;
    p.timers.forEach(p.disarm); p.timers.clear(); p.state = 'dead'; procs.delete(pid);
    for (const f of p.exits) { try { f(); } catch (e) { console.error(e); } }
    emit('exit', { proc: p, why }); emit('proc', p); return true;
  }

  /* ---------- permissions ---------- */
  let perms = {};
  const PERMS = { photos: 'your photos', camera: 'the camera', contacts: 'your contacts', notifications: 'notifications' };
  const perm = {
    names: PERMS,
    state: (app, x) => perms[app]?.[x],
    all: app => perms[app] || {},
    set(app, x, v) { (perms[app] ||= {})[x] = v; fs.save('/system/permissions.json', perms); emit('perm', { app, x, v }); },
    clear(app) { delete perms[app]; fs.save('/system/permissions.json', perms); },
    prompt: async () => false, // replaced by the shell
    async ask(app, x) {
      if (perms[app]?.[x] === undefined) perm.set(app, x, !!(await perm.prompt(app, x)));
      return perms[app][x];
    },
  };

  /* ---------- notifications ---------- */
  let notes = [];
  const saveNotes = () => { fs.save('/system/notifications.json', notes); emit('notes'); };
  function notify({ app, title, body = '', arg = null, tag = null }) {
    if (conf.muted[app]) return null;
    if (tag) notes = notes.filter(n => n.tag !== tag);
    const n = { id: 'n' + Date.now().toString(36) + Math.random().toString(36).slice(2, 6), app, title, body, arg, tag, at: Date.now() };
    notes.unshift(n); notes = notes.slice(0, 40); saveNotes(); emit('notify', n); return n;
  }
  const inbox = {
    list: () => notes, count: app => notes.filter(n => n.app === app).length,
    drop(id) { notes = notes.filter(n => n.id !== id); saveNotes(); },
    clear(f = () => true) { const l = notes.length; notes = notes.filter(n => !f(n)); if (notes.length !== l) saveNotes(); },
  };

  /* ---------- scheduled jobs: absolute due times, so they survive a reload ---------- */
  let jobList = [];
  const saveJobs = () => fs.save('/system/jobs.json', jobList);
  const jobs = {
    list: () => [...jobList].sort((a, b) => a.at - b.at),
    add(j) { jobList = jobList.filter(x => x.id !== j.id); jobList.push(j); saveJobs(); return j.id; },
    cancel(id) { const l = jobList.length; jobList = jobList.filter(x => x.id !== id); if (l !== jobList.length) saveJobs(); },
    tick(t = Date.now()) {
      const due = jobList.filter(j => j.at <= t); if (!due.length) return;
      jobList = jobList.filter(j => j.at > t); saveJobs();
      for (const j of due) {
        const late = t - j.at > 60000;
        emit('job', { ...j, late });
        if (j.kind === 'alarm' && !late) emit('ring', j);
        else notify({ app: j.app, title: late ? 'Missed: ' + j.title : j.title, body: j.body, arg: j.arg });
      }
    },
  };

  /* ---------- calculator: a real parser, no eval ---------- */
  function calc(src) {
    const t = src.replace(/×/g, '*').replace(/÷/g, '/').replace(/−/g, '-').replace(/π/g, 'pi').replace(/√/g, 'sqrt').match(/\d+\.?\d*(?:e[+-]?\d+)?|\.\d+|[a-z]+|[-+*/^%()]/gi) || [];
    if (t.join('').length !== src.replace(/\s/g, '').replace(/√/g, 'sqrt').replace(/π/g, 'pi').length) throw Error('syntax');
    let i = 0;
    const F = { sqrt: Math.sqrt, sin: Math.sin, cos: Math.cos, tan: Math.tan, ln: Math.log, log: Math.log10 };
    const sum = () => {
      let v = mul().v;
      while (t[i] === '+' || t[i] === '-') { const s = t[i++] === '+' ? 1 : -1, r = mul(); v += s * (r.pct ? v * r.v : r.v); }
      return v;
    };
    const mul = () => {
      let l = un();
      while (t[i] === '*' || t[i] === '/' || t[i] === '(' || /^[a-z]/i.test(t[i] || '')) {
        const op = t[i] === '/' ? '/' : '*'; if (t[i] === '*' || t[i] === '/') i++;
        const r = un(); l = { v: op === '*' ? l.v * r.v : l.v / r.v };
      }
      return l;
    };
    const un = () => { if (t[i] === '-') { i++; const r = un(); return { v: -r.v, pct: r.pct }; } if (t[i] === '+') { i++; return un(); } return pow(); };
    const pow = () => { const b = post(); if (t[i] === '^') { i++; return { v: b.v ** un().v }; } return b; };
    const post = () => { let v = atom(), pct = false; while (t[i] === '%') { i++; v /= 100; pct = true; } return { v, pct }; };
    const atom = () => {
      const x = t[i++]; if (x === undefined) throw Error('syntax');
      if (x === '(') { const v = sum(); if (t[i] === ')') i++; else if (i < t.length) throw Error('syntax'); return v; }
      if (/^[\d.]/.test(x)) return +x;
      if (x === 'pi') return Math.PI; if (x === 'e') return Math.E;
      if (Object.hasOwn(F, x)) return F[x](atom());
      throw Error('syntax');
    };
    const v = sum(); if (i < t.length) throw Error('syntax');
    if (!Number.isFinite(v)) throw Error('undefined');
    return +v.toPrecision(12);
  }

  /* ---------- audio ---------- */
  let ctx = null, master = null;
  const audio = {
    ready() {
      if (!ctx && typeof AudioContext !== 'undefined') { ctx = new AudioContext(); master = ctx.createGain(); master.connect(ctx.destination); master.gain.value = conf.volume; on('setting:volume', v => { master.gain.value = v; }); }
      if (ctx?.state === 'suspended') ctx.resume().catch(() => {});
      return ctx;
    },
    tone(f, d = .15, { type = 'sine', gain = .2, at = 0, out } = {}) {
      if (!ctx) return;
      const o = ctx.createOscillator(), g = ctx.createGain(), t = at || ctx.currentTime;
      o.type = type; o.frequency.value = f; g.gain.setValueAtTime(0, t); g.gain.linearRampToValueAtTime(gain, t + .01); g.gain.exponentialRampToValueAtTime(.0008, t + d);
      o.connect(g).connect(out || master); o.start(t); o.stop(t + d + .02);
    },
    bus() { if (!audio.ready()) return null; const g = ctx.createGain(); g.connect(master); return g; },
    chime() { if (conf.sounds && !conf.focus && ctx) [523, 784].forEach((f, i) => audio.tone(f, .3, { at: ctx.currentTime + i * .09, gain: .12 })); },
  };

  return { on, emit, fs, init, wipe, flush, persistent: () => !!db, get, set, online, spawn, suspend, resume, kill, run, procs, perm, notify, inbox, jobs, calc, audio };
})();
if (typeof module !== 'undefined') module.exports = K;
