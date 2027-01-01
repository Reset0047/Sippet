package com.reset.sippet;

import android.annotation.SuppressLint;
import android.app.Activity;
import android.graphics.Bitmap;
import android.graphics.Canvas;
import android.os.Bundle;
import android.view.View;
import android.widget.Button;

import java.time.DayOfWeek;
import java.time.YearMonth;
import java.time.temporal.WeekFields;
import java.util.Locale;

/** All days of a month, and how far the pet has grown. */
public final class MonthActivity extends Activity {
    private final Runnable redraw = () -> this.screen.refresh();
    private Screen screen;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        MainActivity.drawBehindBars(getWindow());
        screen = new Screen(this);
        setContentView(screen);
    }

    @Override
    protected void onStart() {
        super.onStart();
        Sippet.screen = redraw;
        screen.refresh();
    }

    @Override
    protected void onStop() {
        // The next screen may already have put itself there.
        if (Sippet.screen == redraw) Sippet.screen = null;
        super.onStop();
    }

    @SuppressLint("ViewConstructor")
    private static final class Screen extends PictureScreen {
        private final int[] backArea = {6, 32, 34, 28}, nextArea = {157, 32, 34, 28};
        private final Button before, after;
        private final DayOfWeek firstDay = WeekFields.of(Locale.getDefault()).getFirstDayOfWeek();
        private YearMonth month = YearMonth.now();
        private Bitmap board;

        Screen(Activity activity) {
            super(activity);
            before = button(R.string.month_before, true, backArea, view -> turn(-1));
            after = button(R.string.month_after, true, nextArea, view -> turn(1));
            button(R.string.back, true, new int[] {8, 379, 181, 28}, view -> activity.finish());
        }

        private void turn(int by) {
            month = month.plusMonths(by);
            refresh();
        }

        void refresh() {
            board = null;
            invalidate();
        }

        private int first() {
            return Math.round(Math.max(36, clear() + 4));
        }

        @Override
        void arrange() {
            backArea[1] = nextArea[1] = first() - 5;
            board = null;
        }

        @Override
        protected void onDraw(Canvas canvas) {
            if (board == null) {
                long now = System.currentTimeMillis();
                SipData data = Store.load(getContext());
                Look look = data.look(now);
                Art.Month page = data.month(month, now, firstDay);
                before.setVisibility(page.prev ? View.VISIBLE : View.INVISIBLE);
                after.setVisibility(page.next ? View.VISIBLE : View.INVISIBLE);
                board = board(Painter.scenery(getContext(), "app", look.theme), Art.month(look, page, first() > 36 ? first() - 14 : 0));
            }
            drawBoard(canvas, board);
        }
    }
}
