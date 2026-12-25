#!/usr/bin/env python3
"""
FAKE BROKEN SCREEN for Linux - makes a PC look like its graphics card is dying

Run it in a terminal of your desktop:   python3 fake-broken-screen.py

To bring the screen back, type the word shown in the menu: "repair" works in
every language. Emergency exit: Ctrl+Alt+F3, log in, then run
    pkill -f fake-broken-screen

It does not change your files or settings. It takes a picture of the desktop,
keeps it in memory only, and shows it full screen, "broken".
"Turn on" copies this file to ~/.local/share/fake-broken-screen and adds it to the
programs that start with your desktop. "Turn off" removes everything.

Needs only Python 3 and GTK 3, which most desktops already have. License: MIT
"""

import fcntl
import os
import random
import shutil
import signal
import subprocess
import sys
import time

# ------------------------------------------------------------------ settings

# Typing any of these words brings the screen back, whatever the language. A-Z only.
EXIT_WORDS = ("REPAIR", "RIPARA", "REPARA", "REPARE", "REPARIERE", "CONSERTA")

DELAY_LOGIN = 8         # seconds of normal desktop after logging in...
DELAY_UNLOCK = 3        # ...and after unlocking the screen
TRIAL_SECONDS = 45

NAME = "fake-broken-screen"

# ------------------------------------------------------------------ translations
#
# To add a language: copy a block and translate it. Its "word" must also be in
# EXIT_WORDS above, and in the ExitWords of the Windows version.

