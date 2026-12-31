# Sippet

A water tracker for iPhone and Android with a pixel-art pet in a widget. One tap on the widget logs a cup.
It needs iOS 17 or Android 8, or later. Every push to `main` makes one release with both apps.

## Get it on your iPhone

Take `Sippet.ipa` from the newest entry under **Releases** and open it with any sideloading app.
Keep **app extensions** (also called plugins), because the widgets are one, and **app groups**, because the app and the widgets
share their data through them. Saving to Apple Health also needs the signature to allow Health.

## Get it on your Android phone

Open `Sippet.apk` from the newest entry under **Releases** on the phone, and allow your browser to install apps when it asks.
Newer versions install over older ones, as long as both are signed with the same key.

## What is where

| Folder | What it holds |
| --- | --- |
| `Resources/art.js` | All the drawing: pet, health bar, day icons, text. Plain JavaScript that iOS runs directly. |
| `Resources/Scenes` | The lake at four times of day, made by `Tools/build_art.py` |
| `Sources/SippetKit` | Saved data and moods, used by both the app and the widget |
| `Sources/SippetWidget` | The Home Screen and Lock Screen widgets, the live card and the Dynamic Island |
| `Sources/SippetButtons` | What the buttons do, and starting and updating the live card |
| `Sources/Sippet` | The full-screen app and its settings |
| `Sources/SippetKit/HealthSync.swift` | Saves cups to Apple Health, if turned on in Settings |
| `Tools` | Scripts that rebuild the scenery and icon and draw test pictures |
| `Android/app` | The Android app: plain Java without extra libraries |
| `Android/app/.../Art.java` | `art.js` in Java. Change both together: every build checks that they draw the same pictures. |
| `Android/tools` | That check, and the script that draws the icon and the widget previews |
