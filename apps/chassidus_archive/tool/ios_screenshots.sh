#!/usr/bin/env bash
# Takes the App Store listing's pictures on a Mac: runs the app in an iPhone and an iPad simulator
# (integration_test/store_screenshots_test.dart) and takes a picture each time the test says a page
# is ready. Run from the app's folder, with the folder to write to:
#   tool/ios_screenshots.sh build/screenshots [iphone|ipad]
set -euo pipefail
out=${1:?the folder to write to}

# App Store Connect takes these sizes for every iPhone (1320x2868) and iPad (2064x2752).
runtime=$(xcrun simctl list runtimes ios -j | python3 -c '
import json, sys
found = [r for r in json.load(sys.stdin)["runtimes"] if r["isAvailable"]]
print(max(found, key=lambda r: [int(n) for n in r["version"].split(".")])["identifier"])')

# The newest simulator whose name matches: names change with each year's devices.
newest() {
  xcrun simctl list devicetypes -j | python3 -c '
import json, re, sys
found = [t for t in json.load(sys.stdin)["devicetypes"] if re.search(sys.argv[1], t["name"])]
print(found[-1]["identifier"])' "$1"
}

shoot() {
  local kind=$1 type=$2 device status=0
  device=$(xcrun simctl create "store-$kind" "$type" "$runtime")
  xcrun simctl bootstatus "$device" -b > /dev/null
  xcrun simctl status_bar "$device" override --time 9:41 --batteryState charged \
    --batteryLevel 100 --wifiBars 3 --cellularBars 4
  mkdir -p "$out"
  # The reporter that prints as it goes: on GitHub the default one holds every line until the test
  # ends, and the app is gone by then. The alarm ends a run whose app never launches.
  perl -e 'alarm shift; exec @ARGV' 420 flutter test --reporter expanded \
    integration_test/store_screenshots_test.dart -d "$device" 2>&1 |
    while IFS= read -r line; do
      printf '%s\n' "$line"
      if [[ $line =~ SCREENSHOT\ ([a-z0-9_]+) ]]; then
        xcrun simctl io "$device" screenshot --type jpeg --mask ignored \
          "$out/${kind}_${BASH_REMATCH[1]}.jpg" < /dev/null
      fi
    done || status=$?
  xcrun simctl delete "$device"
  # Two pictures alike mean they weren't of the app's pages.
  if [[ $status -eq 0 && $(shasum "$out/$kind"_*.jpg | cut -d' ' -f1 | sort -u | wc -l) -ne 5 ]]; then
    echo "Expected 5 different $kind pictures" >&2
    status=1
  fi
  return "$status"
}

# A simulator sometimes never launches the app, so each gets a second try.
for kind in ${2:-iphone ipad}; do
  case $kind in
    iphone) type=$(newest '^iPhone 1[67] Pro Max$') ;;
    ipad) type=$(newest '^iPad Pro 13-inch') ;;
  esac
  shoot "$kind" "$type" || shoot "$kind" "$type"
done
