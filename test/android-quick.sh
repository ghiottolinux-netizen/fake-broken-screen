#!/bin/bash
. test/android-lib.sh
adb root; sleep 3; adb wait-for-device; adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
adb logcat -c
prova(){ adb shell am start-foreground-service -n $PKG/.GlitchService -a ${1:-try} > /dev/null; }
echo "== quattro angoli, dieci volte"; adb shell settings put secure immersive_mode_confirmations confirmed; adb shell input keyevent HOME
for i in 1 2 3 4 5 6 7 8 9 10; do prova; sleep $((i % 5 * 2 + 2)); atteso 1 "$i guasto" 5; angoli; atteso 0 "$i normale" 3; sleep 1; done
echo "== subito dopo il messaggio di Android"
for i in 1 2 3 4; do adb shell settings delete secure immersive_mode_confirmations > /dev/null; prova; sleep 3; foto m$i-messaggio; tocca "Got it" 1; sleep 2; foto m$i-dopo; angoli; atteso 0 "$i normale al primo tentativo" 2; [ "$(guasto)" = 1 ] && { angoli; atteso 0 "$i normale al secondo tentativo" 3; }; sleep 1; done
adb shell settings put secure immersive_mode_confirmations confirmed
echo "== tendina"; adb shell am force-stop $PKG
for g in 0.8 1.5 2.5 1.5 0.8 2.5; do prova; sleep 9; atteso 1 "guasto" 3; adb shell input swipe 540 3 540 1500 200; sleep $g; foto t-$g-uno; adb shell input swipe 540 3 540 1500 200; sleep 2; foto t-$g-due; p=$(punto FBS); echo "   pausa $g: notifica $p"; adb shell cmd statusbar collapse; sleep 1; angoli; atteso 0 "normale" 3; sleep 1; done
echo "== finestre"; prova; sleep 4; adb shell input swipe 540 3 540 1500 200; sleep 1; adb shell dumpsys window | tr -d '\r' | grep -iE "transient|mCurrentFocus|mFocusedWindow|ControlTarget|statusBars" | cut -c1-200 | head -30; angoli
adb emu kill
