package com.reset.sippet;

import android.annotation.SuppressLint;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.os.SystemClock;
import android.widget.Button;

/** The lake with the pet moving in it. */
@SuppressLint("ViewConstructor")
final class LakeScreen extends PictureScreen {
    private static final long STEP = 90;

    private final Bitmap pet = Bitmap.createBitmap(Art.PW, Art.PH, Bitmap.Config.ARGB_8888);
    private Bitmap largePet;
    private final long start = SystemClock.uptimeMillis();
    private final Button drink;
    /** The health bar with the amount, and the flame. They move down on phones with a tall status bar. */
    private final int[] amountArea = {4, 36, 146, 40}, flameArea = {152, 36, 45, 40};

    private Look look;
    private String sceneryTheme = "";
    private Bitmap scenery;
    /** The scenery with the health bar, the week and the buttons on it, enlarged. Null when it has to be drawn again. */
    private Bitmap board;
    private long lastTap = Long.MIN_VALUE / 2;
    private long lastRefresh;
    private double levelBefore;

    LakeScreen(MainActivity activity) {
        super(activity);
        button(R.string.pet, false, new int[] {60, 256, 76, 80}, view -> {
            touched();
            Sippet.pet(activity);
        });
        button(R.string.own_amount, true, amountArea, view -> Ask.amount(activity, R.string.ask_drink, 0, 1, 3000, ml -> {
            Sippet.drink(activity, ml);
            activity.askForNotifications();
        }));
        OnClickListener month = view -> activity.startActivity(new Intent(activity, MonthActivity.class));
        button(R.string.month, true, flameArea, month);
        button(R.string.month, true, new int[] {6, 341, 185, 36}, month);
        drink = button(R.string.drink_short, true, new int[] {8, 379, 130, 28}, view -> {
            Sippet.drink(activity);
            activity.askForNotifications();
        });
        button(R.string.undo, true, new int[] {139, 379, 25, 28}, view -> Sippet.undo(activity));
        button(R.string.settings, true, new int[] {165, 379, 26, 28}, view -> activity.startActivity(new Intent(activity, SettingsActivity.class)));
        refresh();
    }

    /** Starts the pet's reaction. */
    private void touched() {
        levelBefore = look.level();
        lastTap = SystemClock.uptimeMillis();
    }

    /** After every change, wherever it was made. A new water level moves there smoothly. */
    void refresh() {
        Look before = look;
        look = Store.load(getContext()).look(System.currentTimeMillis());
        if (before == null) {
            levelBefore = look.level();
        } else if (before.ml != look.ml || before.goal != look.goal) {
            levelBefore = before.level();
            lastTap = SystemClock.uptimeMillis();
        }
        if (!sceneryTheme.equals(look.theme)) {
            sceneryTheme = look.theme;
            scenery = Painter.scenery(getContext(), "app", look.theme);
        }
        drink.setContentDescription(getContext().getString(R.string.drink, String.valueOf(look.cup)) + ". " + getContext().getString(R.string.today, String.valueOf(look.ml), String.valueOf(look.goal)));
        board = null;
        lastRefresh = SystemClock.uptimeMillis();
        invalidate();
    }

    /** The row of the health bar */
    private int bar() {
        return Math.round(Math.max(40, clear() + 8));
    }

    @Override
    void arrange() {
        amountArea[1] = flameArea[1] = bar() - 4;
        board = null;
    }

    @Override
    protected void onDraw(Canvas canvas) {
        long now = SystemClock.uptimeMillis();
        if (now - lastRefresh > 20_000) refresh();
        if (board == null) board = board(scenery, Art.hud(look, bar() > 40 ? bar() - 18 : 0));

        int frame = (int) ((now - start) / STEP), since = (int) Math.min(9_999, (now - lastTap) / STEP);
        int wait = look.effect.equals("drink") ? 5 : 0;
        double level = look.level() + (levelBefore - look.level()) * Math.pow(.75, Math.max(0, since - wait));
        Painter.fill(pet, Art.frame(look, frame, since, level));

        drawBoard(canvas, board);
        if (largePet == null || largePet.getWidth() != Art.PW * steps()) largePet = Bitmap.createBitmap(Art.PW * steps(), Art.PH * steps(), Bitmap.Config.ARGB_8888);
        Painter.enlarge(pet, largePet);
        draw(canvas, largePet, 38, 230, Art.PW, Art.PH);
        postInvalidateDelayed(STEP);
    }
}
