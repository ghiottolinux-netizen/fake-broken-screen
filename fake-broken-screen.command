#!/bin/bash
# ==============================================================================
#  FAKE BROKEN SCREEN for Mac - makes a Mac look like its graphics card is dying
#
#  Run it in the Terminal:   bash fake-broken-screen.command
#  then choose a language and an option.
#
#  To bring the screen back, type the word shown in the menu: "repair" works in
#  every language. Emergency exit: hold down Cmd and Option for three seconds.
#
#  It does not change your files or settings. It shows your wallpaper full screen and
#  "broken"; or a picture of the desktop, deleted at once, if macOS already allows it.
#  "Turn on" adds it to the programs that start when you log in.
#  "Turn off" removes everything.
#
#  The menu is right below. The program itself is further down: it is written in
#  JavaScript and run by osascript, which is part of macOS.
#
#  License: MIT
# ==============================================================================

SELF="$(cd "$(dirname "$0")" && pwd)/$(basename "$0")"
LABEL="io.github.fake-broken-screen"
DIR="$HOME/Library/Application Support/FakeBrokenScreen"
AGENT="$HOME/Library/LaunchAgents/$LABEL.plist"

# ------------------------------------------------------------------ translations
#
# To add a language: copy a block, translate it, then add it to LANGUAGES. Its WORD
# must also be in EXIT_WORDS, in the program below: letters A-Z only.

LANGUAGES="en it es fr de pt"

text_en() {
  NAME="English"
  WORD="repair"
  T_TITLE="FAKE BROKEN SCREEN"
  T_TRY="Try it        lasts 45 seconds, then ends by itself"
  T_ON="Turn on       the screen breaks every time you log in or unlock it"
  T_OFF="Turn off      stops it and removes everything"
  T_EXIT="Exit"
  T_LANG="Language"
  T_BACK="To bring the screen back, type (even if you cannot see the letters):"
  T_HELP="Emergency exit: hold down Cmd and Option for three seconds."
  T_ASK="Number, then Enter:"
  T_ON1="It is on: a few seconds after your next login, the screen breaks."
  T_ON2="To see it now, press Ctrl+Cmd+Q and unlock the screen."
  T_OFF1="It is off: nothing is left on this Mac except this file."
  T_ERR="Something went wrong. Copy the lines above and report them on the GitHub page."
  T_KEY="Press Enter to continue."
}

text_it() {
  NAME="Italiano"
  WORD="ripara"
  T_TITLE="SCHERMO GUASTO"
  T_TRY="Prova         dura 45 secondi, poi si chiude da sola"
  T_ON="Attiva        lo schermo si guasta ogni volta che accedi o lo sblocchi"
  T_OFF="Disattiva     spegne e cancella tutto"
  T_EXIT="Esci"
  T_LANG="Lingua"
  T_BACK="Per far tornare normale lo schermo scrivi (anche se non vedi le lettere):"
  T_HELP="Uscita di emergenza: tieni premuti Cmd e Opzione per tre secondi."
  T_ASK="Numero e Invio:"
  T_ON1="Attivato: dal prossimo accesso lo schermo si guasta dopo qualche secondo."
  T_ON2="Per vederlo subito premi Ctrl+Cmd+Q e sblocca lo schermo."
  T_OFF1="Disattivato: sul Mac non resta nulla, a parte questo file."
  T_ERR="Qualcosa non ha funzionato. Copia le righe qui sopra e segnalale sulla pagina GitHub."
  T_KEY="Premi Invio per continuare."
}

text_es() {
  NAME="Español"
  WORD="repara"
  T_TITLE="PANTALLA AVERIADA"
  T_TRY="Probar        dura 45 segundos y termina sola"
  T_ON="Activar       la pantalla se avería cada vez que inicias sesión o la desbloqueas"
  T_OFF="Desactivar    lo detiene y lo borra todo"
  T_EXIT="Salir"
  T_LANG="Idioma"
  T_BACK="Para recuperar la pantalla escribe (aunque no veas las letras):"
  T_HELP="Salida de emergencia: mantén pulsadas Cmd y Opción durante tres segundos."
  T_ASK="Número e Intro:"
  T_ON1="Activado: la próxima vez que inicies sesión, la pantalla se averiará en unos segundos."
  T_ON2="Para verlo ahora, pulsa Ctrl+Cmd+Q y desbloquea la pantalla."
  T_OFF1="Desactivado: en el Mac no queda nada, salvo este archivo."
  T_ERR="Algo ha fallado. Copia las líneas de arriba e infórmanos en la página de GitHub."
  T_KEY="Pulsa Intro para continuar."
}