TEXTS = {
    "en": {
        "language": "English",
        "word": "repair",
        "title": "FAKE BROKEN SCREEN",
        "try": "Try it        lasts 45 seconds, then ends by itself",
        "on": "Turn on       the screen breaks every time you log in or unlock it",
        "off": "Turn off      stops it and removes everything",
        "exit": "Exit",
        "lang": "Language",
        "back": "To bring the screen back, type (even if you cannot see the letters):",
        "help": "Emergency exit: Ctrl+Alt+F3, log in, then: pkill -f fake-broken-screen",
        "ask": "Number, then Enter: ",
        "on1": "It is on: a few seconds after your next login, the screen breaks.",
        "on2": "To see it now, lock the screen and unlock it.",
        "off1": "It is off: nothing is left on this PC except this file.",
        "error": "Something went wrong. Copy the lines above and report them on the GitHub page.",
        "gtk": "GTK 3 for Python is missing. Install it with one of these commands:",
        "desktop": "Run this from your desktop, not from a text console or over SSH.",
        "key": "Press Enter to continue.",
    },
    "it": {
        "language": "Italiano",
        "word": "ripara",
        "title": "SCHERMO GUASTO",
        "try": "Prova         dura 45 secondi, poi si chiude da sola",
        "on": "Attiva        lo schermo si guasta ogni volta che accedi o lo sblocchi",
        "off": "Disattiva     spegne e cancella tutto",
        "exit": "Esci",
        "lang": "Lingua",
        "back": "Per far tornare normale lo schermo scrivi (anche se non vedi le lettere):",
        "help": "Uscita di emergenza: Ctrl+Alt+F3, accedi e scrivi: pkill -f fake-broken-screen",
        "ask": "Numero e Invio: ",
        "on1": "Attivato: dal prossimo accesso lo schermo si guasta dopo qualche secondo.",
        "on2": "Per vederlo subito blocca lo schermo e sbloccalo.",
        "off1": "Disattivato: sul PC non resta nulla, a parte questo file.",
        "error": "Qualcosa non ha funzionato. Copia le righe qui sopra e segnalale sulla pagina GitHub.",
        "gtk": "Manca GTK 3 per Python. Installalo con uno di questi comandi:",
        "desktop": "Avvialo dal desktop, non da una console di testo o via SSH.",
        "key": "Premi Invio per continuare.",
    },
    "es": {
        "language": "Español",
        "word": "repara",
        "title": "PANTALLA AVERIADA",
        "try": "Probar        dura 45 segundos y termina sola",
        "on": "Activar       la pantalla se avería cada vez que inicias sesión o la desbloqueas",
        "off": "Desactivar    lo detiene y lo borra todo",
        "exit": "Salir",
        "lang": "Idioma",
        "back": "Para recuperar la pantalla escribe (aunque no veas las letras):",
        "help": "Salida de emergencia: Ctrl+Alt+F3, inicia sesión y escribe: pkill -f fake-broken-screen",
        "ask": "Número e Intro: ",
        "on1": "Activado: la próxima vez que inicies sesión, la pantalla se averiará en unos segundos.",
        "on2": "Para verlo ahora, bloquea la pantalla y desbloquéala.",
        "off1": "Desactivado: en el PC no queda nada, salvo este archivo.",
        "error": "Algo ha fallado. Copia las líneas de arriba e infórmanos en la página de GitHub.",
        "gtk": "Falta GTK 3 para Python. Instálalo con uno de estos comandos:",
        "desktop": "Ejecútalo desde el escritorio, no desde una consola de texto ni por SSH.",
        "key": "Pulsa Intro para continuar.",
    },
    "fr": {
        "language": "Français",
        "word": "repare",
        "title": "ÉCRAN EN PANNE",
        "try": "Essayer       dure 45 secondes, puis s'arrête tout seul",
        "on": "Activer       l'écran tombe en panne à chaque connexion ou déverrouillage",
        "off": "Désactiver    arrête et supprime tout",
        "exit": "Quitter",
        "lang": "Langue",
        "back": "Pour rétablir l'écran, tapez (même sans voir les lettres) :",
        "help": "Sortie de secours : Ctrl+Alt+F3, connectez-vous et tapez : pkill -f fake-broken-screen",
        "ask": "Numéro, puis Entrée : ",
        "on1": "Activé : quelques secondes après la prochaine connexion, l'écran tombera en panne.",
        "on2": "Pour le voir tout de suite, verrouillez l'écran et déverrouillez-le.",
        "off1": "Désactivé : il ne reste rien sur ce PC, à part ce fichier.",
        "error": "Un problème est survenu. Copiez les lignes ci-dessus et signalez-les sur la page GitHub.",
        "gtk": "GTK 3 pour Python est introuvable. Installez-le avec une de ces commandes :",
        "desktop": "Lancez-le depuis le bureau, pas depuis une console texte ni par SSH.",
        "key": "Appuyez sur Entrée pour continuer.",
    },
    "de": {
        "language": "Deutsch",
        "word": "repariere",
        "title": "KAPUTTER BILDSCHIRM",
        "try": "Testen        dauert 45 Sekunden und endet dann von selbst",
        "on": "Einschalten   der Bildschirm geht bei jeder Anmeldung und Entsperrung kaputt",
        "off": "Ausschalten   beendet und entfernt alles",
        "exit": "Beenden",
        "lang": "Sprache",
        "back": "Um den Bildschirm zurückzuholen, tippen Sie (auch ohne die Buchstaben zu sehen):",
        "help": "Notausgang: Strg+Alt+F3, anmelden, dann: pkill -f fake-broken-screen",
        "ask": "Nummer, dann Eingabetaste: ",
        "on1": "Eingeschaltet: Wenige Sekunden nach der nächsten Anmeldung geht der Bildschirm kaputt.",
        "on2": "Sofort ansehen: Bildschirm sperren und wieder entsperren.",
        "off1": "Ausgeschaltet: Auf dem PC bleibt nichts zurück, außer dieser Datei.",
        "error": "Etwas hat nicht geklappt. Kopieren Sie die Zeilen oben und melden Sie sie auf der GitHub-Seite.",
        "gtk": "GTK 3 für Python fehlt. Installieren Sie es mit einem dieser Befehle:",
        "desktop": "Bitte vom Desktop aus starten, nicht aus einer Textkonsole oder über SSH.",
        "key": "Weiter mit der Eingabetaste.",
    },
    "pt": {
        "language": "Português",
        "word": "conserta",
        "title": "TELA QUEBRADA",
        "try": "Testar        dura 45 segundos e termina sozinho",
        "on": "Ativar        a tela quebra toda vez que você entra ou a desbloqueia",
        "off": "Desativar     para e remove tudo",
        "exit": "Sair",
        "lang": "Idioma",
        "back": "Para a tela voltar ao normal, digite (mesmo sem ver as letras):",
        "help": "Saída de emergência: Ctrl+Alt+F3, entre e digite: pkill -f fake-broken-screen",
        "ask": "Número e Enter: ",
        "on1": "Ativado: alguns segundos depois de você entrar de novo, a tela quebra.",
        "on2": "Para ver agora, bloqueie a tela e desbloqueie.",
        "off1": "Desativado: não sobra nada no PC, além deste arquivo.",
        "error": "Algo deu errado. Copie as linhas acima e avise na página do GitHub.",
        "gtk": "Falta o GTK 3 para Python. Instale com um destes comandos:",
        "desktop": "Execute a partir da área de trabalho, não de um console de texto nem por SSH.",
        "key": "Pressione Enter para continuar.",
    },
}

INSTALL_GTK = """
    Debian, Ubuntu, Mint    sudo apt install python3-gi gir1.2-gtk-3.0
    Fedora                  sudo dnf install python3-gobject gtk3
    Arch, Manjaro           sudo pacman -S python-gobject gtk3
    openSUSE                sudo zypper install python3-gobject typelib-1_0-Gtk-3_0
"""

# ------------------------------------------------------------------ files

