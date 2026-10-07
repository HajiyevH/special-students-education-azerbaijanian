#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../app"
flutter drive \
  --driver=test_driver/android_smoke.dart \
  --target=integration_test/app_flow_test.dart \
  --use-application-binary="${ANDROID_PHONE_TEST_APK:-build/app/outputs/flutter-apk/app-debug.apk}" \
  -d emulator-5554 --no-pub 2>&1 | tee /tmp/android-phone-test.log
if grep -E 'Audio playback error|Audio asset not found' /tmp/android-phone-test.log; then
  exit 1
fi
