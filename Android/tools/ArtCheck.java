import com.reset.sippet.Art;
import com.reset.sippet.Look;
import java.util.Arrays;
import java.util.zip.CRC32;

/** Prints one checksum per picture. art_check.js prints the same list from art.js. */
public class ArtCheck {
    static void show(String name, Art.Cv c) {
        CRC32 sum = new CRC32();
        sum.update(c.bytes());
        System.out.println(name + " " + c.w + "x" + c.h + " " + Long.toHexString(sum.getValue()));
    }

    public static void main(String[] args) {
        int[][] amounts = {{0, 2000, 300}, {300, 2000, 300}, {600, 2000, 300}, {1200, 2000, 300}, {1500, 2000, 300}, {2100, 2000, 300}, {3300, 2000, 300}, {950, 6000, 50}, {500, 500, 1000}, {700, 2500, 350}};
        int[][] times = {{6, 15}, {9, 0}, {13, 119}, {14, 120}, {17, 1}, {20, 30}, {23, 5}, {2, 70}};
        int n = 0;
        for (int[] amount : amounts) {
            for (int[] time : times) {
                for (String effect : new String[] {"", "drink", "pet", "grow"}) {
                    Look s = new Look();
                    s.ml = amount[0];
                    s.goal = amount[1];
                    s.cup = amount[2];
                    s.hour = time[0];
                    s.since = s.ml == 0 ? -1 : time[1];
                    s.theme = Look.theme(s.hour);
                    s.effect = effect;
                    s.form = Art.ORDER[n % 6];
                    s.from = Art.ORDER[(n >> 2) % 6];
                    s.streak = n % 5 == 0 ? 128 : n % 7;
                    s.week = new double[] {1.2, .75, 1.05, .3, 0, .5, (double) s.ml / s.goal};
                    s.letters = "TFSSMTW".split("");
                    String id = n + " ";
                    for (String name : Arrays.asList("widget", "medium", "small", "card", "face")) show(id + name, Art.draw(name, s));
                    show(id + "hud", Art.hud(s, n % 3 * 35));
                    int t = n * 13, e = n % 30;
                    show(id + "frame", Art.frame(s, t, e, Math.min(1, (double) s.ml / s.goal) * (e + 1) / 30));
                    Art.Month m = new Art.Month();
                    m.title = "September 2026";
                    m.letters = "SMTWTFS".split("");
                    m.first = n % 7;
                    m.days = new double[28 + n % 4];
                    for (int i = 0; i < m.days.length; i++) m.days[i] = i % 11 == 7 ? 0 : i > 24 ? -1 : (i * 7 + n) % 9 / 6.0;
                    m.today = n % 30 - 1;
                    m.prev = n % 2 == 0;
                    m.next = n % 3 == 0;
                    m.now = n % 13;
                    m.best = n % 40;
                    m.count = n % 3;
                    m.forms = Arrays.asList(Art.ORDER).subList(0, 1 + n % 6);
                    m.line = "Grows up in " + n % 9 + " goal days";
                    show(id + "month", Art.month(s, m, n % 4 * 36));
                    n++;
                }
            }
        }
    }
}
