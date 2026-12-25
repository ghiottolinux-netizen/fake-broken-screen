# Fake Broken Screen

**Makes a computer or a phone look broken, until you type a secret word or tap the four corners.** For Windows, Mac, Linux and Android.

[Leggi in italiano](README.it.md)

![A desktop breaking down: coloured lines, misplaced blocks, static, then a black screen](preview.gif)

"Sorry, the computer is broken." This is for parents who want to give a child a break from the screen without turning it into a fight.

Coloured lines appear, pieces of the picture jump out of place, and now and then the screen goes black. The keyboard, the mouse and the touch screen stop answering. Use the secret word, or the four corners on a phone, and everything is back to normal.

| | Download | Then |
|---|---|---|
| **Windows** 10 and 11 | [fake-broken-screen.bat](fake-broken-screen.bat) | [Use it on Windows](#use-it-on-windows) |
| **Mac** | [fake-broken-screen.command](fake-broken-screen.command) | [Use it on a Mac](#use-it-on-a-mac) |
| **Linux** | [fake-broken-screen.py](fake-broken-screen.py) | [Use it on Linux](#use-it-on-linux) |
| **Android** 8 or later | [fake-broken-screen.apk](https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.apk) | [Use it on Android](#use-it-on-android) |

There is no iPhone version, because iOS does not let an app cover the rest of the phone.

## Use it on Windows

1. Open [fake-broken-screen.bat](fake-broken-screen.bat) and click the download button at the top right of the file (**Download raw file**). Keep it where your child will not find it.
2. Double-click it. If Windows says the publisher is unknown, choose **More info**, then **Run anyway**.
3. Choose your language: English, Italian, Spanish, French, German or Portuguese.
4. Choose what to do:

| Option | What happens |
|---|---|
| **1 Try it** | The screen breaks for 45 seconds, then repairs itself. Start here. |
| **2 Turn on** | The screen breaks a few seconds after every sign-in: at start-up, after sleep, after Win+L. |
| **3 Turn off** | Stops it and removes everything. |

Once it is on, you can make it happen on the spot: press **Win+L** and sign in again.

## Use it on a Mac

Open **Terminal** and run:

```
curl -LO https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.command
bash fake-broken-screen.command
```

The menu, the languages and the secret words are the same as on Windows. Once it is on, the screen breaks after every login and every time it is unlocked. To make it happen on the spot, press **Ctrl+Cmd+Q** and unlock the screen.

- macOS does not let a program see your desktop without permission. So the screen goes black for a second, then comes back with your wallpaper broken and without the Dock and the icons.
- When you turn it on, macOS may tell you that **osascript** can run in the background. That is this program: leave it on.

## Use it on Linux

Open a terminal on your desktop and run:

```
curl -LO https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.py
python3 fake-broken-screen.py
```

The menu, the languages and the secret words are the same as on Windows. Once it is on, the screen breaks after every login and every time it is unlocked.

- It needs Python 3 and GTK 3, which most desktops already have. If something is missing, it tells you what to install.
- It works on X11 and on Wayland. On Wayland it breaks the real desktop where the system allows it (KDE Plasma, Sway and similar) and your wallpaper elsewhere, as on GNOME.
- GNOME on Wayland asks once whether the program may block the system shortcuts: choose **Allow**, or the Super key will give the trick away.

## Use it on Android

1. On the phone, download [fake-broken-screen.apk](https://github.com/ghiottolinux-netizen/fake-broken-screen/raw/main/fake-broken-screen.apk) and open it. Android asks whether the browser may install apps, and may warn you because this one does not come from a store.
2. Open the app, which is called **FBS**, and choose your language.
3. Tap **Try it for 30 seconds**. The first time, Android wants your permission to display over other apps: find FBS in the list, switch it on and go back. If the phone then shows **Viewing full screen**, tap **Got it**: it will not come back.
4. Tap **Turn on**. From now on the screen breaks a few seconds after every unlock, also after a restart. To make it happen on the spot, lock the phone and unlock it.

To remove it, uninstall the app.

Google is tightening the rules for apps that do not come from a store. During 2027 Android may ask you to allow apps from unverified developers first, which takes a day.

## Bring the screen back

**On a computer,** type the word for your language, even if you cannot see the letters. The screen stays normal until the next sign-in or unlock.

| English | Italiano | Español | Français | Deutsch | Português |
|---|---|---|---|---|---|
| `repair` | `ripara` | `repara` | `repare` | `repariere` | `conserta` |

Every word works in every language.

**On Android,** tap the four corners of the screen in order, clockwise from the top left, with no more than three seconds between one tap and the next.

If that is not enough:

- **Windows:** press **Ctrl+Alt+Del** and open **Task Manager**. That brings the screen back too.
- **Mac:** hold down **Cmd** and **Option** for three seconds.
- **Linux:** press **Ctrl+Alt+F3**, log in, run `pkill -f fake-broken-screen`, then go back with **Ctrl+Alt+F1** or **F2**.
- **Android:** hold down the volume down button for five seconds. Or open the notification called **FBS** and tap **Turn off**. Or restart the phone in safe mode, where the app does not run.

## Before you use it with a child

- **Say straight away that it is not their fault.** Children may think they broke it.
- **It buys time, it does not change habits.** Bring the screen back with a rule, or set time limits with a tool such as [Microsoft Family Safety](https://www.microsoft.com/en-us/microsoft-365/family-safety).
- **Do not use it with anyone who has photosensitive epilepsy.** The effect is designed to stay below three flashes a second over large areas, but nobody has certified it.
- **Do not use it on a phone that your child may need to call for help.** While the screen is broken, the phone can only answer calls and make emergency calls from the lock screen.

## What it does to your device

- It needs no administrator rights and no internet connection. The Android app does not even have the permission to go online.
- It does not change your files or drivers. The picture of the desktop is never sent anywhere, and it stays in memory. Only a Mac that already allows Terminal to record the screen puts it in a temporary file, deleted at once.
- The Android app does not see your screen: it only draws on top of it.
- **Turn on** makes it start with the computer, and **Turn off** removes everything it created:
  - Windows: `%LOCALAPPDATA%\FakeBrokenScreen` and one start-up entry;
  - Mac: `~/Library/Application Support/FakeBrokenScreen` and one file in `~/Library/LaunchAgents`;
  - Linux: `~/.local/share/fake-broken-screen` and one file in `~/.config/autostart`.
- It reads the keyboard only while the screen is broken, to recognise the secret word. Nothing is recorded.
- The sign-in screen stays normal, because the system does not let programs draw there. On Android the same goes for the notifications and the Settings app.
- An antivirus may be suspicious of a home-made program that covers the screen and ignores the keyboard. All the source code is here, so you can check it.

Use it only on your own devices, or with the owner's permission.

## How it works

- **Windows:** the `.bat` file is a menu and a C# program in one. The menu builds the program with the compiler of .NET Framework 4, which is already part of Windows, so there is nothing else to download.
- **Mac:** the `.command` file is a menu and a JavaScript program in one, run by `osascript`, which is part of macOS.
- **Linux:** the `.py` file is a Python program that draws with GTK 3.
- **Android:** the `.apk` file is a small Kotlin app. Its source code is in [android](android); `./gradlew assembleRelease` builds it.

## Add a language

**Windows**, in `fake-broken-screen.bat`:

1. Copy a block from the TRANSLATIONS section and translate it.
2. Add it to the list under `:language` and to the defaults just above it.
3. Add its secret word to `ExitWords`, using only the letters A-Z.

Keep the file in UTF-8 without BOM and with Windows line endings (CRLF).

**Mac**, in `fake-broken-screen.command`: copy a `text_` block, translate it, add its code to `LANGUAGES` and its word to `EXIT_WORDS`.

**Linux**, in `fake-broken-screen.py`: copy a block of `TEXTS`, translate it and add its word to `EXIT_WORDS`.

**Android**, in `android/app/src/main`: translate `res/values/strings.xml` into a new `values-` folder and add the language to `Settings.kt`.

## License

[MIT](LICENSE)
