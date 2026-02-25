#!/usr/bin/env bash
# run_integration_tests.sh
# Boots an iOS Simulator, runs all integration tests, and reports results.
#
# Usage:
#   ./run_integration_tests.sh              # auto-picks iPhone 16 Pro simulator
#   ./run_integration_tests.sh "iPad Pro 11-inch (M4)"   # specify device name
#
# Requirements: Xcode, Flutter SDK, iOS Simulators installed.

set -euo pipefail

DEVICE_NAME="${1:-iPhone 16 Pro}"
APP_DIR="$(cd "$(dirname "$0")/app" && pwd)"

echo "================================================"
echo "  Səsim AAC – Integration Test Runner"
echo "================================================"
echo ""

# ── 1. Find simulator UDID ───────────────────────────────────────────────────
echo "🔍 Looking for simulator: $DEVICE_NAME"
UDID=$(xcrun simctl list devices available -j \
  | python3 -c "
import json, sys
data = json.load(sys.stdin)
for runtime, devices in data['devices'].items():
    for d in devices:
        if d['name'] == sys.argv[1] and d['isAvailable']:
            print(d['udid'])
            sys.exit(0)
print('')
" "$DEVICE_NAME")

if [ -z "$UDID" ]; then
  echo "❌ Simulator '$DEVICE_NAME' not found."
  echo "   Available simulators:"
  xcrun simctl list devices available | grep "iPhone\|iPad" | sed 's/^/     /'
  exit 1
fi
echo "   Found: $UDID"

# ── 2. Boot simulator (if not already running) ──────────────────────────────
STATE=$(xcrun simctl list devices -j | python3 -c "
import json, sys
data = json.load(sys.stdin)
for rt, devs in data['devices'].items():
    for d in devs:
        if d['udid'] == sys.argv[1]:
            print(d['state'])
            sys.exit(0)
" "$UDID")

if [ "$STATE" != "Booted" ]; then
  echo "🚀 Booting simulator..."
  xcrun simctl boot "$UDID"
  open -a Simulator
  echo "   Waiting for simulator to be ready..."
  xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1 || sleep 5
else
  echo "✅ Simulator already booted"
fi

# ── 3. Install dependencies ──────────────────────────────────────────────────
echo ""
echo "📦 Getting Flutter dependencies..."
cd "$APP_DIR"
flutter pub get

# ── 4. Run integration tests ─────────────────────────────────────────────────
echo ""
echo "🧪 Running integration tests on '$DEVICE_NAME'..."
echo "   (This takes ~30-60 seconds for the app to build and tests to run)"
echo ""

if flutter test integration_test/app_flow_test.dart \
    -d "$UDID" \
    --reporter=expanded \
    2>&1; then
  echo ""
  echo "================================================"
  echo "  ✅ All integration tests PASSED"
  echo "================================================"
  exit 0
else
  echo ""
  echo "================================================"
  echo "  ❌ Some integration tests FAILED"
  echo "================================================"
  exit 1
fi
