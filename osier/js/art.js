'use strict';
/* Every picture in Osier is drawn here: wallpapers, sample photos, the virtual camera. */
const Art = (() => {
  const rng = s => () => { s |= 0; s = s + 0x6D2B79F5 | 0; let t = Math.imul(s ^ s >>> 15, 1 | s); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; };
  const P = {
    stems: { name: 'Red stems', sky: ['#f7b48c', '#fbe0bd'], sun: '#fff3d6', hills: ['#e88f7c', '#c85a62', '#8d2a45'], stem: ['#d8394a', '#9c1c36', '#5a0f28'] },
    night: { name: 'After dark', sky: ['#1c1230', '#6b2a52'], sun: '#f6dfc4', hills: ['#55234a', '#38173a', '#210d28'], stem: ['#8d2440', '#5c1532', '#170818'], stars: 1 },
    lake: { name: 'Still lake', sky: ['#2f8f97', '#f3d9a4'], sun: '#fff1c4', hills: ['#5fa39a', '#2b746f', '#134a4b'], water: ['#e7cf9e', '#1d6468'] },
    dunes: { name: 'Dunes', sky: ['#f2c14e', '#f9e7b7'], sun: '#ffffff', hills: ['#eaa24a', '#cf6f34', '#8f3b27'] },
    peaks: { name: 'High pass', sky: ['#4b5fb0', '#f0b7b2'], sun: '#ffe9d0', hills: ['#8f8ac2', '#54549a', '#262a5c'], sharp: 1 },
    moss: { name: 'Moss ridge', sky: ['#cfe3b4', '#fbf4d3'], sun: '#ffffff', hills: ['#94b56a', '#54833f', '#22492c'], stem: ['#3f6b35', '#22492c', '#142f1d'] },
  };
  function scene(c, w, H, kind, seed = 7, pan = 0) {
    const p = P[kind] || P.stems, r = rng(seed), hz = H * .62;
    let g = c.createLinearGradient(0, 0, 0, hz); g.addColorStop(0, p.sky[0]); g.addColorStop(1, p.sky[1]); c.fillStyle = g; c.fillRect(0, 0, w, H);
    if (p.stars) { c.fillStyle = '#fff'; for (let i = 0; i < 90; i++) { c.globalAlpha = .2 + r() * .7; const s = 1 + r() * w / 260; c.fillRect(r() * w, r() * hz * .8, s, s); } c.globalAlpha = 1; }
    const sx = w * (.25 + r() * .5) - pan * w * .05, sy = H * (.3 + r() * .1), sr = w * (.1 + r() * .05);
    c.fillStyle = p.sun; c.globalAlpha = .18; c.beginPath(); c.arc(sx, sy, sr * 1.7, 0, 7); c.fill(); c.globalAlpha = 1; c.beginPath(); c.arc(sx, sy, sr, 0, 7); c.fill();
    p.hills.forEach((col, i) => {
      const y = hz + (i - 1) * H * .1, a = H * (.05 + r() * .04), f = 1.2 + r() * 1.6, o = r() * 6 + pan * (i + 1) * .5;
      const Y = x => y + (p.sharp ? -a * 1.6 * Math.abs(((x / w * f * 1.7 + o) % 1 + 1) % 1 - .5) * 2 + a * .4 * Math.sin(x / w * 23 + o) * .3 : a * Math.sin(x / w * f * 3 + o) + a * .35 * Math.sin(x / w * 9 + o * 2));
      g = c.createLinearGradient(0, y - a, 0, H); g.addColorStop(0, col); g.addColorStop(1, p.hills[Math.min(2, i + 1)]); c.fillStyle = g;
      c.beginPath(); c.moveTo(0, H); for (let x = 0; x <= w + 6; x += 6) c.lineTo(x, Y(x)); c.lineTo(w, H); c.fill();
    });
    if (p.water) {
      const y = H * .72; g = c.createLinearGradient(0, y, 0, H); g.addColorStop(0, p.water[0]); g.addColorStop(1, p.water[1]); c.fillStyle = g; c.fillRect(0, y, w, H);
      c.fillStyle = p.sun; for (let i = 0; i < 26; i++) { c.globalAlpha = .5 - i * .016; const l = sr * (.5 + r() * 1.4); c.fillRect(sx - l / 2 + (r() - .5) * sr, y + 6 + i * H * .009, l, Math.max(1, H * .002)); } c.globalAlpha = 1;
    }
    if (p.stem) for (let L = 0; L < 3; L++) {
      const n = 11 - L * 2; c.lineCap = 'round'; c.strokeStyle = p.stem[L];
      for (let i = 0; i < n; i++) {
        const x = (i + r() * .9) / n * w * 1.1 - w * .05 - pan * w * (.08 + L * .1), len = H * (.26 + r() * .26 + L * .05), lean = (r() - .5) * w * .16, tw = w * (.006 + L * .005);
        const q = t => [x + lean * t * t, H - len * t];
        for (let k = 0; k < 14; k++) { const [a, b] = q(k / 14), [d, e] = q((k + 1) / 14); c.lineWidth = tw * (1 - k / 17); c.beginPath(); c.moveTo(a, b); c.lineTo(d, e); c.stroke(); }
        for (let k = 0; k < 4; k++) { const t = .35 + k * .15, [a, b] = q(t), s = (k + i) % 2 ? 1 : -1, l = len * (.2 - k * .03); c.lineWidth = tw * .5; c.beginPath(); c.moveTo(a, b); c.quadraticCurveTo(a + s * l * .35, b - l * .25, a + s * l * .42, b - l); c.stroke(); }
      }
    }
  }
  const draw = (w, H, kind, seed, pan) => { const c = document.createElement('canvas'); c.width = w; c.height = H; scene(c.getContext('2d'), w, H, kind, seed, pan); return c; };
  return { scene, draw, rng, kinds: P, jpeg: (kind, seed) => draw(540, 720, kind, seed).toDataURL('image/jpeg', .82) };
})();
