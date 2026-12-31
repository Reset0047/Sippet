package com.reset.sippet;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Resources/art.js in Java, function by function and with the same names, so that a change there is easy to repeat here.
 * Android/tools/check_art.sh compares both pixel by pixel, and every build on GitHub runs it.
 * It uses nothing from Android, so it also runs on a computer.
 */
public final class Art {
    /** A picture: red, green, blue and alpha of every pixel, already multiplied by alpha. */
    public static final class Cv {
        public final int w, h;
        public final int[] px;

        Cv(int w, int h) {
            this.w = w;
            this.h = h;
            px = new int[w * h * 4];
        }

        public byte[] bytes() {
            byte[] all = new byte[px.length];
            for (int i = 0; i < all.length; i++) all[i] = (byte) px[i];
            return all;
        }
    }

    public static final class Mood {
        /** 0 wilted, 1 leaf, 2 bud, 3 flower */
        public final int top;
        /** sad, cat, happy, sleep or blink */
        public final String face;
        public final boolean up;
        public final String msg;

        Mood(int top, String face, boolean up, String msg) {
            this.top = top;
            this.face = face;
            this.up = up;
            this.msg = msg;
        }
    }

    // ---------- canvas ----------
    private Cv c;
    private double ga = 1;
    private boolean atop;
    private static final Map<String, double[]> COLORS = new HashMap<>();

    private static double[] col(String k) {
        synchronized (COLORS) {
            double[] v = COLORS.get(k);
            if (v != null) return v;
            if (k.charAt(0) == '#') {
                v = new double[] {Integer.parseInt(k.substring(1, 3), 16), Integer.parseInt(k.substring(3, 5), 16), Integer.parseInt(k.substring(5, 7), 16), 1};
            } else {
                String[] part = k.substring(k.indexOf('(') + 1, k.length() - 1).split(",");
                v = new double[] {Double.parseDouble(part[0]), Double.parseDouble(part[1]), Double.parseDouble(part[2]), part.length > 3 ? Double.parseDouble(part[3]) : 1};
            }
            COLORS.put(k, v);
            return v;
        }
    }

    /** Rounds the way a Uint8ClampedArray does. */
    private static int px(double v) {
        return v <= 0 ? 0 : v >= 255 ? 255 : (int) Math.rint(v);
    }

    private void r(double fx, double fy, double fw, double fh, String k) {
        int x = (int) Math.round(fx), y = (int) Math.round(fy), w = (int) Math.round(fw), h = (int) Math.round(fh);
        int x1 = Math.min(c.w, x + w), y1 = Math.min(c.h, y + h);
        if (x < 0) x = 0;
        if (y < 0) y = 0;
        double[] q = col(k);
        double a = q[3] * ga, b = 1 - a, R = q[0], G = q[1], B = q[2];
        int[] p = c.px;
        for (int j = y; j < y1; j++) {
            for (int i = x, o = (j * c.w + x) * 4; i < x1; i++, o += 4) {
                if (atop) {
                    double d = p[o + 3] / 255.0 * a;
                    p[o] = px(R * d + p[o] * b);
                    p[o + 1] = px(G * d + p[o + 1] * b);
                    p[o + 2] = px(B * d + p[o + 2] * b);
                } else if (a >= 1) {
                    p[o] = (int) R;
                    p[o + 1] = (int) G;
                    p[o + 2] = (int) B;
                    p[o + 3] = 255;
                } else {
                    p[o] = px(R * a + p[o] * b);
                    p[o + 1] = px(G * a + p[o + 1] * b);
                    p[o + 2] = px(B * a + p[o + 2] * b);
                    p[o + 3] = px(255 * a + p[o + 3] * b);
                }
            }
        }
    }

    private void clr(int x, int y, int w, int h) {
        for (int j = Math.max(0, y); j < Math.min(c.h, y + h); j++) {
            for (int o = (j * c.w + Math.max(0, x)) * 4; o < (j * c.w + Math.min(c.w, x + w)) * 4; o++) c.px[o] = 0;
        }
    }

    private void blit(Cv s, int X, int Y) {
        int[] a = s.px, p = c.px;
        for (int j = 0; j < s.h; j++) {
            int y = Y + j;
            if (y < 0 || y >= c.h) continue;
            for (int i = 0; i < s.w; i++) {
                int x = X + i, o = (j * s.w + i) * 4, z = a[o + 3];
                if (z == 0 || x < 0 || x >= c.w) continue;
                int d = (y * c.w + x) * 4;
                double b = 1 - z / 255.0;
                p[d] = px(a[o] + p[d] * b);
                p[d + 1] = px(a[o + 1] + p[d + 1] * b);
                p[d + 2] = px(a[o + 2] + p[d + 2] * b);
                p[d + 3] = px(z + p[d + 3] * b);
            }
        }
    }

