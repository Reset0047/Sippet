package com.reset.sippet;

import android.Manifest;
import android.app.Activity;
import android.content.SharedPreferences;
import android.content.pm.PackageManager;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.Window;
import android.view.WindowManager;

public final class MainActivity extends Activity {
    private final Runnable redraw = () -> this.screen.refresh();
    private LakeScreen screen;

    @Override
    protected void onCreate(Bundle saved) {
        super.onCreate(saved);
        drawBehindBars(getWindow());
        screen = new LakeScreen(this);
        setContentView(screen);
    }

    static void drawBehindBars(Window window) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            window.setDecorFitsSystemWindows(false);
        } else {
            window.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) window.setNavigationBarContrastEnforced(false);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            WindowManager.LayoutParams look = window.getAttributes();
            look.layoutInDisplayCutoutMode = WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES;
            window.setAttributes(look);
        }
    }

    @Override
    protected void onStart() {
        super.onStart();
        Sippet.screen = redraw;
        Sippet.refresh(this, true);
    }

    @Override
    protected void onStop() {
        // The next screen may already have put itself there.
        if (Sippet.screen == redraw) Sippet.screen = null;
        super.onStop();
    }

    /** Since Android 13 a notification needs permission. Sippet asks once, after the first cup in the app, when it is clear what for. */
    void askForNotifications() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU || !Store.load(this).live) return;
        if (checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) == PackageManager.PERMISSION_GRANTED) return;
        SharedPreferences asked = getPreferences(MODE_PRIVATE);
        if (asked.getBoolean("notifications", false)) return;
        asked.edit().putBoolean("notifications", true).apply();
        requestPermissions(new String[] {Manifest.permission.POST_NOTIFICATIONS}, 1);
    }

    @Override
    public void onRequestPermissionsResult(int request, String[] permissions, int[] results) {
        super.onRequestPermissionsResult(request, permissions, results);
        Sippet.refresh(this, true);
    }
}
