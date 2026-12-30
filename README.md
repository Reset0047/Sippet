# Sippet

A water tracker for iPhone with a pixel-art pet in a widget. One tap on the widget logs a cup.
It needs iOS 17 or later, and the app's screen is laid out for iPhone 16.

## Build it on Windows 11 with xtool

You need an iPhone cable, an Apple ID (free is fine) and about 30 GB of free space.

1. **Ubuntu.** In PowerShell as administrator, run this, restart if asked, then open Ubuntu and pick a user name and password:
   ```powershell
   wsl --install -d Ubuntu-24.04
   winget install --exact dorssel.usbipd-win
   ```
2. **Xcode.** Download Xcode 27.1 (the `.xip` file) from <https://developer.apple.com/download/all/?q=Xcode>. Don't open it.
3. **Tools.** In Ubuntu:
   ```bash
   git clone https://github.com/Reset0047/sippet && cd sippet
   ./Tools/setup_wsl.sh
   ```
4. **Sign in.** Open Ubuntu again and run `xtool setup`. Pick **Password**, sign in, then give it the path to the Xcode file, such as `/mnt/c/Users/NAME/Downloads/Xcode_27.1.xip`.
5. **iPhone.** Plug it in, unlock it and tap **Trust**. In PowerShell as administrator, find its BUSID and hand it to Ubuntu:
   ```powershell
   usbipd list
   usbipd bind --busid BUSID
   usbipd attach --wsl --busid BUSID
   ```
   Then `xtool devices` in Ubuntu should show the phone.
6. **Install.** In Ubuntu, in the `sippet` folder: `xtool dev`

The first time, iOS also wants two switches: **Settings > Privacy & Security > Developer Mode**, and
**Settings > General > VPN & Device Management**, where you trust your own Apple ID.

With a free Apple ID the app stops opening after 7 days. Run `xtool dev` again to renew it. Your cups stay.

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
| `Metadata` | The list of widget buttons that iOS needs. Run `Tools/button_list.py` after changing a button. |
| `Tools` | The Windows setup and the scripts that rebuild the art |
