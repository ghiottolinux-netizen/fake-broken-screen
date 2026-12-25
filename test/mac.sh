#!/bin/bash
O=results; F="$HOME/Downloads/fake-broken-screen.command"; cp fake-broken-screen.command "$F"; chmod -x "$F"
xattr -w com.apple.quarantine "0081;676b0000;Safari;" "$F"; ls -l@ "$F"          # come appena scaricato da un browser
sw_vers; system_profiler SPDisplaysDataType 2>/dev/null | grep -E "Resolution|Chipset"; echo "bash $BASH_VERSION, $(uname -m)"
max(){ perl -e 'alarm shift; exec @ARGV' "$@"; }
foto(){ max 20 screencapture -x $2 $O/$1.png; sips -Z 1100 $O/$1.png > /dev/null 2>&1; }
scrivi(){ max 20 osascript -e "tell application \"System Events\" to keystroke \"$1\"" 2>&1; }
vivi(){ pgrep -f "program.js $1" | wc -l | tr -d ' '; }
fine(){ for i in $(seq 1 $(( $2 * 2 ))); do kill -0 $1 2>/dev/null || break; sleep 0.5; done; kill -0 $1 2>/dev/null && { echo "ANCORA VIVO dopo $2 s"; pkill -f program.js; }; wait $1; echo "codice $?"; }
max 20 osascript -e 'tell application "System Events" to tell every desktop to set picture to "/System/Library/CoreServices/DefaultDesktop.heic"'; sleep 2
for n in 1 2 3 4 5 6; do printf "$n\n4\n" | TERM=xterm max 20 bash "$F" > $O/menu$n.txt 2>&1; done
foto 00-prima
echo "== prova"; bash "$F" try > $O/try.log 2>&1 & P=$!; sleep 3; foto 01; sleep 2.5; foto 02; sleep 6; foto 03 -C; sleep 4; foto 04; echo "attivo: $(vivi try)"; ps -axo pcpu,rss,command | grep "[p]rogram.js" | head -1
echo "== parola"; scrivi "riparo"; sleep 1; echo "dopo parola sbagliata: $(vivi try)"; scrivi "ripara"; sleep 2; echo "dopo la parola: $(vivi try)"; fine $P 40; cat $O/try.log; foto 05-dopo
echo "== uscita di emergenza"; bash "$F" try > $O/try2.log 2>&1 & P=$!; sleep 9; echo "attivo: $(vivi try)"; max 20 osascript -e 'tell application "System Events"' -e 'key down command' -e 'key down option' -e 'delay 1.5' -e 'key up option' -e 'key up command' -e 'end tell'; sleep 2; echo "tasti tenuti troppo poco: $(vivi try)"; max 20 osascript -e 'tell application "System Events"' -e 'key down command' -e 'key down option' -e 'delay 3.2' -e 'key up option' -e 'key up command' -e 'end tell'; sleep 1; echo "tasti tenuti tre secondi: $(vivi try)"; fine $P 45; cat $O/try2.log
echo "== altri tasti, clic, e fine da sola"; T=$(date +%s); bash "$F" try > $O/try3.log 2>&1 & P=$!; sleep 9
for k in 'keystroke tab using command down' 'keystroke "q" using command down' 'keystroke "w" using command down' 'key code 53' 'keystroke "h" using command down' 'keystroke "m" using command down' 'keystroke space using command down' 'key code 126 using control down' 'key code 103'; do max 20 osascript -e "tell application \"System Events\" to $k"; done; sleep 2; foto 06-tasti; echo "attivo: $(vivi try)"; fine $P 60; echo "durata $(( $(date +%s)-T )) s"; cat $O/try3.log
echo "== solo lo sfondo (senza permesso di registrare lo schermo)"; sed '1,/^__PROGRAM__$/d; s/allowed = \$.CGPreflightScreenCaptureAccess()/allowed = false/' "$F" > program.js; grep -c "allowed = false" program.js; osascript -l JavaScript program.js try > $O/try4.log 2>&1 & P=$!; sleep 1.2; foto 07-sfondo-1; sleep 4; foto 07-sfondo-2; sleep 3; scrivi "repariere"; fine $P 40; cat $O/try4.log
echo "== attiva"; bash "$F" on; echo "codice $?"; sleep 3; launchctl print gui/$UID/io.github.fake-broken-screen | grep -E "state|pid|last exit"; echo "in attesa: $(vivi login)"; ls -la "$HOME/Library/Application Support/FakeBrokenScreen"; foto 08-attesa
sblocca(){ max 20 osascript -l JavaScript -e "ObjC.import('Foundation'); \$.NSDistributedNotificationCenter.defaultCenter.postNotificationNameObjectUserInfoDeliverImmediately('com.apple.screenIsUnlocked', \$(), \$(), true)"; }
sblocca; sleep 12; foto 09-sbloccato; scrivi "conserta"; sleep 2; foto 10-riparato; echo "ancora in attesa: $(vivi login)"
echo "== all'accesso"; launchctl kickstart -k gui/$UID/io.github.fake-broken-screen; sleep 17; foto 11-accesso
echo "== lasciato acceso"; for i in 1 2 3; do sleep 30; ps -axo pcpu,rss,etime,command | grep "[p]rogram.js" | head -1 | cut -c1-60; done; foto 12-dopo
scrivi "ripara"; sleep 2; foto 13-riparato; echo "ancora in attesa: $(vivi login)"; ps -axo pcpu,rss,command | grep "[p]rogram.js" | head -1 | cut -c1-60
echo "== video"; sblocca; sleep 3; screencapture -x -V 45 /tmp/v.mov; ls -la /tmp/v.mov; max 120 avconvert --source /tmp/v.mov --preset Preset960x540 --output /tmp/v.mp4 --replace | tail -1; cp /tmp/v.mp4 $O/video.mp4 || cp /tmp/v.mov $O/video.mov; scrivi "repara"; sleep 2; echo "ancora in attesa: $(vivi login)"
echo "== attiva due volte dal menu, poi disattiva"; printf '2\n2\n\n2\n\n4\n' | TERM=xterm max 60 bash "$F" > $O/menu-attiva.txt 2>&1; sleep 2; echo "in attesa: $(vivi login)"; printf '2\n3\n\n4\n' | TERM=xterm max 60 bash "$F" > $O/menu-disattiva.txt 2>&1; sleep 1; echo "processi: $(vivi login)"; ls "$HOME/Library/LaunchAgents" "$HOME/Library/Application Support" | grep -i broken; echo "(niente = pulito)"
