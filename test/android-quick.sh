#!/bin/bash
. test/android-lib.sh
adb root; sleep 3; adb wait-for-device
adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null; adb shell input keyevent HOME; adb shell settings put secure immersive_mode_confirmations confirmed
prova(){ adb shell am start -W -n $PKG/.MainActivity > /dev/null 2>&1; sleep 1.5; tocca try_it > /dev/null; sleep 0.5; adb shell input keyevent HOME; }
echo "== dispositivi con il tasto del volume"; adb shell getevent -lp 2>/dev/null | grep -E "add device|VOLUMEDOWN|name:" | grep -B2 VOLUMEDOWN; D=$(adb shell getevent -lp 2>/dev/null | tr -d '\r' | awk '/add device/{d=$4} /VOLUMEDOWN/{print d; exit}'); echo "dispositivo: $D"
echo "== comando dell'emulatore"; prova; sleep 3; (timeout 9 adb shell getevent -lt > $O/getevent.txt 2>&1 &) ; sleep 1; volume 6.5; sleep 2; grep -c VOLUME $O/getevent.txt; head -5 $O/getevent.txt; atteso 0 "comando dell'emulatore" 1
sleep 20
echo "== sendevent"; for i in 1 2 3; do prova; atteso 1 "$i guasto" 6; sleep 2; adb shell "sendevent $D 1 114 1; sendevent $D 0 0 0; sleep 3; sendevent $D 1 114 0; sendevent $D 0 0 0"; sleep 1; atteso 1 "$i tre secondi: resta"; adb shell "sendevent $D 1 114 1; sendevent $D 0 0 0; sleep 6; sendevent $D 1 114 0; sendevent $D 0 0 0"; atteso 0 "$i sei secondi: normale" 2; sleep 1; done
prova; sleep 3; adb shell "sendevent $D 1 114 1; sendevent $D 0 0 0; sleep 2"; adb shell dumpsys input | grep -iE "FocusedWindow|FocusedApp|RecentQueue|KeyEvent|FocusRequest" | cut -c1-260 | tail -25; adb shell "sendevent $D 1 114 0; sendevent $D 0 0 0"
adb emu kill
