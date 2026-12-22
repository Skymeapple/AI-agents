'use strict';
/* Presenter controls: one-tap triggers and a guided walkthrough that drives the real shell. */
const Demo = (() => {
  const wait = ms => new Promise(r => setTimeout(r, ms));
  const reach = f => Shell.unlock(f);
  const actions = [
    { ic: 'chat', name: 'Incoming message', run: () => Msg.receive('juno', 'Are you free for dinner on Thursday?') },
    { ic: 'phone', name: 'Incoming call', run: () => Shell.call(People.get('mara') || { name: 'Mara Voss', phone: '555-0142' }, true) },
    { ic: 'bell', name: 'Alarm in 5 seconds', run: () => { K.jobs.add({ id: 'demo-alarm', app: 'clock', kind: 'alarm', at: Date.now() + 5000, title: 'Demo alarm', body: 'Set 5 seconds ago' }); UI.toast('Rings in 5 seconds'); } },
    { ic: 'lock', name: 'Lock the phone', run: () => Shell.lock() },
    { ic: 'grid', name: 'App switcher', run: () => reach(() => Shell.switcher()) },
    { ic: 'trash', name: 'Erase and start over', run: () => Shell.reset() },
  ];
  const steps = [
    ['Lock screen', 'Live clock and stacked notifications. Swipe up, or press the bar at the bottom.', () => Shell.lock()],
    ['Home', 'Widgets show live data. Long-press an icon for shortcuts, or to rearrange and make folders.', () => reach(() => Shell.goHome())],
    ['A message arrives', 'Sent by a background service. Tap the banner to open the conversation.', () => reach(async () => { await Shell.goHome(); actions[0].run(); })],
    ['Reply', 'Type to Juno. The reply is simulated, but delivery and unread counts are real.', () => reach(() => Shell.open('messages', { id: 'juno' }))],
    ['Take a photo', 'Camera saves to Photos through the file system. Drag the scene to look around.', () => reach(() => Shell.open('camera'))],
    ['Music in the background', 'Start a track, then go home. It keeps playing, with controls in quick settings.', () => reach(() => { Shell.open('music'); Player.play(0, 0); })],
    ['Quick settings', 'Airplane mode really does hold outgoing messages. Focus silences banners.', () => reach(() => Shell.panel('panel-q'))],
    ['App switcher', 'Every open app, live. Flick a card up to stop its process.', () => reach(() => Shell.switcher())],
    ['Install an app', 'Store packages get their own folder and must ask before using your data.', () => reach(() => Shell.open('store'))],
    ['Under the hood', 'Try ps, ls /apps, or notify hello.', () => reach(() => Shell.open('terminal'))],
  ];
  let n = -1;
  function go(i) { n = Math.max(0, Math.min(steps.length - 1, i)); const [t, d, f] = steps[n]; Shell.closePanels(); f(); $('#tour-t').textContent = t; $('#tour-d').textContent = d; $('#tour-n').textContent = `Step ${n + 1} of ${steps.length}`; $('#tour-back').disabled = n === 0; $('#tour-next').textContent = n === steps.length - 1 ? 'Start again' : 'Next'; }
  function init() {
    $('#tour-next').onclick = () => go(n === steps.length - 1 ? 0 : n + 1); $('#tour-back').onclick = () => go(n - 1);
    $('#acts').append(...actions.map(a => h('button', { onclick: a.run }, icon(a.ic, 20), a.name)));
  }
  return { actions, steps, go, init, wait };
})();
Demo.init(); Shell.boot();
