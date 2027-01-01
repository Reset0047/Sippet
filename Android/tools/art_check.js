// Prints one checksum per picture. ArtCheck.java prints the same list from Art.java.
const art = require('../../Resources/art.js'), zlib = require('zlib');
const table = Array.from({ length: 256 }, (_, i) => { let v = i; for (let k = 0; k < 8; k++) v = v & 1 ? 0xEDB88320 ^ (v >>> 1) : v >>> 1; return v >>> 0; });
const crc = zlib.crc32 || (b => { let v = 0xFFFFFFFF; for (const x of b) v = table[(v ^ x) & 255] ^ (v >>> 8); return (v ^ 0xFFFFFFFF) >>> 0; });
const show = (name, c) => console.log(name + ' ' + c.w + 'x' + c.h + ' ' + crc(Buffer.from(c.px)).toString(16));
const theme = h => h >= 5 && h < 8 ? 'dawn' : h >= 8 && h < 16 ? 'day' : h >= 16 && h < 19 ? 'sunset' : 'night';
let n = 0;
for (const [ml, goal, cup] of [[0, 2000, 300], [300, 2000, 300], [600, 2000, 300], [1200, 2000, 300], [1500, 2000, 300], [2100, 2000, 300], [3300, 2000, 300], [950, 6000, 50], [500, 500, 1000], [700, 2500, 350]])
  for (const [hour, since] of [[6, 15], [9, 0], [13, 119], [14, 120], [17, 1], [20, 30], [23, 5], [2, 70]])
    for (const fx of ['', 'drink', 'pet', 'grow']) {
      const s = { th: theme(hour), ml, goal, cup, hour, since: ml === 0 ? -1 : since, fx, form: art._.ORDER[n % 6], from: art._.ORDER[(n >> 2) % 6], streak: n % 5 === 0 ? 128 : n % 7, week: [1.2, .75, 1.05, .3, 0, .5, ml / goal].map((f, i) => ({ f, l: 'TFSSMTW'[i] })) };
      for (const name of ['widget', 'medium', 'small', 'card', 'face']) show(n + ' ' + name, art[name](s));
      show(n + ' hud', art.hud(s, n % 3 * 35));
      const t = n * 13, e = n % 30;
      show(n + ' frame', art.frame(s, t, e, Math.min(1, ml / goal) * (e + 1) / 30));
      const days = Array.from({ length: 28 + n % 4 }, (_, i) => i % 11 === 7 ? 0 : i > 24 ? -1 : (i * 7 + n) % 9 / 6);
      show(n + ' month', art.month(s, { title: 'September 2026', letters: 'SMTWTFS'.split(''), first: n % 7, days, today: n % 30 - 1, prev: n % 2 === 0, next: n % 3 === 0, now: n % 13, best: n % 40, count: n % 3, forms: art._.ORDER.slice(0, 1 + n % 6), line: 'Grows up in ' + n % 9 + ' goal days' }, n % 4 * 36));
      n++;
    }
