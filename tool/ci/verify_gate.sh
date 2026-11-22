#!/usr/bin/env bash
# Checks that built artifacts hold the study guide only when they should, by strings only its
# code carries: feature_flags' marker (studyGuideBuildMarker, reached from code behind the flag),
# the study guide package's own (studyGuideCodeMarker, its plugin's) and the folder its source
# reads (PublishedStudySource.folder). The last two are in the study guide's code itself, so a
# use of package:study_guide that escaped `if (studyGuideEnabled)` is caught too. A closed-beta or
# preview build must hold every one, which also proves this check can see them; every other build
# (production web, the store releases) must hold none.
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
root="$(dirname "$0")/../.."
# Each string, with the file that must define it: a string the code no longer has would make
# every check below pass for nothing.
markers=(SHY-STUDY-GUIDE-CLOSED-BETA-BUILD SHY-STUDY-GUIDE-PLUGIN-CODE data/study-beta)
sources=(
  packages/feature_flags/lib/feature_flags.dart
  packages/study_guide/lib/src/plugin/study_guide_plugin.dart
  packages/study_guide/lib/src/data/published_study_source.dart
)
for i in "${!markers[@]}"; do
  if ! grep -qF "'${markers[$i]}'" "$root/${sources[$i]}"; then
    echo "::error::${sources[$i]} no longer defines '${markers[$i]}'; update verify_gate.sh with it."
    exit 1
  fi
done

case "$channel" in
  closed-beta | preview) expected=present ;;
  production) expected=absent ;;
  *)
    echo "::error::Unknown release channel '$channel'."
    exit 1
    ;;
esac

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# Which of the markers are in the given files: prints present (all of them), absent (none) or
# partial: <the ones found>.
search() {
  local found=()
  for m in "${markers[@]}"; do
    if grep -aqF "$m" "$@"; then found+=("$m"); fi
  done
  if [ "${#found[@]}" -eq "${#markers[@]}" ]; then
    echo present
  elif [ "${#found[@]}" -eq 0 ]; then
    echo absent
  else
    echo "partial: ${found[*]}"
  fi
}

# Whether the study guide is in the compiled code of one artifact (search's answer).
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
    search "${files[@]}"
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
      search "${files[@]}"
      ;;
    *)
      search "$artifact"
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
      echo "::error::$artifact holds the study guide ($found), which may ship only to the closed beta and branch previews (packages/feature_flags)."
    else
      echo "::error::$artifact is a $channel build without all of the study guide's markers ($found): the flag didn't reach the build, or verify_gate.sh can no longer see them."
    fi
  else
    echo "$artifact: study guide $found, as expected for $channel."
  fi
done

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  printf '%s\n' "$summary" >> "$GITHUB_STEP_SUMMARY"
fi
exit "$failed"
