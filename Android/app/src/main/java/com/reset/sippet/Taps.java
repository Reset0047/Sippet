package com.reset.sippet;

import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

import java.time.LocalDate;

/** Receives taps on the widgets and the notification, and the alarm that redraws them. */
public final class Taps extends BroadcastReceiver {
    static final String DRINK = "com.reset.sippet.DRINK";
    static final String UNDO = "com.reset.sippet.UNDO";
    static final String PET = "com.reset.sippet.PET";
    static final String REFRESH = "com.reset.sippet.REFRESH";
    static final String SWIPED = "com.reset.sippet.SWIPED";

    static PendingIntent intent(Context context, String action) {
        Intent tap = new Intent(context, Taps.class).setAction(action).addFlags(Intent.FLAG_RECEIVER_FOREGROUND);
        return PendingIntent.getBroadcast(context, 0, tap, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    static PendingIntent openApp(Context context) {
        Intent open = new Intent(context, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        return PendingIntent.getActivity(context, 0, open, PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
    }

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = String.valueOf(intent.getAction());
        switch (action) {
            case DRINK:
                Sippet.drink(context);
                break;
            case UNDO:
                Sippet.undo(context);
                break;
            case PET:
                Sippet.pet(context);
                break;
            case SWIPED:
                Store.change(context, data -> data.swiped = LocalDate.now().toString());
                break;
            case REFRESH:
            case Intent.ACTION_TIME_CHANGED:
            case Intent.ACTION_TIMEZONE_CHANGED:
            case Intent.ACTION_MY_PACKAGE_REPLACED:
                Sippet.refresh(context, false);
                break;
            default:
                break;
        }
    }
}
