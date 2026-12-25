#!/bin/bash
O=results; F=fake-broken-screen.command; D="$HOME/Library/Application Support/FakeBrokenScreen"
max(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
vivi(){ pgrep -f "program.js $1" | wc -l | tr -d ' '; }
sed '1,/^__PROGRAM__$/d' $F > program.js; cp program.js trace-program.js; cat >> trace-program.js <<'JS'
{ const k = director.key, s = director.stayInFront; let n = 0;
  director.key = function (e) { console.log('tasto ' + Number(e.modifierFlags).toString(16) + ' ' + Number(e.keyCode)); return k.call(this, e); };
  director.stayInFront = function () { const r = s.call(this); const a = $.NSApplication.sharedApplication; if (n++ % 4 === 0) console.log('attiva ' + a.isActive + ' opzioni ' + a.presentationOptions + ' sistema ' + a.currentSystemPresentationOptions + ' tasti ' + Number($.NSEvent.modifierFlags).toString(16)); return r; }; }
JS
echo "== tasti e opzioni"; osascript -l JavaScript trace-program.js try > $O/tasti.log 2>&1 & P=$!; sleep 5
for k in 'key code 53' 'key code 53 using {command down, option down}' 'key code 53 using {control down, option down}' 'keystroke "x" using {command down, option down}'; do max 20 osascript -e "tell application \"System Events\" to $k"; sleep 1; done
max 20 osascript -e 'tell application "System Events"' -e 'key down command' -e 'key down option' -e 'delay 3.2' -e 'key up option' -e 'key up command' -e 'end tell'; sleep 1.5; echo "ancora attivo: $(vivi try)"; cat $O/tasti.log
echo "== login a mano"; mkdir -p "$D"; touch "$D/wait"; max 12 osascript -l JavaScript program.js login > $O/login.log 2>&1; echo "codice $?  (142 = era ancora in attesa, bene)"; cat $O/login.log
echo "== login con launchd"; rm -rf "$D"; bash $F on; A="$HOME/Library/LaunchAgents/io.github.fake-broken-screen.plist"; launchctl bootout gui/$UID/io.github.fake-broken-screen
plutil -insert StandardErrorPath -string /tmp/fbs.err "$A"; touch "$D/wait"; launchctl bootstrap gui/$UID "$A"; sleep 5; launchctl print gui/$UID/io.github.fake-broken-screen | grep -E "state|pid|last exit|domain|session"; cat /tmp/fbs.err; echo "in attesa: $(vivi login)"
bash $F off
