#!/bin/bash
. test/android-lib.sh
adb root; sleep 3; adb wait-for-device; adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null
adb logcat -c; adb shell settings put secure immersive_mode_confirmations confirmed; adb shell input keyevent HOME
prova(){ adb shell am start-foreground-service -n $PKG/.GlitchService -a ${1:-try} > /dev/null; }
echo "== tendina"; n=0
while IFS='|' read -r nome gesti <&3; do n=$((n + 1)); r=""
  for i in 1 2 3; do prova; sleep 8; adb shell "$gesti" < /dev/null; sleep 1.5; p=$(punto FBS); [ "$p" = ASSENTE ] && p=$(punto "Turn off"); r="$r [$p]"; [ $i = 1 ] && foto g$n; adb shell cmd statusbar collapse < /dev/null; sleep 1; angoli < /dev/null; sleep 1; done; echo "$nome:$r"
done 3<<'G'
mezzo secondo|input swipe 540 3 540 1500 200; sleep 0.5; input swipe 540 3 540 1500 200
un secondo|input swipe 540 3 540 1500 200; sleep 1; input swipe 540 3 540 1500 200
un secondo, dalla barra|input swipe 540 3 540 1500 200; sleep 1; input swipe 540 60 540 1500 400
un secondo, lento|input swipe 540 3 540 1500 200; sleep 1; input swipe 540 3 540 1500 700
tutti e due lenti|input swipe 540 3 540 1500 700; sleep 0.8; input swipe 540 30 540 1700 700
tre scorrimenti|input swipe 540 3 540 1500 300; sleep 0.6; input swipe 540 20 540 1500 300; sleep 0.6; input swipe 540 20 540 1500 300
G
echo "== senza il guasto"; adb shell input swipe 540 3 540 1500 200; sleep 2; foto g-senza; echo "$(punto Manage) $(punto 'Do Not Disturb')"; adb shell cmd statusbar collapse
echo "== bloccato durante il guasto"; adb shell locksettings set-pin 1234 | tail -1; prova wait; prova; sleep 3; blocca; sleep 1; adb shell input swipe 540 3 540 1500 300; sleep 2; foto g-bloccato; echo "FBS dalla schermata di blocco: $(punto FBS)"
adb emu kill