DATA = os.path.join(os.environ.get("XDG_DATA_HOME") or os.path.expanduser("~/.local/share"), NAME)
CONFIG = os.environ.get("XDG_CONFIG_HOME") or os.path.expanduser("~/.config")
COPY = os.path.join(DATA, NAME + ".py")
AUTOSTART = os.path.join(CONFIG, "autostart", NAME + ".desktop")
# GNOME asks once whether the program may block the system shortcuts, and remembers
# the answer only for programs that have an entry like this one.
ENTRY = os.path.join(os.path.dirname(DATA), "applications", NAME + ".desktop")
LOCK = os.path.join(os.environ.get("XDG_RUNTIME_DIR") or DATA, NAME + ".lock")


def find_python():
    """The Python that has GTK: often the one of the system, not the first in the PATH."""
    test = "import gi; gi.require_version('Gtk', '3.0'); from gi.repository import Gtk, GdkPixbuf"
    seen = []
    for path in ("/usr/bin/python3", sys.executable) + tuple(
            "/usr/bin/python3.%d" % n for n in range(20, 5, -1)):
        if path and path not in seen and os.path.exists(path):
            seen.append(path)
            if subprocess.call([path, "-c", test], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL) == 0:
                return path
    return None


def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)


def start_waiting(python):
    subprocess.Popen([python, COPY, "--wait"], start_new_session=True, stdin=subprocess.DEVNULL,
                     stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, cwd="/")


def stop_waiting():
    """Ends the copy that waits in the background, if there is one."""
    try:
        with open(LOCK) as f:
            pid = int(f.read())
        for _ in range(30):
            with open("/proc/%d/cmdline" % pid, "rb") as f:
                if NAME.encode() not in f.read():
                    return
            os.kill(pid, signal.SIGTERM)
            time.sleep(0.1)
    except (OSError, ValueError):
        pass


def turn_on(python):
    stop_waiting()
    os.makedirs(DATA, exist_ok=True)
    if os.path.abspath(__file__) != COPY:
        shutil.copyfile(os.path.abspath(__file__), COPY)
    entry = ("[Desktop Entry]\nType=Application\nName=Fake Broken Screen\n"
             "Exec=\"%s\" \"%s\" %s\nNoDisplay=true\nTerminal=false\n")
    write(ENTRY, entry % (python, COPY, "--try"))
    write(AUTOSTART, entry % (python, COPY, "--login"))
    start_waiting(python)


def turn_off():
    stop_waiting()
    for path in (AUTOSTART, ENTRY, LOCK):
        if os.path.exists(path):
            os.remove(path)
    shutil.rmtree(DATA, ignore_errors=True)


# ------------------------------------------------------------------ menu

def clear():
    if sys.stdout.isatty():
        print("\033[2J\033[H", end="")


def system_language():
    for name in ("LC_ALL", "LC_MESSAGES", "LANG"):
        code = os.environ.get(name, "")[:2].lower()
        if code:
            return code if code in TEXTS else "en"
    return "en"


def choose_language():
    codes = list(TEXTS)
    default = system_language()
    while True:
        clear()
        print("\n  FAKE BROKEN SCREEN 1.0\n")
        for i, code in enumerate(codes, 1):
            print("  %d = %s" % (i, TEXTS[code]["language"]))
        answer = input("\n  1-%d, Enter = %s: " % (len(codes), TEXTS[default]["language"])).strip()
        if not answer:
            return TEXTS[default]
        if answer.isdigit() and 1 <= int(answer) <= len(codes):
            return TEXTS[codes[int(answer) - 1]]