    private void disc(double x, double y, int R, String k) {
        for (int j = -R; j <= R; j++) {
            double w = Math.floor(Math.sqrt(R * R + R * .8 - j * j));
            r(x - w, y + j, 2 * w + 1, 1, k);
        }
    }

    private void rr(double x, double y, double w, double h, String k) {
        r(x + 1, y, w - 2, 1, k);
        r(x, y + 1, w, h - 2, k);
        r(x + 1, y + h - 1, w - 2, 1, k);
    }

    private void rr2(double x, double y, double w, double h, String k) {
        r(x + 2, y, w - 4, 1, k);
        r(x + 1, y + 1, w - 2, 1, k);
        r(x, y + 2, w, h - 4, k);
        r(x + 1, y + h - 2, w - 2, 1, k);
        r(x + 2, y + h - 1, w - 4, 1, k);
    }

    // ---------- type ----------
    /** Every letter with its columns, eight pixels each, top pixel in the lowest bit. */
    private static final String FT = ""
        +         "03E5149453E 1427F40 24261514946 32141454B31 41814127F10 52745454539 63C4A494930 70171090503 83649494936 906494"
        +         "9291E !5F %2313086462 '0503 +08083E0808 -08080808 .6060 /2010080402 :36 ?0201510906 A7E1111117E B7F49494936 C3"
        +         "E41414122 D7F4141221C E7F49494941 F7F09090901 G3E4149497A H7F0808087F I417F41 J2040413F01 K7F08142241 L7F40404"
        +         "040 M7F020C027F N7F0408107F O3E4141413E P7F09090906 Q3E4151215E R7F09192946 S4649494931 T01017F0101 U3F4040403"
        +         "F V1F2040201F W3F4038403F X6314081463 Y0708700807 Z6151494543 a2054545478 b7F48444438 c3844444420 d384444487F "
        +         "e3854545418 f087E0901 g0C5252523E h7F08040478 i447D40 j4080847D k7F102844 l417F40 m7C04180478 n7C08040478 o384"
        +         "4444438 pFC24242418 q18242424FC r7C08040408 s4854545420 t043F444020 u3C4040207C v1C2040201C w3C4030403C x44281"
        +         "02844 y0C5050503C z4464544C44";
    private static final Map<Character, int[]> GLYPHS = new HashMap<>();

    static {
        for (String one : FT.split(" ")) {
            int[] columns = new int[(one.length() - 1) / 2];
            for (int i = 0; i < columns.length; i++) columns[i] = Integer.parseInt(one.substring(1 + i * 2, 3 + i * 2), 16);
            GLYPHS.put(one.charAt(0), columns);
        }
    }

    private static int[] gl(char ch) {
        int[] g = GLYPHS.get(ch);
        return g != null ? g : GLYPHS.get('?');
    }

    private static int TW(Object text) {
        String s = String.valueOf(text);
        int w = 0;
        for (int i = 0; i < s.length(); i++) w += (s.charAt(i) == ' ' ? 2 : gl(s.charAt(i)).length) + 1;
        return w - 1;
    }

    private int T(Object text, int x, int y, String k) {
        String s = String.valueOf(text);
        for (int n = 0; n < s.length(); n++) {
            if (s.charAt(n) == ' ') {
                x += 3;
                continue;
            }
            for (int b : gl(s.charAt(n))) {
                for (int j = 0; j < 8; j++) if ((b >> j & 1) == 1) r(x, y + j, 1, 1, k);
                x++;
            }
            x++;
        }
        return x;
    }

    // ---------- palettes ----------
    private static final class Theme {
        final String fl, ol, tint;

        Theme(String fl, String ol, String tint) {
            this.fl = fl;
            this.ol = ol;
            this.tint = tint;
        }
    }

    private static Theme TH(String name) {
        switch (name) {
            case "dawn": return DAWN;
            case "sunset": return SUNSET;
            case "night": return NIGHT;
            default: return DAY;
        }
    }