text_fr() {
  NAME="Français"
  WORD="repare"
  T_TITLE="ÉCRAN EN PANNE"
  T_TRY="Essayer       dure 45 secondes, puis s'arrête tout seul"
  T_ON="Activer       l'écran tombe en panne à chaque connexion ou déverrouillage"
  T_OFF="Désactiver    arrête et supprime tout"
  T_EXIT="Quitter"
  T_LANG="Langue"
  T_BACK="Pour rétablir l'écran, tapez (même sans voir les lettres) :"
  T_HELP="Sortie de secours : maintenez Cmd et Option enfoncées pendant trois secondes."
  T_ASK="Numéro, puis Entrée :"
  T_ON1="Activé : quelques secondes après la prochaine connexion, l'écran tombera en panne."
  T_ON2="Pour le voir tout de suite, faites Ctrl+Cmd+Q et déverrouillez l'écran."
  T_OFF1="Désactivé : il ne reste rien sur ce Mac, à part ce fichier."
  T_ERR="Un problème est survenu. Copiez les lignes ci-dessus et signalez-les sur la page GitHub."
  T_KEY="Appuyez sur Entrée pour continuer."
}

text_de() {
  NAME="Deutsch"
  WORD="repariere"
  T_TITLE="KAPUTTER BILDSCHIRM"
  T_TRY="Testen        dauert 45 Sekunden und endet dann von selbst"
  T_ON="Einschalten   der Bildschirm geht bei jeder Anmeldung und Entsperrung kaputt"
  T_OFF="Ausschalten   beendet und entfernt alles"
  T_EXIT="Beenden"
  T_LANG="Sprache"
  T_BACK="Um den Bildschirm zurückzuholen, tippen Sie (auch ohne die Buchstaben zu sehen):"
  T_HELP="Notausgang: Cmd und Wahltaste drei Sekunden lang gedrückt halten."
  T_ASK="Nummer, dann Eingabetaste:"
  T_ON1="Eingeschaltet: Wenige Sekunden nach der nächsten Anmeldung geht der Bildschirm kaputt."
  T_ON2="Sofort ansehen: Ctrl+Cmd+Q drücken und den Bildschirm wieder entsperren."
  T_OFF1="Ausgeschaltet: Auf dem Mac bleibt nichts zurück, außer dieser Datei."
  T_ERR="Etwas hat nicht geklappt. Kopieren Sie die Zeilen oben und melden Sie sie auf der GitHub-Seite."
  T_KEY="Weiter mit der Eingabetaste."
}

text_pt() {
  NAME="Português"
  WORD="conserta"
  T_TITLE="TELA QUEBRADA"
  T_TRY="Testar        dura 45 segundos e termina sozinho"
  T_ON="Ativar        a tela quebra toda vez que você entra ou a desbloqueia"
  T_OFF="Desativar     para e remove tudo"
  T_EXIT="Sair"
  T_LANG="Idioma"
  T_BACK="Para a tela voltar ao normal, digite (mesmo sem ver as letras):"
  T_HELP="Saída de emergência: mantenha Cmd e Option pressionadas por três segundos."
  T_ASK="Número e Enter:"
  T_ON1="Ativado: alguns segundos depois de você entrar de novo, a tela quebra."
  T_ON2="Para ver agora, pressione Ctrl+Cmd+Q e desbloqueie a tela."
  T_OFF1="Desativado: não sobra nada no Mac, além deste arquivo."
  T_ERR="Algo deu errado. Copie as linhas acima e avise na página do GitHub."
  T_KEY="Pressione Enter para continuar."
}

# ------------------------------------------------------------------ actions

# Writes the program, found at the end of this same file, to the given folder.
extract() {
  mkdir -p "$1" && sed '1,/^__PROGRAM__$/d' "$SELF" > "$1/program.js"
}

try_it() {
  local folder status
  folder="$(mktemp -d)"
  extract "$folder" && osascript -l JavaScript "$folder/program.js" try
  status=$?
  rm -rf "$folder"
  return $status
}

turn_on() {
  extract "$DIR" && mkdir -p "$(dirname "$AGENT")" || return 1
  cat > "$AGENT" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>/usr/bin/osascript</string>
    <string>-l</string>
    <string>JavaScript</string>
    <string>$DIR/program.js</string>
    <string>login</string>
  </array>
  <key>RunAtLoad</key><true/>
  <key>LimitLoadToSessionType</key><string>Aqua</string>
  <key>ProcessType</key><string>Interactive</string>
</dict>
</plist>
PLIST
  # launchd starts it right now too: this file tells it to only wait, this time.
  stop
  touch "$DIR/wait"
  launchctl bootstrap "gui/$UID" "$AGENT"
}