def menu():
    t = choose_language()
    while True:
        clear()
        print("\n  %s\n" % t["title"])
        for i, key in enumerate(("try", "on", "off", "exit", "lang"), 1):
            print("  %d = %s" % (i, t[key]))
        print("\n  %s  %s\n  %s\n" % (t["back"], t["word"], t["help"]))
        answer = input("  " + t["ask"]).strip()
        if answer == "4":
            return
        if answer == "5":
            t = choose_language()
            continue
        if answer not in ("1", "2", "3"):
            continue
        print()
        if answer == "3":
            turn_off()
            print("  " + t["off1"])
        elif not (os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY")):
            print("  " + t["desktop"])
        else:
            python = find_python()
            if not python:
                print("  " + t["gtk"] + "\n" + INSTALL_GTK)
            elif answer == "1":
                if subprocess.call([python, os.path.abspath(__file__), "--try"]) == 0:
                    continue
                print("\n  " + t["error"])
            else:
                turn_on(python)
                print("  %s\n  %s\n  %s  %s" % (t["on1"], t["on2"], t["back"], t["word"]))
        input("\n  " + t["key"])


# ------------------------------------------------------------------ the effect
#
# GTK is loaded only here, in the process that breaks the screen: if anything goes
# wrong that process ends, and the screen is back to normal.

def run(mode):
    # One picture point = one screen point, also on high-density displays.
    os.environ["GDK_SCALE"] = "1"
    os.environ["GDK_DPI_SCALE"] = "1"
    os.environ["NO_AT_BRIDGE"] = "1"        # silences a harmless warning

    import gi
    gi.require_version("Gtk", "3.0")
    gi.require_version("Gdk", "3.0")
    from gi.repository import Gdk, GdkPixbuf, Gio, GLib, Gtk

    GLib.set_prgname(NAME)
    NEAREST = GdkPixbuf.InterpType.NEAREST
    Pixbuf = GdkPixbuf.Pixbuf
    ok, _ = Gtk.init_check([])
    if not ok:
        sys.exit("No desktop found.")
    wayland = "Wayland" in type(Gdk.Display.get_default()).__name__

    # -------------------------------------------------------------- pictures

    def blank(w, h, color=0x000000ff):
        p = Pixbuf.new(GdkPixbuf.Colorspace.RGB, True, 8, w, h)
        p.fill(color)
        return p

    def from_bytes(data, w, h):
        return Pixbuf.new_from_bytes(GLib.Bytes.new(bytes(data)), GdkPixbuf.Colorspace.RGB, True, 8, w, h, w * 4)

    def rect(p, x, y, w, h, color):
        x2, y2 = min(p.get_width(), x + w), min(p.get_height(), y + h)
        x, y = max(0, x), max(0, y)
        if x2 > x and y2 > y:
            p.new_subpixbuf(x, y, x2 - x, y2 - y).fill(color)

    def cover(p, w, h):
        """Scales and crops a picture so that it fills w x h."""
        k = max(w / p.get_width(), h / p.get_height())
        sw, sh = max(w, round(p.get_width() * k)), max(h, round(p.get_height() * k))
        if (sw, sh) != (p.get_width(), p.get_height()):
            p = p.scale_simple(sw, sh, GdkPixbuf.InterpType.BILINEAR)
        return p.new_subpixbuf((sw - w) // 2, (sh - h) // 2, w, h)

    def load(data):
        loader = GdkPixbuf.PixbufLoader()
        loader.write(data)
        loader.close()
        return loader.get_pixbuf()

    def wallpaper():
        source = Gio.SettingsSchemaSource.get_default()
        if source and source.lookup("org.gnome.desktop.background", True):
            settings = Gio.Settings.new("org.gnome.desktop.background")
            keys = ["picture-uri"]
            if source.lookup("org.gnome.desktop.interface", True).has_key("color-scheme"):
                if "dark" in Gio.Settings.new("org.gnome.desktop.interface").get_string("color-scheme"):
                    keys.insert(0, "picture-uri-dark")
            for key in keys:
                if settings.props.settings_schema.has_key(key):
                    path = Gio.File.new_for_uri(settings.get_string(key)).get_path()
                    if path and os.path.exists(path):
                        return Pixbuf.new_from_file(path)
        return None

    def photograph():
        """A picture of the whole desktop. On Wayland a program may not take one by
        itself: the desktop's own tool is used if there is one, or else the wallpaper."""
        if not wayland:
            root = Gdk.get_default_root_window()
            return Gdk.pixbuf_get_from_window(root, 0, 0, root.get_width(), root.get_height()), True
        try:
            if shutil.which("grim"):
                return load(subprocess.check_output(["grim", "-"], stderr=subprocess.DEVNULL, timeout=8)), True
            if shutil.which("spectacle"):
                path = os.path.join(os.environ.get("XDG_RUNTIME_DIR", "/tmp"), NAME + ".png")
                try:
                    subprocess.call(["spectacle", "-b", "-n", "-f", "-o", path],
                                    stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=8)
                    return Pixbuf.new_from_file(path), True
                finally:
                    if os.path.exists(path):
                        os.remove(path)
        except (GLib.Error, OSError, subprocess.SubprocessError):
            pass
        try:
            return wallpaper(), False
        except GLib.Error:
            return None, False

    def shots(places):
        """One picture for each monitor."""
        picture, whole = photograph()
        right = max(p.x + p.width for p in places)
        bottom = max(p.y + p.height for p in places)
        result = []
        for p in places:
            if picture is None:
                shot = blank(p.width, p.height, 0x18305cff)
            elif not whole:
                shot = cover(picture, p.width, p.height)
            else:
                k = picture.get_width() / right if wayland else 1
                part = picture.new_subpixbuf(
                    int(p.x * k), int(p.y * k),
                    min(int(p.width * k), picture.get_width() - int(p.x * k)),
                    min(int(p.height * k), picture.get_height() - int(p.y * k)))
                shot = cover(part, p.width, p.height)
            result.append(shot.copy() if shot.get_has_alpha() else shot.add_alpha(False, 0, 0, 0))
        return result, whole and picture is not None

    # -------------------------------------------------------------- the fault itself
    #
    # Safety rule: large areas change about twice a second at most, to stay well away
    # from the three flashes a second that can trigger photosensitive seizures.

    # Where the letters are on most keyboards, for layouts that have no Latin letters at all.
    QWERTY = dict(zip(list(range(24, 34)) + list(range(38, 47)) + list(range(52, 59)), "QWERTYUIOPASDFGHJKLZXCVBNM"))

    INKS = (0xff00d6, 0x00ff62, 0x00e8ff, 0xffffff, 0x463cff, 0x000000, 0xffe600)
    FIRST_BLACKOUT = 6.2

    class Glitch:
        def __init__(self, shot, seed, monitor, whole):
            self.W, self.H = shot.get_width(), shot.get_height()
            self.scale = max(0.6, self.H / 1080)
            self.cell = max(16, round(32 * self.scale))
            self.random = random.Random(seed + 7919 * monitor)
            self.blackouts = random.Random(seed)    # the same on every monitor: they go black together
            self.shot = shot
            self.wrong = self.scramble(shot)
            self.canvas = blank(self.W, self.H)
            self.noise = self.create_noise()
            self.patterns = [self.create_pattern(i) for i in range(4)]
            self.tints = blank(16, 16, 0xd600beff), blank(16, 16, 0x00dc78ff)
            self.black = self.failed = False
            self.now = self.next_step = self.blackout_end = 0
            # With only the wallpaper, go black at once: panels and icons must not just vanish.
            self.next_blackout = FIRST_BLACKOUT if whole else 0
            self.shake = 0
            self.create_lines()
            self.patches = [[3.0 + 0.6 * i if i < 5 else FIRST_BLACKOUT, self.patch()] for i in range(9)]
            self.shuffle()
            self.compose()

        def S(self, v):
            return max(1, round(v * self.scale))

        # ---- timeline: 0-2 s normal, then lines and patches, black at 6 s, then full failure

        def advance(self, t):
            """Moves on to time t. Returns True if the picture has changed."""
            self.now = t
            r = self.random
            if self.black:
                if t < self.blackout_end:
                    return False
                self.black, self.failed = False, True
                self.shuffle()
                self.next_step = t + 0.6
            elif t >= self.next_blackout:
                self.black = True
                self.blackout_end = t + 0.8 + self.blackouts.random()
                self.next_blackout = self.blackout_end + 13 + self.blackouts.random() * 14
                return True
            elif t >= self.next_step:
                self.worsen()
                self.next_step = t + 0.45 + r.random() * 0.45
            else:
                return False
            self.compose()
            return True

        # Small change: one or two areas, the rest stays still.
        def worsen(self):
            r = self.random
            self.shake = r.randint(-self.S(9), self.S(9)) if r.random() < 0.3 else 0
            r.choice(self.patches)[1] = self.patch()
            if self.failed and r.random() < 0.6:
                r.choice(self.patches)[1] = self.patch()
            self.bands[r.randrange(len(self.bands))] = self.band()

        # Big change: only after the screen has been black.
        def shuffle(self):
            r, W, H = self.random, self.W, self.H
            for p in self.patches:
                p[1] = self.patch()
            self.bands = [self.band() for _ in range(7)]
            self.slanted = r.randrange(H * 35 // 100, H * 66 // 100), H * r.randrange(16, 25) // 100
            self.slant = r.choice((-1, 1)) * self.S(r.randrange(5, 9))
            self.tint = W * r.randrange(26, 44) // 100, W * r.randrange(52, 66) // 100
            self.dots = self.area(20, 34, 26, 48), self.area(16, 30, 18, 34)
            self.snow = r.randrange(H * 5 // 100, H * 30 // 100), self.S(r.randrange(26, 52))

        def area(self, w0, w1, h0, h1):
            r, c = self.random, self.cell
            w = self.W * r.randrange(w0, w1) // 100 // c * c
            h = self.H * r.randrange(h0, h1) // 100 // c * c
            return r.randrange(0, (self.W - w) // c) * c, r.randrange(0, (self.H - h) // c) * c, w, h

        # ---- damaged areas

        # A patch is a group of rows of small squares taken from another part of the screen.
        def patch(self):
            r, c, W, H = self.random, self.cell, self.W, self.H
            length = r.randrange(5, 16)
            x, y = r.randrange(-2, W // c - 4), r.randrange(0, H // c - 2)
            jump_x, jump_y = r.randrange(-W // 2, W // 2), r.randrange(-H // 2, H // 2)
            kind, pattern, runs = r.randrange(4), r.randrange(4), []
            for i in range(r.randrange(3, 11)):
                if r.random() < 0.12:
                    continue
                x0 = max(0, (x + r.randrange(-2, 3)) * c)
                x1 = min(W, x0 + max(2, length + r.randrange(-4, 5)) * c)
                y0, y1 = (y + i) * c, min(H, (y + i + 1) * c)
                if x1 <= x0 or y1 <= y0:
                    continue
                w, h = x1 - x0, y1 - y0
                runs.append((x0, y0, w, h, max(0, min(x0 + jump_x, W - w)), max(0, min(y0 + jump_y, H - h)),
                             r.randrange(4) if r.random() < 0.2 else kind, pattern))
            return runs

        def band(self):
            r = self.random
            return (r.randrange(self.H), self.S(r.randrange(5, 58)),
                    r.choice((-1, 1)) * self.S(r.randrange(14, 190)), r.random() < 0.4)

        # Fixed vertical lines, plus a dense area that looks like a barcode.
        def create_lines(self):
            r, W = self.random, self.W
            self.lines = [(1.8 + 0.4 * i, r.randrange(W), self.S(r.randrange(1, 4)), r.choice(INKS))
                          for i in range(11)]
            x = W * r.randrange(12, 76) // 100
            end = x + W * r.randrange(7, 12) // 100
            while x < end:
                w = self.S(r.randrange(1, 7))
                self.lines.append((5.0, x, w, r.choice(INKS)))
                x += w + self.S(r.randrange(0, 8))

        # ---- composition: redone only when something changes

        def compose(self):
            c, W, H = self.canvas, self.W, self.H
            self.shot.copy_area(0, 0, W, H, c, 0, 0)
            if self.failed:
                top, height = self.slanted
                step = self.S(3)
                for i, y in enumerate(range(top, min(H, top + height), step)):
                    self.slide(self.shot, y, step, i * self.slant)
            runs = [run for born, patch in self.patches if self.now >= born for run in patch]
            for x, y, w, h, sx, sy, kind, _ in runs:
                if kind == 3:
                    rect(c, x, y, w, h, 0x000000ff)
                else:
                    (self.wrong if kind else self.shot).copy_area(sx, sy, w, h, c, x, y)
            for y, h, shift, wrong in self.bands if self.failed else self.bands[:1] if self.shake else ():
                self.slide(self.wrong if wrong else self.shot, y, h, shift)
            for x, y, w, h, _, _, kind, pattern in runs:
                if kind >= 2:
                    self.stamp(pattern, x, y, w, h)
            if self.failed:
                left, right = self.tint
                self.tints[0].composite(c, 0, 0, left, H, 0, 0, W / 16, H / 16, NEAREST, 58)
                self.tints[1].composite(c, right, 0, W - right, H, 0, 0, W / 16, H / 16, NEAREST, 40)
                for i, (x, y, w, h) in enumerate(self.dots):
                    for row in range(y, y + h, self.cell):
                        self.stamp(i, x, row, w, self.cell)
            for born, x, w, ink in self.lines:
                if self.now >= born:
                    rect(c, x, 0, w, H, ink << 8 | 0xff)

        # A horizontal strip moved sideways: what leaves one edge comes back from the other.
        def slide(self, source, y, h, shift):
            h = min(h, self.H - y)
            if h > 0:
                shift %= self.W
                source.copy_area(0, y, self.W - shift, h, self.canvas, shift, y)
                if shift:
                    source.copy_area(self.W - shift, y, shift, h, self.canvas, 0, y)

        def stamp(self, pattern, x, y, w, h):
            h = min(h, self.H - y)
            self.patterns[pattern].composite(self.canvas, x, y, w, h, 0, y, 1, 1, NEAREST, 255)

        # ---- raw material

        # The same picture with its colours scrambled.
        def scramble(self, shot):
            data = shot.read_pixel_bytes().get_data()
            red, green, blue = data[0::4], data[1::4], data[2::4]
            out = bytearray(b"\xff") * len(data)
            out[0::4] = green.translate(bytes(v & 0xE0 | 0x0C for v in range(256)))
            out[1::4] = blue.translate(bytes((v ^ 0x38) & 0xC0 | 0x18 for v in range(256)))
            out[2::4] = red.translate(bytes(v & 0xE0 | 0x1C for v in range(256)))
            return from_bytes(out, self.W, self.H)

        # Fine-grained static, a little larger than needed: every frame shows a different part of it.
        def create_noise(self):
            grain = max(1, round(self.scale))
            w, h = self.W // grain + 200, self.S(180) // grain
            grey = os.urandom(w * h)
            out = bytearray(b"\xff") * (w * h * 4)
            out[0::4] = out[1::4] = out[2::4] = grey
            for i in self.random.sample(range(w * h), w * h // 12):
                out[i * 4:i * 4 + 3] = bytes((grey[i], grey[i - 1], grey[i - 2]))
            p = from_bytes(out, w, h)
            return p if grain == 1 else p.scale_simple(w * grain, h * grain, NEAREST)

        def static(self):
            _, h = self.snow
            return self.noise.new_subpixbuf(self.random.randrange(self.noise.get_width() - self.W + 1),
                                            self.random.randrange(self.noise.get_height() - h + 1), self.W, h)

        # Small coloured dashes at regular intervals: the classic sign of failing video memory.
        def create_pattern(self, i):
            c = self.cell
            u, thin = max(2, c // 8), max(2, c // 8) // 2 + 1
            p = blank(self.W, c, 0x00000000)
            for x in range(0, self.W, c * 2):
                if i == 0:
                    for n, ink in enumerate((0xff00ffff, 0x00ff00ff) * 2):
                        rect(p, x + (0, 8, 4, 12)[n] * u, n * 2 * u, u * 2, thin, ink)
                elif i == 1:
                    for n in range(0, 16, 4):
                        rect(p, x + n * u, 0, thin, u * 2, 0x00ffffff)
                        rect(p, x + (n + 2) * u, u * 4, thin, u * 3, 0x000000ff)
                elif i == 2:
                    for n in range(0, 16, 2):
                        rect(p, x + n * u, 0, u, c, 0x000000aa)
                    rect(p, x + u * 3, u, u, u * 2, 0xffff00ff)
                    rect(p, x + u * 11, u * 5, u, u * 2, 0xff1493ff)
                else:
                    for m in range(0, 8, 2):
                        for n in range(m // 2 % 2 * 2, 16, 4):
                            rect(p, x + n * u, m * u, u * 2, u * 2, 0x3c00c896)
                    rect(p, x + u * 6, u * 3, u * 3, thin, 0xffffffff)
            return p

        # The mouse pointer breaks too: it becomes a square of static that still follows the hand.
        def pointer(self):
            side = self.S(32)
            u, p = max(2, side // 8), blank(side, side, 0x00000000)
            for y in range(0, side, u):
                for x in range(0, side, u):
                    if self.random.randrange(5):
                        rect(p, x, y, u, u, self.random.choice(INKS) << 8 | 0xff)
            return Gdk.Cursor.new_from_pixbuf(Gdk.Display.get_default(), p, side // 2, side // 2)

    # -------------------------------------------------------------- one window for each monitor

    class GlitchWindow(Gtk.Window):
        def __init__(self, place, monitor, glitch):
            # X11: outside the window manager's control. Wayland: an ordinary full-screen window.
            Gtk.Window.__init__(self, type=Gtk.WindowType.TOPLEVEL if wayland else Gtk.WindowType.POPUP)
            self.glitch, self.cursor = glitch, None
            self.set_title(" ")
            self.set_decorated(False)
            self.set_default_size(place.width, place.height)
            self.connect("delete-event", lambda *_: True)       # Alt+F4 does not close it
            self.layers = Gtk.Layout()
            self.layers.set_size_request(place.width, place.height)
            self.base, self.static = Gtk.Image(), Gtk.Image()
            self.layers.put(self.base, 0, 0)
            self.layers.put(self.static, 0, 0)
            self.add(self.layers)
            self.refresh()
            self.layers.show()
            self.base.show()
            if wayland:
                self.fullscreen_on_monitor(Gdk.Screen.get_default(), monitor)
            else:
                self.move(place.x, place.y)
                self.resize(place.width, place.height)
            self.show()

        def refresh(self):
            self.base.set_from_pixbuf(self.glitch.canvas)
            self.layers.move(self.base, self.glitch.shake, 0)
            if self.glitch.failed:
                self.layers.move(self.static, 0, self.glitch.snow[0])

        def advance(self, t):
            g = self.glitch
            if g.advance(t):
                self.layers.set_visible(not g.black)
                if not g.black:
                    self.refresh()
            if g.failed and not g.black:
                self.static.set_from_pixbuf(g.static())
                self.static.show()
            if t > 2.2 and not self.cursor:
                self.cursor = g.pointer()
                self.get_window().set_cursor(self.cursor)
                return True         # the pointer has just changed
            return False

    # -------------------------------------------------------------- decides when to break the screen and when to repair it

    class Director:
        def __init__(self):
            self.windows, self.typed, self.due = [], "", None
            self.seat = Gdk.Display.get_default().get_default_seat()
            if mode == "--try":
                self.break_screen()
            elif mode == "--login":
                self.due = time.monotonic() + DELAY_LOGIN
            GLib.timeout_add(500, self.check)

        def unlocked(self):
            if not self.windows:
                self.due = time.monotonic() + DELAY_UNLOCK

        def check(self):
            if self.due and time.monotonic() >= self.due and not self.windows:
                self.due = None
                self.break_screen()
            return True

        def break_screen(self):
            display = Gdk.Display.get_default()
            places = [display.get_monitor(i).get_geometry() for i in range(display.get_n_monitors())]
            seed = random.randrange(1 << 30)
            pictures, whole = shots(places)
            for i, place in enumerate(places):
                w = GlitchWindow(place, i, Glitch(pictures[i], seed, i, whole))
                w.connect("key-press-event", self.key)
                self.windows.append(w)
            self.typed, self.frames, self.grabbed = "", 0, False
            self.start = time.monotonic()
            self.stay_in_front()
            GLib.timeout_add(80, self.frame, priority=GLib.PRIORITY_LOW)     # drawing comes first

        def frame(self):
            t = time.monotonic() - self.start
            if self.word_typed() or (mode == "--try" and t > TRIAL_SECONDS):
                return self.repair()
            changed = [w.advance(t) for w in self.windows]
            self.frames += 1
            if self.frames % 6 == 0 or any(changed):
                self.stay_in_front(again=any(changed))
                # If the keyboard cannot be taken, the exit word would not be heard: give up.
                if not self.grabbed and t > 10:
                    return self.repair()
            return True

        def stay_in_front(self, again=False):
            first = self.windows[0]
            if wayland:
                if not any(w.is_active() for w in self.windows):
                    first.present()
                if not self.grabbed and first.is_active():
                    # Asks the desktop to pass Super, Alt+Tab and the like to this window.
                    self.seat.grab(first.get_window(), Gdk.SeatCapabilities.KEYBOARD, True, None, None, None)
                    self.grabbed = True
                self.grabbed = self.grabbed or any(w.is_active() for w in self.windows)
                return
            for w in self.windows:
                w.get_window().raise_()
            if not self.grabbed or again:
                self.grabbed = self.seat.grab(first.get_window(), Gdk.SeatCapabilities.ALL, True, first.cursor,
                                              None, None) == Gdk.GrabStatus.SUCCESS

        def repair(self):
            self.seat.ungrab()
            for w in self.windows:
                w.destroy()
            self.windows = []
            Gdk.Display.get_default().flush()
            if mode == "--try":
                Gtk.main_quit()
            return False

        def key(self, _, event):
            letter = chr(Gdk.keyval_to_unicode(event.keyval)).upper()
            if not "A" <= letter <= "Z":
                # Other alphabets: look for the Latin letter on the same key.
                keymap = Gdk.Keymap.get_for_display(Gdk.Display.get_default())
                found, _, values = keymap.get_entries_for_keycode(event.hardware_keycode)
                letters = [chr(Gdk.keyval_to_unicode(v)).upper() for v in values] if found else []
                position = QWERTY.get(event.hardware_keycode, "")
                letter = next((c for c in letters if "A" <= c <= "Z"), position)
            self.typed = (self.typed + letter)[-12:]
            return True

        def word_typed(self):
            return self.typed.endswith(EXIT_WORDS)

    css = Gtk.CssProvider()
    css.load_from_data(b"* { background: #000; }")
    Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(), css, Gtk.STYLE_PROVIDER_PRIORITY_USER)
    signal.signal(signal.SIGTERM, signal.SIG_DFL)
    signal.signal(signal.SIGINT, signal.SIG_DFL)

    # An error in a callback must not leave the screen covered.
    def failed(kind, error, trace):
        sys.__excepthook__(kind, error, trace)
        os._exit(1)
    sys.excepthook = failed

    director = Director()
    if mode != "--try":
        watch_unlock(Gio, GLib, director.unlocked)
    Gtk.main()


def watch_unlock(Gio, GLib, unlocked):
    """Calls unlocked() when the user unlocks the screen, on the main desktops."""
    connections = []

    def active_changed(connection, sender, path, interface, name, values):
        if values.unpack()[0] is False:
            unlocked()

    def session_changed(connection, sender, path, interface, name, values):
        if values.unpack()[1].get("LockedHint") is False:
            unlocked()

    try:
        bus = Gio.bus_get_sync(Gio.BusType.SESSION, None)
        for desktop in ("gnome", "freedesktop", "cinnamon", "mate", "xfce"):
            bus.signal_subscribe(None, "org.%s.ScreenSaver" % desktop, "ActiveChanged", None, None,
                                 Gio.DBusSignalFlags.NONE, active_changed)
        connections.append(bus)
    except Exception:
        pass
    try:
        bus = Gio.bus_get_sync(Gio.BusType.SYSTEM, None)
        login = "org.freedesktop.login1"
        path = bus.call_sync(login, "/org/freedesktop/login1", login + ".Manager", "GetSession",
                             GLib.Variant("(s)", (os.environ["XDG_SESSION_ID"],)),
                             None, Gio.DBusCallFlags.NONE, 2000, None).unpack()[0]
        bus.signal_subscribe(login, "org.freedesktop.DBus.Properties", "PropertiesChanged", path,
                             login + ".Session", Gio.DBusSignalFlags.NONE, session_changed)
        connections.append(bus)
    except Exception:
        pass
    watch_unlock.connections = connections


def main():
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    if mode in ("--login", "--wait"):
        os.makedirs(os.path.dirname(LOCK), exist_ok=True)
        lock = open(LOCK, "a+")
        try:
            fcntl.flock(lock, fcntl.LOCK_EX | fcntl.LOCK_NB)    # only one at a time
        except OSError:
            return
        lock.truncate(0)
        lock.write(str(os.getpid()))
        lock.flush()
        run(mode)
    elif mode == "--try":
        run(mode)
    elif not mode:
        try:
            menu()
        except (EOFError, KeyboardInterrupt):
            print()
    else:
        print(__doc__)


if __name__ == "__main__":
    main()
