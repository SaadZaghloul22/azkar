#!/usr/bin/env bash
# Runs on the CI emulator: store screenshots of the app in every language.
set -u
mkdir -p store
FAIL=0
for L in ar en ur id tr fr; do
  flutter drive --driver=test_driver/integration_test.dart \
    --target=integration_test/store_shots_test.dart --dart-define=SHOT_LANG=$L \
    > store/drive_$L.txt 2>&1 || FAIL=1
  tail -3 store/drive_$L.txt
done
mv screenshots/*.png store/ 2>/dev/null || true
ls store
echo "store=$FAIL" > store/status.txt
exit $FAIL
