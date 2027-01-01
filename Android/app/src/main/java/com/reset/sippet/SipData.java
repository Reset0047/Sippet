package com.reset.sippet;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.TextStyle;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;

/** Everything Sippet remembers, and what follows from it. The same rules as Store.swift and Look.swift. Uses nothing from Android. */
public final class SipData {
    public static final class Cup {
        public final String id;
        public final long at;
        public final int ml;

        public Cup(String id, long at, int ml) {
            this.id = id;
            this.at = at;
            this.ml = ml;
        }
    }

    /** A daily goal that is over. Days before that moment keep being measured by it, so a new goal never changes the past. */
    public static final class OldGoal {
        public final long until;
        public final int ml;

        public OldGoal(long until, int ml) {
            this.until = until;
            this.ml = ml;
        }
    }

    /** How long "Yum!" and "Hehe!" stay, and "I grew!". */
    static final long EFFECT = 3_000, GROWING = 10_000;
    static final long THIRST = 120 * 60_000;

    public final List<Cup> cups = new ArrayList<>();
    public int cupMl = 300;
    public int goalMl = 2000;
    /** Oldest first */
    public final List<OldGoal> oldGoals = new ArrayList<>();
    public long lastPet;
    /** Whether the live notification is wanted. */
    public boolean live = true;
    /** The day on which the live notification was last swiped away, such as 2026-12-31. It stays away for that day. */
    public String swiped = "";

    static LocalDate day(long at) {
        return Instant.ofEpochMilli(at).atZone(ZoneId.systemDefault()).toLocalDate();
    }

    public List<Cup> cupsOn(LocalDate day) {
        List<Cup> found = new ArrayList<>();
        for (Cup cup : cups) if (day(cup.at).equals(day)) found.add(cup);
        return found;
    }

    /** The newest cup of the day until now, or null. */
    private Cup newest(long now) {
        Cup best = null;
        for (Cup cup : cupsOn(day(now))) if (cup.at <= now && (best == null || cup.at >= best.at)) best = cup;
        return best;
    }

    public void drink(long now, int ml) {
        cups.add(new Cup(UUID.randomUUID().toString(), now, ml));
    }

    public void setGoal(long now, int ml) {
        // Of several changes on one day, only the first one says which goal the days before it had.
        boolean noted = !oldGoals.isEmpty() && day(oldGoals.get(oldGoals.size() - 1).until).equals(day(now));
        if (ml != goalMl && !noted) oldGoals.add(new OldGoal(now, goalMl));
        goalMl = ml;
    }

    private int goalOn(LocalDate date) {
        for (OldGoal old : oldGoals) if (day(old.until).isAfter(date)) return Math.max(1, old.ml);
        return Math.max(1, goalMl);
    }

    /** All days with water until now, oldest first */
    private TreeMap<LocalDate, List<Cup>> byDay(long now) {
        TreeMap<LocalDate, List<Cup>> days = new TreeMap<>();
        for (Cup cup : cups) if (cup.at <= now) days.computeIfAbsent(day(cup.at), none -> new ArrayList<>()).add(cup);
        return days;
    }

    private static TreeMap<LocalDate, Integer> totals(Map<LocalDate, List<Cup>> days) {
        TreeMap<LocalDate, Integer> totals = new TreeMap<>();
        for (Map.Entry<LocalDate, List<Cup>> one : days.entrySet()) {
            int sum = 0;
            for (Cup cup : one.getValue()) sum += cup.ml;
            totals.put(one.getKey(), sum);
        }
        return totals;
    }

    // ---------- growing ----------
    private static final int GROWS_UP = 3, CHANGES = 14;

    /** The days that reached their goal, oldest first */
    private List<LocalDate> goalDays(Map<LocalDate, Integer> totals) {
        List<LocalDate> days = new ArrayList<>();
        for (Map.Entry<LocalDate, Integer> one : totals.entrySet()) if (one.getValue() >= goalOn(one.getKey())) days.add(one.getKey());
        return days;
    }

    /** Every form the pet has had, the current one last: a baby, grown up after 3 goal days, and after every 14 the one that fits how they were reached. */
    private List<String> forms(List<LocalDate> days, Map<LocalDate, List<Cup>> byDay) {
        List<String> forms = new ArrayList<>();
        forms.add("drip");
        if (days.size() >= GROWS_UP) forms.add("sprout");
        for (int end = CHANGES; end <= days.size(); end += CHANGES) forms.add(habit(days, end - CHANGES, end, byDay));
        return forms;
    }

    private String habit(List<LocalDate> days, int from, int to, Map<LocalDate, List<Cup>> byDay) {
        int comebacks = 0;
        double early = 0, late = 0, all = 0;
        for (int i = from; i < to; i++) {
            LocalDate date = days.get(i);
            if (i > 0 && !days.get(i - 1).equals(date.minusDays(1))) comebacks++;
            // Only until the goal was reached, so that a later cup can't change the form again on the same day.
            int sum = 0, goal = goalOn(date);
            List<Cup> cups = new ArrayList<>(byDay.getOrDefault(date, new ArrayList<>()));
            cups.sort((a, b) -> Long.compare(a.at, b.at));
            for (Cup cup : cups) {
                if (sum >= goal) break;
                sum += cup.ml;
                int hour = Instant.ofEpochMilli(cup.at).atZone(ZoneId.systemDefault()).getHour();
                if (hour >= 5 && hour < 12) early += cup.ml;
                if (hour >= 18 || hour < 5) late += cup.ml;
                all += cup.ml;
            }
        }
        if (comebacks >= 4) return "splash";
        if (early >= all / 2) return "sunny";
        if (late >= all / 2) return "moony";
        return "lotus";
    }

