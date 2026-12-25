#!/bin/bash
export PATH="$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"
export ANDROID_AVD_HOME="$HOME/.android/avd"; mkdir -p "$ANDROID_AVD_HOME"
PKG=io.github.ghiottolinux_netizen.fakebrokenscreen; O=results
IMG="system-images;android-35;google_apis;x86_64"
yes | sdkmanager --install "$IMG" emulator platform-tools > /dev/null 2>&1; echo "sdkmanager $?"
echo no | avdmanager create avd -n t -k "$IMG" -d pixel_6 --force | tail -1
emulator -avd t -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect -memory 4096 > $O/emulator.log 2>&1 &
aspetta(){ timeout 240 adb wait-for-device || { echo "emulatore assente"; tail -5 $O/emulator.log; exit 1; }; for i in $(seq 1 150); do [ "$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')" = 1 ] && break; sleep 2; done; sleep 12; }
aspetta; adb shell getprop ro.build.version.release
adb shell settings put global window_animation_scale 0; adb shell settings put system screen_off_timeout 600000
# firma provvisoria, solo per la prova
keytool -genkeypair -keystore t.jks -storepass prova1 -keypass prova1 -alias t -keyalg RSA -validity 100 -dname CN=t > /dev/null 2>&1
BT=$(ls -d $ANDROID_HOME/build-tools/* | tail -1); cp $O/app-release-unsigned.apk t.apk; $BT/apksigner sign --ks t.jks --ks-pass pass:prova1 t.apk; ls -la t.apk
adb install t.apk
foto(){ timeout 30 adb exec-out screencap -p > $O/$1.png; }
punto(){ rm -f u.xml; timeout 40 adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb pull /sdcard/u.xml u.xml > /dev/null 2>&1; python3 - "$1" <<'PY'
import re,sys; s=open('u.xml',encoding='utf8').read(); m=re.search(r'<node[^>]*(?:resource-id="[^"]*/%s"|text="%s")[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"'%(sys.argv[1],sys.argv[1]),s)
print((int(m[1])+int(m[3]))//2,(int(m[2])+int(m[4]))//2) if m else print("ASSENTE")
PY
}
tocca(){ p=$(punto "$1"); echo "tocco $1: $p"; [ "$p" = ASSENTE ] || adb shell input tap $p; }
vivo(){ adb shell dumpsys window windows | grep -c "Window #.*$PKG}" ; }
sopra(){ echo "   finestra del guasto presente: $(adb shell dumpsys window windows | grep -A3 "u0 $PKG}" | grep -c 'ty=APPLICATION_OVERLAY')"; }
angoli(){ for p in "120 330" "960 330" "960 2150" "120 2150"; do adb shell input tap $p; done; }
adb logcat -c
echo "== schermata"; adb shell am start -W -n $PKG/.MainActivity | grep Status; sleep 2; foto 01-inglese; tocca language; sleep 1; foto 02-lingue; tocca Italiano; sleep 2; foto 03-italiano
echo "== senza permesso: lo chiede"; tocca try_it; sleep 1; foto 04-permesso; tocca Continua; sleep 3; foto 05-impostazioni; adb shell dumpsys activity activities | grep -m1 -i ResumedActivity
adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell input keyevent BACK; sleep 1; adb shell dumpsys activity activities | grep -m1 -i ResumedActivity; sopra; angoli; sleep 1; echo "chiuso con gli angoli:"; sopra
echo "== prova"; adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS; adb shell am start -n $PKG/.MainActivity > /dev/null; sleep 1; tocca try_it; adb shell input keyevent HOME; sleep 0.5; foto 06-prova-1; sleep 3.5; foto 07-prova-5; sleep 5; foto 08-prova-10; sopra
echo "== un bambino che ci prova"; adb shell input keyevent HOME; adb shell input keyevent BACK; adb shell input keyevent APP_SWITCH; adb shell input tap 540 1200; adb shell input swipe 540 2380 540 900 200; adb shell input keyevent VOLUME_UP; sleep 1; foto 09-tasti; sopra
adb shell input swipe 540 5 540 1400 250; sleep 1.5; foto 10-tendina; adb shell cmd statusbar collapse; sleep 0.5
echo "== si chiude da sola dopo 30 s"; sleep 18; sopra; foto 11-fine
echo "== attiva, blocca, sblocca"; adb shell locksettings set-pin 1234; adb shell am start -n $PKG/.MainActivity > /dev/null; sleep 1.5; tocca turn; sleep 1; foto 12-attivo
adb shell input keyevent HOME; adb shell input keyevent SLEEP; sleep 2; adb shell input keyevent WAKEUP; sleep 5; echo "schermo acceso ma ancora bloccato:"; sopra
sblocca(){ adb shell wm dismiss-keyguard; sleep 1; adb shell input text 1234; adb shell input keyevent ENTER; }
sblocca; sleep 1; echo "appena sbloccato:"; sopra; sleep 9; echo "10 secondi dopo:"; sopra; foto 13-sbloccato
adb shell input tap 540 1200; angoli; sleep 1; echo "dopo gli angoli:"; sopra; adb shell dumpsys activity services $PKG | grep -E "isForeground|ServiceRecord" | head -2
echo "== riavvio"; adb reboot; sleep 5; aspetta; sblocca; sleep 14; sopra; foto 14-riavvio; angoli; sleep 1; sopra
echo "== disattiva dalla notifica"; adb shell cmd statusbar expand-notifications; sleep 2; foto 15-notifica; adb shell cmd statusbar collapse
adb shell am start -n $PKG/.MainActivity > /dev/null; sleep 1.5; tocca turn; sleep 1; foto 16-spento; echo "servizio dopo Disattiva: $(adb shell dumpsys activity services $PKG | grep -c ServiceRecord)"
echo "== errori"; adb logcat -d | grep -E "AndroidRuntime|FATAL|$PKG.*(Exception|Error)" | head -30
adb emu kill
