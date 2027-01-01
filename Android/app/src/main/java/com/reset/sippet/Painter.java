package com.reset.sippet;

import android.content.Context;
import android.graphics.Bitmap;
import android.graphics.BitmapFactory;
import android.graphics.Canvas;
import android.graphics.Paint;
import android.graphics.PorterDuff;
import android.graphics.PorterDuffXfermode;
import android.graphics.Rect;

import java.io.IOException;
import java.io.InputStream;
import java.nio.ByteBuffer;

/** Turns the drawings into Android pictures. */
final class Painter {
    private Painter() {}

    static Bitmap bitmap(Art.Cv drawing) {
        Bitmap bitmap = Bitmap.createBitmap(drawing.w, drawing.h, Bitmap.Config.ARGB_8888);
        fill(bitmap, drawing);
        return bitmap;
    }

    static void fill(Bitmap bitmap, Art.Cv drawing) {
        bitmap.copyPixelsFromBuffer(ByteBuffer.wrap(drawing.bytes()));
    }

    /** The lake at one time of day. The files are shared with the iPhone app. */
    static Bitmap scenery(Context context, String place, String theme) {
        try (InputStream file = context.getAssets().open(place + "_" + theme + ".png")) {
            return BitmapFactory.decodeStream(file).copy(Bitmap.Config.ARGB_8888, true);
        } catch (IOException e) {
            throw new IllegalStateException(e);
        }
    }

    /** The scenery of a place with a drawing on top of it. */
    static Bitmap picture(Context context, String place, String theme, Art.Cv drawing) {
        Bitmap picture = scenery(context, place, theme);
        new Canvas(picture).drawBitmap(bitmap(drawing), null, new Rect(0, 0, picture.getWidth(), picture.getHeight()), sharp());
        return picture;
    }

    /** Every pixel becomes a square of times x times pixels. */
    static Bitmap enlarged(Bitmap small, int times) {
        Bitmap large = Bitmap.createBitmap(small.getWidth() * times, small.getHeight() * times, Bitmap.Config.ARGB_8888);
        enlarge(small, large);
        return large;
    }

    /** The same into a picture that is already there, for something that is drawn many times a second. */
    static void enlarge(Bitmap small, Bitmap large) {
        large.eraseColor(0);
        new Canvas(large).drawBitmap(small, null, new Rect(0, 0, large.getWidth(), large.getHeight()), sharp());
    }

    /**
     * Enlarged to any size, with round corners. Going straight to a size like 5.6 times would make some art pixels wider than others.
     * So it first becomes a little too large in whole steps and is then shrunk smoothly.
     */
    static Bitmap scaled(Bitmap art, int width, int height, float corner) {
        Bitmap small = enlarged(art, steps((float) width / art.getWidth()));
        Bitmap large = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888);
        Canvas canvas = new Canvas(large);
        Paint paint = smooth();
        if (corner > 0) {
            canvas.drawRoundRect(0, 0, width, height, corner, corner, new Paint(Paint.ANTI_ALIAS_FLAG));
            paint.setXfermode(new PorterDuffXfermode(PorterDuff.Mode.SRC_IN));
        }
        canvas.drawBitmap(small, null, new Rect(0, 0, width, height), paint);
        return large;
    }

    /** The next whole number of screen pixels per art pixel. */
    static int steps(float scale) {
        return Math.max(1, (int) Math.ceil(scale - .001f));
    }

    static Paint smooth() {
        return new Paint(Paint.FILTER_BITMAP_FLAG);
    }

    private static Paint sharp() {
        Paint paint = new Paint();
        paint.setFilterBitmap(false);
        return paint;
    }
}