    private static final Theme DAWN = new Theme("#33457a", "#33386f", "rgba(255,170,170,.10)");
    private static final Theme DAY = new Theme("#1f5a5c", "#234079", "rgba(255,255,255,0)");
    private static final Theme SUNSET = new Theme("#352a5c", "#33245e", "rgba(255,120,80,.13)");
    private static final Theme NIGHT = new Theme("#17214a", "#121a45", "rgba(44,64,150,.20)");
    private static final String N = "#141a3c", WH = "#ffffff";

    // ---------- pet ----------
    public static final int PW = 120, PH = 110, PX = 60, PY = 72;
    private static final int[] ROWS = new int[53];

    static {
        for (int y = -26; y <= 26; y++) {
            double v = 1 - Math.pow(Math.abs(y) / 24.0, 2.35);
            ROWS[y + 26] = v <= 0 ? -1 : (int) Math.floor((y > 0 ? 26.5 : 25 + 1.5 * (24 + y) / 24) * Math.pow(v, 1 / 2.35));
        }
    }

    private static int ROW(int y) {
        return ROWS[y + 26];
    }

    private Cv pet(String th, int top, String face, boolean up, double level, double t, double sl) {
        Cv o = c, s = new Cv(PW, PH);
        int X = PX, Y = PY;
        c = s;
        String LG = "#cfe6f7", LS = "#9dbfe0";
        int S = Y - 23;
        boolean low = top == 0;
        for (int d : new int[] {-1, 1}) {
            rr2(X + d * 11 - 6, Y + 20, 12, 10, LG);
            r(X + d * 11 - 4, Y + 28, 8, 2, LS);
            if (up) {
                rr2(X + d * 29 - 3, Y - 11, 6, 10, LG);
                rr(X + d * 26 - 3, Y - 5, 6, 6, LG);
            } else {
                rr(X + d * 26 - 3, Y + 4, 6, 6, LG);
                rr2(X + d * 29 - 3, Y + 6, 6, low ? 10 : 8, LG);
                r(X + d * 29 - 1, Y + (low ? 14 : 12), 3, 1, LS);
            }
        }
        if (low) {
            r(X - 1, S - 11, 2, 13, "#7f9a55");
            r(X, S - 13, 5, 2, "#7f9a55");
            r(X + 5, S - 12, 3, 2, "#7f9a55");
            r(X + 6, S - 10, 5, 2, "#c9c067");
            r(X + 6, S - 8, 7, 3, "#c9c067");
            r(X + 8, S - 5, 5, 2, "#a59a4c");
            r(X + 10, S - 3, 2, 1, "#a59a4c");
            r(X + 8, S - 9, 1, 4, "#e4de96");
        } else {
            r(X - 1, S - 8, 2, 10, "#3f9e5d");
            rr2(X + 1, S - 11, 11, 6, "#8be070");
            r(X + 2, S - 7, 8, 1, "#4fb865");
            r(X + 3, S - 9, 6, 1, "#c8f59b");
            if (top > 1) {
                rr2(X - 12, S - 9, 11, 6, "#8be070");
                r(X - 10, S - 5, 8, 1, "#4fb865");
                r(X - 9, S - 7, 6, 1, "#c8f59b");
            }
            if (top == 2) {
                rr2(X - 3, S - 15, 6, 7, "#ff9ebb");
                r(X - 2, S - 14, 2, 3, "#ffd0dd");
            }
            if (top == 3) {
                int fy0 = S - 13;
                for (int i = 0; i < 5; i++) {
                    double a = -Math.PI / 2 + i * Math.PI * .4;
                    disc(X + Math.round(5 * Math.cos(a)), fy0 + Math.round(5 * Math.sin(a)), 3, i == 2 || i == 3 ? "#f07fa3" : "#ff9ebb");
                }
                for (int i = 0; i < 5; i++) {
                    double a = -Math.PI / 2 + i * Math.PI * .4;
                    r(X + Math.round(6 * Math.cos(a)) - 1, fy0 + Math.round(6 * Math.sin(a)) - 1, 2, 2, "#ffd0dd");
                }
                disc(X, fy0, 2, "#ffd35c");
                r(X - 1, fy0 - 1, 1, 1, "#fff3b8");
            }
        }
        double f = Math.max(0, Math.min(1, level)), sy = f <= 0 ? 99 : 22 - f * 39;
        for (int y = -24; y <= 24; y++) {
            int w = ROW(y);
            if (w < 0) continue;
            clr(X - w, Y + y, 2 * w + 1, 1);
            for (int x = -w; x <= w; x++) {
                double W = w + 1;
                int ax = Math.abs(x);
                boolean rim = w - ax < 2 || ROW(y - 2) < ax || ROW(y + 2) < ax;
                double sf = sy + sl * x / W, cap = 2.4 * Math.sqrt(1 - x / W * x / W);
                String k;
                if (y > sf + cap) {
                    double v = x * .35 + y;
                    k = v > 17 ? "#2f63cc" : v > 8 ? "#3f82e6" : "#59a8f7";
                    if (rim) k = x > 0 || y > 14 ? (x > 8 && y > 4 && y < 17 ? "#8fd0ff" : "#2f63cc") : "#8fd0ff";
                } else if (y > sf - cap) {
                    k = y < sf - cap + 1.2 ? "#e6fbff" : "#a5e6fb";
                } else {
                    k = rim ? "rgba(240,250,255,.92)" : "rgba(214,234,250,.62)";
                }
                r(X + x, Y + y, 1, 1, k);
            }
        }
        for (int[] h : new int[][] {{-19, -9, 2, 8}, {-18, -12, 2, 3}, {-16, -14, 2, 2}, {-18, 2, 1, 2}}) r(X + h[0], Y + h[1], h[2], h[3], "rgba(255,255,255,.95)");
        if (f > .1) {
            for (int i = 0; i < 5; i++) {
                double by = 21 - (t * .45 + i * 9) % 40;
                if (by > sy + 4) r(X - 13 + i * 7, Y + by, 2, 2, "#a9defe");
            }
        }
        int F = Y - 1;
        int[] E = {-12, 7};
        switch (face) {
            case "happy":
                for (int d : new int[] {-13, 7}) {
                    r(X + d, F + 1, 1, 2, N);
                    r(X + d + 1, F, 1, 2, N);
                    r(X + d + 2, F - 1, 3, 2, N);
                    r(X + d + 5, F, 1, 2, N);
                    r(X + d + 6, F + 1, 1, 2, N);
                }
                break;
            case "blink":
                for (int d : E) r(X + d, F + 2, 6, 1, N);
                break;
            case "sleep":
                for (int d : E) {
                    r(X + d, F + 1, 1, 1, N);
                    r(X + d + 1, F + 2, 4, 1, N);
                    r(X + d + 5, F + 1, 1, 1, N);
                }
                break;
            default:
                for (int d : E) {
                    rr(X + d, F - 3, 6, 8, N);
                    r(X + d + 1, F - 2, 2, 3, WH);
                    r(X + d + 4, F + 2, 1, 1, "#7fb8ff");
                    r(X + d + 2, F + 4, 2, 1, "#3a56a8");
                }
        }
        if (face.equals("happy")) {
            r(X - 3, F + 5, 7, 1, N);
            r(X - 3, F + 6, 7, 2, "#7a2346");
            r(X - 2, F + 7, 5, 2, "#ff8fa8");
            r(X - 2, F + 9, 5, 1, N);
        } else if (face.equals("sad") || (face.equals("blink") && low)) {
            r(X - 1, F + 6, 3, 1, N);
            r(X - 2, F + 7, 1, 1, N);
            r(X + 2, F + 7, 1, 1, N);
        } else if (face.equals("sleep")) {
            r(X - 1, F + 6, 2, 1, N);
        } else {
            r(X - 3, F + 5, 1, 1, N);
            r(X - 2, F + 6, 2, 1, N);
            r(X, F + 5, 1, 1, N);
            r(X + 1, F + 6, 2, 1, N);
            r(X + 3, F + 5, 1, 1, N);
        }
        if (!face.equals("sad") && !low || face.equals("happy")) {
            for (int d : new int[] {-18, 14}) {
                r(X + d, F + 5, 5, 2, "#ff9ebb");
                r(X + d + 1, F + 4, 3, 1, "#ff9ebb");
            }
        }
        Theme p = TH(th);
        List<int[]> L = new ArrayList<>();
        for (int y = 30; y < 106; y++) {
            for (int x = 24; x < 96; x++) {
                if (A(s, x, y) == 0 && (A(s, x - 1, y) != 0 || A(s, x + 1, y) != 0 || A(s, x, y - 1) != 0 || A(s, x, y + 1) != 0)) L.add(new int[] {x, y});
            }
        }
        for (int[] one : L) r(one[0], one[1], 1, 1, p.ol);
        atop = true;
        r(0, 0, PW, PH, p.tint);
        atop = false;
        c = o;
        return s;
    }

