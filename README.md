# Sippet

A water tracker for iPhone with a pixel-art pet in a widget. One tap on the widget logs a cup.
It needs iOS 17 or later, and the app's screen is laid out for iPhone 16.

## Get it on your iPhone

A push to `main` starts "Build the app" under **Actions**, which puts `Sippet.ipa` under **Releases** for any sideloading app.
Keep **app extensions** (also called plugins), because the widgets are one, and **app groups**, because the app and the widgets
share their data through them. Saving to Apple Health also needs the signature to allow Health.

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
