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
                for (String effect : new String[] {"", "drink", "pet"}) {
                    Look s = new Look();
                    s.ml = amount[0];
                    s.goal = amount[1];
                    s.cup = amount[2];
                    s.hour = time[0];
                    s.since = s.ml == 0 ? -1 : time[1];
                    s.theme = Look.theme(s.hour);
                    s.effect = effect;
                    s.streak = n % 5 == 0 ? 128 : n % 7;
                    s.week = new double[] {1.2, .75, 1.05, .3, 0, .5, (double) s.ml / s.goal};
                    s.letters = "TFSSMTW".split("");
                    String id = n + " ";
                    for (String name : Arrays.asList("widget", "medium", "small", "card", "face")) show(id + name, Art.draw(name, s));
                    show(id + "hud", Art.hud(s, n % 3 * 35));
                    int t = n * 13, e = n % 30;
                    show(id + "frame", Art.frame(s, t, e, Math.min(1, (double) s.ml / s.goal) * (e + 1) / 30));
                    n++;
                }
            }
        }
    }
}