    private static int A(Cv s, int x, int y) {
        return x < 0 || y < 0 || x >= PW || y >= PH ? 0 : s.px[(y * PW + x) * 4 + 3];
    }

    private void heart(int x, int y) {
        String k = "#ff7f9c";
        r(x + 1, y, 2, 1, k);
        r(x + 4, y, 2, 1, k);
        r(x, y + 1, 7, 2, k);
        r(x + 1, y + 3, 5, 1, k);
        r(x + 2, y + 4, 3, 1, k);
        r(x + 3, y + 5, 1, 1, k);
    }

    // ---------- small parts ----------
    /** One day of the week as a tiny pet. */
    private void mini(int x, int Y, double f, boolean droops) {
        boolean g = f >= 1;
        int L = 11 - (int) Math.round(Math.min(1, f) * 11);
        int[] widths = {7, 9, 11, 13, 13, 13, 13, 13, 13, 11, 9};
        r(x - 4, Y + 11, 3, 1, "#cfe6f7");
        r(x + 2, Y + 11, 3, 1, "#cfe6f7");
        for (int j = 0; j < widths.length; j++) {
            int w = widths[j], h = w >> 1;
            r(x - h, Y + j, w, 1, j < L ? "#aebfe2" : j == L && !g ? "#c2f0ff" : j > 7 ? "#3f82e6" : "#59a8f7");
            r(x - h, Y + j, 1, 1, "#e2effb");
            if (j < L) r(x + h, Y + j, 1, 1, "#e2effb");
        }
        r(x - 3, Y, 7, 1, "#e2effb");
        r(x - 4, Y + 2, 1, 2, WH);
        if (g) {
            for (int q : new int[] {-3, 3}) {
                r(x + q - 1, Y + 5, 1, 1, N);
                r(x + q, Y + 4, 1, 1, N);
                r(x + q + 1, Y + 5, 1, 1, N);
                r(x + (q < 0 ? -5 : 4), Y + 7, 2, 1, "#ff9ebb");
            }
            r(x - 1, Y + 7, 3, 1, N);
            r(x, Y + 8, 1, 1, "#ff8fa8");
            r(x, Y - 2, 1, 2, "#4fb865");
            r(x - 1, Y - 7, 3, 5, "#ff9ebb");
            r(x - 2, Y - 6, 5, 3, "#ff9ebb");
            r(x - 1, Y - 3, 3, 1, "#f07fa3");
            r(x, Y - 5, 1, 1, "#ffe07a");
        } else {
            for (int q : new int[] {-3, 3}) r(x + q, Y + 4, 1, 2, N);
            r(x - 1, Y + 7, 3, 1, N);
            if (droops) {
                r(x - 2, Y + 8, 1, 1, N);
                r(x + 2, Y + 8, 1, 1, N);
                r(x, Y - 3, 1, 3, "#a59a4c");
                r(x + 1, Y - 4, 2, 1, "#a59a4c");
                r(x + 3, Y - 3, 2, 2, "#c9c067");
            } else {
                r(x, Y - 3, 1, 3, "#4fb865");
                r(x + 1, Y - 5, 4, 2, "#8be070");
                r(x + 1, Y - 3, 2, 1, "#4fb865");
            }
        }
    }

