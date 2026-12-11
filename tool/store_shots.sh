#!/usr/bin/env bash
# Runs on the CI emulator: store screenshots of the app in every language.
set -u
mkdir -p store
FAIL=0
declare -A TZ=([ar]=Asia/Riyadh [en]=Europe/London [ur]=Asia/Karachi [id]=Asia/Jakarta [tr]=Europe/Istanbul [fr]=Europe/Paris)
adb root >/dev/null 2>&1; sleep 3
for L in ar en ur id tr fr; do
  # prayer times are shown in the phone's local time, so match the city used for each language
  adb shell "setprop persist.sys.timezone ${TZ[$L]}" >/dev/null 2>&1
  adb shell "cmd alarm set-timezone ${TZ[$L]}" >/dev/null 2>&1
  echo "$L tz=$(adb shell getprop persist.sys.timezone)"
  flutter drive --driver=test_driver/integration_test.dart \
    --target=integration_test/store_shots_test.dart --dart-define=SHOT_LANG=$L \
    > store/drive_$L.txt 2>&1 || FAIL=1
  tail -3 store/drive_$L.txt
done
mv screenshots/*.png store/ 2>/dev/null || true
ls store
echo "store=$FAIL" > store/status.txt
exit $FAIL
