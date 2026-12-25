#!/bin/bash
# android.sh <livello API>
. test/android-lib.sh
adb logcat -c
echo "== schermata"; apri; foto 01-inglese; tocca language; sleep 1; foto 02-lingue
if [ $API = 35 ]; then for l in Español Français Deutsch Português Italiano; do tocca $l; sleep 2; foto lingua-$l-1; adb shell input swipe 540 1900 540 300 400; sleep 1; foto lingua-$l-2; adb shell input swipe 540 300 540 1900 400; sleep 1; [ $l = Italiano ] || { tocca language; sleep 1; }; done; else tocca Italiano; fi; sleep 2; foto 03-italiano
echo "== prima prova: chiede il permesso"; tocca try_it; sleep 1; foto 04-permesso; tocca Continua; sleep 4; foto 05-impostazioni; [ $API -ge 30 ] && { tocca FBS; sleep 2; }; tocca "Allow display over other apps"; sleep 1; foto 06-permesso-dato; for i in 1 2 3; do adb shell dumpsys activity activities | grep -iE "ResumedActivity" | grep -q $PKG && break; adb shell input keyevent BACK; sleep 1.5; done; echo "   indietro: $i"
atteso 1 "dato il permesso, la prova parte da sola" 5; sleep 3; foto 07-prova; tocca "Got it" 1; sleep 2; angoli; atteso 0 "i quattro angoli la chiudono" 3; sleep 28; atteso 0 "(finita comunque)"
echo "== seconda prova"; apri; tocca try_it; T=$(date +%s); adb shell input keyevent HOME; sleep 0.4; foto 08-prova-1; sleep 3.6; foto 09-prova-5; sleep 5; foto 10-prova-10; atteso 1 "attiva"
adb shell "input tap 960 330; input tap 120 330; input tap 960 2150; input tap 120 2150"; sleep 0.5; atteso 1 "angoli nell'ordine sbagliato: resta"; echo "   passati $(( $(date +%s) - T )) s"
atteso 0 "dopo 30 secondi finisce da sola" 25; echo "   passati $(( $(date +%s) - T )) s"; servizio 0 "e il servizio si spegne"
echo "== attiva"; adb shell input keyevent HOME; apri; tocca turn; sleep 2; foto 12-notifiche; [ $API -ge 33 ] && tocca Allow; sleep 1; foto 13-attivo; servizio 1 "servizio in attesa"; atteso 0 "schermo ancora normale"
adb shell locksettings set-pin 1234 | tail -1; blocca; sleep 5; atteso 0 "acceso ma bloccato: niente"; foto 14-bloccato; sblocca; atteso 0 "appena sbloccato: normale"; atteso 1 "qualche secondo dopo lo sblocco: guasto" 15; sleep 9; foto 15-sbloccato
for k in HOME BACK APP_SWITCH VOLUME_UP; do adb shell input keyevent $k; done; adb shell input tap 540 1200; adb shell input swipe 540 2390 540 1200 150; sleep 3; foto 11-tasti; atteso 1 "tasti e gesti: resta"
blocca; sblocca; sleep 5; atteso 1 "bloccato e sbloccato di nuovo: ancora guasto"; angoli; atteso 0 "quattro angoli: normale" 3; sleep 8; atteso 0 "resta normale fino al prossimo sblocco"; servizio 1 "ma il servizio aspetta ancora"
echo "== chiamate"; blocca; sblocca; atteso 1 "guasto" 15; sleep 8; adb emu gsm call 5551234 > /dev/null; sleep 4; foto 23-chiamata-in-arrivo; adb emu gsm cancel 5551234 > /dev/null; sleep 1; blocca; sleep 2; foto 24-bloccato-durante-il-guasto; adb shell am start -a com.android.phone.EmergencyDialer.DIAL 2>&1 | grep -i error; sleep 4; foto 25-emergenza; adb shell input keyevent BACK; adb shell input keyevent HOME; sblocca; sleep 4; angoli; atteso 0 "quattro angoli: normale" 3
echo "== uscita di emergenza: tasto del volume ($TASTI)"; blocca; sblocca; atteso 1 "guasto" 15; volume 3; sleep 1; atteso 1 "tre secondi: resta"; volume 6; atteso 0 "sei secondi: normale" 3; sleep 6; atteso 0 "resta normale fino al prossimo sblocco"; servizio 1 "il servizio aspetta ancora"
echo "== uscita di emergenza: notifica"; blocca; sblocca; atteso 1 "guasto" 15; sleep 6
for i in 1 2 3 4; do adb shell "input swipe 540 3 540 1500 700; sleep 0.8; input swipe 540 30 540 1700 700"; sleep 2.5; p=$(punto FBS); [ "$p" != ASSENTE ] && break; adb shell cmd statusbar collapse; sleep 4; done; echo "   tentativi: $i, notifica: $p"
if [ "$(punto Disattiva)" = ASSENTE ] && [ "$p" != ASSENTE ]; then set -- $p; adb shell input swipe $1 $2 $1 $(($2 + 500)) 400; sleep 1.5; fi; foto 18-notifica-aperta
tocca Disattiva; atteso 0 "la notifica lo spegne" 4; servizio 0 "servizio spento"; adb shell cmd statusbar collapse; sleep 1; foto 19-dopo
echo "== riavvio"; apri; tocca turn; sleep 1; servizio 1 "attivo"
[ $API -ge 29 ] && { adb reboot; sleep 8; aspetta 45; atteso 0 "riavviato e bloccato: niente"; sblocca; atteso 1 "dopo il primo sblocco: guasto" 90; sleep 6; foto 20-riavvio; angoli; atteso 0 "quattro angoli: normale" 3; }
echo "== orizzontale"; adb shell settings put system accelerometer_rotation 0; blocca; sblocca; atteso 1 "guasto" 15; sleep 8; apri; adb shell settings put system user_rotation 1; sleep 12; foto 22-orizzontale; atteso 1 "girato: ancora guasto"
adb shell "input tap 200 150; input tap 2200 150; input tap 2200 950; input tap 200 950"; atteso 0 "quattro angoli in orizzontale: normale" 3; adb shell settings put system user_rotation 0; sleep 2; angoli
echo "== disattiva"; adb shell input keyevent HOME; apri; tocca turn; sleep 1; servizio 0 "servizio spento"; foto 21-spento; blocca; sblocca; sleep 8; atteso 0 "dopo lo sblocco: normale"
if [ $API = 35 ]; then echo "== video"; apri; tocca turn; sleep 1; adb shell input keyevent HOME; blocca; sblocca; atteso 1 "guasto" 15; adb shell screenrecord --time-limit 45 --size 540x1200 /sdcard/v.mp4; adb pull /sdcard/v.mp4 $O/video.mp4 | tail -1; angoli; fi
echo "== errori"; adb logcat -d | grep -E "FATAL|AndroidRuntime: (java|Caused|Process)|WindowManager.*$PKG.*(denied|Permission)" | head -30; echo "(niente = pulito)"
adb emu kill