    private static String[] tone(Look s) {
        double f = (double) s.ml / s.goal;
        return f < .25 ? new String[] {"#ff5a5f", "#ffa39c", "#c9344a"} : f < .7 ? new String[] {"#ffbf3f", "#ffe597", "#dd8a22"} : new String[] {"#58d67f", "#b8f7bd", "#2fa463"};
    }

    private void health(int x, int y, int w, Look s, String ol, boolean bare) {
        double f = (double) s.ml / s.goal;
        int n = s.cupsNeeded(), full = n * s.cup;
        String[] K = tone(s);
        rr2(x + 7, y + 1, w - 7, 15, ol);
        rr2(x + 8, y + 2, w - 9, 13, "#f4f8ff");
        rr(x + 10, y + 4, w - 13, 9, "#1a2148");
        int bx = x + 19, bw = w - 23, q = f >= 1 ? bw : (int) Math.round(Math.min(1, (double) s.ml / full) * bw);
        if (q > 0) {
            r(bx, y + 5, q, 7, K[0]);
            r(bx, y + 5, q, 2, K[1]);
            r(bx, y + 10, q, 2, K[2]);
        }
        if (n <= 14) for (int i = 1; i < n; i++) r(bx - 1 + Math.round((double) i * bw / n), y + 5, 1, 7, "#1a2148");
        int[][] dr = {{1, 0}, {1, 0}, {3, 1}, {5, 2}, {5, 2}, {7, 3}, {9, 4}, {11, 5}, {11, 5}, {13, 6}, {13, 6}, {13, 6}, {11, 5}, {9, 4}, {5, 2}};
        int dx = x + 8;
        for (int j = 0; j < dr.length; j++) r(dx - dr[j][1] - 2, y + j - 1, dr[j][0] + 4, 3, ol);
        r(dx - 1, y - 2, 3, 1, ol);
        for (int j = 0; j < dr.length; j++) r(dx - dr[j][1], y + j, dr[j][0], 1, j > 10 ? "#3f82e6" : "#59a8f7");
        r(dx - 4, y + 8, 2, 3, "#d4f0ff");
        r(dx - 3, y + 6, 1, 2, "#d4f0ff");
        if (!bare) T(s.ml + " / " + s.goal + " ml", x + 20, y + 20, WH);
    }

