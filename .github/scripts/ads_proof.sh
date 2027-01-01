#!/usr/bin/env bash
# Runs inside the emulator. The app is built in PROFILE mode with ADMOB_PROOF=true,
# so it serves Google's public test units and every placement is live. The screen
# fires the placements on a fixed clock (PROOF_ADS_SEQUENCE) and this script
# photographs at the matching seconds, because Flutter exposes no tappable nodes.
set +e
PKG=$(sed -n 's/^PKG=//p' apk/package.txt | head -1)
ACT=$(sed -n 's/^ACT=//p' apk/package.txt | head -1)
APK=$(find apk -name '*.apk' | head -1)
mkdir -p proof
adb install -r "${APK}"; echo "install exit: $?"
adb logcat -c
adb shell am start -W -n "${PKG}/${ACT}"
shot() { adb shell screencap -p "/sdcard/$1.png"; adb pull "/sdcard/$1.png" "proof/$1.png" >/dev/null 2>&1; }

sleep 20; shot 01_banner_and_native          # banner + native, nothing covering them
sleep 12; shot 02_interstitial               # fired at t=25
adb shell input tap 1010 95                  # close the interstitial (top-right X)
sleep 34; shot 03_app_open                   # fired at t=60
adb shell input tap 1010 95                  # close the app-open ad
sleep 34; shot 04_rewarded                   # fired at t=95
adb logcat -d > proof/logcat.txt
echo "== ads lines"; grep -i -E 'Ads: |AdsInit' proof/logcat.txt | tail -20
echo "== verdict"
for f in 01_banner_and_native 02_interstitial 03_app_open 04_rewarded; do
  test -s "proof/$f.png" && echo "$f: captured" || echo "$f: MISSING"
done
ls -la proof
exit 0
