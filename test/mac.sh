#!/bin/bash
O=results; F=fake-broken-screen.command; sw_vers; system_profiler SPDisplaysDataType | grep -E "Resolution|Chipset"; id -un
foto(){ screencapture -x $O/$1.png; sips -Z 1100 $O/$1.png > /dev/null 2>&1; }
scrivi(){ osascript -e "tell application \"System Events\" to keystroke \"$1\"" 2>&1; }
vivi(){ pgrep -f "program.js $1" | wc -l | tr -d ' '; }
bash -n $F && echo "bash 3.2 ok: $BASH_VERSION"
echo "== menu"; for n in 1 2 3 4 5 6; do printf "$n\n4\n" | TERM=xterm bash $F 2>&1 | grep -aE "^  1 = |^  [A-ZÉ ]+$" | tail -2; done; echo "Invio:"; printf "\n4\n" | TERM=xterm bash $F 2>&1 | tail -4
foto 00-prima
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
