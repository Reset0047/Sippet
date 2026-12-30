# Sippet

A water tracker for iPhone with a pixel-art pet in a widget. One tap on the widget logs a cup.

## Get it on your phone

1. Push this folder to the `main` branch of a GitHub repository.
2. Open **Actions** and wait for "Build the app" to finish.
3. Open **Releases** and download `Sippet.ipa`.
4. Sideload it, and keep **app groups** turned on if your tool asks. The app and the widget share their data through them.
5. Hold the Home Screen, tap **Edit**, then **Add Widget**, and pick the large Sippet widget.

## What is where

| Folder | What it holds |
| --- | --- |
| `Resources/art.js` | All the drawing: pet, health bar, day icons, text. Plain JavaScript that iOS runs directly. |
| `Resources/Scenes` | The lake at four times of day, made by `Tools/build_art.py` |
| `Shared` | Saved data, moods and buttons, used by both the app and the widget |
| `Widget` | The Home Screen widget |
| `App` | The full-screen app and its settings |
| `Tools` | Scripts that rebuild the scenery and icon and draw test pictures |

It needs iOS 17 or later. The app's screen is laid out for iPhone 16.
