package com.reset.sippet;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.ComponentName;
import android.content.Context;
import android.os.Build;
import android.os.Bundle;
import android.util.DisplayMetrics;
import android.util.SizeF;
import android.view.View;
import android.widget.RemoteViews;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/** The Home Screen widgets. There are three in the list, but each of them picks the picture that fits when it is resized. */
public abstract class LakeWidget extends AppWidgetProvider {
    public static final class Small extends LakeWidget {
        @Override
        SizeF usual() { return new SizeF(160, 160); }
    }

    public static final class Medium extends LakeWidget {
        @Override
        SizeF usual() { return new SizeF(340, 159); }
    }

    public static final class Large extends LakeWidget {
        @Override
        SizeF usual() { return new SizeF(340, 356); }
    }

    /** The size to draw for a launcher that doesn't say how large its widgets are. */
    abstract SizeF usual();

    /** A picture and where its buttons are, in art pixels: left, top, right, bottom. */
    private enum Face {
        SMALL("small", 79, 79, new int[] {0, 0, 79, 79}, null, null),
        MEDIUM("medium", 169, 79, new int[] {76, 51, 140, 77}, new int[] {140, 51, 167, 77}, new int[] {4, 4, 72, 76}),
        LARGE("widget", 169, 177, new int[] {6, 148, 138, 174}, new int[] {139, 148, 165, 174}, new int[] {52, 42, 118, 120});

        final String picture;
        final int w, h;
        final int[] drink, undo, pet;

        Face(String picture, int w, int h, int[] drink, int[] undo, int[] pet) {
            this.picture = picture;
            this.w = w;
            this.h = h;
            this.drink = drink;
            this.undo = undo;
            this.pet = pet;
        }

        /** Narrow widgets get the small picture, because text would be too tiny in the others. Otherwise the one that fills more. */
        static Face forSize(float width, float height) {
            if (width < 230) return SMALL;
            return MEDIUM.filled(width, height) >= LARGE.filled(width, height) ? MEDIUM : LARGE;
        }

        private float filled(float width, float height) {
            float scale = Math.min(width / w, height / h);
            return scale * scale * w * h;
        }
    }

    @Override
    public void onUpdate(Context context, AppWidgetManager manager, int[] ids) {
        for (int id : ids) update(context, manager, id);
        Sippet.plan(context.getApplicationContext());
    }

    @Override
    public void onAppWidgetOptionsChanged(Context context, AppWidgetManager manager, int id, Bundle options) {
        update(context, manager, id);
    }

    static void updateAll(Context context) {
        AppWidgetManager manager = AppWidgetManager.getInstance(context);
        if (manager == null) return;
        for (LakeWidget one : new LakeWidget[] {new Small(), new Medium(), new Large()}) {
            for (int id : manager.getAppWidgetIds(new ComponentName(context, one.getClass()))) one.update(context, manager, id);
        }
    }

    private void update(Context context, AppWidgetManager manager, int id) {
        Look look = Store.load(context).look(System.currentTimeMillis());
        Bundle options = manager.getAppWidgetOptions(id);

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            List<SizeF> sizes = options.getParcelableArrayList(AppWidgetManager.OPTION_APPWIDGET_SIZES);
            if (sizes != null && !sizes.isEmpty()) {
                List<SizeF> some = new ArrayList<>(sizes.subList(0, Math.min(4, sizes.size())));
                Map<SizeF, RemoteViews> all = new HashMap<>();
                for (SizeF size : some) all.put(size, draw(context, look, size, some.size()));
                manager.updateAppWidget(id, new RemoteViews(all));
                return;
            }
        }

        int least = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH), most = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH);
        int low = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT), high = options.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT);
        if (least <= 0 || most <= 0 || low <= 0 || high <= 0) {
            manager.updateAppWidget(id, draw(context, look, usual(), 1));
        } else {
            // Android means: wide and low when the phone lies on its side, narrow and high when it is upright.
            RemoteViews lying = draw(context, look, new SizeF(most, low), 2), upright = draw(context, look, new SizeF(least, high), 2);
            manager.updateAppWidget(id, new RemoteViews(lying, upright));
        }
    }

    /** count: how many pictures go into one update. Android refuses an update whose pictures are too large together. */
    private static RemoteViews draw(Context context, Look look, SizeF size, int count) {
        DisplayMetrics screen = context.getResources().getDisplayMetrics();
        float width = Math.max(40, size.getWidth()) * screen.density, height = Math.max(40, size.getHeight()) * screen.density;
        Face face = Face.forSize(size.getWidth(), size.getHeight());
        float unit = Math.min(width / face.w, height / face.h);
        float left = (width - face.w * unit) / 2, top = (height - face.h * unit) / 2;

        float limit = 1.2f * screen.widthPixels * screen.heightPixels / count, pixels = face.w * unit * face.h * unit;
        float detail = pixels > limit ? (float) Math.sqrt(limit / pixels) : 1;
        int w = Math.max(1, Math.round(face.w * unit * detail)), h = Math.max(1, Math.round(face.h * unit * detail));

        RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.widget);
        views.setImageViewBitmap(R.id.picture, Painter.scaled(
                Painter.picture(context, face.picture, look.theme, Art.draw(face.picture, look)), w, h, 22 * screen.density * detail));
        views.setContentDescription(R.id.picture, context.getString(R.string.today, String.valueOf(look.ml), String.valueOf(look.goal)));
        views.setOnClickPendingIntent(R.id.picture, Taps.openApp(context));

        area(views, R.id.drink_area, R.id.drink, face.drink, unit, left, top, width, height);
        views.setOnClickPendingIntent(R.id.drink, Taps.intent(context, Taps.DRINK));
        views.setContentDescription(R.id.drink, context.getString(R.string.drink, String.valueOf(look.cup)));
        area(views, R.id.undo_area, R.id.undo, face.undo, unit, left, top, width, height);
        views.setOnClickPendingIntent(R.id.undo, Taps.intent(context, Taps.UNDO));
        area(views, R.id.pet_area, R.id.pet, face.pet, unit, left, top, width, height);
        views.setOnClickPendingIntent(R.id.pet, Taps.intent(context, Taps.PET));
        return views;
    }

    /** Puts an invisible button over a drawn one by leaving space around it. */
    private static void area(RemoteViews views, int area, int button, int[] box, float unit, float left, float top, float width, float height) {
        views.setViewVisibility(area, box == null ? View.GONE : View.VISIBLE);
        if (box == null) return;
        views.setViewPadding(area, Math.round(left + box[0] * unit), Math.round(top + box[1] * unit),
                Math.round(width - left - box[2] * unit), Math.round(height - top - box[3] * unit));
        views.setViewVisibility(button, View.VISIBLE);
    }
}
