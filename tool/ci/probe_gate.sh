#!/usr/bin/env bash
# Tests the study guide flag's logic and that the compiler removes the code behind it, in seconds:
# compiles packages/feature_flags/tool/probe.dart ahead of time (a release build, like the app's)
# with each combination of the build flags, and checks its marker is in the executable only for
# the closed beta and the branch previews. ci.yml runs it; it needs the workspace's packages fetched (flutter pub get).
#
#   tool/ci/probe_gate.sh
set -euo pipefail
cd "$(dirname "$0")/../.."

marker=SHY-STUDY-GUIDE-CLOSED-BETA-BUILD
out=$(mktemp -d)
trap 'rm -rf "$out"' EXIT

# channel, STUDY_GUIDE, whether the marker is expected. dev is any build that didn't go through
# tool/ci/flutter_build.sh: a release build of it must leave the study guide out too.
cases="
production true absent
preview true present
preview false absent
closed-beta false absent
dev true absent
dev false absent
closed-beta true present
"

failed=0
while read -r channel requested expected; do
  [ -n "$channel" ] || continue
  exe="$out/probe-$channel-$requested"
  dart compile exe packages/feature_flags/tool/probe.dart -o "$exe" \
    -DRELEASE_CHANNEL="$channel" -DSTUDY_GUIDE="$requested" > /dev/null
  if grep -aqF "$marker" "$exe"; then found=present; else found=absent; fi
  if [ "$found" = "$expected" ]; then
    echo "RELEASE_CHANNEL=$channel STUDY_GUIDE=$requested: study guide $found, as expected."
  else
    echo "::error::RELEASE_CHANNEL=$channel STUDY_GUIDE=$requested: study guide $found, expected $expected (packages/feature_flags)."
    failed=1
  fi
done <<< "$cases"
exit "$failed"
