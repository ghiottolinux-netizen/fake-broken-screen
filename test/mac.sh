#!/bin/bash
O=results; F=fake-broken-screen.command; sw_vers; system_profiler SPDisplaysDataType | grep -E "Resolution|Chipset"; id -un
foto(){ screencapture -x $O/$1.png; sips -Z 1100 $O/$1.png > /dev/null 2>&1; }
scrivi(){ osascript -e "tell application \"System Events\" to keystroke \"$1\"" 2>&1; }
vivi(){ pgrep -f "program.js $1" | wc -l | tr -d ' '; }
echo "bash $BASH_VERSION, $(uname -m)"
echo "== menu"; for n in 1 2 3 4 5 6; do printf "$n\n4\n" | TERM=xterm bash $F 2>&1 | grep -aE "^  1 = |^  [A-ZÉ ]+$" | tail -2; done; echo "Invio:"; printf "\n4\n" | TERM=xterm bash $F 2>&1 | tail -4
foto 00-prima
echo "== traccia"; sed '1,/^__PROGRAM__$/d' $F > trace.js; cat >> trace.js <<'JS'
{ let n = 0; const wrap = (name, f) => function (...a) { if (n++ < 400) console.log('> ' + name); const r = f.apply(this, a); if (n < 400) console.log('< ' + name); return r; };
  for (const [o, p] of [[director, 'd.'], [Glitch.prototype, 'g.']]) for (const k of Object.getOwnPropertyNames(o)) if (typeof o[k] === 'function' && !['constructor', 'S', 'piece'].includes(k)) o[k] = wrap(p + k, o[k]);
  draw = wrap('draw', draw); filtered = wrap('filtered', filtered); fromCore = wrap('fromCore', fromCore); cover = wrap('cover', cover); photograph = wrap('photograph', photograph); createPointer = wrap('createPointer', createPointer); }
JS
prog(){ sed '1,/^__PROGRAM__$/d' $F | sed 's/^function run(argv)/function run_real(argv)/'; }
pezzo(){ { prog; echo "function run() { $.NSApplication.sharedApplication; const L = $.CALayer.layer; $2; return 'ok'; }"; } > piece.js; echo "$1: $(osascript -l JavaScript piece.js 2>&1 | tail -2)"; }
echo "== pezzi"
pezzo campione 'L.contents = swatch(0xff0000); layer(L, 0, 0, 10, 10, swatch(0x00ff00, .5))'
pezzo inclina 'L.frame = $.NSMakeRect(0, 0, 100, 100); L.setAffineTransform($.CGAffineTransformMake(1, 0, 2, 1, 0, 0)); console.log(L.frame.size.width)'
pezzo puntatore 'const p = createPointer(); p.set'
pezzo opzioni '$.NSApplication.sharedApplication.presentationOptions = 0; console.log($.CGShieldingWindowLevel())'
pezzo filtro 'L.magnificationFilter = $.kCAFilterNearest; console.log(ObjC.unwrap(L.magnificationFilter))'
pezzo schermi 'console.log(ObjC.unwrap($.NSScreen.screens).map(s => [s.frame.size.width, s.frame.size.height, s.backingScaleFactor]))'
osascript -l JavaScript trace.js try > $O/trace.log 2>&1 & T=$!; sleep 13; foto 00-traccia; kill $T 2>/dev/null; wait $T; echo "codice $?"; tail -12 $O/trace.log
echo "== prova"; bash $F try > $O/try.log 2>&1 & P=$!; sleep 3; foto 01; sleep 2.5; foto 02; sleep 6; foto 03; sleep 4; foto 04; echo "attivo: $(vivi try)"; ps -axo pcpu,rss,command | grep "[p]rogram.js" | head -2
echo "== parola"; scrivi "riparo"; sleep 1; echo "dopo parola sbagliata: $(vivi try)"; scrivi "ripara"; sleep 2; echo "dopo la parola: $(vivi try)"; wait $P; echo "codice $?"; cat $O/try.log; foto 05-dopo
echo "== uscita di emergenza"; bash $F try > $O/try2.log 2>&1 & P=$!; sleep 9; echo "attivo: $(vivi try)"; osascript -e 'tell application "System Events" to key code 53 using {command down, option down}'; sleep 2; echo "dopo Cmd+Opzione+Esc: $(vivi try)"; cat $O/try2.log
echo "== Cmd+Tab, Cmd+Q, Esc e fine da sola"; T=$(date +%s); bash $F try > $O/try3.log 2>&1 & P=$!; sleep 9; for k in 'keystroke tab using command down' 'keystroke "q" using command down' 'keystroke "w" using command down' 'key code 53' 'keystroke "h" using command down'; do osascript -e "tell application \"System Events\" to $k"; done; sleep 2; foto 06-tasti; echo "attivo: $(vivi try)"; wait $P; echo "codice $? dopo $(( $(date +%s)-T )) s"; cat $O/try3.log
echo "== attiva"; bash $F on; echo "codice $?"; sleep 3; launchctl print gui/$UID/io.github.fake-broken-screen | grep -E "state|pid|last exit"; echo "in attesa: $(vivi login)"; ls -la "$HOME/Library/Application Support/FakeBrokenScreen"; foto 07-attesa
sblocca(){ osascript -l JavaScript -e "ObjC.import('Foundation'); \$.NSDistributedNotificationCenter.defaultCenter.postNotificationNameObjectUserInfoDeliverImmediately('com.apple.screenIsUnlocked', null, null, true)"; }
sblocca; sleep 12; foto 08-sbloccato; scrivi "conserta"; sleep 2; foto 09-riparato; echo "ancora in attesa: $(vivi login)"; sblocca; sleep 9; foto 10-sbloccato; scrivi "repair"; sleep 2; echo "ancora in attesa: $(vivi login)"
echo "== all'accesso"; launchctl kickstart -k gui/$UID/io.github.fake-broken-screen; sleep 17; foto 11-accesso; scrivi "ripara"; sleep 2; foto 12-dopo
echo "== disattiva"; bash $F off; sleep 1; echo "processi: $(vivi login)"; ls "$HOME/Library/LaunchAgents" "$HOME/Library/Application Support" | grep -i broken; echo "(niente = pulito)"
log show --last 6m --predicate 'process == "osascript"' --style compact 2>/dev/null | grep -iE "error|exception|fake" | head -20
