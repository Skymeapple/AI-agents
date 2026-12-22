'use strict';
const test = require('node:test'), assert = require('node:assert'), K = require('../js/kernel.js');
const sleep = ms => new Promise(r => setTimeout(r, ms));
test.before(() => K.init());

test('file system: write, list, move, copy, remove', () => {
  K.fs.write('/home/a/b.txt', 'hi'); assert.equal(K.fs.read('/home/a/../a/b.txt'), 'hi');
  K.fs.mv('/home/a', '/home/c'); assert.equal(K.fs.read('/home/c/b.txt'), 'hi'); assert.ok(!K.fs.exists('/home/a'));
  K.fs.cp('/home/c/b.txt', '/home/d.txt'); assert.deepEqual(K.fs.ls('/home').map(f => f.name), ['c', 'd.txt']);
  K.fs.write('/home/cc', 'x'); K.fs.rm('/home/c'); assert.ok(K.fs.exists('/home/cc'));
  assert.throws(() => K.fs.rm('/system'), /protected/); assert.throws(() => K.fs.mv('/home/cc', '/home/d.txt'), /already exists/);
});
test('sandbox refuses paths outside the app folder', () => {
  const s = K.fs.scoped('x'); s.write('n.txt', '1'); assert.equal(K.fs.read('/apps/x/data/n.txt'), '1');
  assert.throws(() => s.read('../../y/data/z'), /outside sandbox/); assert.throws(() => s.write('../../../system/settings.json', ''), /outside sandbox/);
});
test('suspended processes stop, resume, and die with their timers', async () => {
  const p = K.spawn({ app: 't' }); let n = 0, once = 0; p.every(10, () => n++); p.after(60, () => once++);
  await sleep(35); K.suspend(p.pid); const at = n; assert.ok(at > 0); await sleep(60); assert.equal(n, at); assert.equal(once, 0);
  K.resume(p.pid); await sleep(60); assert.ok(n > at); assert.equal(once, 1);
  K.kill(p.pid); const end = n; await sleep(30); assert.equal(n, end); assert.ok(!K.procs.has(p.pid));
});
test('a crash ends only the process that threw', async () => {
  const bad = K.spawn({ app: 'bad' }), ok = K.spawn({ app: 'ok' }), err = console.error; console.error = () => {}; let why;
  const off = K.on('exit', e => { why = e.why; }); bad.after(1, () => { throw Error('x'); }); await sleep(15); off(); console.error = err;
  assert.equal(why, 'crash'); assert.ok(!K.procs.has(bad.pid)); assert.ok(K.procs.has(ok.pid)); K.kill(ok.pid);
});
test('permissions ask once and remember', async () => {
  let asked = 0; K.perm.prompt = async () => { asked++; return false; };
  assert.equal(await K.perm.ask('x', 'photos'), false); assert.equal(await K.perm.ask('x', 'photos'), false); assert.equal(asked, 1);
  K.perm.set('x', 'photos', true); assert.equal(await K.perm.ask('x', 'photos'), true);
});
test('jobs fire when due, alarms ring, late ones are reported as missed', () => {
  const now = Date.now(), rung = []; K.on('ring', j => rung.push(j.id));
  K.jobs.add({ id: 'a', app: 'x', at: now + 1000, title: 'A' }); K.jobs.add({ id: 'b', app: 'x', kind: 'alarm', at: now + 1000, title: 'B' }); K.jobs.add({ id: 'c', app: 'x', kind: 'alarm', at: now - 9e5, title: 'C' });
  K.jobs.tick(now); assert.equal(K.inbox.list()[0].title, 'Missed: C'); K.jobs.tick(now + 1001);
  assert.deepEqual(rung, ['b']); assert.equal(K.inbox.list()[0].title, 'A'); assert.equal(K.jobs.list().length, 0);
});
test('muted apps do not notify', () => { K.set('muted', { z: true }); assert.equal(K.notify({ app: 'z', title: 'no' }), null); });
test('calculator precedence, percent, functions and errors', () => {
  for (const [q, v] of [['2+3×4', 14], ['(2+3)×4', 20], ['200+10%', 220], ['50%', .5], ['2^3^2', 512], ['-2^2', -4], ['√(16)+1', 5], ['2(3+4)', 14], ['0.1+0.2', .3], ['9÷4', 2.25], ['2×(3+4', 14]]) assert.equal(K.calc(q), v, q);
  for (const q of ['2+', '1÷0', 'alert(1)', '2..3', '3)', 'constructor(1)']) assert.throws(() => K.calc(q), undefined, q);
});
