#!/usr/bin/env bash
# Checks that built artifacts hold the study guide only when they should: its marker string
# (studyGuideBuildMarker in packages/feature_flags) is in the compiled code only when the study
# guide is compiled in. A closed-beta build must have it, which also proves this check can see it;
# every other build must not.
#
#   tool/ci/verify_gate.sh <channel> <artifact...>
#
# An artifact is a web build directory (build/web), an .apk, an .aab, an .ipa, or a compiled file
# (the iOS App.framework/App, libapp.so). Paths are relative to the caller's directory.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "usage: $0 <production|preview|closed-beta> <artifact...>" >&2
  exit 2
fi

channel=$1
shift
marker=SHY-STUDY-GUIDE-CLOSED-BETA-BUILD
# The marker must be the one the app compiles in, or every check below passes for nothing.
flags="$(dirname "$0")/../../packages/feature_flags/lib/feature_flags.dart"
if ! grep -q "'$marker'" "$flags"; then
  echo "::error::$flags no longer defines the marker $marker; update verify_gate.sh with it."
  exit 1
fi

case "$channel" in
  closed-beta) expected=present ;;
  production | preview) expected=absent ;;
  *)
    echo "::error::Unknown release channel '$channel'."
    exit 1
    ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Whether the marker is in the compiled code of one artifact: prints present or absent.
scan() {
  local artifact=$1
  if [ -d "$artifact" ]; then
    # A web build: dart2js's main.dart.js (which --wasm also emits, as the fallback) and the
    # dart2wasm module with its JS glue.
    local files=()
    while IFS= read -r -d '' f; do files+=("$f"); done < <(
      find "$artifact" -type f \( -name '*.js' -o -name '*.mjs' -o -name '*.wasm' \) -print0)
    if [ "${#files[@]}" -eq 0 ]; then
      echo "::error::$artifact has no compiled web code." >&2
      return 1
    fi
    if grep -aqF "$marker" "${files[@]}"; then echo present; else echo absent; fi
    return 0
  fi
  if [ ! -f "$artifact" ]; then
    echo "::error::$artifact doesn't exist." >&2
    return 1
  fi
  case "$artifact" in
    *.apk | *.aab | *.ipa)
      local dir
      dir="$work/$(basename "$artifact")"
      mkdir -p "$dir"
      # The Dart code is libapp.so in an APK or bundle, App.framework/App in an IPA.
      unzip -qo "$artifact" '*libapp.so' '*App.framework/App' -d "$dir" 2>/dev/null || true
      local files=()
      while IFS= read -r -d '' f; do files+=("$f"); done < <(
        find "$dir" -type f \( -name libapp.so -o -path '*App.framework/App' \) -print0)
      if [ "${#files[@]}" -eq 0 ]; then
        echo "::error::$artifact has no compiled Dart code (libapp.so or App.framework/App)." >&2
        return 1
      fi
      if grep -aqF "$marker" "${files[@]}"; then echo present; else echo absent; fi
      ;;
    *)
      if grep -aqF "$marker" "$artifact"; then echo present; else echo absent; fi
      ;;
  esac
}

failed=0
summary="### Study guide gate ($channel)"$'\n\n'"| Artifact | Study guide | Expected |"$'\n'"| --- | --- | --- |"
for artifact in "$@"; do
  found=$(scan "$artifact")
  summary+=$'\n'"| \`$artifact\` | $found | $expected |"
  if [ "$found" != "$expected" ]; then
    failed=1
    if [ "$expected" = absent ]; then
      echo "::error::$artifact holds the study guide, which may ship only to the closed beta (packages/feature_flags)."
    else
      echo "::error::$artifact is a closed-beta build without the study guide's marker: the flag didn't reach the build, or verify_gate.sh can no longer see it."
    fi
  else
    echo "$artifact: study guide $found, as expected for $channel."
  fi
done

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  printf '%s\n' "$summary" >> "$GITHUB_STEP_SUMMARY"
fi
exit "$failed"