    /** Text with a dark outline, for places without a plain background */
    private void edge(Object t, int x, int y, String k) {
        for (int[] d : new int[][] {{-1, 0}, {1, 0}, {0, -1}, {0, 1}}) T(t, x + d[0], y + d[1], k);
        T(t, x, y, WH);
    }

    private void streak(int right, int y, int n) {
        int x = right - TW(n) - 10;
        String k = "#ff9a5c";
        r(x + 3, y, 1, 1, k);
        r(x + 2, y + 1, 2, 2, k);
        r(x + 1, y + 3, 5, 1, k);
        r(x, y + 4, 7, 4, k);
        r(x + 1, y + 8, 5, 1, k);
        r(x + 2, y + 5, 3, 3, "#ffe08a");
        T(n, x + 10, y + 1, WH);
    }

    private void bubble(int x, int y, int max, String s, String ol) {
        int w = TW(s) + 10;
        x = Math.min(x, max - w);
        ga = .28;
        rr2(x - 1, y - 1, w + 2, 17, ol);
        ga = 1;
        rr2(x, y, w, 14, WH);
        r(x + 5, y + 14, 4, 1, WH);
        r(x + 4, y + 15, 3, 1, WH);
        r(x + 3, y + 16, 2, 1, WH);
        T(s, x + 5, y + 3, ol);
    }

    private void undoIcon(int x, int y) {
        r(x, y + 2, 7, 1, WH);
        r(x + 1, y + 1, 1, 3, WH);
        r(x + 2, y, 1, 5, WH);
        r(x + 7, y + 3, 1, 1, WH);
        r(x + 8, y + 4, 1, 2, WH);
        r(x + 7, y + 6, 1, 1, WH);
        r(x + 3, y + 7, 4, 1, WH);
    }

    private void gearIcon(int x, int y, String bg) {
        r(x + 4, y, 3, 11, WH);
        r(x, y + 4, 11, 3, WH);
        r(x + 1, y + 1, 2, 2, WH);
        r(x + 8, y + 1, 2, 2, WH);
        r(x + 1, y + 8, 2, 2, WH);
        r(x + 8, y + 8, 2, 2, WH);
        r(x + 2, y + 2, 7, 7, WH);
        r(x + 4, y + 4, 3, 3, bg);
    }

    private void week(int x0, int step, int y, Look s) {
        for (int i = 0; i < s.week.length; i++) {
            int x = x0 + i * step;
            boolean last = i == s.week.length - 1;
            mini(x, y, s.week[i], s.week[i] < (last ? .25 : .5));
            T(s.letters[i], x - (TW(s.letters[i]) >> 1), y + 15, last ? WH : "rgba(255,255,255,.55)");
        }
    }

    private void button(int x, int y, int w, int h, String s) {
        rr2(x, y, w, h, "#59a8f7");
        T(s, x + ((w - TW(s)) >> 1), y + ((h - 7) >> 1), "#0c1a45");
    }

