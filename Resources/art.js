// Sippet pixel art engine. Pure JavaScript, no DOM: the app and the widget run it with JavaScriptCore,
// and Tools/ runs the same file with Node to make the scenes and check the art.
var art = (function () {
'use strict';
// ---------- canvas ----------
function Cv(w, h) { this.w = w; this.h = h; this.px = new Uint8ClampedArray(w * h * 4); }
var c = null, ga = 1, atop = false, cache = {};
function col(k) {
  var v = cache[k]; if (v) return v;
  if (k[0] === '#') {
    if (k.length === 4) k = '#' + k[1] + k[1] + k[2] + k[2] + k[3] + k[3];
    v = [parseInt(k.substr(1, 2), 16), parseInt(k.substr(3, 2), 16), parseInt(k.substr(5, 2), 16), 1];
  } else {
    v = k.slice(k.indexOf('(') + 1, -1).split(',').map(Number); if (v.length < 4) v.push(1);
  }
  return cache[arguments[0]] = v;
}
function r(x, y, w, h, k) {
  x = Math.round(x); y = Math.round(y); w = Math.round(w); h = Math.round(h);
  var x1 = Math.min(c.w, x + w), y1 = Math.min(c.h, y + h); if (x < 0) x = 0; if (y < 0) y = 0;
  var q = col(k), a = q[3] * ga, b = 1 - a, p = c.px, R = q[0], G = q[1], B = q[2];
  for (var j = y; j < y1; j++) for (var i = x, o = (j * c.w + x) * 4; i < x1; i++, o += 4) {
    if (atop) { var d = p[o + 3] / 255 * a; p[o] = R * d + p[o] * b; p[o + 1] = G * d + p[o + 1] * b; p[o + 2] = B * d + p[o + 2] * b; }
    else if (a >= 1) { p[o] = R; p[o + 1] = G; p[o + 2] = B; p[o + 3] = 255; }
    else { p[o] = R * a + p[o] * b; p[o + 1] = G * a + p[o + 1] * b; p[o + 2] = B * a + p[o + 2] * b; p[o + 3] = 255 * a + p[o + 3] * b; }
  }
}
function clr(x, y, w, h) { for (var j = Math.max(0, y); j < Math.min(c.h, y + h); j++) c.px.fill(0, (j * c.w + Math.max(0, x)) * 4, (j * c.w + Math.min(c.w, x + w)) * 4); }
function blit(s, X, Y) {
  var a = s.px, p = c.px;
  for (var j = 0; j < s.h; j++) { var y = Y + j; if (y < 0 || y >= c.h) continue;
    for (var i = 0; i < s.w; i++) { var x = X + i, o = (j * s.w + i) * 4, z = a[o + 3]; if (!z || x < 0 || x >= c.w) continue;
      var d = (y * c.w + x) * 4, b = 1 - z / 255; p[d] = a[o] + p[d] * b; p[d + 1] = a[o + 1] + p[d + 1] * b; p[d + 2] = a[o + 2] + p[d + 2] * b; p[d + 3] = z + p[d + 3] * b; } }
}
function disc(x, y, R, k) { for (var j = -R; j <= R; j++) { var w = Math.floor(Math.sqrt(R * R + R * .8 - j * j)); r(x - w, y + j, 2 * w + 1, 1, k); } }
function rr(x, y, w, h, k) { r(x + 1, y, w - 2, 1, k); r(x, y + 1, w, h - 2, k); r(x + 1, y + h - 1, w - 2, 1, k); }
function rr2(x, y, w, h, k) { r(x + 2, y, w - 4, 1, k); r(x + 1, y + 1, w - 2, 1, k); r(x, y + 2, w, h - 4, k); r(x + 1, y + h - 2, w - 2, 1, k); r(x + 2, y + h - 1, w - 4, 1, k); }
// ---------- type ----------
var FT = {'!':'5F','%':'2313086462',"'":'0503','+':'08083E0808','-':'08080808','.':'6060','/':'2010080402',':':'36','?':'0201510906','0':'3E5149453E','1':'427F40','2':'4261514946','3':'2141454B31','4':'1814127F10','5':'2745454539','6':'3C4A494930','7':'0171090503','8':'3649494936','9':'064949291E',A:'7E1111117E',B:'7F49494936',C:'3E41414122',D:'7F4141221C',E:'7F49494941',F:'7F09090901',G:'3E4149497A',H:'7F0808087F',I:'417F41',J:'2040413F01',K:'7F08142241',L:'7F40404040',M:'7F020C027F',N:'7F0408107F',O:'3E4141413E',P:'7F09090906',Q:'3E4151215E',R:'7F09192946',S:'4649494931',T:'01017F0101',U:'3F4040403F',V:'1F2040201F',W:'3F4038403F',X:'6314081463',Y:'0708700807',Z:'6151494543',a:'2054545478',b:'7F48444438',c:'3844444420',d:'384444487F',e:'3854545418',f:'087E0901',g:'0C5252523E',h:'7F08040478',i:'447D40',j:'4080847D',k:'7F102844',l:'417F40',m:'7C04180478',n:'7C08040478',o:'3844444438',p:'FC24242418',q:'18242424FC',r:'7C08040408',s:'4854545420',t:'043F444020',u:'3C4040207C',v:'1C2040201C',w:'3C4030403C',x:'4428102844',y:'0C5050503C',z:'4464544C44'};
function gl(ch) { return FT[ch] || FT['?']; }
function TW(s) { s = String(s); var w = 0; for (var i = 0; i < s.length; i++) w += (s[i] === ' ' ? 2 : gl(s[i]).length / 2) + 1; return w - 1; }
function T(s, x, y, k) { s = String(s); for (var n = 0; n < s.length; n++) { if (s[n] === ' ') { x += 3; continue; } var g = gl(s[n]); for (var i = 0; i < g.length; i += 2) { var b = parseInt(g.substr(i, 2), 16); for (var j = 0; j < 8; j++) if (b >> j & 1) r(x, y + j, 1, 1, k); x++; } x++; } return x; }
// ---------- palettes ----------
var TH = {
dawn:{sky:['#4f64ad','#8a86c9','#dca6c4','#ffd9bd'],cl:['#fff0e6','#f3bcc4','#b795c4'],hill:['#a795c4','#7f7cb2'],tree:['#56609a','#6f7bb0'],gr:['#9ed08e','#6aa97e','#4b8472'],fg:'#223057',fl:'#33457a',orb:'#fff6dc',ol:'#33386f',tint:'rgba(255,170,170,.10)',wa:'rgba(92,96,170,.30)',oy:-34},
day:{sky:['#2f7fd0','#55a8e6','#8fd0f2','#d5f1f3'],cl:['#ffffff','#d6ecf8','#9cc8e6'],hill:['#86bfdb','#5a9fbb'],tree:['#2f7a72','#479a83'],gr:['#a6e07a','#69bd68','#3f9160'],fg:'#123c45',fl:'#1f5a5c',orb:'#fff9d8',ol:'#234079',tint:'rgba(255,255,255,0)',wa:'rgba(24,96,160,.30)',oy:-39},
sunset:{sky:['#2c2f6b','#6e4a8f','#d9687c','#ffb679'],cl:['#ffc39a','#e0798a','#8b4f8c'],hill:['#97568b','#663f7d'],tree:['#3f2d63','#573d78'],gr:['#a8b06a','#6c8a5f','#45655a'],fg:'#1f1a3f',fl:'#352a5c',orb:'#fff0b8',ol:'#33245e',tint:'rgba(255,120,80,.13)',wa:'rgba(70,40,110,.34)',oy:-26},
night:{sky:['#0b1030','#141d4a','#223370','#3b5596'],cl:['#5870b0','#3a4f90','#273872'],hill:['#2a3d7c','#1d2d62'],tree:['#121d48','#1e2f66'],gr:['#4f9a80','#2c6a66','#1b4852'],fg:'#0a1029',fl:'#17214a',orb:'#fbf6da',ol:'#121a45',tint:'rgba(44,64,150,.20)',wa:'rgba(10,18,60,.34)',oy:-39}};
var N = '#141a3c', WH = '#ffffff';
// ---------- pet ----------
// top: 0 wilted, 1 leaf, 2 bud, 3 flower. face: 'sad' 'cat' 'happy' 'sleep' 'blink'. f: water level 0...1
// form: how far it has grown. Everything about one form is in FORMS, its function and mini().
var PW = 120, PH = 110, PX = 60, PY = 72, ROW = {};
for (var _y = -26; _y <= 26; _y++) { var _v = 1 - Math.pow(Math.abs(_y) / 24, 2.35); ROW[_y] = _v <= 0 ? -1 : Math.floor((_y > 0 ? 26.5 : 25 + 1.5 * (24 + _y) / 24) * Math.pow(_v, 1 / 2.35)); }
// n: name, p: water from dark to light, sh: half of the shadow, then where the pet stands in each picture
var FORMS = {
drip:{n:'Drip',p:['#2f7fd0','#4a9df0','#79c2fb','#b5e4ff'],sh:13,small:32,medium:43,card:42,island:27},
sprout:{n:'Sprout',p:['#2f63cc','#3f82e6','#59a8f7','#8fd0ff'],sh:24,small:40,medium:43,card:42,island:39},
lotus:{n:'Lotus',p:['#23868f','#37adad','#5ccfc4','#a8f2e0'],sh:24,small:45,medium:44,card:44,island:44},
sunny:{n:'Sunny',p:['#de7a2a','#f29c36','#ffc256','#ffe79c'],sh:24,small:41,medium:43,card:43,island:39},
moony:{n:'Moony',p:['#3a36a0','#5650cc','#7d75ec','#beb6ff'],sh:16,small:46,medium:46,card:46,island:45},
splash:{n:'Splash',p:['#17609e','#2186cc','#43aeea','#a5e2ff'],sh:28,small:41,medium:43,card:42,island:39}};
var ORDER = ['drip', 'sprout', 'lotus', 'sunny', 'moony', 'splash'];
function formOf(s) { return FORMS[s.form] ? s.form : 'sprout'; }
// Where the middle of the pet goes, so that a flower or petals are not cut off
function stand(s, place, top) { var k = formOf(s), y = FORMS[k][place]; if (k !== 'sprout') return y; return place === 'small' ? (top === 3 ? 46 : top === 2 ? 42 : 40) : place === 'medium' ? (top === 3 ? 45 : 43) : place === 'card' ? (top === 3 ? 44 : 42) : (top === 3 ? 46 : 39); }
function rows(h, half) { var w = {}; for (var y = -h - 2; y <= h + 2; y++) w[y] = Math.floor(half(y)); return w; }
function oval(a, b, e) { return function (y) { var v = 1 - Math.pow(Math.abs(y) / b, e); return v <= 0 ? -1 : a * Math.pow(v, 1 / e); }; }
var HALF = { lotus: rows(23, oval(26, 23, 2.35)), sunny: rows(22, oval(23, 22, 2.3)), splash: rows(22, oval(31, 22, 2.3)),
  moony: rows(23, function (y) { var w = oval(26, 23, 2.35)(y); return y > 12 ? w + 1.5 * Math.cos((y - 12) * .3) : w; }),
  drip: rows(20, function (y) { return y < -20 || y > 13 ? -1 : y < -4 ? 15 * Math.pow((y + 21) / 17, .72) - .2 : 15.4 * Math.sqrt(1 - (y + 1) / 15.5 * ((y + 1) / 15.5)); }) };
// A glass body of 2h + 1 rows with water in it
function glass(X, Y, h, W2, p, f, sl, t) {
  var sy = f <= 0 ? 99 : h * (.917 - 1.625 * f), x, y, i;
  for (y = -h; y <= h; y++) { var w = W2[y]; if (w < 0) continue; clr(X - w, Y + y, 2 * w + 1, 1);
    for (x = -w; x <= w; x++) { var W = w + 1, ax = Math.abs(x), rim = w - ax < 2 || W2[y - 2] < ax || W2[y + 2] < ax, sf = sy + sl * x / W, cap = 2.2 * Math.sqrt(1 - x / W * x / W), k;
      if (y > sf + cap) { var v = (x * .35 + y) * 24 / h; k = v > 17 ? p[0] : v > 8 ? p[1] : p[2]; if (rim) k = x > 0 || y > h * .6 ? (x > 8 && y > 4 && y < h * .7 ? p[3] : p[0]) : p[3]; }
      else if (y > sf - cap) k = y < sf - cap + 1.2 ? '#f3fdff' : p[3];
      else k = rim ? 'rgba(240,250,255,.92)' : 'rgba(214,234,250,.62)';
      r(X + x, Y + y, 1, 1, k); } }
  if (f > .1) for (i = 0; i < 4; i++) { var by = h - 4 - (t * .45 + i * 9) % 36; if (by > sy + 4) r(X - 13 + i * 8, Y + by, 2, 2, p[3]); }
}
function shine(X, Y) { [[-19, -9, 2, 8], [-18, -12, 2, 3], [-16, -14, 2, 2], [-18, 2, 1, 2]].forEach(function (h) { r(X + h[0], Y + h[1], h[2], h[3], 'rgba(255,255,255,.95)'); }); }
function feet(X, y, d, k, k2) { [-1, 1].forEach(function (q) { rr2(X + q * d - 6, y, 12, 10, k); r(X + q * d - 4, y + 8, 8, 2, k2); }); }
function arms(X, Y, up, low, k, k2) { [-1, 1].forEach(function (d) {
  if (up) { rr2(X + d * 29 - 3, Y - 11, 6, 10, k); rr(X + d * 26 - 3, Y - 5, 6, 6, k); }
  else { rr(X + d * 26 - 3, Y + 4, 6, 6, k); rr2(X + d * 29 - 3, Y + 6, 6, low ? 10 : 8, k); r(X + d * 29 - 1, Y + (low ? 14 : 12), 3, 1, k2); } }); }
// F: row of the eyes, d: how far they are from the middle, b: the same for the cheeks, M: row of the mouth, calm: the mouth of the 'cat' face
function visage(X, F, d, b, M, face, low, calm) {
  var E = [-d - 3, d - 2];
  if (face === 'happy') [-d - 4, d - 2].forEach(function (e) { r(X + e, F + 1, 1, 2, N); r(X + e + 1, F, 1, 2, N); r(X + e + 2, F - 1, 3, 2, N); r(X + e + 5, F, 1, 2, N); r(X + e + 6, F + 1, 1, 2, N); });
  else if (face === 'blink') E.forEach(function (e) { r(X + e, F + 2, 6, 1, N); });
  else if (face === 'sleep') E.forEach(function (e) { r(X + e, F + 1, 1, 1, N); r(X + e + 1, F + 2, 4, 1, N); r(X + e + 5, F + 1, 1, 1, N); });
  else E.forEach(function (e) { rr(X + e, F - 3, 6, 8, N); r(X + e + 1, F - 2, 2, 3, WH); r(X + e + 4, F + 2, 1, 1, '#7fb8ff'); r(X + e + 2, F + 4, 2, 1, '#3a56a8'); });
  if (face === 'sad' || (face === 'blink' && low)) { r(X - 1, M + 1, 3, 1, N); r(X - 2, M + 2, 1, 1, N); r(X + 2, M + 2, 1, 1, N); }
  else if (face === 'sleep') r(X - 1, M + 1, 2, 1, N);
  else if (face === 'happy' || calm === 'open') { r(X - 3, M, 7, 1, N); r(X - 3, M + 1, 7, 2, '#7a2346'); r(X - 2, M + 2, 5, 2, '#ff8fa8'); r(X - 2, M + 4, 5, 1, N); }
  else if (calm === 'dot') r(X - 1, M + 1, 3, 1, N);
  else { r(X - 3, M, 1, 1, N); r(X - 2, M + 1, 2, 1, N); r(X, M, 1, 1, N); r(X + 1, M + 1, 2, 1, N); r(X + 3, M, 1, 1, N); }
  if (face !== 'sad' && !low || face === 'happy') [-b - 2, b - 2].forEach(function (e) { r(X + e, F + 5, 5, 2, '#ff9ebb'); r(X + e + 1, F + 4, 3, 1, '#ff9ebb'); });
}
function drip(X, Y, q, f, low) {
  var p = FORMS.drip.p, H = HALF.drip, sy = f <= 0 ? 99 : 12 - 26 * f, sl = q.sl || 0, x, y;
  [-1, 1].forEach(function (d) { rr(X + d * 6 - 4, Y + 10, 8, 6, '#cfe6f7'); if (q.up) rr(X + d * 17 - 2, Y - 5, 5, 6, '#cfe6f7'); });
  if (low) { r(X, Y - 25, 1, 6, '#7f9a55'); r(X + 1, Y - 26, 4, 2, '#c9c067'); r(X + 5, Y - 25, 2, 4, '#a59a4c'); r(X - 4, Y - 25, 4, 2, '#c9c067'); r(X - 6, Y - 24, 2, 4, '#a59a4c'); }
  else {
    r(X, Y - 25, 1, 6, '#3f9e5d'); rr(X + 1, Y - 28, 6, 4, '#8be070'); rr(X - 6, Y - 27, 6, 4, '#8be070'); r(X + 2, Y - 25, 4, 1, '#4fb865'); r(X - 5, Y - 24, 4, 1, '#4fb865');
    if (q.top === 2) { rr(X - 2, Y - 31, 5, 5, '#ff9ebb'); r(X - 1, Y - 30, 1, 2, '#ffd0dd'); }
    if (q.top === 3) { rr(X - 2, Y - 36, 5, 11, '#ff9ebb'); rr(X - 5, Y - 33, 11, 5, '#ff9ebb'); r(X - 1, Y - 35, 2, 1, '#ffd0dd'); r(X - 4, Y - 32, 1, 2, '#ffd0dd'); r(X - 1, Y - 32, 3, 3, '#ffd35c'); }
  }
  for (y = -20; y <= 13; y++) { var w = H[y]; if (w < 0) continue; clr(X - w, Y + y, 2 * w + 1, 1);
    for (x = -w; x <= w; x++) { var e = w - Math.abs(x) < 1 || y > 11, sf = sy + sl * x / (w + 1), v = x * .4 + y, k;
      if (y > sf) k = e ? (x < 0 ? p[3] : p[0]) : v > 9 ? p[0] : v > 4 ? p[1] : p[2];
      else if (y > sf - 2) k = '#e6fbff';
      else k = e ? 'rgba(240,250,255,.92)' : 'rgba(214,234,250,.66)';
      r(X + x, Y + y, 1, 1, k); } }
  r(X - 11, Y - 4, 2, 4, WH); r(X - 8, Y - 9, 2, 3, WH);
  visage(X, Y + 1, 7, 12, Y + 5, q.face, low, 'dot');
}
function sprout(X, Y, q, f, low) {
  var S = Y - 23, top = q.top, i, x, y, a;
  feet(X, Y + 20, 11, '#cfe6f7', '#9dbfe0'); arms(X, Y, q.up, low, '#cfe6f7', '#9dbfe0');
  if (low) { r(X - 1, S - 11, 2, 13, '#7f9a55'); r(X, S - 13, 5, 2, '#7f9a55'); r(X + 5, S - 12, 3, 2, '#7f9a55'); r(X + 6, S - 10, 5, 2, '#c9c067'); r(X + 6, S - 8, 7, 3, '#c9c067'); r(X + 8, S - 5, 5, 2, '#a59a4c'); r(X + 10, S - 3, 2, 1, '#a59a4c'); r(X + 8, S - 9, 1, 4, '#e4de96'); }
  else {
    r(X - 1, S - 8, 2, 10, '#3f9e5d'); rr2(X + 1, S - 11, 11, 6, '#8be070'); r(X + 2, S - 7, 8, 1, '#4fb865'); r(X + 3, S - 9, 6, 1, '#c8f59b');
    if (top > 1) { rr2(X - 12, S - 9, 11, 6, '#8be070'); r(X - 10, S - 5, 8, 1, '#4fb865'); r(X - 9, S - 7, 6, 1, '#c8f59b'); }
    if (top === 2) { rr2(X - 3, S - 15, 6, 7, '#ff9ebb'); r(X - 2, S - 14, 2, 3, '#ffd0dd'); }
    if (top === 3) { var fy0 = S - 13;
      for (i = 0; i < 5; i++) { a = -Math.PI / 2 + i * Math.PI * .4; disc(X + Math.round(5 * Math.cos(a)), fy0 + Math.round(5 * Math.sin(a)), 3, i === 2 || i === 3 ? '#f07fa3' : '#ff9ebb'); }
      for (i = 0; i < 5; i++) { a = -Math.PI / 2 + i * Math.PI * .4; r(X + Math.round(6 * Math.cos(a)) - 1, fy0 + Math.round(6 * Math.sin(a)) - 1, 2, 2, '#ffd0dd'); }
      disc(X, fy0, 2, '#ffd35c'); r(X - 1, fy0 - 1, 1, 1, '#fff3b8'); }
  }
  var sy = f <= 0 ? 99 : 22 - f * 39, sl = q.sl || 0;
  for (y = -24; y <= 24; y++) { var w = ROW[y]; if (w < 0) continue; clr(X - w, Y + y, 2 * w + 1, 1);
    for (x = -w; x <= w; x++) { var W = w + 1, ax = Math.abs(x), rim = w - ax < 2 || ROW[y - 2] < ax || ROW[y + 2] < ax, sf = sy + sl * x / W, cap = 2.4 * Math.sqrt(1 - x / W * x / W), k;
      if (y > sf + cap) { var v = x * .35 + y; k = v > 17 ? '#2f63cc' : v > 8 ? '#3f82e6' : '#59a8f7'; if (rim) k = x > 0 || y > 14 ? (x > 8 && y > 4 && y < 17 ? '#8fd0ff' : '#2f63cc') : '#8fd0ff'; }
      else if (y > sf - cap) k = y < sf - cap + 1.2 ? '#e6fbff' : '#a5e6fb';
      else k = rim ? 'rgba(240,250,255,.92)' : 'rgba(214,234,250,.62)';
      r(X + x, Y + y, 1, 1, k); } }
  shine(X, Y);
  if (f > .1) for (i = 0; i < 5; i++) { var by = 21 - ((q.t || 0) * .45 + i * 9) % 40; if (by > sy + 4) r(X - 13 + i * 7, Y + by, 2, 2, '#a9defe'); }
  visage(X, Y - 1, 9, 16, Y + 4, q.face, low, 'cat');
}
function petal(x, y, h, w, ln, k, k2) { for (var j = 0; j < h; j++) { var g = j / (h - 1), q = Math.max(1, Math.round(w * Math.pow(Math.sin(Math.PI * (.18 + .82 * g)) + 1e-9, .8))), cx = x + Math.round(ln * g * g); r(cx - (q >> 1), y - j, q, 1, k); if (q > 3 && j > 1) r(cx - (q >> 1), y - j, 1, 1, k2); } }
function lotus(X, Y, q, f, low) {
  var S = Y - 22, K = low ? ['#a5707f', '#c2919c', '#b27f8d', '#cda3ac', '#c2919c', '#dcbcc3', '#cda3ac', '#e6d0d5', '#d3adb6', '#ead8dc'] : ['#e56b98', '#ff9ebb', '#f283aa', '#ffb3cb', '#ff9ebb', '#ffd0dd', '#ffb3cb', '#ffe0ea', '#ffc6d8', '#fff0f5'];
  feet(X, Y + 19, 11, '#c9efe2', '#8ccdbb'); arms(X, Y, q.up, low, '#c9efe2', '#8ccdbb');
  glass(X, Y, 23, HALF.lotus, FORMS.lotus.p, f, q.sl || 0, q.t || 0); shine(X, Y);
  rr2(X - 17, S - 1, 35, 6, low ? '#8b8f4f' : '#4fae6a'); rr2(X - 17, S - 2, 35, 5, low ? '#b3b56e' : '#8bdc74'); r(X - 12, S - 1, 24, 1, low ? '#d0cf98' : '#c4f59d'); r(X + 9, S + 1, 5, 2, low ? '#8b8f4f' : '#4fae6a');
  petal(X - 9, S, 11, 7, -9, K[0], K[1]); petal(X + 9, S, 11, 7, 9, K[0], K[1]); petal(X - 5, S - 1, 17, 8, -4, K[2], K[3]); petal(X + 5, S - 1, 17, 8, 4, K[2], K[3]); petal(X, S - 1, 20, 9, 0, K[4], K[5]);
  petal(X - 6, S + 1, 10, 8, -7, K[6], K[7]); petal(X + 6, S + 1, 10, 8, 7, K[6], K[7]); petal(X, S + 1, 11, 9, 0, K[8], K[9]);
  visage(X, Y - 1, 9, 16, Y + 4, q.face, low, 'cat');
}
function sunny(X, Y, q, f, low) {
  var K = low ? ['#b08a45', '#c9a860', '#d8c088', '#94713a'] : ['#f0a52e', '#ffc63d', '#ffdf70', '#e08a26'], x, y, j, L = [3, 5, 6, 7, 7, 7, 6, 5, 4, 3, 2, 1];
  feet(X, Y + 22, 10, '#ffe9bd', '#e8b96a');
  for (y = -36; y <= 36; y++) for (x = -36; x <= 36; x++) { var d = Math.sqrt(x * x + y * y), g = Math.atan2(y, x), u = Math.abs(Math.cos(g * 6)), v = Math.abs(Math.sin(g * 6)), A1 = 24 + 9 * Math.pow(u, .75), A2 = 24 + 8 * Math.pow(v, .75);
    if (d < A1) r(X + x, Y + y, 1, 1, u < .45 ? K[0] : d > A1 - 2.5 || u < .7 ? K[1] : K[2]); else if (d < A2) r(X + x, Y + y, 1, 1, K[3]); }
  [-1, 1].forEach(function (e) { for (j = 0; j < 12; j++) r(X + e * (28 + j), Y + (q.up ? -12 - Math.round(j * .6) : 12 + Math.round(j * (low ? .7 : .3))) - (L[j] >> 1), 1, L[j], low ? '#a9a65c' : j % 4 === 3 ? '#4fb865' : '#7fd66b'); });
  glass(X, Y, 22, HALF.sunny, FORMS.sunny.p, f, q.sl || 0, q.t || 0);
  r(X - 17, Y - 8, 2, 7, WH); r(X - 16, Y - 11, 2, 3, WH); r(X - 14, Y - 13, 2, 2, WH);
  visage(X, Y - 1, 8, 15, Y + 4, q.face, low, 'open');
}
function moony(X, Y, q, f, low) {
  var p = FORMS.moony.p, t = q.t || 0, n, j, x, y;
  for (n = 0; n < 5; n++) for (j = 0; j < 16 - n % 2 * 3; j++) r(X - 16 + n * 8 + Math.round(1.6 * Math.sin(j * .55 + n + t * .16)) - 1, Y + 17 + j, j > 11 ? 2 : 3, 1, j > 8 ? '#beb6ff' : '#8e86ee');
  for (y = -9; y <= 9; y++) for (x = -9; x <= 9; x++) if (x * x + y * y <= 74 && (x - 4) * (x - 4) + (y + 3) * (y + 3) > 46) r(X + x, Y - 32 + y, 1, 1, low ? '#a9a48e' : x + y < -7 ? '#fffbe0' : '#ffe08a');
  glass(X, Y, 23, HALF.moony, p, f, q.sl || 0, t); shine(X, Y);
  if (!low) [[-14, 10], [13, -8], [4, 14], [-6, 15], [17, 8], [-2, -11], [9, 11]].forEach(function (g) { r(X + g[0], Y + g[1], 1, 1, '#fff7c4'); if ((g[0] + g[1]) % 2 === 0) { r(X + g[0] - 1, Y + g[1], 3, 1, '#fff7c4'); r(X + g[0], Y + g[1] - 1, 1, 3, '#fff7c4'); } });
  visage(X, Y - 1, 9, 16, Y + 4, q.face, low, 'dot');
  // Sleepy eyelids
  if (q.face === 'cat') [-12, 7].forEach(function (e) { clr(X + e - 1, Y - 4, 8, 3); r(X + e - 1, Y - 4, 8, 3, f > .68 ? p[2] : 'rgba(214,234,250,.62)'); r(X + e - 1, Y - 1, 8, 1, N); });
}
function splash(X, Y, q, f, low) {
  var p = FORMS.splash.p, H = HALF.splash, B1 = '#d6f6ff', B2 = '#8fdcff', y, hi = q.top === 3 ? 3 : 0;
  [-1, 1].forEach(function (d) { var g = q.up ? -6 : low ? 10 : 7; rr2(X + d * 30 - 6, Y + g, 12, 8, p[1]); r(X + d * 30 - 4, Y + g + 6, 8, 1, p[0]); });
  rr2(X - 25, Y - 29, 9, 8, p[2]); rr2(X - 34, Y - 26, 9, 7, p[1]); r(X - 26, Y - 22, 6, 9, p[1]);
  feet(X, Y + 16, 12, p[2], p[0]);
  if (!low) { r(X - 1, Y - 34 - hi, 3, 13 + hi, B2); r(X - 1, Y - 34 - hi, 1, 13 + hi, B1);
    [-1, 1].forEach(function (d) { [[1, -37], [3, -39], [5, -39], [7, -38], [9, -36], [10, -33]].forEach(function (g, j) { rr(X + d * g[0] - 2, Y + g[1] - hi, 4, j > 3 ? 5 : 4, j % 2 ? B2 : B1); }); }); }
  glass(X, Y, 22, H, p, f, q.sl || 0, q.t || 0);
  r(X - 24, Y - 7, 2, 6, WH); r(X - 23, Y - 10, 2, 3, WH); r(X - 21, Y - 12, 3, 2, WH);
  for (y = 9; y < 20; y++) { var w = Math.floor(Math.min(H[y] - 3, 18 * Math.sqrt(Math.max(0, 1 - (y - 20) / 11.5 * ((y - 20) / 11.5))))); if (w > 0) r(X - w, Y + y, 2 * w + 1, 1, y % 3 === 2 ? '#a9d8ee' : '#e8f8ff'); }
  visage(X, Y - 2, 12, 20, Y + 2, q.face, low, 'open');
}
function pet(q) {
  var o = c, s = new Cv(PW, PH), f = Math.max(0, Math.min(1, q.f)), low = q.top === 0, k = formOf(q), i, x, y; c = s;
  if (k === 'drip') drip(PX, PY + 14, q, f, low);
  else if (k === 'lotus') lotus(PX, PY + 1, q, f, low);
  else if (k === 'sunny') sunny(PX, PY - 2, q, f, low);
  else if (k === 'moony') moony(PX, PY - 3, q, f, low);
  else if (k === 'splash') splash(PX, PY + 4, q, f, low);
  else sprout(PX, PY, q, f, low);
  var p = s.px, L = [], A = function (x, y) { return x < 0 || y < 0 || x >= PW || y >= PH ? 0 : p[(y * PW + x) * 4 + 3]; };
  for (y = 12; y < 108; y++) for (x = 12; x < 108; x++) if (!A(x, y) && (A(x - 1, y) || A(x + 1, y) || A(x, y - 1) || A(x, y + 1))) L.push(x, y);
  for (i = 0; i < L.length; i += 2) r(L[i], L[i + 1], 1, 1, TH[q.th].ol);
  atop = true; r(0, 0, PW, PH, TH[q.th].tint);
  // While it grows it is only a bright shape
  if (q.glow > 0) { ga = q.glow; r(0, 0, PW, PH, WH); ga = 1; }
  atop = false; c = o; return s;
}
function heart(x, y) { var k = '#ff7f9c'; r(x + 1, y, 2, 1, k); r(x + 4, y, 2, 1, k); r(x, y + 1, 7, 2, k); r(x + 1, y + 3, 5, 1, k); r(x + 2, y + 4, 3, 1, k); r(x + 3, y + 5, 1, 1, k); }
// ---------- small parts ----------
// One day as a tiny pet. f: share of the goal, today: softer rules while the day is still going,
// dry: whether it droops, if the pet's mood decides that instead of f
var MINI = [7, 9, 11, 13, 13, 13, 13, 13, 13, 11, 9], TINY = [1, 3, 5, 7, 9, 11, 11, 11, 11, 9, 7];
function mini(x, Y, f, today, dry, form) {
  var k = FORMS[form] ? form : 'sprout', p = FORMS[k].p, baby = k === 'drip', e = baby ? 1 : 0, g = f >= 1, lw = dry === undefined ? f < (today ? .25 : .5) : dry, L = 11 - Math.round(Math.min(1, f) * 11);
  if (g && k === 'sunny') { disc(x, Y + 5, 8, '#ffc63d'); [[-8, 2], [-8, 8], [8, 2], [8, 8], [-3, -3], [3, -3], [-3, 13], [3, 13]].forEach(function (q) { r(x + q[0], Y + q[1], 1, 1, '#e08a26'); }); }
  if (k === 'moony') [-4, -1, 2, 4].forEach(function (q, i) { r(x + q, Y + 11, 1, i % 2 ? 1 : 2, '#beb6ff'); });
  else { r(x - 4 + e, Y + 11, 3 - e, 1, '#cfe6f7'); r(x + 2, Y + 11, 3 - e, 1, '#cfe6f7'); }
  (baby ? TINY : MINI).forEach(function (w, j) { var h = w >> 1; r(x - h, Y + j, w, 1, j < L ? '#aebfe2' : j === L && !g ? '#c2f0ff' : j > 7 ? p[1] : p[2]); r(x - h, Y + j, 1, 1, '#e2effb'); if (j < L) r(x + h, Y + j, 1, 1, '#e2effb'); });
  if (!baby) { r(x - 3, Y, 7, 1, '#e2effb'); r(x - 4, Y + 2, 1, 2, WH); }
  if (g) { [-3, 3].forEach(function (q) { r(x + q - 1, Y + 5 + e, 1, 1, N); r(x + q, Y + 4 + e, 1, 1, N); r(x + q + 1, Y + 5 + e, 1, 1, N); r(x + (q < 0 ? -5 : 4), Y + 7 + e, 2, 1, '#ff9ebb'); });
    r(x - 1, Y + 7 + e, 3, 1, N); r(x, Y + 8 + e, 1, 1, '#ff8fa8');
    if (k === 'lotus') { r(x - 4, Y - 1, 9, 1, '#4fae6a'); r(x - 1, Y - 6, 3, 5, '#ff9ebb'); r(x - 4, Y - 4, 2, 3, '#f283aa'); r(x + 3, Y - 4, 2, 3, '#f283aa'); r(x, Y - 7, 1, 2, '#ffb3cb'); r(x, Y - 3, 1, 2, '#ffe0ea'); }
    else if (k === 'sunny') r(x - 2, Y + 1, 5, 1, '#fff3c4');
    else if (k === 'moony') { r(x - 1, Y - 7, 3, 1, '#ffe08a'); r(x - 2, Y - 6, 2, 4, '#ffe08a'); r(x - 1, Y - 2, 4, 1, '#ffe08a'); r(x + 2, Y - 3, 2, 1, '#ffe08a'); }
    else if (k === 'splash') { r(x, Y - 5, 1, 5, '#8fdcff'); r(x - 3, Y - 6, 3, 1, '#d6f6ff'); r(x + 1, Y - 6, 3, 1, '#d6f6ff'); r(x - 4, Y - 5, 1, 2, '#8fdcff'); r(x + 4, Y - 5, 1, 2, '#8fdcff'); }
    else { r(x, Y - 2, 1, 2, '#4fb865'); r(x - 1, Y - 7, 3, 5, '#ff9ebb'); r(x - 2, Y - 6, 5, 3, '#ff9ebb'); r(x - 1, Y - 3, 3, 1, '#f07fa3'); r(x, Y - 5, 1, 1, '#ffe07a'); } }
  else { [-3, 3].forEach(function (q) { r(x + q, Y + 4 + e, 1, 2, N); }); r(x - 1, Y + 7 + e, 3, 1, N);
    if (lw) { r(x - 2, Y + 8 + e, 1, 1, N); r(x + 2, Y + 8 + e, 1, 1, N); r(x, Y - 3, 1, 3, '#a59a4c'); r(x + 1, Y - 4, 2, 1, '#a59a4c'); r(x + 3, Y - 3, 2, 2, '#c9c067'); }
    else { r(x, Y - 3, 1, 3, '#4fb865'); r(x + 1, Y - 5, 4, 2, '#8be070'); r(x + 1, Y - 3, 2, 1, '#4fb865'); } }
}
function tone(s) { var f = s.ml / s.goal; return f < .25 ? ['#ff5a5f', '#ffa39c', '#c9344a'] : f < .7 ? ['#ffbf3f', '#ffe597', '#dd8a22'] : ['#58d67f', '#b8f7bd', '#2fa463']; }
function health(x, y, w, ml, goal, cup, ol, bare) {
  var f = ml / goal, n = Math.max(1, Math.ceil(goal / cup)), full = n * cup, K = tone({ ml: ml, goal: goal }), i;
  rr2(x + 7, y + 1, w - 7, 15, ol); rr2(x + 8, y + 2, w - 9, 13, '#f4f8ff'); rr(x + 10, y + 4, w - 13, 9, '#1a2148');
  var bx = x + 19, bw = w - 23, q = f >= 1 ? bw : Math.round(Math.min(1, ml / full) * bw);
  if (q > 0) { r(bx, y + 5, q, 7, K[0]); r(bx, y + 5, q, 2, K[1]); r(bx, y + 10, q, 2, K[2]); }
  if (n <= 14) for (i = 1; i < n; i++) r(bx - 1 + Math.round(i * bw / n), y + 5, 1, 7, '#1a2148');
  var dr = [[1, 0], [1, 0], [3, 1], [5, 2], [5, 2], [7, 3], [9, 4], [11, 5], [11, 5], [13, 6], [13, 6], [13, 6], [11, 5], [9, 4], [5, 2]], dx = x + 8;
  dr.forEach(function (d, j) { r(dx - d[1] - 2, y + j - 1, d[0] + 4, 3, ol); }); r(dx - 1, y - 2, 3, 1, ol);
  dr.forEach(function (d, j) { r(dx - d[1], y + j, d[0], 1, j > 10 ? '#3f82e6' : '#59a8f7'); }); r(dx - 4, y + 8, 2, 3, '#d4f0ff'); r(dx - 3, y + 6, 1, 2, '#d4f0ff');
  if (!bare) T(ml + ' / ' + goal + ' ml', x + 20, y + 20, WH);
}
// Text with a dark outline, for places without a plain background
function edge(t, x, y, k) { [[-1, 0], [1, 0], [0, -1], [0, 1]].forEach(function (d) { T(t, x + d[0], y + d[1], k); }); T(t, x, y, WH); }
function fire(x, y) { var k = '#ff9a5c'; r(x + 3, y, 1, 1, k); r(x + 2, y + 1, 2, 2, k); r(x + 1, y + 3, 5, 1, k); r(x, y + 4, 7, 4, k); r(x + 1, y + 8, 5, 1, k); r(x + 2, y + 5, 3, 3, '#ffe08a'); }
function streak(right, y, n) { var x = right - TW(n) - 10; fire(x, y); T(n, x + 10, y + 1, WH); }
function bubble(x, y, max, s, ol) { var w = TW(s) + 10; x = Math.min(x, max - w); ga = .28; rr2(x - 1, y - 1, w + 2, 17, ol); ga = 1; rr2(x, y, w, 14, WH); r(x + 5, y + 14, 4, 1, WH); r(x + 4, y + 15, 3, 1, WH); r(x + 3, y + 16, 2, 1, WH); T(s, x + 5, y + 3, ol); }
function undoIcon(x, y) { r(x, y + 2, 7, 1, WH); r(x + 1, y + 1, 1, 3, WH); r(x + 2, y, 1, 5, WH); r(x + 7, y + 3, 1, 1, WH); r(x + 8, y + 4, 1, 2, WH); r(x + 7, y + 6, 1, 1, WH); r(x + 3, y + 7, 4, 1, WH); }
function gearIcon(x, y, bg) { r(x + 4, y, 3, 11, WH); r(x, y + 4, 11, 3, WH); r(x + 1, y + 1, 2, 2, WH); r(x + 8, y + 1, 2, 2, WH); r(x + 1, y + 8, 2, 2, WH); r(x + 8, y + 8, 2, 2, WH); r(x + 2, y + 2, 7, 7, WH); r(x + 4, y + 4, 3, 3, bg); }
function week(x0, step, y, s) { var days = s.week; days.forEach(function (d, i) { var x = x0 + i * step, last = i === days.length - 1; mini(x, y, d.f, last, undefined, s.form); T(d.l, x - (TW(d.l) >> 1), y + 15, last ? WH : 'rgba(255,255,255,.55)'); }); }
function button(x, y, w, h, s) { rr2(x, y, w, h, '#59a8f7'); T(s, x + ((w - TW(s)) >> 1), y + ((h - 7) >> 1), '#0c1a45'); }
// ---------- mood ----------
// s: {ml, goal, cup, hour, since (minutes since the last cup, -1 if none today), fx: '' | 'drink' | 'pet' | 'grow', form, from: the form before, while it grows}
function mood(s) {
  var f = s.ml / s.goal, top = f >= 1 ? 3 : f >= .7 ? 2 : f >= .25 ? 1 : 0, awake = s.hour >= 8 && s.hour < 23, m;
  if (f >= 1) m = { top: 3, face: 'happy', up: true, msg: 'Thank you!' };
  else if (s.hour >= 23 || s.hour < 5) m = { top: Math.max(1, top), face: 'sleep', up: false, msg: 'Zzz' };
  else if (s.ml === 0 && s.hour < 10) m = { top: 1, face: 'cat', up: false, msg: 'Morning!' };
  else if (s.since < 0 || (awake && s.since >= 120)) m = { top: 0, face: 'sad', up: false, msg: "I'm thirsty" };
  else m = { top: Math.max(1, top), face: 'cat', up: false, msg: top === 2 ? 'So close!' : 'More?' };
  if (s.fx === 'drink' && f < 1) m = { top: Math.max(1, top), face: 'happy', up: false, msg: 'Yum!' };
  if (s.fx === 'pet') m = { top: Math.max(m.top, 1), face: 'happy', up: true, msg: 'Hehe!' };
  if (s.fx === 'grow') m = { top: m.top, face: 'happy', up: true, msg: 'I grew!' };
  return m;
}
function petals(w, h) { for (var i = 0; i < 8; i++) { var x = (i * 37 + 9) % w, y = (i * 29 + 40) % h; r(x, y, 2, 1, '#ffc4d2'); r(x + 1, y + 1, 1, 1, '#ff9ebb'); } }
function flies(w, y0) { for (var i = 0; i < 6; i++) { var x = 14 + Math.round(i * (w - 28) / 5), y = y0 + (i * 7) % 20; ga = .35; r(x - 1, y - 1, 3, 3, '#d6f07a'); ga = 1; r(x, y, 1, 1, '#fbffc4'); } }
// ---------- pictures ----------
var WGT = { w: 169, h: 177, cx: 85, feet: 117 }, APP = { w: 197, h: 426, cx: 98, feet: 332 };
function shadow(x, y, s) { var w = FORMS[formOf(s)].sh; r(x - w, y - 1, 2 * w, 4, 'rgba(8,16,40,.30)'); r(x - w + 5, y - 2, 2 * w - 10, 6, 'rgba(8,16,40,.22)'); }
function flat(x, y, s) { var w = FORMS[formOf(s)].sh - 3; r(x - w, y, 2 * w, 4, 'rgba(8,16,40,.30)'); }
// The pet as it stands still on widgets and cards
function still(s, m) { return pet({ th: s.th, form: s.form, top: m.top, face: m.face, up: m.up, f: s.ml / s.goal, t: 14 }); }
// Everything on the large widget except the scenery
function widget(s) {
  c = new Cv(WGT.w, WGT.h); ga = 1; atop = false;
  var p = TH[s.th], m = mood(s), X = WGT.cx, g = WGT.feet, hop = s.fx === 'pet' ? -5 : 0;
  shadow(X, g - 1, s); blit(still(s, m), X - PX, g - 102 + hop);
  if (s.fx === 'pet') { heart(46, 62); heart(118, 70); heart(55, 48); }
  if (s.ml >= s.goal) petals(WGT.w, 118); if (s.th === 'night') flies(WGT.w, 98);
  health(8, 10, 118, s.ml, s.goal, s.cup, p.ol); streak(158, 14, s.streak);
  if (formOf(s) === 'drip') bubble(103, 69, 163, m.msg, p.ol); else bubble(109, 53, 163, m.msg, p.ol); week(18, 22, 128, s);
  button(9, 153, 128, 16, 'Drink ' + s.cup + ' ml'); rr2(141, 153, 20, 16, p.fl); undoIcon(146, 157);
  return c;
}
// The medium widget: the pet on the left, everything else on the right
function medium(s) {
  c = new Cv(169, 79); ga = 1; atop = false; var p = TH[s.th], m = mood(s), n = s.ml + ' / ' + s.goal + ' ml';
  flat(38, 71, s); blit(still(s, m), 38 - PX, stand(s, 'medium', m.top) - PY - (s.fx === 'pet' ? 3 : 0));
  if (s.fx === 'pet') { heart(6, 14); heart(63, 10); }
  edge(m.msg, 80, 8, p.ol); edge(s.streak, 161 - TW(s.streak), 8, p.ol); streak(161, 7, s.streak);
  health(73, 21, 89, s.ml, s.goal, s.cup, p.ol, true); edge(n, 92, 41, p.ol);
  button(80, 55, 58, 16, 'Drink'); rr2(141, 55, 20, 16, p.fl); undoIcon(146, 59);
  return c;
}
// The small widget: the pet behind its health bar. All of it is one button.
function small(s) {
  c = new Cv(79, 79); ga = 1; atop = false; var p = TH[s.th], m = mood(s), n = Math.round(s.ml / s.cup) + '/' + Math.max(1, Math.ceil(s.goal / s.cup));
  blit(still(s, m), 39 - PX, stand(s, 'small', m.top) - PY);
  edge(n, 6, 6, p.ol); edge(s.streak, 73 - TW(s.streak), 6, p.ol); streak(73, 5, s.streak);
  clr(0, 74, 79, 5); health(3, 58, 71, s.ml, s.goal, s.cup, p.ol, true);
  return c;
}
function pencil(x, y, k) { for (var i = 0; i < 5; i++) r(x + 1 + i, y + 5 - i, 2, 1, k); r(x, y + 6, 1, 1, k); }
// The app's screen without scenery and without the pet, which is drawn on its own so that it can move
// up: how many rows a shorter iPhone hides at the top
function hud(s, up) {
  c = new Cv(APP.w, APP.h); ga = 1; atop = false; var p = TH[s.th], m = mood(s), top = up > 20 ? up + 18 : 40;
  shadow(APP.cx, APP.feet - 1, s); health(10, top, 138, s.ml, s.goal, s.cup, p.ol); streak(184, top + 4, s.streak);
  if (s.form) pencil(34 + TW(s.ml + ' / ' + s.goal + ' ml'), top + 20, 'rgba(255,255,255,.7)');
  if (formOf(s) === 'drip') bubble(116, 284, 190, m.msg, p.ol); else bubble(122, 268, 190, m.msg, p.ol); week(20, 26, 352, s);
  button(10, 383, 126, 20, 'Drink ' + s.cup + ' ml'); rr2(140, 383, 22, 20, p.fl); undoIcon(146, 389); rr2(166, 383, 22, 20, p.fl); gearIcon(172, 388, p.fl);
  return c;
}
// Small digits for the dates
var D3 = ['75557', '26227', '71747', '71717', '55711', '74717', '74757', '71111', '75757', '75711'];
function date(n, x, y, k) { var s = String(n), w = s.length * 4 - 1; x -= w >> 1; for (var i = 0; i < s.length; i++) for (var j = 0; j < 5; j++) { var b = +D3[+s[i]][j]; for (var q = 0; q < 3; q++) if (b >> (2 - q) & 1) r(x + i * 4 + q, y + j, 1, 1, k); } }
function arrow(x, y, d, k) { for (var i = 0; i < 4; i++) r(d < 0 ? x + 3 - i : x + i, y + i, 1, 7 - 2 * i, k); }
// A whole month over the app's scenery, and below it how far the pet has grown.
// m: {title, letters, first: column of the 1st, days: share of the goal (-1 for days without a pet), today: its index or -1,
//     prev, next: whether there are more months, now, best, count, forms: those it has had, line: what comes next}
function month(s, m, up) {
  c = new Cv(APP.w, APP.h); ga = 1; atop = false; var p = TH[s.th], top = up > 20 ? up + 14 : 36, i, x, y;
  r(0, 0, APP.w, APP.h, p.fg); for (i = 3; i < c.px.length; i += 4) { c.px[i - 3] = Math.round(c.px[i - 3] * .8); c.px[i - 2] = Math.round(c.px[i - 2] * .8); c.px[i - 1] = Math.round(c.px[i - 1] * .8); c.px[i] = 204; }
  T(m.title, (APP.w - TW(m.title)) >> 1, top + 5, WH);
  if (m.prev) { rr2(10, top, 22, 18, p.fl); arrow(19, top + 5, -1, WH); } if (m.next) { rr2(165, top, 22, 18, p.fl); arrow(174, top + 5, 1, WH); }
  for (i = 0; i < 7; i++) T(m.letters[i], 20 + i * 26 - (TW(m.letters[i]) >> 1), top + 24, 'rgba(255,255,255,.55)');
  var n = Math.ceil((m.first + m.days.length) / 7), step = Math.min(29, Math.floor((300 - top - 42) / n)), y0 = top + 42;
  // The streaks: a warm band behind goal days that follow each other
  m.days.forEach(function (f, i) { if (f < 1) return; var at = m.first + i, q = at % 7; x = 20 + q * 26; y = y0 + Math.floor(at / 7) * step;
    var b = i + 1 < m.days.length && m.days[i + 1] >= 1; rr2(x - 11, y - 1, 23, 14, 'rgba(255,154,92,.42)');
    if (b && q < 6) r(x + 12, y + 1, 3, 10, 'rgba(255,154,92,.42)'); });
  m.days.forEach(function (f, i) { var at = m.first + i, here = i === m.today; x = 20 + at % 7 * 26; y = y0 + Math.floor(at / 7) * step;
    if (f < 0) r(x - 1, y + 6, 3, 1, 'rgba(255,255,255,.22)'); else mini(x, y, f, here, undefined, s.form);
    date(i + 1, x, y + 14, here ? '#ffe08a' : f < 0 ? 'rgba(255,255,255,.35)' : 'rgba(255,255,255,.75)'); });
  var t = [[m.now, 'now'], [m.best, 'best'], [m.count, m.count === 1 ? 'goal day' : 'goal days']], w = 10 + 24, k = 'rgba(255,255,255,.62)';
  t.forEach(function (q) { w += TW(q[0]) + 3 + TW(q[1]); }); x = (APP.w - w) >> 1; y = 303;
  fire(x, y - 1); x += 10; t.forEach(function (q) { x = T(q[0], x, y, WH) + 2; x = T(q[1], x, y, k) + 11; });
  rr2(8, 317, 181, 54, 'rgba(255,255,255,.10)');
  ORDER.forEach(function (k, i) { x = 24 + i * 30; var had = m.forms.indexOf(k) >= 0, now = formOf(s) === k;
    if (now) rr2(x - 12, 319, 25, 24, 'rgba(255,255,255,.20)');
    if (had) mini(x, 328, 1, false, undefined, k);
    else { (k === 'drip' ? TINY : MINI).forEach(function (w, j) { r(x - (w >> 1), 328 + j, w, 1, 'rgba(4,8,28,.75)'); }); T('?', x - (TW('?') >> 1), 330, 'rgba(255,255,255,.55)'); } });
  T(FORMS[formOf(s)].n, (APP.w - TW(FORMS[formOf(s)].n)) >> 1, 346, WH); T(m.line, (APP.w - TW(m.line)) >> 1, 358, 'rgba(255,255,255,.75)');
  button(10, 383, 177, 20, 'Back');
  return c;
}
// One frame of the moving pet. t: frame number, e: frames since the last tap, lvl: water level that eases toward the real one
function frame(s, t, e, lvl) {
  var m = mood(s), face = m.face, hop = 0;
  if (t % 46 < 2 && (face === 'cat' || face === 'sad')) face = 'blink';
  var bob = m.face === 'sleep' ? Math.floor(t / 18) % 2 : Math.floor(t / (m.top === 3 ? 5 : 11)) % 2;
  if (s.fx === 'pet' && e < 16) hop = -Math.round(7 * Math.abs(Math.sin(e / 16 * Math.PI * 2)));
  if (s.fx === 'drink' && e > 5 && e < 10) hop = 2;
  var sl = s.fx === 'drink' && e < 22 ? (1 - e / 22) * 2.2 * Math.sin(e * .8) : .5 * Math.sin(t * .12);
  // Growing: a bright shape flickers between the old and the new form, faster and faster, and then fades into the new one
  var form = s.form, glow = 0;
  if (s.fx === 'grow' && e < 30) { glow = e < 24 ? 1 : (30 - e) / 6; if (e < 22 && Math.floor(e * e / 36) % 2 === 0) form = s.from; }
  var b = pet({ th: s.th, form: form, top: m.top, face: face, up: m.up, f: lvl, t: t, sl: sl, glow: glow });
  c = new Cv(PW, PH); ga = 1; atop = false; blit(b, 0, bob + hop);
  if (s.fx === 'grow' && e < 40) for (var i = 0; i < 8; i++) { var a = i * Math.PI / 4 + .2, d = 8 + (e * 2 + i * 5) % 44; r(PX + Math.round(d * Math.cos(a)), 72 + Math.round(d * Math.sin(a)), 2, 2, i % 2 ? '#fff3b8' : WH); }
  if (s.fx === 'pet' && e < 22) { heart(20, Math.round(52 - e * .8)); heart(94, Math.round(60 - e * .8)); heart(30, Math.round(38 - e * .8)); }
  if (s.fx === 'drink' && e < 6) { var y = 4 + e * 5; r(PX - 1, y - 2, 2, 2, '#8fd0ff'); rr(PX - 2, y, 5, 5, '#6fc0ff'); r(PX - 1, y + 1, 1, 2, WH); }
  return c;
}
// Lock Screen pictures. iOS shows only their brightness there, so they are plain white on nothing.
function ring(s) {
  c = new Cv(36, 36); ga = 1; atop = false;
  var f = Math.min(1, s.ml / s.goal), low = mood(s).top === 0, x = 18, Y = 14, i, j;
  for (j = 0; j < 36; j++) for (i = 0; i < 36; i++) { var a = i - 17.5, b = j - 17.5, d = Math.sqrt(a * a + b * b); if (d < 17.8 && d > 14.6) r(i, j, 1, 1, (Math.atan2(a, -b) / (2 * Math.PI) + 1) % 1 <= f ? WH : 'rgba(255,255,255,.28)'); }
  (formOf(s) === 'drip' ? TINY : MINI).forEach(function (w, n) { r(x - (w >> 1), Y + n, w, 1, WH); }); r(x - 4, Y + 11, 3, 1, WH); r(x + 2, Y + 11, 3, 1, WH); r(x, Y - 3, 1, 3, WH);
  if (f >= 1) { [-3, 3].forEach(function (q) { clr(x + q - 1, Y + 5, 1, 1); clr(x + q, Y + 4, 1, 1); clr(x + q + 1, Y + 5, 1, 1); }); r(x - 1, Y - 7, 3, 5, WH); r(x - 2, Y - 6, 5, 3, WH); clr(x, Y - 5, 1, 1); }
  else { clr(x - 3, Y + 4, 1, 2); clr(x + 3, Y + 4, 1, 2); if (low) { r(x + 1, Y - 4, 2, 1, WH); r(x + 3, Y - 3, 2, 2, WH); } else { r(x + 1, Y - 5, 4, 2, WH); r(x + 1, Y - 3, 2, 1, WH); } }
  clr(x - 1, Y + 7, 3, 1); if (low) { clr(x - 2, Y + 8, 1, 1); clr(x + 2, Y + 8, 1, 1); } else if (f >= 1) clr(x, Y + 8, 1, 1);
  return c;
}
function cups(s) {
  c = new Cv(80, 36); ga = 1; atop = false;
  var n = Math.max(1, Math.ceil(s.goal / s.cup)), dim = 'rgba(255,255,255,.28)', f = Math.min(1, s.ml / s.goal), i, w;
  T('/ ' + s.goal, T(s.ml, 9, 8, WH) + 3, 8, 'rgba(255,255,255,.7)');
  if (n <= 12) { w = Math.floor((62 - (n - 1)) / n); for (i = 0; i < n; i++) r(9 + i * (w + 1), 21, w, 7, f >= 1 || (i + 1) * s.cup <= s.ml ? WH : dim); }
  else { r(9, 21, 62, 7, dim); r(9, 21, Math.round(62 * f), 7, WH); }
  return c;
}
// Live card on the Lock Screen, without its scenery
function card(s) {
  c = new Cv(186, 80); ga = 1; atop = false; var p = TH[s.th], m = mood(s);
  flat(46, 71, s); blit(still(s, m), 46 - PX, stand(s, 'card', m.top) - PY);
  edge(m.msg, 92, 9, p.ol); edge(s.streak, 177 - TW(s.streak), 9, p.ol); streak(177, 8, s.streak);
  edge(s.ml + ' / ' + s.goal + ' ml', 104, 43, p.ol); health(84, 23, 94, s.ml, s.goal, s.cup, p.ol); button(90, 56, 88, 17, 'Drink ' + s.cup + ' ml');
  return c;
}
// The lower part of the opened Dynamic Island: the pet looks up over the bottom edge
function island(s) {
  c = new Cv(186, 56); ga = 1; atop = false; var m = mood(s), K = tone(s), n = Math.max(1, Math.ceil(s.goal / s.cup)), q, i;
  blit(pet({ th: 'day', form: s.form, top: m.top, face: m.face, up: m.up, f: s.ml / s.goal, t: 14 }), 43 - PX, stand(s, 'island', m.top) - PY);
  T(m.msg, 88, 1, WH); T(s.ml, 172 - TW(s.ml), 1, 'rgba(255,255,255,.6)');
  rr2(88, 12, 84, 11, '#f4f8ff'); r(90, 14, 80, 7, '#1a2148'); q = s.ml >= s.goal ? 80 : Math.round(Math.min(1, s.ml / (n * s.cup)) * 80);
  if (q > 0) { r(90, 14, q, 7, K[0]); r(90, 14, q, 2, K[1]); r(90, 19, q, 2, K[2]); }
  if (n <= 12) for (i = 1; i < n; i++) r(89 + Math.round(i * 80 / n), 14, 1, 7, '#1a2148');
  button(88, 28, 84, 17, 'Drink ' + s.cup + ' ml'); return c;
}
// Small pieces for the closed Dynamic Island
function face(s) { c = new Cv(17, 20); ga = 1; atop = false; mini(8, 7, Math.min(1, s.ml / s.goal), true, mood(s).top === 0, s.form); return c; }
function count(s) { var t = Math.round(s.ml / s.cup) + '/' + Math.max(1, Math.ceil(s.goal / s.cup)); c = new Cv(TW(t), 8); ga = 1; atop = false; T(t, 0, 0, mood(s).top === 0 ? '#ff7a7e' : tone(s)[0]); return c; }
function name(s) { var n = FORMS[formOf(s)].n; c = new Cv(TW(n), 9); ga = 1; atop = false; T(n, 0, 1, '#8fa3d4'); return c; }
function flame(s) { c = new Cv(10 + TW(s.streak), 9); ga = 1; atop = false; streak(c.w, 0, s.streak); return c; }
return { card: card, island: island, face: face, count: count, name: name, flame: flame, widget: widget, medium: medium, small: small, hud: hud, month: month, ring: ring, cups: cups, frame: frame, mood: mood, _: { Cv: Cv, TH: TH, r: r, rr: rr, rr2: rr2, disc: disc, blit: blit, pet: pet, FORMS: FORMS, ORDER: ORDER, WGT: WGT, APP: APP, use: function (k) { c = k; ga = 1; atop = false; }, alpha: function (v) { ga = v; } } };
})();
if (typeof module !== 'undefined') module.exports = art;
