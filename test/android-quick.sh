#!/bin/bash
. test/android-lib.sh
adb root; sleep 3; adb wait-for-device; adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS; adb shell settings put system accelerometer_rotation 0
adb shell settings put secure immersive_mode_confirmations confirmed
adb logcat -c
prova(){ adb shell am start-foreground-service -n $PKG/.GlitchService -a try | tail -1; }
dettagli(){ adb shell dumpsys window windows | tr -d '\r' | awk -v p="$PKG" '/Window #/{w=index($0,p"}")>0} w' | grep -E "Window #|mAttrs|isVisible|mHasSurface|Frames|mFullConfiguration|Requested|isReadyForDisplay|mPolicyVisib|animat|Surface: shown" | cut -c1-260; }
adb shell am start -a android.settings.SETTINGS > /dev/null; sleep 3
prova; sleep 9; foto q1-verticale; echo "== verticale"; dettagli
adb shell settings put system user_rotation 1; for i in 1 2 3 4 5; do sleep 1.5; foto q2-orizzontale-$i; done; echo "== orizzontale"; dettagli
echo "== processo"; adb shell "ps -A | grep fakebroken"; P=$(adb shell pidof $PKG); adb shell "debuggerd -b $P" 2>/dev/null | grep -A25 '"main"\|sysTid='$P | head -40; adb shell "top -b -n 1 -p $P" | tail -2
adb shell settings put system user_rotation 0; sleep 4; foto q3-verticale; echo "== di nuovo verticale"; dettagli; angoli; atteso 0 "quattro angoli" 3
adb logcat -d > $O/logcat.txt; grep -E " $P .*|fakebroken|AsyncRotation|ANR" $O/logcat.txt | grep -vE "chatty" | tail -80 | cut -c1-230
adb emu kill