# launchd takes a moment to stop a program: starting it again too early fails.
stop() {
  local i
  launchctl bootout "gui/$UID/$LABEL" 2>/dev/null
  for i in 1 2 3 4 5 6 7 8 9 10; do
    launchctl print "gui/$UID/$LABEL" > /dev/null 2>&1 || return 0
    sleep 0.5
  done
}

turn_off() {
  stop
  rm -f "$AGENT"
  rm -rf "$DIR"
}

# ------------------------------------------------------------------ menu

choose_language() {
  local system default code n i
  system="$(defaults read -g AppleLocale 2>/dev/null)"
  default="en"
  for code in $LANGUAGES; do [ "$code" = "${system:0:2}" ] && default="$code"; done
  while true; do
    clear
    printf '\n  FAKE BROKEN SCREEN 1.0\n\n'
    i=0
    for code in $LANGUAGES; do i=$((i + 1)); "text_$code"; echo "  $i = $NAME"; done
    "text_$default"
    printf '\n  1-%d, Enter = %s: ' "$i" "$NAME"
    read -r n || exit 0
    [ -z "$n" ] && return
    i=0
    for code in $LANGUAGES; do i=$((i + 1)); [ "$n" = "$i" ] && "text_$code" && return; done
  done
}

wait_enter() {
  printf '\n  %s ' "$T_KEY"
  read -r _ || exit 0
}

menu() {
  local n
  choose_language
  while true; do
    clear
    printf '\n  %s\n\n  1 = %s\n  2 = %s\n  3 = %s\n  4 = %s\n  5 = %s\n\n  %s  %s\n  %s\n\n  %s ' \
      "$T_TITLE" "$T_TRY" "$T_ON" "$T_OFF" "$T_EXIT" "$T_LANG" "$T_BACK" "$WORD" "$T_HELP" "$T_ASK"
    read -r n || exit 0
    case "$n" in
      1) try_it || { printf '\n  %s\n' "$T_ERR"; wait_enter; } ;;
      2) if turn_on; then printf '\n  %s\n  %s\n  %s  %s\n' "$T_ON1" "$T_ON2" "$T_BACK" "$WORD"
         else printf '\n  %s\n' "$T_ERR"; fi; wait_enter ;;
      3) turn_off; printf '\n  %s\n' "$T_OFF1"; wait_enter ;;
      4) exit 0 ;;
      5) choose_language ;;
    esac
  done
}

case "$1" in
  try) try_it ;;
  on) turn_on ;;
  off) turn_off ;;
  *) menu ;;
esac
exit

__PROGRAM__
ObjC.import('Cocoa');
ObjC.import('QuartzCore');
ObjC.import('stdlib');      // for exit

// ------------------------------------------------------------------ settings

// Typing any of these words brings the screen back, whatever the language. A-Z only.
const EXIT_WORDS = ['REPAIR', 'RIPARA', 'REPARA', 'REPARE', 'REPARIERE', 'CONSERTA'];

const DELAY_LOGIN = 8;          // seconds of normal desktop after logging in...
const DELAY_UNLOCK = 3;         // ...and after unlocking the screen
const TRIAL_SECONDS = 45;

// ------------------------------------------------------------------ small tools

const clock = () => Date.now() / 1000;
const int = (a, b) => a + Math.floor(Math.random() * (b - a));      // from a to b, b excluded
const sign = () => Math.random() < 0.5 ? -1 : 1;
const pick = list => list[int(0, list.length)];
const clamp = (v, max) => Math.max(0, Math.min(v, max));
const ink = (rgb, alpha) => $.NSColor.colorWithSRGBRedGreenBlueAlpha(
  (rgb >> 16) / 255, (rgb >> 8 & 255) / 255, (rgb & 255) / 255, alpha === undefined ? 1 : alpha);

// A layer always shows a picture, even when it is a plain colour (see swatch): giving it
// a colour crashes the program in this language.
function layer(parent, x, y, w, h, contents) {
  const l = $.CALayer.layer;
  l.frame = $.NSMakeRect(x, y, w, h);
  if (contents) l.contents = contents;
  parent.addSublayer(l);
  return l;
}

function empty(parent) {
  parent.sublayers = $.NSArray.array;
}

