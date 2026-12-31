package com.reset.sippet;

import android.annotation.SuppressLint;
import android.content.Context;
import android.content.Intent;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Insets;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.os.Build;
import android.os.SystemClock;
import android.util.TypedValue;
import android.view.HapticFeedbackConstants;
import android.view.View;
import android.view.WindowInsets;
import android.widget.Button;
import android.widget.FrameLayout;

/** The whole app is one picture of 197 x 426 art pixels, with the pet moving in it and invisible buttons over the drawn ones. */
@SuppressLint("ViewConstructor")
final class LakeScreen extends FrameLayout {
    private static final long STEP = 90;
    /** Left, top, width, height in art pixels, in the order of the children. */
    private static final int[][] AREAS = {{60, 256, 76, 80}, {8, 379, 130, 28}, {139, 379, 25, 28}, {165, 379, 26, 28}};

    private final Paint smooth = Painter.smooth();
    private final Bitmap pet = Bitmap.createBitmap(Art.PW, Art.PH, Bitmap.Config.ARGB_8888);
    private final long start = SystemClock.uptimeMillis();
    private final RectF box = new RectF();
    private final Rect lastRow = new Rect();
    private final Button drink;

    private Look look;
    private String sceneryTheme = "";
    private Bitmap scenery;
    /** The scenery with the health bar, the week and the buttons on it, enlarged. Null when it has to be drawn again. */
    private Bitmap board;
    private long lastTap = Long.MIN_VALUE / 2;
    private long lastRefresh;
    private double levelBefore;

    private int insetTop, insetBottom;
    /** Where the picture is: screen pixels per art pixel, its left and top edge, and how many of its rows are above the screen. */
    private float unit = 1, left, top;
    private float hidden;

    LakeScreen(MainActivity activity) {
        super(activity);
        setWillNotDraw(false);
        setBackgroundColor(Color.BLACK);
        button(R.string.pet, false, view -> {
            touched();
            Sippet.pet(activity);
        });
        drink = button(R.string.drink_short, true, view -> {
            Sippet.drink(activity);
            activity.askForNotifications();
        });
        button(R.string.undo, true, view -> Sippet.undo(activity));
        button(R.string.settings, true, view -> activity.startActivity(new Intent(activity, SettingsActivity.class)));
        refresh();
    }

    private Button button(int label, boolean ripple, OnClickListener action) {
        Button button = new Button(getContext());
        button.setContentDescription(getContext().getString(label));
        button.setMinimumWidth(0);
        button.setMinimumHeight(0);
        button.setPadding(0, 0, 0, 0);
        button.setStateListAnimator(null);
        button.setSoundEffectsEnabled(false);
        TypedValue back = new TypedValue();
        if (ripple && getContext().getTheme().resolveAttribute(android.R.attr.selectableItemBackground, back, true)) button.setBackgroundResource(back.resourceId);
        else button.setBackground(null);
        button.setOnClickListener(view -> {
            view.performHapticFeedback(HapticFeedbackConstants.VIRTUAL_KEY);
            action.onClick(view);
        });
        addView(button);
        return button;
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

    @Override
    public WindowInsets onApplyWindowInsets(WindowInsets insets) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Insets bars = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
            insetTop = bars.top;
            insetBottom = bars.bottom;
        } else {
            insetTop = insets.getSystemWindowInsetTop();
            insetBottom = insets.getSystemWindowInsetBottom();
        }
        requestLayout();
        return insets;
    }

    @Override
    protected void onLayout(boolean changed, int l, int t, int r, int b) {
        place(r - l, b - t);
        for (int i = 0; i < getChildCount(); i++) {
            int[] area = AREAS[i];
            int x = Math.round(left + area[0] * unit), y = Math.round(top + area[1] * unit), w = Math.round(area[2] * unit), h = Math.round(area[3] * unit);
            View child = getChildAt(i);
            child.measure(MeasureSpec.makeMeasureSpec(w, MeasureSpec.EXACTLY), MeasureSpec.makeMeasureSpec(h, MeasureSpec.EXACTLY));
            child.layout(x, y, x + w, y + h);
        }
        board = null;
    }

    private void place(int width, int height) {
        // The picture covers the screen. Whole numbers are sharpest, so they are used if that cuts off almost nothing at the sides.
        float exact = Math.max((float) width / Art.APP_W, (float) height / Art.APP_H);
        int whole = Painter.steps(exact);
        unit = (Art.APP_W - (float) width / whole) / 2 <= 4 ? whole : exact;
        // A tablet or an unfolded phone is so wide that it would hide the pet. There the picture is centered, with black on both sides.
        int mostHidden = 110;
        if (Art.APP_H - height / unit > mostHidden) unit = (float) height / (Art.APP_H - mostHidden);

        // Three navigation buttons are taller than the grass below the drawn buttons, so the picture moves up for them.
        float lift = Math.max(0, insetBottom / unit - 19);
        hidden = Math.max(0, Art.APP_H - height / unit) + lift;
        left = Math.round((width - Art.APP_W * unit) / 2);
        top = Math.round(-hidden * unit);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        long now = SystemClock.uptimeMillis();
        if (now - lastRefresh > 20_000) refresh();
        int steps = Painter.steps(unit);
        if (board == null) {
            // The health bar goes below the clock and the camera.
            float bar = Math.max(40, hidden + insetTop / unit + 8);
            Bitmap picture = scenery.copy(Bitmap.Config.ARGB_8888, true);
            new Canvas(picture).drawBitmap(Painter.bitmap(Art.hud(look, bar > 40 ? Math.round(bar) - 18 : 0)), null, new Rect(0, 0, Art.APP_W, Art.APP_H), null);
            board = Painter.enlarged(picture, steps);
        }

        int frame = (int) ((now - start) / STEP), since = (int) Math.min(9_999, (now - lastTap) / STEP);
        int wait = look.effect.equals("drink") ? 5 : 0;
        double level = look.level() + (levelBefore - look.level()) * Math.pow(.75, Math.max(0, since - wait));
        Painter.fill(pet, Art.frame(look, frame, since, level));

        draw(canvas, board, 0, 0, Art.APP_W, Art.APP_H);
        float bottom = top + Art.APP_H * unit;
        if (bottom < getHeight()) {
            lastRow.set(0, board.getHeight() - 1, board.getWidth(), board.getHeight());
            box.set(left, bottom - 1, left + Art.APP_W * unit, getHeight());
            canvas.drawBitmap(board, lastRow, box, smooth);
        }
        draw(canvas, Painter.enlarged(pet, steps), 38, 230, Art.PW, Art.PH);
        postInvalidateDelayed(STEP);
    }

    private void draw(Canvas canvas, Bitmap picture, int x, int y, int w, int h) {
        box.set(left + x * unit, top + y * unit, left + (x + w) * unit, top + (y + h) * unit);
        canvas.drawBitmap(picture, null, box, smooth);
    }
}