    // ---------- mood ----------
    public static Mood mood(Look s) {
        double f = (double) s.ml / s.goal;
        int top = f >= 1 ? 3 : f >= .7 ? 2 : f >= .25 ? 1 : 0;
        boolean awake = s.hour >= 8 && s.hour < 23;
        Mood m;
        if (f >= 1) m = new Mood(3, "happy", true, "Thank you!");
        else if (s.hour >= 23 || s.hour < 5) m = new Mood(Math.max(1, top), "sleep", false, "Zzz");
        else if (s.ml == 0 && s.hour < 10) m = new Mood(1, "cat", false, "Morning!");
        else if (s.since < 0 || (awake && s.since >= 120)) m = new Mood(0, "sad", false, "I'm thirsty");
        else m = new Mood(Math.max(1, top), "cat", false, top == 2 ? "So close!" : "More?");
        if (s.effect.equals("drink") && f < 1) m = new Mood(Math.max(1, top), "happy", false, "Yum!");
        if (s.effect.equals("pet")) m = new Mood(Math.max(m.top, 1), "happy", true, "Hehe!");
        return m;
    }

    private void petals(int w, int h) {
        for (int i = 0; i < 8; i++) {
            int x = (i * 37 + 9) % w, y = (i * 29 + 40) % h;
            r(x, y, 2, 1, "#ffc4d2");
            r(x + 1, y + 1, 1, 1, "#ff9ebb");
        }
    }

    private void flies(int w, int y0) {
        for (int i = 0; i < 6; i++) {
            int x = 14 + (int) Math.round(i * (w - 28) / 5.0), y = y0 + (i * 7) % 20;
            ga = .35;
            r(x - 1, y - 1, 3, 3, "#d6f07a");
            ga = 1;
            r(x, y, 1, 1, "#fbffc4");
        }
    }

    // ---------- pictures ----------
    public static final int APP_W = 197, APP_H = 426;
    private static final int APP_CX = 98, APP_FEET = 332;

    private Art(int w, int h) {
        c = new Cv(w, h);
    }

    private void shadow(int x, int y) {
        r(x - 24, y - 1, 48, 4, "rgba(8,16,40,.30)");
        r(x - 19, y - 2, 38, 6, "rgba(8,16,40,.22)");
    }

    private Cv pet(Look s, Mood m) {
        return pet(s.theme, m.top, m.face, m.up, (double) s.ml / s.goal, 14, 0);
    }

    /** Everything on the large widget except the scenery */
    private static Cv widget(Look s) {
        int w = 169, h = 177, X = 85, g = 117;
        Art a = new Art(w, h);
        Theme p = TH(s.theme);
        Mood m = mood(s);
        boolean petted = s.effect.equals("pet");
        a.shadow(X, g - 1);
        a.blit(a.pet(s, m), X - PX, g - 102 + (petted ? -5 : 0));
        if (petted) {
            a.heart(46, 62);
            a.heart(118, 70);
            a.heart(55, 48);
        }
        if (s.ml >= s.goal) a.petals(w, 118);
        if (s.theme.equals("night")) a.flies(w, 98);
        a.health(8, 10, 118, s, p.ol, false);
        a.streak(158, 14, s.streak);
        a.bubble(109, 53, 163, m.msg, p.ol);
        a.week(18, 22, 128, s);
        a.button(9, 153, 128, 16, "Drink " + s.cup + " ml");
        a.rr2(141, 153, 20, 16, p.fl);
        a.undoIcon(146, 157);
        return a.c;
    }

    /** The medium widget: the pet on the left, everything else on the right */
    private static Cv medium(Look s) {
        Art a = new Art(169, 79);
        Theme p = TH(s.theme);
        Mood m = mood(s);
        a.r(17, 71, 42, 4, "rgba(8,16,40,.30)");
        a.blit(a.pet(s, m), 38 - PX, (m.top == 3 ? 45 : 43) - PY - (s.effect.equals("pet") ? 3 : 0));
        if (s.effect.equals("pet")) {
            a.heart(6, 14);
            a.heart(63, 10);
        }
        a.edge(m.msg, 80, 8, p.ol);
        a.edge(s.streak, 161 - TW(s.streak), 8, p.ol);
        a.streak(161, 7, s.streak);
        a.health(73, 21, 89, s, p.ol, true);
        a.edge(s.ml + " / " + s.goal + " ml", 92, 41, p.ol);
        a.button(80, 55, 58, 16, "Drink");
        a.rr2(141, 55, 20, 16, p.fl);
        a.undoIcon(146, 59);
        return a.c;
    }