    /** What the month screen shows. firstDay: the day on which weeks begin */
    public Art.Month month(YearMonth month, long now, DayOfWeek firstDay) {
        LocalDate today = day(now);
        TreeMap<LocalDate, List<Cup>> byDay = byDay(now);
        TreeMap<LocalDate, Integer> totals = totals(byDay);
        List<LocalDate> reached = goalDays(totals);
        LocalDate begin = totals.isEmpty() ? today : totals.firstKey();

        Art.Month page = new Art.Month();
        page.title = month.getMonth().getDisplayName(TextStyle.FULL, Locale.ENGLISH) + " " + month.getYear();
        for (int i = 0; i < 7; i++) page.letters[i] = letter(firstDay.plus(i));
        page.first = (month.atDay(1).getDayOfWeek().getValue() - firstDay.getValue() + 7) % 7;
        page.days = new double[month.lengthOfMonth()];
        for (int i = 0; i < page.days.length; i++) {
            LocalDate date = month.atDay(i + 1);
            page.days[i] = date.isAfter(today) || date.isBefore(begin) ? -1 : (double) totals.getOrDefault(date, 0) / goalOn(date);
            if (date.equals(today)) page.today = i;
        }
        page.prev = month.isAfter(YearMonth.from(begin));
        page.next = month.isBefore(YearMonth.from(today));

        int run = 0;
        for (int i = 0; i < reached.size(); i++) {
            run = i > 0 && reached.get(i - 1).equals(reached.get(i).minusDays(1)) ? run + 1 : 1;
            page.best = Math.max(page.best, run);
            if (YearMonth.from(reached.get(i)).equals(month)) page.count++;
        }
        page.now = streak(totals, today);
        page.forms = forms(reached, byDay);
        int n = reached.size(), left = n < GROWS_UP ? GROWS_UP - n : CHANGES - n % CHANGES;
        page.line = (n < GROWS_UP ? "Grows up in " : n < CHANGES ? "Grows again in " : "May change in ") + left + (left == 1 ? " goal day" : " goal days");
        return page;
    }

    private static String letter(DayOfWeek day) {
        return "MTWTFSS".substring(day.getValue() - 1, day.getValue());
    }

    /** Goal days in a row until today. Today only counts once it has reached its goal, but it doesn't break the row before. */
    private int streak(Map<LocalDate, Integer> totals, LocalDate today) {
        int streak = 0;
        LocalDate back = totals.getOrDefault(today, 0) >= goalOn(today) ? today : today.minusDays(1);
        while (totals.getOrDefault(back, 0) >= goalOn(back)) {
            streak++;
            back = back.minusDays(1);
        }
        return streak;
    }

    /** Takes back the newest cup of today. Earlier days are never touched. */
    public void undo(long now) {
        Cup last = newest(now);
        if (last != null) cups.remove(last);
    }

    public Look look(long now) {
        LocalDate today = day(now);
        int goal = Math.max(1, goalMl);
        TreeMap<LocalDate, List<Cup>> byDay = byDay(now);
        TreeMap<LocalDate, Integer> totals = totals(byDay);

        Look look = new Look();
        look.ml = totals.getOrDefault(today, 0);
        look.goal = goal;
        look.cup = Math.max(1, cupMl);
        look.hour = Instant.ofEpochMilli(now).atZone(ZoneId.systemDefault()).getHour();
        look.theme = Look.theme(look.hour);

        look.week = new double[7];
        look.letters = new String[7];
        for (int i = 0; i < 7; i++) {
            LocalDate date = today.minusDays(6 - i);
            look.week[i] = (double) totals.getOrDefault(date, 0) / goalOn(date);
            look.letters[i] = letter(date.getDayOfWeek());
        }

        look.streak = streak(totals, today);
        List<LocalDate> reached = goalDays(totals);
        look.form = last(forms(reached, byDay));

        Cup last = newest(now);
        look.since = last == null ? -1 : (int) ((now - last.at) / 60_000);
        if (last != null && now - last.at < EFFECT) look.effect = "drink";
        if (last != null && now - last.at < GROWING && look.ml >= goal && look.ml - last.ml < goal) {
            // This cup reached the goal. Was the pet different without it?
            look.from = last(forms(reached.subList(0, reached.size() - 1), byDay));
            if (!look.from.equals(look.form)) look.effect = "grow";
        }
        if (lastPet <= now && now - lastPet < EFFECT && (last == null || lastPet > last.at)) look.effect = "pet";
        return look;
    }

    /** The next moment when the picture changes without a tap. */
    public long nextChange(long now) {
        ZoneId zone = ZoneId.systemDefault();
        LocalDate today = day(now);
        long next = today.plusDays(1).atStartOfDay(zone).toInstant().toEpochMilli();
        for (int hour : new int[] {5, 8, 10, 16, 19, 23}) next = sooner(next, today.atTime(hour, 0).atZone(zone).toInstant().toEpochMilli(), now);
        Cup last = newest(now);
        if (last != null) {
            next = sooner(next, last.at + EFFECT, now);
            next = sooner(next, last.at + GROWING, now);
            next = sooner(next, last.at + THIRST, now);
        }
        return sooner(next, lastPet + EFFECT, now);
    }

    private static String last(List<String> forms) {
        return forms.get(forms.size() - 1);
    }

    private static long sooner(long best, long candidate, long now) {
        return candidate > now && candidate < best ? candidate : best;
    }
}