// Draws a picture of w x h points, with one or more pixels per point.
function draw(w, h, pixels, paint) {
  const rep = $.NSBitmapImageRep.alloc.initWithBitmapDataPlanesPixelsWidePixelsHighBitsPerSampleSamplesPerPixelHasAlphaIsPlanarColorSpaceNameBytesPerRowBitsPerPixel(
    null, Math.round(w * pixels), Math.round(h * pixels), 8, 4, true, false, $.NSDeviceRGBColorSpace, 0, 0);
  rep.size = $.NSMakeSize(w, h);
  $.NSGraphicsContext.saveGraphicsState;
  $.NSGraphicsContext.setCurrentContext($.NSGraphicsContext.graphicsContextWithBitmapImageRep(rep));
  paint();
  $.NSGraphicsContext.restoreGraphicsState;
  const image = $.NSImage.alloc.initWithSize($.NSMakeSize(w, h));
  image.addRepresentation(rep);
  return image;
}

function fill(x, y, w, h, color) {
  color.setFill;
  $.NSBezierPath.fillRect($.NSMakeRect(x, y, w, h));
}

// A picture in the form that layers want; all of them can share it.
const contents = (image, pixels) => image.layerContentsForContentsScale(pixels || 1);

const swatches = {};
function swatch(rgb, alpha) {
  const key = rgb + '/' + alpha;
  return swatches[key] = swatches[key] || contents(draw(1, 1, 1, () => fill(0, 0, 1, 1, ink(rgb, alpha))));
}

// ------------------------------------------------------------------ the picture to break

function filtered(image, names) {
  let picture = $.CIImage.imageWithData(image.TIFFRepresentation);
  for (const [name, values] of names) {
    const f = $.CIFilter.filterWithName(name);
    f.setDefaults;
    f.setValueForKey(picture, 'inputImage');
    for (const key in values) f.setValueForKey(values[key], key);
    picture = f.outputImage;
  }
  return picture;
}

function fromCore(picture, w, h, pixels) {
  const rep = $.NSCIImageRep.imageRepWithCIImage(picture);
  const image = $.NSImage.alloc.initWithSize(rep.size);
  image.addRepresentation(rep);
  return draw(w, h, pixels, () => image.drawInRectFromRectOperationFraction(
    $.NSMakeRect(0, 0, w, h), $.NSZeroRect, $.NSCompositingOperationCopy, 1));
}

function cover(image, w, h, pixels) {
  const s = image.size, k = Math.max(w / s.width, h / s.height);
  return draw(w, h, pixels, () => image.drawInRectFromRectOperationFraction(
    $.NSMakeRect((w - s.width * k) / 2, (h - s.height * k) / 2, s.width * k, s.height * k),
    $.NSZeroRect, $.NSCompositingOperationCopy, 1));
}

// The real desktop if macOS already allows it, without ever asking; or else the wallpaper.
function photograph(screens) {
  let allowed = false;
  try {
    ObjC.bindFunction('CGPreflightScreenCaptureAccess', ['bool', []]);
    allowed = $.CGPreflightScreenCaptureAccess();
  } catch (e) { /* older than macOS 11 */ }
  const folder = ObjC.unwrap($.NSTemporaryDirectory()), pictures = [];
  if (allowed) {
    const files = screens.map((_, i) => folder + 'fbs-' + $.NSProcessInfo.processInfo.processIdentifier + '-' + i + '.png');
    const task = $.NSTask.alloc.init;
    task.launchPath = '/usr/sbin/screencapture';
    task.arguments = $(['-x'].concat(files));
    task.launch;
    task.waitUntilExit;
    for (const file of files) {
      const image = $.NSImage.alloc.initWithContentsOfFile(file);
      pictures.push(image.isNil() ? null : image);
      $.NSFileManager.defaultManager.removeItemAtPathError(file, null);
    }
  }
  return screens.map((screen, i) => {
    if (pictures[i]) return { image: pictures[i], whole: true };
    const url = $.NSWorkspace.sharedWorkspace.desktopImageURLForScreen(screen);
    const image = url.isNil() ? url : $.NSImage.alloc.initWithContentsOfURL(url);
    return { image: image.isNil() ? null : image, whole: false };
  });
}

// ------------------------------------------------------------------ the fault itself
//
// Safety rule: large areas change about twice a second at most, to stay well away from
// the three flashes a second that can trigger photosensitive seizures.

const INKS = [0xff00d6, 0x00ff62, 0x00e8ff, 0xffffff, 0x463cff, 0x000000, 0xffe600];
const FIRST_BLACKOUT = 6.2;

