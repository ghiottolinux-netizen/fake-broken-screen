#!/bin/bash
# android.sh <livello API>
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export ANDROID_AVD_HOME="$HOME/.android/avd"; mkdir -p "$ANDROID_AVD_HOME"
API=$1; PKG=io.github.ghiottolinux_netizen.fakebrokenscreen; O=results
IMG="system-images;android-$API;google_apis;x86_64"; API=${API%%.*}
yes 2>/dev/null | sdkmanager --install "$IMG" emulator platform-tools > /dev/null 2>&1
echo no | avdmanager create avd -n t -k "$IMG" -d pixel_6 --force > /dev/null 2>&1; echo "avd $?"
emulator -avd t -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -memory 4096 -cores 4 > $O/emulator.log 2>&1 &
aspetta(){ timeout 240 adb wait-for-device || { echo "emulatore assente"; tail -5 $O/emulator.log; exit 1; }; for i in $(seq 1 150); do [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 2; done; sleep ${1:-25}; }
aspetta; echo "Android $(adb shell getprop ro.build.version.release)"
adb shell settings put system screen_off_timeout 600000; adb shell settings put global hide_error_dialogs 1
keytool -genkeypair -keystore t.jks -storepass prova1 -keypass prova1 -alias t -keyalg RSA -validity 100 -dname CN=t > /dev/null 2>&1      # firma provvisoria, solo per la prova
BT=$(ls -d $ANDROID_HOME/build-tools/* | tail -1); cp $O/app-release-unsigned.apk t.apk; $BT/apksigner sign --ks t.jks --ks-pass pass:prova1 t.apk; adb install t.apk | tail -1
foto(){ timeout 30 adb exec-out screencap -p > $O/$1.png; }
punto(){ rm -f u.xml; timeout 40 adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; timeout 20 adb pull /sdcard/u.xml u.xml > /dev/null 2>&1; adb shell rm -f /sdcard/u.xml; python3 - "$1" <<'PY'
import html,re,sys
try: s=open('u.xml',encoding='utf8').read()
except OSError: print("ASSENTE"); sys.exit()
for n in re.findall(r'<node[^>]*>',s):
    a={k:html.unescape(v) for k,v in re.findall(r'([\w-]+)="([^"]*)"',n)}
    if sys.argv[1].lower() in (a.get('text','').lower(),a.get('content-desc','').lower(),a.get('resource-id','').split('/')[-1].lower()):
        x=list(map(int,re.findall(r'\d+',a['bounds']))); print((x[0]+x[2])//2,(x[1]+x[3])//2); break
else: print("ASSENTE")
PY
}
tocca(){ local p i; for i in $(seq 1 ${2:-3}); do p=$(punto "$1"); [ "$p" != ASSENTE ] && break; sleep 1; done; echo "   tocco $1: $p"; [ "$p" != ASSENTE ] && adb shell input tap $p; }
guasto(){ adb shell dumpsys window windows | tr -d '\r' | awk -v p="$PKG" '/Window #/{w=index($0,p"}")>0} w&&/ty=APPLICATION_OVERLAY/{n++} END{print n+0}'; }
atteso(){ local g=$(guasto); [ "$g" = "$1" ] && echo "OK   $2" || echo "NO   $2 (atteso $1, trovato $g)"; }
servizio(){ local s=$(adb shell dumpsys activity services $PKG | grep -c "isForeground=true"); [ "$s" = "$1" ] && echo "OK   $2" || echo "NO   $2 (atteso $1, trovato $s)"; }
angoli(){ for p in "120 330" "960 330" "960 2150" "120 2150"; do adb shell input tap $p; done; sleep 1; }
apri(){ adb shell am start -W -n $PKG/.MainActivity > /dev/null 2>&1; sleep 2; }
blocca(){ adb shell input keyevent HOME; adb shell input keyevent SLEEP; sleep 2; adb shell input keyevent WAKEUP; sleep 1; }
sblocca(){ adb shell wm dismiss-keyguard; sleep 1.5; adb shell input text 1234; adb shell input keyevent ENTER; }
adb logcat -c
echo "== schermata"; apri; foto 01-inglese; tocca language; sleep 1; foto 02-lingue; tocca Italiano; sleep 2; foto 03-italiano
echo "== prima prova: chiede il permesso"; tocca try_it; sleep 1; foto 04-permesso; tocca Continua; sleep 4; foto 05-impostazioni; [ $API -ge 30 ] && { tocca FBS; sleep 2; }; tocca "Allow display over other apps"; sleep 1; foto 06-permesso-dato; for i in 1 2 3; do adb shell dumpsys activity activities | grep -iE "ResumedActivity" | grep -q $PKG && break; adb shell input keyevent BACK; sleep 1.5; done; echo "   indietro: $i"
atteso 1 "dato il permesso, la prova parte da sola"; sleep 3; foto 07-prova; tocca "Got it" 1; sleep 1; angoli; atteso 0 "i quattro angoli la chiudono"
echo "== seconda prova"; apri; tocca try_it; T=$(date +%s); adb shell input keyevent HOME; sleep 0.4; foto 08-prova-1; sleep 3.6; foto 09-prova-5; sleep 5; foto 10-prova-10; atteso 1 "attiva"
adb shell input tap 960 330; adb shell input tap 120 330; adb shell input tap 960 2150; adb shell input tap 120 2150; sleep 0.5; atteso 1 "angoli nell'ordine sbagliato: resta"
for k in HOME BACK APP_SWITCH VOLUME_UP; do adb shell input keyevent $k; done; adb shell input tap 540 1200; adb shell input swipe 540 2390 540 1200 150; sleep 2.5; foto 11-tasti; atteso 1 "tasti e gesti: resta"
sleep $(( 33 - $(date +%s) + T )); atteso 0 "dopo 30 secondi finisce da sola"; servizio 0 "e il servizio si spegne"
echo "== attiva"; adb shell input keyevent HOME; apri; tocca turn; sleep 2; foto 12-notifiche; [ $API -ge 33 ] && tocca Allow; sleep 1; foto 13-attivo; servizio 1 "servizio in attesa"; atteso 0 "schermo ancora normale"
adb shell locksettings set-pin 1234 | tail -1; blocca; sleep 5; atteso 0 "acceso ma bloccato: niente"; foto 14-bloccato; sblocca; sleep 0.7; atteso 0 "appena sbloccato: normale"; sleep 5; atteso 1 "qualche secondo dopo lo sblocco: guasto"; sleep 5; foto 15-sbloccato
blocca; sblocca; sleep 4; atteso 1 "bloccato e sbloccato di nuovo: ancora guasto"; angoli; atteso 0 "quattro angoli: normale"; sleep 6; atteso 0 "resta normale fino al prossimo sblocco"; servizio 1 "ma il servizio aspetta ancora"
echo "== uscita di emergenza dalla notifica"; blocca; sblocca; sleep 8; atteso 1 "guasto"
for i in 1 2; do adb shell input swipe 540 3 540 1500 200; sleep 2; foto 16-scorrimento-$i; p=$(punto FBS); [ "$p" != ASSENTE ] && break; done; echo "   scorrimenti: $i, notifica: $p"
if [ "$(punto Disattiva)" = ASSENTE ] && [ "$p" != ASSENTE ]; then set -- $p; adb shell input swipe $1 $2 $1 $(($2 + 500)) 400; sleep 1.5; fi; foto 18-notifica-aperta
tocca Disattiva; sleep 1.5; atteso 0 "la notifica lo spegne"; servizio 0 "servizio spento"; adb shell cmd statusbar collapse; sleep 1; foto 19-dopo
echo "== riavvio"; apri; tocca turn; sleep 1; servizio 1 "attivo"; adb reboot; sleep 8; aspetta 45; atteso 0 "riavviato e bloccato: niente"; sblocca; sleep 25; atteso 1 "dopo il primo sblocco: guasto"; foto 20-riavvio; angoli; atteso 0 "quattro angoli: normale"
echo "== orizzontale"; blocca; sblocca; sleep 13; adb shell settings put system accelerometer_rotation 0; adb shell am start -a android.settings.SETTINGS > /dev/null; adb shell settings put system user_rotation 1; sleep 4; foto 22-orizzontale; atteso 1 "girato: ancora guasto"
if [ $API = 35 ]; then echo "== video"; adb shell settings put system user_rotation 0; adb shell input keyevent HOME; adb shell screenrecord --time-limit 45 --size 540x1200 /sdcard/v.mp4; adb pull /sdcard/v.mp4 $O/video.mp4 | tail -1; adb shell settings put system user_rotation 1; sleep 2; fi
for p in "200 150" "2200 150" "2200 950" "200 950"; do adb shell input tap $p; done; sleep 1; atteso 0 "quattro angoli in orizzontale: normale"; adb shell settings put system user_rotation 0; sleep 2
echo "== disattiva"; apri; tocca turn; sleep 1; servizio 0 "servizio spento"; foto 21-spento; blocca; sblocca; sleep 6; atteso 0 "dopo lo sblocco: normale"
echo "== errori"; adb logcat -d | grep -E "FATAL|AndroidRuntime: (java|Caused|Process)|WindowManager.*$PKG.*(denied|Permission)" | head -30; echo "(niente = pulito)"
adb emu kill
