package com.reset.sippet;

import android.content.Context;
import android.util.AtomicFile;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONException;
import org.json.JSONObject;

import java.io.File;
import java.io.FileNotFoundException;
import java.io.FileOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

/** Keeps SipData in one file. The app, the widgets and the notification all run in the same process, so one copy in memory is enough. */
final class Store {
    interface Edit {
        void on(SipData data);
    }

    private static SipData data;

    private Store() {}

    static synchronized SipData load(Context context) {
        if (data == null) data = read(file(context));
        return data;
    }

    static synchronized void change(Context context, Edit edit) {
        SipData now = load(context);
        edit.on(now);
        write(file(context), now);
    }

    private static File file(Context context) {
        return new File(context.getFilesDir(), "sippet.json");
    }

    private static SipData read(File file) {
        SipData data = new SipData();
        String text;
        try {
            text = new String(new AtomicFile(file).readFully(), StandardCharsets.UTF_8);
        } catch (FileNotFoundException none) {
            return data;
        } catch (IOException e) {
            // Better no Sippet for a moment than an empty file over a good one.
            throw new IllegalStateException("Can't read the saved cups", e);
        }
        try {
            JSONObject all = new JSONObject(text);
            JSONArray cups = all.getJSONArray("cups");
            for (int i = 0; i < cups.length(); i++) {
                JSONObject cup = cups.getJSONObject(i);
                data.cups.add(new SipData.Cup(cup.getString("id"), cup.getLong("at"), cup.getInt("ml")));
            }
            data.cupMl = all.optInt("cupMl", data.cupMl);
            data.goalMl = all.optInt("goalMl", data.goalMl);
            JSONArray goals = all.optJSONArray("oldGoals");
            for (int i = 0; goals != null && i < goals.length(); i++) data.oldGoals.add(new SipData.OldGoal(goals.getJSONObject(i).getLong("until"), goals.getJSONObject(i).getInt("ml")));
            data.lastPet = all.optLong("lastPet");
            data.live = all.optBoolean("live", true);
            data.swiped = all.optString("swiped");
            return data;
        } catch (JSONException e) {
            Log.e("Sippet", "The saved cups are damaged. Keeping them aside.", e);
            if (!file.renameTo(new File(file.getParentFile(), "sippet-damaged.json"))) Log.e("Sippet", "Couldn't keep them");
            return new SipData();
        }
    }

    private static void write(File file, SipData data) {
        AtomicFile safe = new AtomicFile(file);
        FileOutputStream out = null;
        try {
            JSONArray cups = new JSONArray();
            for (SipData.Cup cup : data.cups) cups.put(new JSONObject().put("id", cup.id).put("at", cup.at).put("ml", cup.ml));
            JSONArray goals = new JSONArray();
            for (SipData.OldGoal old : data.oldGoals) goals.put(new JSONObject().put("until", old.until).put("ml", old.ml));
            JSONObject all = new JSONObject().put("cups", cups).put("oldGoals", goals).put("cupMl", data.cupMl).put("goalMl", data.goalMl)
                    .put("lastPet", data.lastPet).put("live", data.live).put("swiped", data.swiped);
            out = safe.startWrite();
            out.write(all.toString().getBytes(StandardCharsets.UTF_8));
            safe.finishWrite(out);
        } catch (IOException | JSONException e) {
            Log.e("Sippet", "Couldn't save", e);
            if (out != null) safe.failWrite(out);
        }
    }
}