class Glitch {
  constructor(root, w, h, pixels, photo, blackouts) {
    this.W = w;
    this.H = h;
    this.scale = Math.max(0.6, h / 1080);
    this.cell = Math.max(16, Math.round(32 * this.scale));
    this.blackouts = blackouts;         // the same on every monitor: they go black together
    const shot = photo.image ? cover(photo.image, w, h, pixels)
      : draw(w, h, 1, () => fill(0, 0, w, h, ink(0x18305c)));
    this.shot = contents(shot, pixels);
    this.wrong = contents(this.scramble(shot));
    this.tiles = [0, 1, 2, 3].map(i => contents(this.createTiles(i)));

    this.world = layer(root, 0, 0, w, h);
    this.world.contents = this.shot;
    this.slanted = layer(this.world, 0, 0, w, h);
    this.slanted.masksToBounds = true;
    this.patches = Array.from({ length: 9 }, (_, i) => ({ born: i < 5 ? 3 + 0.6 * i : FIRST_BLACKOUT, layer: layer(this.world, 0, 0, w, h) }));
    this.bands = Array.from({ length: 7 }, () => layer(this.world, 0, 0, w, h));
    this.tints = layer(this.world, 0, 0, w, h);
    this.lines = this.createLines();
    this.snow = layer(this.world, 0, 0, w, 1);
    this.snow.contents = contents(this.createNoise());
    this.snow.magnificationFilter = $.kCAFilterNearest;

    this.now = this.nextStep = this.blackoutEnd = 0;
    // With only the wallpaper, go black at once: the Dock and the icons must not just vanish.
    this.nextBlackout = photo.whole ? FIRST_BLACKOUT : 0;
    this.black = this.failed = false;
    for (const p of this.patches) this.corrupt(p);
    this.show();
  }

  S(v) { return Math.max(1, Math.round(v * this.scale)); }

  // ---- timeline: 0-2 s normal, then lines and patches, black at 6 s, then full failure

  advance(t) {
    this.now = t;
    if (this.black) {
      if (t < this.blackoutEnd) return;
      this.black = false;
      this.failed = true;
      this.shuffle();
      this.nextStep = t + 0.6;
    } else if (t >= this.nextBlackout) {
      this.black = true;
      const [length, pause] = this.blackouts(this.nextBlackout);
      this.blackoutEnd = t + 0.8 + length;
      this.nextBlackout = this.blackoutEnd + 13 + pause * 14;
    } else if (t >= this.nextStep) {
      this.worsen();
      this.nextStep = t + 0.45 + Math.random() * 0.45;
    } else {
      this.flicker();
      return;
    }
    this.show();
    this.flicker();
  }

  show() {
    this.world.hidden = this.black;
    for (const p of this.patches) p.layer.hidden = this.now < p.born;
    for (const l of this.lines) l.layer.hidden = this.now < l.born;
    this.snow.hidden = this.tints.hidden = this.slanted.hidden = !this.failed;
    for (const b of this.bands) b.hidden = !this.failed;
  }

  // Small change: one or two areas, the rest stays still.
  worsen() {
    const shake = Math.random() < 0.3 ? sign() * this.S(int(2, 10)) : 0;
    this.world.frame = $.NSMakeRect(shake, 0, this.W, this.H);
    this.corrupt(pick(this.patches));
    if (this.failed && Math.random() < 0.6) this.corrupt(pick(this.patches));
    if (this.failed) this.slide(pick(this.bands));
  }

  // Big change: only after the screen has been black.
  shuffle() {
    const { W, H } = this;
    for (const p of this.patches) this.corrupt(p);
    for (const b of this.bands) this.slide(b);
    this.slant();
    empty(this.tints);
    const right = W * int(52, 66) / 100;
    layer(this.tints, 0, 0, W * int(26, 44) / 100, H, swatch(0xd600be, 0.23));
    layer(this.tints, right, 0, W - right, H, swatch(0x00dc78, 0.16));
    this.dots(0, 20, 34, 26, 48);
    this.dots(1, 16, 30, 18, 34);
    this.snow.frame = $.NSMakeRect(0, H * int(70, 95) / 100, W, this.S(int(26, 52)));
  }

  dots(tile, w0, w1, h0, h1) {
    const c = this.cell, w = Math.floor(this.W * int(w0, w1) / 100 / c) * c, h = Math.floor(this.H * int(h0, h1) / 100 / c) * c;
    const x = int(0, Math.floor((this.W - w) / c)) * c, y = int(0, Math.floor((this.H - h) / c)) * c;
    this.piece(this.tints, this.tiles[tile], x, y, w, h, x, y);
  }

  // ---- damaged areas

