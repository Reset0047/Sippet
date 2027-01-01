package com.reset.sippet;

import android.annotation.SuppressLint;
import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.graphics.Color;
import android.graphics.Insets;
import android.graphics.Paint;
import android.graphics.Rect;
import android.graphics.RectF;
import android.os.Build;
import android.util.TypedValue;
import android.view.HapticFeedbackConstants;
import android.view.View;
import android.view.WindowInsets;
import android.widget.Button;
import android.widget.FrameLayout;

/** A screen that is one picture of 197 x 426 art pixels, with invisible buttons over the drawn ones. */
@SuppressLint("ViewConstructor")
abstract class PictureScreen extends FrameLayout {
    private final Paint smooth = Painter.smooth();
    private final RectF box = new RectF();
    private final Rect lastRow = new Rect();

    private int insetTop, insetBottom;
    /** Where the picture is: screen pixels per art pixel, its left and top edge, and how many of its rows are above the screen. */
    private float unit = 1, left, top, hidden;

    PictureScreen(Context context) {
        super(context);
        setWillNotDraw(false);
        setBackgroundColor(Color.BLACK);
    }

    /** area: left, top, width and height in art pixels. It may be changed later, in arrange. */
    final Button button(int label, boolean ripple, int[] area, OnClickListener action) {
        Button button = new Button(getContext());
        button.setContentDescription(getContext().getString(label));
        button.setMinimumWidth(0);
        button.setMinimumHeight(0);
        button.setPadding(0, 0, 0, 0);
        button.setStateListAnimator(null);
        button.setSoundEffectsEnabled(false);
        button.setTag(area);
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

    /** The place on the screen has changed: move buttons that depend on it, and draw everything again. */
    abstract void arrange();

    /** The first row of the picture that is below the clock and the camera */
    final float clear() {
        return hidden + insetTop / unit;
    }

    /** How much larger the pictures have to be for draw */
    final int steps() {
        return Painter.steps(unit);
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
        if (r <= l || b <= t) return;
        place(r - l, b - t);
        arrange();
        for (int i = 0; i < getChildCount(); i++) {
            View child = getChildAt(i);
            int[] area = (int[]) child.getTag();
            int x = Math.round(left + area[0] * unit), y = Math.round(top + area[1] * unit), w = Math.round(area[2] * unit), h = Math.round(area[3] * unit);
            child.measure(MeasureSpec.makeMeasureSpec(w, MeasureSpec.EXACTLY), MeasureSpec.makeMeasureSpec(h, MeasureSpec.EXACTLY));
            child.layout(x, y, x + w, y + h);
        }
        invalidate();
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

    /** Draws an enlarged picture of the whole screen. Its last row goes on to the bottom edge. */
    final void drawBoard(Canvas canvas, Bitmap board) {
        draw(canvas, board, 0, 0, Art.APP_W, Art.APP_H);
        float bottom = top + Art.APP_H * unit;
        if (bottom < getHeight()) {
            lastRow.set(0, board.getHeight() - 1, board.getWidth(), board.getHeight());
            box.set(left, bottom - 1, left + Art.APP_W * unit, getHeight());
            canvas.drawBitmap(board, lastRow, box, smooth);
        }
    }

    final void draw(Canvas canvas, Bitmap picture, int x, int y, int w, int h) {
        box.set(left + x * unit, top + y * unit, left + (x + w) * unit, top + (y + h) * unit);
        canvas.drawBitmap(picture, null, box, smooth);
    }

    /** The scenery with a drawing on it, enlarged for the screen */
    final Bitmap board(Bitmap scenery, Art.Cv drawing) {
        Bitmap picture = scenery.copy(Bitmap.Config.ARGB_8888, true);
        new Canvas(picture).drawBitmap(Painter.bitmap(drawing), null, new Rect(0, 0, Art.APP_W, Art.APP_H), null);
        return Painter.enlarged(picture, steps());
    }
}
