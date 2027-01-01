package com.reset.sippet;

import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.drawable.Icon;
import android.os.Build;
import android.os.Bundle;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;

/**
 * Today's water as a notification that stays: Android's answer to the live card and the Dynamic Island.
 * Android 16 can also show it as a chip in the status bar, and Samsung in its Now Bar.
 */
final class LiveCard {
    private static final String CHANNEL = "today";
    private static final int ID = 1;
    private static final int BLUE = 0xFF59A8F7;

    private LiveCard() {}

    /** Appears with the first cup of the day and goes when the day ends. See Sippet.refresh for opened. */
    static void update(Context context, boolean opened) {
        NotificationManager manager = context.getSystemService(NotificationManager.class);
        SipData data = Store.load(context);
        Look look = data.look(System.currentTimeMillis());
        look.effect = "";
        boolean done = look.ml >= look.goal, swiped = data.swiped.equals(LocalDate.now().toString());
        if (swiped && opened && !done) {
            Store.change(context, now -> now.swiped = "");
            swiped = false;
        }
        if (!data.live || swiped || look.ml == 0) {
            manager.cancel(ID);
            return;
        }

        NotificationChannel channel = new NotificationChannel(CHANNEL, context.getString(R.string.channel), NotificationManager.IMPORTANCE_DEFAULT);
        channel.setSound(null, null);
        channel.enableVibration(false);
        channel.setShowBadge(false);
        manager.createNotificationChannel(channel);
        manager.notify(ID, build(context, look, done));
    }

    private static Notification build(Context context, Look look, boolean done) {
        Notification.Builder card = new Notification.Builder(context, CHANNEL)
                .setSmallIcon(R.drawable.ic_drop)
                .setLargeIcon(portrait(look))
                .setContentTitle(look.ml + " / " + look.goal + " ml")
                .setContentText(Art.mood(look).msg)
                .setColor(BLUE)
                .setContentIntent(Taps.openApp(context))
                .setDeleteIntent(Taps.intent(context, Taps.SWIPED))
                .setOngoing(!done)
                .setOnlyAlertOnce(true)
                .setShowWhen(false)
                .setCategory(Notification.CATEGORY_PROGRESS)
                .setVisibility(Notification.VISIBILITY_PUBLIC)
                .addAction(new Notification.Action.Builder((Icon) null, context.getString(R.string.drink, String.valueOf(look.cup)), Taps.intent(context, Taps.DRINK)).build())
                .addAction(new Notification.Action.Builder((Icon) null, context.getString(R.string.undo), Taps.intent(context, Taps.UNDO)).build());

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.BAKLAVA) {
            // Only plain styles without own layouts may become a chip, so the lake can't be in this one.
            int cups = look.cupsNeeded(), full = cups <= 12 ? cups * look.cup : look.goal;
            List<Notification.ProgressStyle.Segment> parts = new ArrayList<>();
            for (int i = 0; i < (cups <= 12 ? cups : 1); i++) parts.add(new Notification.ProgressStyle.Segment(cups <= 12 ? look.cup : look.goal).setColor(BLUE));
            Bitmap pet = Painter.bitmap(Art.draw("face", look));
            card.setStyle(new Notification.ProgressStyle()
                    .setProgressSegments(parts)
                    .setProgress(done ? full : Math.min(full, look.ml))
                    .setProgressTrackerIcon(Icon.createWithBitmap(Painter.scaled(pet, pet.getWidth() * 5, pet.getHeight() * 5, 0))));
            card.setShortCriticalText(look.cupsDrunk() + "/" + look.cupsNeeded());
            // Notification.EXTRA_REQUEST_PROMOTED_ONGOING, which is newer than the SDK this is built with.
            Bundle wish = new Bundle();
            wish.putBoolean("android.requestPromotedOngoing", !done);
            card.addExtras(wish);
        } else {
            Bitmap lake = Painter.picture(context, "card", look.theme, Art.card(look, false));
            card.setProgress(look.goal, Math.min(look.goal, look.ml), false);
            card.setStyle(new Notification.BigPictureStyle().bigPicture(Painter.scaled(lake, lake.getWidth() * 6, lake.getHeight() * 6, 0)));
        }
        return card.build();
    }

    /** The pet alone, cut out as a square. */
    private static Bitmap portrait(Look look) {
        Bitmap pet = Painter.bitmap(Art.frame(look, 14, 99, look.level()));
        // The baby is smaller, so the cut-out is too.
        Bitmap cut = look.form.equals("drip") ? Bitmap.createBitmap(pet, 33, 50, 54, 54) : Bitmap.createBitmap(pet, 21, 27, 78, 78);
        return Painter.scaled(cut, 312, 312, 0);
    }
}
