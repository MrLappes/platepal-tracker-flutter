#!/usr/bin/env bash
# Deep-link checks for the PlatePal contract on a running emulator with the
# tracker debug APK installed. Assertions read a uiautomator dump; a screenshot
# is kept for every step.
#
# Usage: tool/e2e/cross_app_e2e.sh <out-dir>
set -uo pipefail

out="${1:-e2e-out}"
mkdir -p "$out"
package=com.platepal.platepaltracker
repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd)"
fixture="$repo_root/test/fixtures/cross_app/import_dish_v1.json"
import_uri="$(python3 -I -c '
import json, sys
cases = json.load(open(sys.argv[1]))["build"]
print(next(c["uri"] for c in cases if c["id"] == "basic"))' "$fixture")"
dish_name=Lasagne
failures=0

adb_ui() { timeout 40 adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; timeout 20 adb exec-out cat /sdcard/ui.xml; }

# wait_for <pattern> <seconds>: poll the UI dump until the pattern shows up.
wait_for() {
  local pattern="$1" deadline=$((SECONDS + $2))
  while (( SECONDS < deadline )); do
    if adb_ui | grep -qiE "$pattern"; then return 0; fi
    sleep 2
  done
  return 1
}

# check <name> <pattern>: assert, then screenshot and keep the dump.
check() {
  local name="$1" pattern="$2" status=PASS
  wait_for "$pattern" 120 || { status=FAIL; failures=$((failures + 1)); }
  timeout 30 adb exec-out screencap -p >"$out/$name.png"
  adb_ui >"$out/$name.xml"
  printf '%s %s (expected /%s/)\n' "$status" "$name" "$pattern"
}

launch() { timeout 60 adb shell am start -W -a android.intent.action.VIEW -d "$1" "$package" >/dev/null; }

dismiss_system_dialogs() {
  adb shell am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS >/dev/null 2>&1 || true
}

# The launcher can ANR under emulator load; its dialog would hide the app.
adb shell am force-stop com.google.android.apps.nexuslauncher || true

# Seeded app: onboarding is done, so the deep links open straight on top of home.
ADB="$(command -v adb)" bash "$repo_root/tool/screenshots/push_demo_data.sh" en
sleep 5

# (a) cold start: process stopped, link launches it.
adb shell am force-stop "$package"
adb logcat -c
launch "$import_uri"
check a_cold_import "Imported from PlatePal|$dish_name"
check a_cold_import_name "$dish_name"
adb logcat -d | grep -iE 'flutter : (Launch|Initial|Router)|DeepLink|ActivityTaskManager.*START' >"$out/a_cold_import.log" || true

# (b) warm start: app running on another screen, link arrives in the live app.
adb shell am force-stop "$package"
adb shell monkey -p "$package" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 10
dismiss_system_dialogs
launch "$import_uri"
check b_warm_import "Imported from PlatePal"
check b_warm_import_name "$dish_name"

# (d) the connect link opens the PlatePal connect screen.
adb shell am force-stop "$package"
launch 'platepaltracker://connect-platepal'
# The emulator has no PlatePal account or network, so the screen may show
# its connection error instead of the consent text.
check d_connect "Connect accounts|Voluntary|Continue to PlatePal|Waiting for confirmation|Connected with PlatePal|check the connection|Sign in to your account"

# (c) first launch before onboarding: data cleared, link still opens the import.
adb shell pm clear "$package" >/dev/null
sleep 3
adb logcat -c
launch "$import_uri"
if ! wait_for "Imported from PlatePal|$dish_name" 60; then
  # Keep what the first start logged, then retry once: a first start after
  # pm clear on a loaded emulator can stay on the splash screen for minutes.
  echo "first attempt did not show the import, relaunching once"
  adb logcat -d | grep -iE 'flutter|AndroidRuntime|FATAL|ANR|Skipped [0-9]+ frames' | tail -80 >"$out/c_first_attempt.log" || true
  timeout 30 adb exec-out screencap -p >"$out/c_first_attempt.png"
  adb shell am force-stop "$package"
  launch "$import_uri"
fi
check c_first_launch_import "Imported from PlatePal|$dish_name"

if adb logcat -d -s AndroidRuntime:E | grep -q "FATAL EXCEPTION"; then
  echo "FAIL crash found in logcat"
  adb logcat -d -s AndroidRuntime:E >"$out/crash.log"
  failures=$((failures + 1))
fi

echo "failures: $failures"
(( failures == 0 ))