  // Shows the part of a picture that starts at sx, sy.
  piece(parent, picture, x, y, w, h, sx, sy) {
    const l = layer(parent, x, y, w, h, picture);
    l.contentsRect = $.NSMakeRect(sx / this.W, sy / this.H, w / this.W, h / this.H);
    return l;
  }

  // A patch is a group of rows of small squares taken from another part of the screen.
  corrupt(patch) {
    const { W, H, cell: c } = this, cols = Math.floor(W / c);
    empty(patch.layer);
    const length = int(5, 16), x = int(-2, cols - 4), y = int(0, Math.floor(H / c) - 2);
    const jumpX = int(-W / 2, W / 2), jumpY = int(-H / 2, H / 2), main = int(0, 4), tile = pick(this.tiles);
    for (let i = 0, rows = int(3, 11); i < rows; i++) {
      if (Math.random() < 0.12) continue;
      const x0 = Math.max(0, (x + int(-2, 3)) * c), x1 = Math.min(W, x0 + Math.max(2, length + int(-4, 5)) * c);
      const y0 = (y + i) * c, y1 = Math.min(H, y0 + c), w = x1 - x0, h = y1 - y0;
      if (w <= 0 || h <= 0) continue;
      const kind = Math.random() < 0.2 ? int(0, 4) : main;
      if (kind === 3) layer(patch.layer, x0, y0, w, h, swatch(0));
      else this.piece(patch.layer, kind ? this.wrong : this.shot, x0, y0, w, h, clamp(x0 + jumpX, W - w), clamp(y0 + jumpY, H - h));
      if (kind >= 2) this.piece(patch.layer, tile, x0, y0, w, h, x0, y0);
    }
  }

  // A horizontal strip moved sideways: what leaves one edge comes back from the other.
  slide(band) {
    const { W, H } = this, y = int(0, H), h = Math.min(this.S(int(5, 58)), H - y);
    const shift = (sign() * this.S(int(14, 190)) + W) % W, picture = Math.random() < 0.4 ? this.wrong : this.shot;
    empty(band);
    this.piece(band, picture, shift, y, W - shift, h, 0, y);
    this.piece(band, picture, 0, y, shift, h, W - shift, y);
  }

  // A strip that leans to one side, as when the lines of a picture have the wrong length.
  slant() {
    const { W, H } = this, h = H * int(16, 25) / 100, y = H * int(12, 50) / 100, lean = sign() * int(14, 26) / 10;
    this.slanted.frame = $.NSMakeRect(0, y, W, h);
    empty(this.slanted);
    const sheet = layer(this.slanted, 0, 0, W, h);
    for (const x of [-W, 0, W]) this.piece(sheet, this.shot, x, 0, W, h, 0, y);
    sheet.setAffineTransform($.CGAffineTransformMake(1, 0, lean, 1, 0, 0));
  }

  // Fixed vertical lines, plus a dense area that looks like a barcode.
  createLines() {
    const { W, H } = this, lines = [], add = (born, x, w) => lines.push({ born, layer: layer(this.world, x, 0, w, H, swatch(pick(INKS))) });
    for (let i = 0; i < 11; i++) add(1.8 + 0.4 * i, int(0, W), this.S(int(1, 4)));
    let x = W * int(12, 76) / 100;
    for (const end = x + W * int(7, 12) / 100; x < end;) {
      const w = this.S(int(1, 7));
      add(5, Math.round(x), w);
      x += w + this.S(int(0, 8));
    }
    return lines;
  }

  // ---- every frame: only the thin strip of static

  flicker() {
    if (!this.failed || this.black) return;
    const h = this.snow.frame.size.height / 260;
    this.snow.contentsRect = $.NSMakeRect(Math.random() * 0.2, Math.random() * (1 - h), 0.8, h);
  }

  // ---- raw material

  // The same picture with its colours scrambled.
  scramble(shot) {
    const v = (x, y, z) => $.CIVector.vectorWithXYZW(x, y, z, 0);
    return fromCore(filtered(shot, [
      ['CIColorMatrix', { inputRVector: v(0, 1, 0), inputGVector: v(0, 0, 1), inputBVector: v(1, 0, 0) }],
      ['CIColorPosterize', { inputLevels: $(5) }]
    ]), this.W, this.H, 1);
  }

