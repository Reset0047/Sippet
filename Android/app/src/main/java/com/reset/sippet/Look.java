package com.reset.sippet;

/** Everything the drawing code needs to know to draw one moment. The same as Look.swift and the "s" in art.js. */
public final class Look {
    public String theme = "day";
    public int ml;
    public int goal = 2000;
    public int cup = 300;
    public int hour = 14;
    /** Minutes since the last cup of today, or -1 if there was none. */
    public int since = -1;
    /** "", "drink" or "pet" */
    public String effect = "";
    public int streak;
    /** The last seven days, today last: the share of the goal and the first letter of the day. */
    public double[] week = new double[0];
    public String[] letters = new String[0];

    public double level() {
        return Math.min(1, (double) ml / goal);
    }

    /** How many cups the goal takes. */
    public int cupsNeeded() {
        return Math.max(1, (int) Math.ceil((double) goal / cup));
    }

    public int cupsDrunk() {
        return (int) Math.round((double) ml / cup);
    }

    public static String theme(int hour) {
        if (hour >= 5 && hour < 8) return "dawn";
        if (hour >= 8 && hour < 16) return "day";
        if (hour >= 16 && hour < 19) return "sunset";
        return "night";
    }
}
