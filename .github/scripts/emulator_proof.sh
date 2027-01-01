#!/usr/bin/env bash
# Runs inside the Android emulator after boot.
#
# The question is the one the issue asks: does a RELEASE build of this app open
# and stay up, and does it come up in Arabic and in English with a real screen
# on each? A launch crash in this fleet happens inside androidx.startup before
# any Dart runs, so a green test suite says nothing about it.
set +e

PKG=$(sed -n 's/^PKG=//p' apk/package.txt | head -1)
ACT=$(sed -n 's/^ACT=//p' apk/package.txt | head -1)
APK=$(find apk -name '*.apk' | head -1)
mkdir -p proof
echo "== package ${PKG} activity ${ACT} apk ${APK}"
if [ -z "${PKG}" ] || [ -z "${ACT}" ] || [ -z "${APK}" ]; then
  echo "VERDICT: nothing to install or launch"
  exit 1
fi

adb install -r "${APK}"
echo "install exit: $?"
adb shell pm list packages | grep -i roidnet

fail=0
for loc in ar en; do
  echo "== switching device locale to ${loc}"
  adb root >/dev/null 2>&1
  sleep 2
  adb shell "setprop persist.sys.locale ${loc}; setprop ctl.restart zygote" >/dev/null 2>&1
  # The framework restarts, so wait for the package manager AND a booted system
  # before launching; launching into a half-started framework gives an empty pid
  # with nothing in the log, which is not the crash this proof is looking for.
  adb wait-for-device
  for i in $(seq 1 90); do
    booted=$(adb shell getprop sys.boot_completed 2>/dev/null | tr -d '\r')
    if [ "${booted}" = "1" ] && adb shell pm list packages 2>/dev/null | grep -q "${PKG}"; then break; fi
    sleep 2
  done
  sleep 20
  adb shell am force-stop "${PKG}" >/dev/null 2>&1
  sleep 2
  adb logcat -c
  adb shell am start -W -n "${PKG}/${ACT}"
  echo "launch exit: $?"
  sleep 25
  PID=$(adb shell pidof "${PKG}")
  echo "locale=${loc} pid=[${PID}]"
  adb shell screencap -p "/sdcard/proof_${loc}.png"
  adb pull "/sdcard/proof_${loc}.png" "proof/${loc}_release.png" >/dev/null 2>&1
  adb logcat -d > "proof/logcat_${loc}.txt"
  if [ -n "${PID}" ] && ! grep -q "FATAL EXCEPTION" "proof/logcat_${loc}.txt"; then
    echo "locale=${loc}: alive 20s after launch, no FATAL EXCEPTION"
  else
    echo "locale=${loc}: FAILED - pid empty or FATAL EXCEPTION"
    grep -n -B 2 -A 10 "FATAL EXCEPTION" "proof/logcat_${loc}.txt" | head -60
    fail=1
  fi
done

ls -la proof
if [ "${fail}" -eq 0 ]; then
  echo "VERDICT: the release build opened and stayed up in Arabic and in English"
  exit 0
fi
echo "VERDICT: the release build did not survive in at least one language"
exit 1
