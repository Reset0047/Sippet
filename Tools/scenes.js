// Makes the scenery: node Tools/scenes.js <out folder>. Writes raw RGBA files that Tools/build_art.py turns into PNGs.
const fs = require('fs'), path = require('path'), art = require('../Resources/art.js'), { Cv, TH, r, rr, disc, use, alpha } = art._;
const B = [0,8,2,10,12,4,14,6,3,11,1,9,15,7,13,5];
const hx = k => [1,3,5].map(i => parseInt(k.substr(i, 2), 16)), mix = (a, b, f) => { a = hx(a); b = hx(b); return 'rgb(' + a.map((v, i) => Math.round(v + (b[i] - v) * f)) + ')'; };
const rnd = i => { const v = Math.sin(i * 127.1 + 11.7) * 43758.5; return v - Math.floor(v); };
// HY: far shore, BY: near bank, FY: dark grass in front, cs: cloud size, x0: how far the picture is shifted
function scene(k, o) {
  const { W, H, HY, BY, FY, cs, x0, ox } = o, p = TH[k], c = new Cv(W, H); use(c);
  const L = []; for (let i = 0; i <= o.steps; i++) { const v = i / o.steps * 3, q = Math.min(2, Math.floor(v)); L.push(mix(p.sky[q], p.sky[q + 1], v - q)); }
  for (let y = 0; y < HY; y++) for (let x = 0; x < W; x++) r(x, y, 1, 1, L[Math.min(o.steps, Math.floor((y + o.crop) / (HY + o.crop) * o.steps + (B[(y & 3) * 4 + (x & 3)] + .5) / 16))]);
  if (k === 'night') for (let i = 0; i < o.stars; i++) { const x = Math.floor(rnd(i) * W), y = Math.floor(rnd(i + 99) * HY * .75); r(x, y, 1, 1, i % 6 ? (i % 2 ? '#51659f' : '#7f93cc') : '#eef3ff'); if (o.big && i % 23 === 0) { alpha(.6); r(x - 1, y, 3, 1, '#cfdcff'); r(x, y - 1, 1, 3, '#cfdcff'); alpha(1); } }
  const oy = HY + Math.round(p.oy * o.orb), R = o.big ? 14 : 9;
  alpha(.16); disc(ox, oy, R + 8, p.orb); disc(ox, oy, R + 4, p.orb); alpha(1); disc(ox, oy, R, p.orb);
  if (k === 'night') { disc(ox - 3, oy - 2, o.big ? 3 : 2, '#e3dcb9'); r(ox + 3, oy + 2, 3, 2, '#e3dcb9'); r(ox + 1, oy - 6, 2, 1, '#e3dcb9'); if (o.big) disc(ox + 6, oy + 6, 1, '#e3dcb9'); }
  const ch = x => cs * (5 + 30 * Math.exp(-Math.pow((x - 158) / (27 * o.cw), 2)) + 11 * Math.exp(-Math.pow((x - 112) / 16, 2)) + 9 * Math.exp(-Math.pow((x - 4) / 20, 2)));
  const lay = o.big ? 8 : 5;
  for (let q = lay; q >= 0; q--) for (let i = 0; i < 23; i++) { const x = i * 12 + (q % 2) * 6 - 3 + rnd(i * 7 + q) * 5, h = ch(Math.min(x, 186)) * q / lay, y = HY - 11 - h, R = Math.round((5 + rnd(i * 3 + q * 5) * 4 + (q < 3 ? 2 : 0)) * (o.big ? 1.25 : 1)); if (q > 2 && ch(Math.min(x, 186)) < 9 * cs) continue; const z = (lay - q) * .5 / lay, X = Math.round(x) - x0, Y = Math.round(y);
    disc(X, Y, R, mix(p.cl[1], p.sky[3], z)); disc(X + 1, Y + 3, R - 2, mix(p.cl[2], p.sky[3], z + .15)); disc(X - 1, Y - 1, R - 2, mix(p.cl[1], p.sky[3], z)); disc(X - 2, Y - 2, Math.max(1, R - 4), mix(p.cl[0], p.sky[3], z)); }
  const hills = [x => HY - 16 + 6 * Math.sin(x * .04 + .6) + 3 * Math.sin(x * .1 + 2), x => HY - 9 + 4 * Math.sin(x * .055 + 3.6) + 1.5 * Math.sin(x * .16)];
  hills.forEach((h, i) => { for (let x = 0; x < W; x++) { const y = Math.round(h(x + x0)); r(x, y, 1, HY - y, p.hill[i]); } });
  for (let i = 0; i < 66; i++) { const x = Math.floor(i * 3.2 + rnd(i) * 3), e = Math.abs(x - 93) / 93, R = Math.round(2 + rnd(i + 40) * 2 + e * 3.4), y = HY - R + 1; disc(x - x0, y, R, p.tree[0]); if (R > 2) { disc(x - x0 - 1, y - 1, R - 2, p.tree[1]); r(x - x0 - R + 2, y + 1, 2, 1, p.tree[0]); } }
  r(0, HY - 1, W, 1, p.tree[0]);
  const im = c.px.slice(0, W * HY * 4);
  for (let y = HY; y < BY + 9; y++) { const d = y - HY, sr = Math.max(0, HY - 1 - Math.round(d * 2.2)), sx = Math.round(Math.sin(d * 1.9) * (.6 + Math.min(26, d) * .12)); for (let x = 0; x < W; x++) { const u = Math.max(0, Math.min(W - 1, x - sx)), a = (sr * W + u) * 4; for (let q = 0; q < 4; q++) c.px[(y * W + x) * 4 + q] = im[a + q]; } }
  r(0, HY, W, BY + 9 - HY, p.wa);
  const deep = BY - HY; alpha(.4); for (let i = 0; i < Math.round(deep * 1.3); i++) r(Math.floor(rnd(i + 60) * W), HY + 2 + Math.floor(rnd(i + 7) * (deep - 1)), 3 + Math.floor(rnd(i) * 9), 1, p.sky[3]); alpha(1);
  const pads = o.big ? [[22, 38, 7, 1], [44, 46, 6, 0], [168, 34, 6, 0], [181, 45, 7, 1], [12, 22, 4, 0], [150, 18, 4, 0]] : [[22, 11, 6, 1], [37, 14, 5, 0], [158, 10, 5, 0]];
  for (const q of pads) { const X = q[0] - x0, Y = HY + q[1]; r(X - q[2], Y + 1, q[2] * 2, 1, p.gr[2]); r(X - q[2], Y, q[2] * 2, 1, p.gr[1]); r(X - q[2] + 2, Y - 1, q[2] * 2 - 4, 1, p.gr[0]); if (q[3]) { r(X - 1, Y - 4, 3, 3, '#ffb3c6'); r(X - 2, Y - 3, 5, 1, '#ff8fa9'); r(X, Y - 4, 1, 1, '#fff'); } }
  const bank = x => Math.round(BY + 2.6 * Math.sin(x * .03 + .9) + 1.1 * Math.sin(x * .11));
  for (let i = 0; i < W; i++) { const x = i + x0, y = bank(x); r(i, y, 1, H - y, p.gr[1]); r(i, y, 1, 2, p.gr[0]); if (rnd(x) > .45) r(i, y - 1 - Math.floor(rnd(x + 5) * 2), 1, 3, p.gr[0]); const z = y + 9 + Math.round(2 * Math.sin(x * .12 + 1)); r(i, z, 1, H - z, p.gr[2]); }
  for (let i = 0; i < 58; i++) { const x = Math.floor(rnd(i + 200) * 196), y = bank(x) + 3 + Math.floor(rnd(i + 300) * 14), z = y > bank(x) + 9, k2 = z ? p.gr[1] : p.gr[i % 2 ? 0 : 2]; r(x - x0, y, 1, 2, k2); r(x - x0 + 1, y + 1, 1, 1, k2); }
  for (const f of [[33, 9, '#ffb3c6'], [46, 12, '#fff'], [140, 8, '#ffe08a'], [151, 11, '#ffb3c6'], [53, 6, '#ffe08a']]) { const X = f[0] - x0, Y = BY + f[1]; r(X - 1, Y, 3, 1, f[2]); r(X, Y - 1, 1, 3, f[2]); r(X, Y, 1, 1, '#f3a83c'); }
  const blade = (x, y0, h, lean, k) => { for (let j = 0; j < h; j++) { const f = j / h; r(x + Math.round(lean * f * f), y0 - j, f < .55 ? 2 : 1, 1, k); } };
  const E = o.big ? 1.35 : 1;
  for (let i = 0; i < 38; i++) { const e = i % 2, q = rnd(i + 500), x = e ? W - q * q * 34 : q * q * 30, h = (14 + (1 - q) * 26 * (.6 + rnd(i + 520) * .5)) * E; blade(Math.round(x), FY + 8, Math.round(h), (e ? -1 : 1) * (2 + rnd(i + 540) * 7), i % 3 ? p.fg : p.fl); }
  for (const q of [[W - 13, 26, -1], [W - 7, 32, -2], [9, 24, 1]]) { const h = Math.round((q[1] + 8) * E); blade(q[0], FY + 8, h, q[2], p.fg); rr(q[0] + q[2] - 1, FY + 8 - h - 6, 3, 9, p.fg); }
  for (let x = 0; x < W; x++) { const y = FY + Math.round(1.6 * Math.sin((x + x0) * .05 + 2)); r(x, y, 1, H - y, p.fg); }
  for (let i = 0; i < W / 1.9; i++) blade(Math.floor(i * 1.9), FY + 3, Math.round(3 + rnd(i + 700) * 6), (rnd(i + 800) - .5) * 5, p.fg);
  return c;
}
const small = { W: 169, H: 177, HY: 91, BY: 108, FY: 125, cs: 1, cw: 1, x0: 8, ox: 30, steps: 15, crop: 13, stars: 60, orb: 1 };
const tall = { W: 197, H: 426, HY: 262, BY: 323, FY: 346, cs: 1.9, cw: 1.25, x0: -3, ox: 48, steps: 34, crop: 0, stars: 190, orb: 3, big: true };
const mid = { W: 186, H: 196, HY: 104, BY: 121, FY: 142, cs: .35, cw: 1, x0: 0, ox: 11, steps: 15, crop: 0, stars: 70, orb: .75 };
const wide = { ...mid, W: 169, cs: .35, ox: 11 };
const tiny = { W: 79, H: 177, HY: 91, BY: 108, FY: 125, cs: .3, cw: 1, x0: 92, ox: -60, steps: 15, crop: 13, stars: 26, orb: .9 };
const crop = (s, y, h) => ({ w: s.w, h, px: s.px.slice(y * s.w * 4, (y + h) * s.w * 4) });
const out = process.argv[2]; fs.mkdirSync(out, { recursive: true });
for (const k of Object.keys(TH)) for (const [n, o] of [['widget', small], ['app', tall]]) { const s = scene(k, o); fs.writeFileSync(path.join(out, `${n}_${k}_${s.w}x${s.h}.rgba`), Buffer.from(s.px)); }
for (const k of Object.keys(TH)) { const s = crop(scene(k, mid), 57, 80); fs.writeFileSync(path.join(out, `card_${k}_${s.w}x${s.h}.rgba`), Buffer.from(s.px)); }
for (const k of Object.keys(TH)) for (const [n, s] of [['medium', crop(scene(k, wide), 58, 79)], ['small', crop(scene(k, tiny), 52, 79)]]) fs.writeFileSync(path.join(out, `${n}_${k}_${s.w}x${s.h}.rgba`), Buffer.from(s.px));
