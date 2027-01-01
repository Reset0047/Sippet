package com.reset.sippet;

import android.Manifest;
import android.app.Activity;
import android.app.NotificationManager;
import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Intent;
import android.graphics.Insets;
import android.graphics.Paint;
import android.graphics.Typeface;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.text.format.DateFormat;
import android.view.Gravity;
import android.view.View;
import android.view.ViewGroup;
import android.view.WindowInsets;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.Switch;
import android.widget.TextView;

import java.time.LocalDate;
import java.util.Date;
import java.util.List;
import java.util.function.IntConsumer;

/** Every change is saved at once. */
public final class SettingsActivity extends Activity {
    private LinearLayout page;
    private TextView cup, goal, blocked;
    private LinearLayout today;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        MainActivity.drawBehindBars(getWindow());
        page = new LinearLayout(this);
        page.setOrientation(LinearLayout.VERTICAL);
        ScrollView scroll = new ScrollView(this);
        scroll.setClipToPadding(false);
        scroll.addView(page);
        scroll.setOnApplyWindowInsetsListener((view, insets) -> {
            int side = dp(20);
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
                Insets bars = insets.getInsets(WindowInsets.Type.systemBars() | WindowInsets.Type.displayCutout());
                view.setPadding(side + bars.left, dp(16) + bars.top, side + bars.right, dp(24) + bars.bottom);
            } else {
                view.setPadding(side, dp(16) + insets.getSystemWindowInsetTop(), side, dp(24) + insets.getSystemWindowInsetBottom());
            }
            return insets;
        });
        setContentView(scroll);

        TextView title = text(R.string.settings, 26);
        title.setTypeface(Typeface.DEFAULT_BOLD);
        page.addView(title);

        header(R.string.amounts);
        cup = amount(step -> setCup(Store.load(this).cupMl + step * 50));
        cup.setOnClickListener(view -> Ask.amount(this, R.string.ask_cup, Store.load(this).cupMl, LEAST_CUP, MOST_CUP, this::setCup));
        goal = amount(step -> setGoal(Store.load(this).goalMl + step * 100));
        goal.setOnClickListener(view -> Ask.amount(this, R.string.ask_goal, Store.load(this).goalMl, LEAST_GOAL, MOST_GOAL, this::setGoal));
        note(R.string.amounts_note);

        header(R.string.cups_today);
        today = new LinearLayout(this);
        today.setOrientation(LinearLayout.VERTICAL);
        page.addView(today);

        header(R.string.notification);
        Switch live = new Switch(this);
        live.setText(R.string.live);
        live.setTextSize(17);
        live.setMinHeight(dp(48));
        live.setChecked(Store.load(this).live);
        live.setOnCheckedChangeListener((view, on) -> {
            Store.change(this, data -> data.live = on);
            if (on && !allowed() && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) requestPermissions(new String[] {Manifest.permission.POST_NOTIFICATIONS}, 1);
            changed(true);
        });
        page.addView(live);
        note(R.string.live_note);
        blocked = note(R.string.blocked);
        blocked.setTextColor(0xFFFFBF3F);
        blocked.setMinHeight(dp(48));
        blocked.setOnClickListener(view -> startActivity(new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).putExtra(Settings.EXTRA_APP_PACKAGE, getPackageName())));

        AppWidgetManager widgets = AppWidgetManager.getInstance(this);
        if (widgets != null && widgets.isRequestPinAppWidgetSupported()) {
            header(R.string.add_widget);
            LinearLayout row = row();
            pin(row, widgets, R.string.small, LakeWidget.Small.class);
            pin(row, widgets, R.string.medium, LakeWidget.Medium.class);
            pin(row, widgets, R.string.large, LakeWidget.Large.class);
        }
        show();
    }

    @Override
    protected void onResume() {
        super.onResume();
        show();
    }

    @Override
    public void onRequestPermissionsResult(int request, String[] permissions, int[] results) {
        super.onRequestPermissionsResult(request, permissions, results);
        changed(true);
    }

    private static final int LEAST_CUP = 10, MOST_CUP = 2000, LEAST_GOAL = 250, MOST_GOAL = 10000;

    private void setCup(int ml) {
        Store.change(this, data -> data.cupMl = between(LEAST_CUP, ml, MOST_CUP));
        changed(false);
    }

    private void setGoal(int ml) {
        Store.change(this, data -> data.setGoal(System.currentTimeMillis(), between(LEAST_GOAL, ml, MOST_GOAL)));
        changed(false);
    }

    private boolean allowed() {
        return getSystemService(NotificationManager.class).areNotificationsEnabled();
    }

    private void changed(boolean opened) {
        Sippet.refresh(this, opened);
        show();
    }

    /** Fills in everything that can change. */
    private void show() {
        SipData data = Store.load(this);
        cup.setText(getString(R.string.cup, String.valueOf(data.cupMl)));
        goal.setText(getString(R.string.goal, String.valueOf(data.goalMl)));
        blocked.setVisibility(data.live && !allowed() ? View.VISIBLE : View.GONE);

        today.removeAllViews();
        List<SipData.Cup> cups = data.cupsOn(LocalDate.now());
        cups.sort((a, b) -> Long.compare(b.at, a.at));
        for (SipData.Cup one : cups) {
            LinearLayout row = row(today);
            TextView label = text(getString(R.string.cup_at, DateFormat.getTimeFormat(this).format(new Date(one.at)), String.valueOf(one.ml)), 17);
            row.addView(label, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1));
            row.addView(button(getString(R.string.delete), view -> {
                Store.change(this, saved -> saved.cups.removeIf(other -> other.id.equals(one.id)));
                changed(false);
            }));
        }
        if (cups.isEmpty()) {
            TextView none = text(R.string.no_cups, 15);
            none.setAlpha(.6f);
            today.addView(none);
        }
    }

    private static int between(int least, int value, int most) {
        return Math.max(least, Math.min(most, value));
    }

    // ---------- building blocks ----------

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    private TextView text(CharSequence words, int size) {
        TextView view = new TextView(this);
        view.setText(words);
        view.setTextSize(size);
        view.setTextColor(0xFFFFFFFF);
        return view;
    }

    private TextView text(int words, int size) {
        return text(getString(words), size);
    }

    private void header(int words) {
        TextView view = text(words, 14);
        view.setTextColor(0xFF59A8F7);
        view.setTypeface(Typeface.DEFAULT_BOLD);
        view.setPadding(0, dp(28), 0, dp(6));
        page.addView(view);
    }

    private TextView note(int words) {
        TextView view = text(words, 14);
        view.setAlpha(.8f);
        view.setGravity(Gravity.CENTER_VERTICAL);
        page.addView(view);
        return view;
    }

    private LinearLayout row() {
        return row(page);
    }

    private LinearLayout row(LinearLayout parent) {
        LinearLayout row = new LinearLayout(this);
        row.setGravity(Gravity.CENTER_VERTICAL);
        parent.addView(row, new LinearLayout.LayoutParams(ViewGroup.LayoutParams.MATCH_PARENT, ViewGroup.LayoutParams.WRAP_CONTENT));
        return row;
    }

    private Button button(CharSequence words, View.OnClickListener action) {
        Button button = new Button(this, null, android.R.attr.borderlessButtonStyle);
        button.setText(words);
        button.setAllCaps(false);
        button.setTextSize(16);
        button.setMinWidth(dp(56));
        button.setMinimumWidth(dp(56));
        button.setOnClickListener(action);
        return button;
    }

    /** A line with an amount, which can be tapped to type another one, and buttons for less and more. */
    private TextView amount(IntConsumer change) {
        LinearLayout row = row();
        TextView label = text("", 17);
        label.setMinHeight(dp(48));
        label.setGravity(Gravity.CENTER_VERTICAL);
        label.setPaintFlags(label.getPaintFlags() | Paint.UNDERLINE_TEXT_FLAG);
        row.addView(label, new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1));
        for (int step : new int[] {-1, 1}) {
            Button button = button(step < 0 ? "−" : "+", view -> change.accept(step));
            button.setTextSize(22);
            button.setContentDescription(getString(step < 0 ? R.string.less : R.string.more));
            row.addView(button);
        }
        return label;
    }

    private void pin(LinearLayout row, AppWidgetManager widgets, int name, Class<?> widget) {
        row.addView(button(getString(name), view -> widgets.requestPinAppWidget(new ComponentName(this, widget), null, null)),
                new LinearLayout.LayoutParams(0, ViewGroup.LayoutParams.WRAP_CONTENT, 1));
    }
}
