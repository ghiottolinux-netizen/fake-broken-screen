# Fake Broken Screen

**Makes a PC look like its graphics card is dying, until you type a secret word.** For Windows and Linux.

[Leggi in italiano](README.it.md)

![A desktop breaking down: coloured lines, misplaced blocks, static, then a black screen](preview.gif)

"Sorry, the computer is broken." This is for parents who want to give a child a break from the PC without turning it into a fight.

It takes a picture of your real desktop and breaks it live. The keyboard stops answering, the mouse pointer turns into a square of static, and now and then the screen goes black. Type the secret word and everything is back to normal.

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

## Bring the screen back

Type the word for your language, even if you cannot see the letters. The PC stays normal until the next sign-in or unlock.

| English | Italiano | Español | Français | Deutsch | Português |
|---|---|---|---|---|---|
| `repair` | `ripara` | `repara` | `repare` | `repariere` | `conserta` |

Every word works in every language. If you forget it:

- **Windows:** press **Ctrl+Alt+Del** and open **Task Manager**. That brings the screen back too.
- **Linux:** press **Ctrl+Alt+F3**, log in, run `pkill -f fake-broken-screen`, then go back with **Ctrl+Alt+F1** or **F2**.

## Before you use it with a child

- **Say straight away that it is not their fault.** Children may think they broke it.
- **It buys time, it does not change habits.** Bring the PC back with a rule, or set time limits with a tool such as [Microsoft Family Safety](https://www.microsoft.com/en-us/microsoft-365/family-safety).
- **Do not use it with anyone who has photosensitive epilepsy.** The effect is designed to stay below three flashes a second over large areas, but nobody has certified it.

## What it does to your PC

- It runs on Windows 10 and 11 and on Linux, with no installation, no administrator rights and no internet connection.
- It does not change your files or drivers. The picture of the desktop stays in memory: it is never saved or sent.
- **Turn on** creates one folder and one entry among the programs that start with the PC. **Turn off** deletes them. The folder is `%LOCALAPPDATA%\FakeBrokenScreen` on Windows and `~/.local/share/fake-broken-screen` on Linux.
- It reads the keyboard only while the screen is broken, to recognise the secret word. Nothing is recorded.
- The sign-in screen stays normal, because the system does not let programs draw there.
- An antivirus may be suspicious of a home-made program that covers the screen and ignores the keyboard. All the source code is in that one file, so you can check it.

Use it only on your own computer, or with the owner's permission.

## How it works

- **Windows:** the `.bat` file is a menu and a C# program in one. The menu builds the program with the compiler of .NET Framework 4, which is already part of Windows, so there is nothing else to download.
- **Linux:** the `.py` file is a Python program that draws with GTK 3.

## Add a language

**Windows**, in `fake-broken-screen.bat`:

1. Copy a block from the TRANSLATIONS section and translate it.
2. Add it to the list under `:language` and to the defaults just above it.
3. Add its secret word to `ExitWords`, using only the letters A-Z.

Keep the file in UTF-8 without BOM and with Windows line endings (CRLF).

**Linux**, in `fake-broken-screen.py`: copy a block of `TEXTS`, translate it and add its word to `EXIT_WORDS`.

## License

[MIT](LICENSE)
