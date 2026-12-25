# funzioni comuni: accende il telefono simulato e installa l'app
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
BT=$(ls -d $ANDROID_HOME/build-tools/* | tail -1); cp $O/app-release-unsigned.apk t.apk; $BT/apksigner sign --ks t.jks --ks-pass pass:prova1 t.apk; [ -f fake-broken-screen.apk ] && cp fake-broken-screen.apk t.apk && echo "app firmata: $(sha256sum t.apk)"; adb install t.apk | tail -1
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
guasto(){ adb shell dumpsys window windows | tr -d '\r' | awk -v p="$PKG" '/Window #/{w=index($0,p"}")>0} w&&/ty=(APPLICATION_OVERLAY|2038)/{n++} END{print n+0}'; }
atteso(){ local g i; for i in $(seq 1 ${3:-1}); do g=$(guasto); [ "$g" = "$1" ] && break; sleep 1; done; [ "$g" = "$1" ] && echo "OK   $2" || echo "NO   $2 (atteso $1, trovato $g)"; }   # atteso <0|1> <che cosa> [secondi di pazienza]
servizio(){ local s=$(adb shell dumpsys activity services $PKG | grep -c "isForeground=true"); [ "$s" = "$1" ] && echo "OK   $2" || echo "NO   $2 (atteso $1, trovato $s)"; }
volume(){ adb shell "sendevent $TASTI 1 114 1; sendevent $TASTI 0 0 0; sleep $1; sendevent $TASTI 1 114 0; sendevent $TASTI 0 0 0"; }   # tiene premuto il tasto del volume
angoli(){ adb shell "input tap 120 330; input tap 960 330; input tap 960 2150; input tap 120 2150"; sleep 1; }
apri(){ adb shell am start -W -n $PKG/.MainActivity > /dev/null 2>&1; sleep 2; }
blocca(){ adb shell input keyevent HOME; adb shell input keyevent SLEEP; sleep 2; adb shell input keyevent WAKEUP; sleep 1; }
sblocca(){ adb shell wm dismiss-keyguard; sleep 1.5; adb shell input text 1234; adb shell input keyevent ENTER; }
adb root > /dev/null; sleep 3; adb wait-for-device; TASTI=$(adb shell getevent -lp 2>/dev/null | tr -d '\r' | awk '/add device/{d=$4} /VOLUMEDOWN/&&!f{print d; f=1}')