    /** The small widget: the pet behind its health bar. All of it is one button. */
    private static Cv small(Look s) {
        Art a = new Art(79, 79);
        Theme p = TH(s.theme);
        Mood m = mood(s);
        a.blit(a.pet(s, m), 39 - PX, (m.top == 3 ? 46 : m.top == 2 ? 42 : 40) - PY);
        a.edge(s.cupsDrunk() + "/" + s.cupsNeeded(), 6, 6, p.ol);
        a.edge(s.streak, 73 - TW(s.streak), 6, p.ol);
        a.streak(73, 5, s.streak);
        a.clr(0, 74, 79, 5);
        a.health(3, 58, 71, s, p.ol, true);
        return a.c;
    }

    /** The live card of the iPhone. The notification's picture can't be tapped, so there it comes without the button. */
    public static Cv card(Look s, boolean withButton) {
        Art a = new Art(186, 80);
        Theme p = TH(s.theme);
        Mood m = mood(s);
        a.r(25, 71, 42, 4, "rgba(8,16,40,.30)");
        a.blit(a.pet(s, m), -14, m.top == 3 ? -28 : -30);
        a.edge(m.msg, 92, 9, p.ol);
        a.edge(s.streak, 177 - TW(s.streak), 9, p.ol);
        a.streak(177, 8, s.streak);
        a.edge(s.ml + " / " + s.goal + " ml", 104, 43, p.ol);
        a.health(84, 23, 94, s, p.ol, false);
        if (withButton) a.button(90, 56, 88, 17, "Drink " + s.cup + " ml");
        return a.c;
    }

    /** The app's screen without scenery and without the pet. up: how many rows of the picture are hidden at the top */
    public static Cv hud(Look s, int up) {
        Art a = new Art(APP_W, APP_H);
        Theme p = TH(s.theme);
        Mood m = mood(s);
        int top = up > 20 ? up + 18 : 40;
        a.shadow(APP_CX, APP_FEET - 1);
        a.health(10, top, 138, s, p.ol, false);
        a.streak(184, top + 4, s.streak);
        a.bubble(122, 268, 190, m.msg, p.ol);
        a.week(20, 26, 352, s);
        a.button(10, 383, 126, 20, "Drink " + s.cup + " ml");
        a.rr2(140, 383, 22, 20, p.fl);
        a.undoIcon(146, 389);
        a.rr2(166, 383, 22, 20, p.fl);
        a.gearIcon(172, 388, p.fl);
        return a.c;
    }

    /** One frame of the moving pet. t: frame number, e: frames since the last tap, level: eases toward the real water level */
    public static Cv frame(Look s, int t, int e, double level) {
        Art a = new Art(PW, PH);
        Mood m = mood(s);
        String face = m.face;
        boolean drinking = s.effect.equals("drink"), petted = s.effect.equals("pet");
        long hop = 0;
        if (t % 46 < 2 && (face.equals("cat") || face.equals("sad"))) face = "blink";
        int bob = m.face.equals("sleep") ? t / 18 % 2 : t / (m.top == 3 ? 5 : 11) % 2;
        if (petted && e < 16) hop = -Math.round(7 * Math.abs(Math.sin(e / 16.0 * Math.PI * 2)));
        if (drinking && e > 5 && e < 10) hop = 2;
        double sl = drinking && e < 22 ? (1 - e / 22.0) * 2.2 * Math.sin(e * .8) : .5 * Math.sin(t * .12);
        a.blit(a.pet(s.theme, m.top, face, m.up, level, t, sl), 0, bob + (int) hop);
        if (petted && e < 22) {
            a.heart(20, (int) Math.round(52 - e * .8));
            a.heart(94, (int) Math.round(60 - e * .8));
            a.heart(30, (int) Math.round(38 - e * .8));
        }
        if (drinking && e < 6) {
            int y = 4 + e * 5;
            a.r(PX - 1, y - 2, 2, 2, "#8fd0ff");
            a.rr(PX - 2, y, 5, 5, "#6fc0ff");
            a.r(PX - 1, y + 1, 1, 2, WH);
        }
        return a.c;
    }

    /** The tiny pet from the closed Dynamic Island, used as the notification's picture */
    private static Cv face(Look s) {
        Art a = new Art(17, 20);
        a.mini(8, 7, Math.min(1, (double) s.ml / s.goal), mood(s).top == 0);
        return a.c;
    }

    /** name: the same names as in art.js */
    public static Cv draw(String name, Look s) {
        switch (name) {
            case "widget": return widget(s);
            case "medium": return medium(s);
            case "small": return small(s);
            case "card": return card(s, true);
            case "face": return face(s);
            default: throw new IllegalArgumentException(name);
        }
    }
}
