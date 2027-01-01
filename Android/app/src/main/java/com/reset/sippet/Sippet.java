package com.reset.sippet;

import android.app.AlarmManager;
import android.content.Context;
import android.os.Handler;
import android.os.Looper;

/** What the buttons do, wherever they are, and keeping everything that is on screen up to date. */
final class Sippet {
    /** Redraws the app while it is open. */
    static Runnable screen;

    private static final Handler MAIN = new Handler(Looper.getMainLooper());
    private static Runnable effectEnd;

    private Sippet() {}

    static void drink(Context context) {
        drink(context, Store.load(context).cupMl);
    }

    static void drink(Context context, int ml) {
        Store.change(context, data -> data.drink(System.currentTimeMillis(), ml));
        refresh(context, false);
    }

    static void undo(Context context) {
        Store.change(context, data -> data.undo(System.currentTimeMillis()));
        refresh(context, false);
    }

    static void pet(Context context) {
        Store.change(context, data -> data.lastPet = System.currentTimeMillis());
        refresh(context, false);
    }

    /** opened: the person opened the app, which brings back a notification that was swiped away. */
    static void refresh(Context context, boolean opened) {
        Context app = context.getApplicationContext();
        if (screen != null) screen.run();
        LakeWidget.updateAll(app);
        LiveCard.update(app, opened);
        plan(app);
    }

    /** Makes sure that this runs again when the picture changes next. */
    static void plan(Context app) {
        long now = System.currentTimeMillis();
        SipData data = Store.load(app);
        long next = data.nextChange(now);

        // "Yum!" ends after three seconds, which is too soon for an alarm. The alarm stays as a backup in case the app is stopped.
        if (effectEnd != null) MAIN.removeCallbacks(effectEnd);
        effectEnd = null;
        String effect = data.look(now).effect;
        if (!effect.isEmpty()) {
            effectEnd = () -> refresh(app, false);
            MAIN.postDelayed(effectEnd, (effect.equals("grow") ? SipData.GROWING : SipData.EFFECT) + 100);
        }

        // Not exact and without waking the phone: nobody looks at a widget while the screen is off.
        AlarmManager alarms = app.getSystemService(AlarmManager.class);
        alarms.setWindow(AlarmManager.RTC, next + 500, 10 * 60_000, Taps.intent(app, Taps.REFRESH));
    }
}
