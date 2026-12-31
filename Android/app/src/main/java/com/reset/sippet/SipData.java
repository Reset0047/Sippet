package com.reset.sippet;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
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

    /** How long "Yum!" and "Hehe!" stay. */
    static final long EFFECT = 3_000;
    static final long THIRST = 120 * 60_000;

    public final List<Cup> cups = new ArrayList<>();
    public int cupMl = 300;
    public int goalMl = 2000;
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

    public void drink(long now) {
        cups.add(new Cup(UUID.randomUUID().toString(), now, cupMl));
    }

    /** Takes back the newest cup of today. Earlier days are never touched. */
    public void undo(long now) {
        Cup last = newest(now);
        if (last != null) cups.remove(last);
    }

    public Look look(long now) {
        LocalDate today = day(now);
        int goal = Math.max(1, goalMl);
        Map<LocalDate, Integer> totals = new HashMap<>();
        for (Cup cup : cups) if (cup.at <= now) totals.merge(day(cup.at), cup.ml, Integer::sum);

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
            look.week[i] = (double) totals.getOrDefault(date, 0) / goal;
            look.letters[i] = "MTWTFSS".substring(date.getDayOfWeek().getValue() - 1, date.getDayOfWeek().getValue());
        }

        LocalDate back = look.ml >= goal ? today : today.minusDays(1);
        while (totals.getOrDefault(back, 0) >= goal) {
            look.streak++;
            back = back.minusDays(1);
        }

        Cup last = newest(now);
        look.since = last == null ? -1 : (int) ((now - last.at) / 60_000);
        if (last != null && now - last.at < EFFECT) look.effect = "drink";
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
            next = sooner(next, last.at + THIRST, now);
        }
        return sooner(next, lastPet + EFFECT, now);
    }

    private static long sooner(long best, long candidate, long now) {
        return candidate > now && candidate < best ? candidate : best;
    }
}
