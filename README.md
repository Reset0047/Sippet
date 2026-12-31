# Sippet

A water tracker for iPhone with a pixel-art pet in a widget. One tap on the widget logs a cup.
It needs iOS 17 or later, and the app's screen is laid out for iPhone 16.

## Build it on Windows 11 with xtool

You need about 30 GB of free space and an Apple ID to download Xcode.

1. **Ubuntu.** In PowerShell as administrator, run this, restart if asked, then open Ubuntu and pick a user name and password:
   ```powershell
   wsl --install -d Ubuntu-24.04
   ```
2. **Xcode.** Download Xcode 27.1 (the `.xip` file) from <https://developer.apple.com/download/all/?q=Xcode>. Don't open it.
3. **Tools.** In Ubuntu:
   ```bash
   git clone https://github.com/Reset0047/sippet && cd sippet
   ./Tools/setup_wsl.sh
   ```
4. **Apple's parts.** Open Ubuntu again and point xtool at the Xcode file. Change `NAME` and the file name to match yours:
   ```bash
   xtool sdk install /mnt/c/Users/NAME/Downloads/Xcode_27.1.xip
   ```
5. **Build.**
   ```bash
   cd ~/sippet && xtool dev build --configuration release --ipa
   ```
   The app is `xtool/Sippet.ipa`.

Get that file onto the phone and open it in any sideloading app. Keep **app extensions** (also called plugins), because the
widget is one, and **app groups**, because the app and the widget share their data through them.

### Or install over a cable, without a sideloading app

Run `xtool setup` and sign in with an Apple ID. In PowerShell as administrator, run
`winget install --exact dorssel.usbipd-win`, find the phone with `usbipd list`, then hand it to Ubuntu with
`usbipd bind --busid BUSID` and `usbipd attach --wsl --busid BUSID`. After that, `xtool dev` builds and installs in one go.
With a free Apple ID the app stops opening after 7 days, and running `xtool dev` again renews it.

## Build it on GitHub

A push to `main` starts "Build the app" under **Actions**, which puts `Sippet.ipa` under **Releases** for any sideloading tool.
Keep **app groups** turned on when you sideload, because the app and the widget share their data through them.

## What is where

| Folder | What it holds |
| --- | --- |
| `Resources/art.js` | All the drawing: pet, health bar, day icons, text. Plain JavaScript that iOS runs directly. |
| `Resources/Scenes` | The lake at four times of day, made by `Tools/build_art.py` |
| `Sources/SippetKit` | Saved data and moods, used by both the app and the widget |
| `Sources/SippetWidget` | The Home Screen widget and its buttons |
| `Sources/Sippet` | The full-screen app and its settings |
| `Sources/SippetKit/HealthSync.swift` | Saves cups to Apple Health, if turned on in Settings |
| `Metadata` | The list of widget buttons that iOS needs. Run `Tools/button_list.py` after changing a button. |
| `Tools` | The Windows setup and the scripts that rebuild the art |