  createNoise() {
    const w = Math.round(this.W / this.scale * 1.25), h = 260;
    const noise = $.CIFilter.filterWithName('CIRandomGenerator').outputImage;
    const f = $.CIFilter.filterWithName('CIColorControls');
    f.setDefaults;
    f.setValueForKey(noise, 'inputImage');
    f.setValueForKey($(0.15), 'inputSaturation');
    // Drawn over grey, because the random picture is also randomly transparent.
    const flat = f.outputImage.imageByCroppingToRect($.NSMakeRect(0, 0, w, h));
    const image = fromCore(flat, w, h, 1);
    return draw(w, h, 1, () => {
      fill(0, 0, w, h, ink(0x505050));
      image.drawInRectFromRectOperationFraction($.NSMakeRect(0, 0, w, h), $.NSZeroRect, $.NSCompositingOperationSourceOver, 1);
    });
  }

  // Small coloured dashes at regular intervals, all over the screen: the classic sign of failing video memory.
  createTiles(i) {
    const c = this.cell, u = Math.max(2, Math.floor(c / 8)), thin = Math.floor(u / 2) + 1;
    const box = (color, x, y, w, h) => fill(x * u, y * u, w, h, color);
    const tile = draw(c * 2, c, 1, () => {
      if (i === 0) {
        for (const [n, x] of [0, 8, 4, 12].entries()) box(ink(n % 2 ? 0x00ff00 : 0xff00ff), x, n * 2, u * 2, thin);
      } else if (i === 1) {
        for (let x = 0; x < 16; x += 4) { box(ink(0x00ffff), x, 0, thin, u * 2); box(ink(0), x + 2, 4, thin, u * 3); }
      } else if (i === 2) {
        for (let x = 0; x < 16; x += 2) box(ink(0, 0.67), x, 0, u, c);
        box(ink(0xffff00), 3, 1, u, u * 2); box(ink(0xff1493), 11, 5, u, u * 2);
      } else {
        for (let y = 0; y < 8; y += 2) for (let x = y / 2 % 2 * 2; x < 16; x += 4) box(ink(0x3c00c8, 0.59), x, y, u * 2, u * 2);
        box(ink(0xffffff), 6, 3, u * 3, thin);
      }
    });
    return draw(this.W, this.H, 1, () => fill(0, 0, this.W, this.H, $.NSColor.colorWithPatternImage(tile)));
  }
}

// The mouse pointer breaks too: it becomes a square of static that still follows the hand.
function createPointer() {
  const image = draw(32, 32, 1, () => {
    for (let y = 0; y < 32; y += 4) for (let x = 0; x < 32; x += 4) if (int(0, 5)) fill(x, y, 4, 4, ink(pick(INKS)));
  });
  return $.NSCursor.alloc.initWithImageHotSpot(image, $.NSMakePoint(16, 16));
}

// ------------------------------------------------------------------ breaks the screen and repairs it

// The position of the letters on the keyboard, for layouts without Latin letters.
const KEYS = { 0: 'A', 1: 'S', 2: 'D', 3: 'F', 4: 'H', 5: 'G', 6: 'Z', 7: 'X', 8: 'C', 9: 'V', 11: 'B', 12: 'Q', 13: 'W', 14: 'E', 15: 'R',
  16: 'Y', 17: 'T', 31: 'O', 32: 'U', 34: 'I', 35: 'P', 37: 'L', 38: 'J', 40: 'K', 45: 'N', 46: 'M' };

