// Draws sample widget and app pictures: node Tools/preview.js <out folder>
const fs = require('fs'), path = require('path'), art = require('../Resources/art.js'), out = process.argv[2]; fs.mkdirSync(out, { recursive: true });
const wk = (h, n) => [8, 5, 7, 2, 5, 7, n].map((v, i) => ({ f: v * 300 / 2000, l: 'TFSSMTW'[i] }));
const st = (th, n, hour, since, fx = '') => ({ th, ml: n * 300, goal: 2000, cup: 300, hour, since, fx, streak: n >= 7 ? 2 : 1, week: wk(0, n) });
const S = { a: st('night', 3, 20, 30), b: st('day', 1, 13, 30), c: st('sunset', 5, 17, 30), d: st('dawn', 7, 7, 30), e: st('night', 4, 21, 150), f: st('day', 3, 12, 1, 'pet'), g: st('night', 2, 1, 90), h: st('dawn', 0, 7, -1) };
for (const k in S) { const w = art.widget(S[k]); fs.writeFileSync(path.join(out, `w_${k}_${S[k].th}_${w.w}x${w.h}.rgba`), Buffer.from(w.px)); }
for (const k of ['a', 'b', 'c', 'd']) { const h = art.hud(S[k]), f = art.frame(S[k], 14, 99, S[k].ml / 2000); art._.use(h); art._.blit(f, 98 - 60, 332 - 102); fs.writeFileSync(path.join(out, `h_${k}_${S[k].th}_${h.w}x${h.h}.rgba`), Buffer.from(h.px)); }
let t = process.hrtime.bigint(); for (let i = 0; i < 100; i++) art.frame(S.a, i, 99, .45); console.log('frame ms', Number(process.hrtime.bigint() - t) / 1e8);
