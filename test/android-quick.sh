#!/bin/bash
. test/android-lib.sh
adb shell appops set $PKG SYSTEM_ALERT_WINDOW allow; adb shell pm grant $PKG android.permission.POST_NOTIFICATIONS 2>/dev/null; adb shell input keyevent HOME
prova(){ adb shell am start -W -n $PKG/.MainActivity > /dev/null 2>&1; sleep 1.5; tocca try_it > /dev/null; sleep 0.5; adb shell input keyevent HOME; }
echo "impostazione all'inizio: $(adb shell settings get secure immersive_mode_confirmations)"
echo "== telefono mai usato a schermo intero"; for i in 1 2 3 4; do prova; atteso 1 "$i guasto" 6; sleep 4; foto n$i; [ $API -ge 29 ] && tocca "Got it" 1; sleep 1.5; angoli; atteso 0 "$i quattro angoli" 3; sleep 1; done
echo "== telefono gia' usato a schermo intero"; adb shell settings put secure immersive_mode_confirmations confirmed; sleep 1
for i in 1 2 3 4; do prova; atteso 1 "$i guasto" 6; sleep 5; foto u$i; angoli; atteso 0 "$i quattro angoli" 3; sleep 1; done
echo "== tasto del volume"; for i in 1 2 3; do prova; atteso 1 "$i guasto" 6; sleep 2; volume 3; atteso 1 "$i tre secondi: resta"; volume 6.5; atteso 0 "$i piu' di cinque secondi: normale" 2; sleep 1; done; foto v-dopo
adb shell dumpsys audio | grep -A12 "STREAM_MUSIC:" | grep -iE "current|index" | head -2
adb emu kill