const director = {
  windows: [], glitches: [], due: 0, start: 0, frames: 0, typed: '', heard: 0, released: 0, pointer: null, over: false,

  breakScreen() {
    const app = $.NSApplication.sharedApplication, screens = ObjC.unwrap($.NSScreen.screens), photos = photograph(screens);
    const plan = {}, blackouts = key => plan[Math.round(key)] = plan[Math.round(key)] || [Math.random(), Math.random()];
    $.CATransaction.begin;
    $.CATransaction.setDisableActions(true);
    screens.forEach((screen, i) => {
      const f = screen.frame, w = $.FBSWindow.alloc.initWithContentRectStyleMaskBackingDefer(f, 0, $.NSBackingStoreBuffered, false);
      w.releasedWhenClosed = false;
      w.level = $.CGShieldingWindowLevel();
      w.backgroundColor = $.NSColor.blackColor;
      w.collectionBehavior = 1 | 16 | 64 | 256;     // on every Space, still, out of the window cycle, over full-screen apps
      w.animationBehavior = 2;                      // no animation
      w.contentView.wantsLayer = true;
      w.contentView.layer.masksToBounds = true;
      this.glitches.push(new Glitch(w.contentView.layer, f.size.width, f.size.height, screen.backingScaleFactor, photos[i], blackouts));
      w.setFrameDisplay(f, true);
      w.orderFrontRegardless;
      this.windows.push(w);
    });
    $.CATransaction.commit;
    this.typed = '';
    this.over = false;
    this.frames = 0;
    this.pointer = null;
    this.start = this.heard = this.released = clock();
    this.stayInFront();
  },

  stayInFront() {
    const app = $.NSApplication.sharedApplication;
    if (!app.isActive) app.activateIgnoringOtherApps(true);
    // No Dock, no menu bar, no Cmd+Tab, no Cmd+H.
    if (app.isActive && app.presentationOptions != 298) app.presentationOptions = 298;
    if (!this.windows.some(w => w.isKeyWindow)) this.windows[0].makeKeyAndOrderFront($());
    if (app.isActive) this.heard = clock();
  },

  frame() {
    const now = clock(), t = now - this.start, held = Number($.NSEvent.modifierFlags);
    // Emergency exit: Cmd and Option held down.
    if (!(held & 1 << 20) || !(held & 1 << 19)) this.released = now;
    // If the keyboard cannot be heard, the exit word would not be either: give up.
    if (this.over || now - this.released > 2.5 || now - this.heard > 10 || MODE === 'try' && t > TRIAL_SECONDS) return this.repair();
    $.CATransaction.begin;
    $.CATransaction.setDisableActions(true);
    for (const g of this.glitches) g.advance(t);
    $.CATransaction.commit;
    if (t > 2.2 && !this.pointer) this.pointer = createPointer();
    if (this.pointer) this.pointer.set;
    if (++this.frames % 6 === 0) this.stayInFront();
  },

  repair() {
    const app = $.NSApplication.sharedApplication;
    app.presentationOptions = 0;
    for (const w of this.windows) w.close;
    this.windows = [];
    this.glitches = [];
    $.NSCursor.arrowCursor.set;
    if (MODE === 'try') $.exit(0);
    app.hide($());
  },

  tick() {
    if (this.windows.length) return this.frame();
    if (this.due && clock() >= this.due) {
      this.due = 0;
      this.breakScreen();
    }
  },

  unlocked() {
    if (!this.windows.length) this.due = clock() + DELAY_UNLOCK;
  },

  key(event) {
    const code = Number(event.keyCode), text = (ObjC.unwrap(event.charactersIgnoringModifiers) || '').toUpperCase();
    this.typed = (this.typed + (/^[A-Z]$/.test(text) ? text : /^[ -~]*$/.test(text) ? '' : KEYS[code] || '')).slice(-12);
    if (EXIT_WORDS.some(w => this.typed.endsWith(w))) this.over = true;
  }
};

// An error must not leave the screen covered.
function safely(action) {
  try {
    return action();
  } catch (e) {
    console.log('fake-broken-screen: ' + e + '\n' + (e.stack || ''));
    $.exit(1);
  }
}

ObjC.registerSubclass({
  name: 'FBSWindow',
  superclass: 'NSWindow',
  methods: {
    // Methods that NSWindow already has: macOS knows their types.
    'canBecomeKeyWindow': () => true,
    'canBecomeMainWindow': () => true,
    'keyDown:': e => { safely(() => director.key(e)); },
    'performKeyEquivalent:': e => { safely(() => director.key(e)); return true; }
  }
});

ObjC.registerSubclass({
  name: 'FBSClock',
  superclass: 'NSObject',
  methods: {
    'tick:': { types: ['void', ['id']], implementation: () => { safely(() => director.tick()); } },
    'unlocked:': { types: ['void', ['id']], implementation: () => { safely(() => director.unlocked()); } }
  }
});

let MODE = 'try';

function run(argv) {
  MODE = argv[0] || 'try';
  const app = $.NSApplication.sharedApplication, target = $.FBSClock.alloc.init;
  app.setActivationPolicy($.NSApplicationActivationPolicyAccessory);
  if (MODE === 'login') {
    const files = $.NSFileManager.defaultManager;
    const waitFile = ObjC.unwrap($.NSHomeDirectory()) + '/Library/Application Support/FakeBrokenScreen/wait';
    if (files.fileExistsAtPath(waitFile)) files.removeItemAtPathError(waitFile, null);     // just turned on
    else director.due = clock() + DELAY_LOGIN;
    $.NSDistributedNotificationCenter.defaultCenter.addObserverSelectorNameObjectSuspensionBehavior(
      target, 'unlocked:', 'com.apple.screenIsUnlocked', $(), 4);      // 4 = at once, even in the background
  } else {
    director.due = clock();
  }
  $.NSTimer.scheduledTimerWithTimeIntervalTargetSelectorUserInfoRepeats(0.08, target, 'tick:', $(), true);
  app.run;
}
