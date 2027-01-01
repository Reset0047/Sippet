package com.reset.sippet;

import android.app.Activity;
import android.app.AlertDialog;
import android.text.InputFilter;
import android.text.InputType;
import android.view.View;
import android.view.WindowManager;
import android.view.inputmethod.EditorInfo;
import android.view.inputmethod.InputMethodManager;
import android.widget.EditText;
import android.widget.FrameLayout;

import java.util.function.IntConsumer;

/** Asks for an amount with the number keyboard. */
final class Ask {
    private Ask() {}

    static void amount(Activity activity, int title, int start, int least, int most, IntConsumer done) {
        EditText field = new EditText(activity);
        field.setInputType(InputType.TYPE_CLASS_NUMBER);
        field.setFilters(new InputFilter[] {new InputFilter.LengthFilter(5)});
        field.setImeOptions(EditorInfo.IME_ACTION_DONE);
        field.setSelectAllOnFocus(true);
        field.setTextSize(24);
        if (start > 0) field.setText(String.valueOf(start));
        else field.setHint("300");

        int side = Math.round(20 * activity.getResources().getDisplayMetrics().density);
        FrameLayout box = new FrameLayout(activity);
        box.setPadding(side, side / 2, side, 0);
        box.addView(field);

        AlertDialog dialog = new AlertDialog.Builder(activity).setTitle(title).setView(box)
                .setPositiveButton(R.string.ok, null).setNegativeButton(R.string.cancel, null).create();
        if (dialog.getWindow() != null) dialog.getWindow().setSoftInputMode(WindowManager.LayoutParams.SOFT_INPUT_STATE_ALWAYS_VISIBLE);
        dialog.show();
        // Set after show(), because a listener given to the builder would close the dialog even if the amount is wrong.
        View ok = dialog.getButton(AlertDialog.BUTTON_POSITIVE);
        ok.setOnClickListener(view -> {
            int value;
            try {
                value = Integer.parseInt(field.getText().toString().trim());
            } catch (NumberFormatException none) {
                value = -1;
            }
            if (value < least || value > most) {
                field.setError(activity.getString(R.string.range, String.valueOf(least), String.valueOf(most)));
                return;
            }
            dialog.dismiss();
            done.accept(value);
        });
        field.setOnEditorActionListener((view, action, key) -> {
            if (action != EditorInfo.IME_ACTION_DONE) return false;
            ok.performClick();
            return true;
        });
        field.requestFocus();
        field.postDelayed(() -> activity.getSystemService(InputMethodManager.class).showSoftInput(field, 0), 200);
    }
}
