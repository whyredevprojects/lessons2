#!/usr/bin/env bash
# Checks that built artifacts hold the study beta only when they should, by strings only its code
# carries: feature_flags' marker (studyBetaBuildMarker, reached from code behind the flag) and the
# folder of the beta export (StudyEdition.beta's, in the study guide's source), so a use of the
# beta export that escaped `if (studyBetaEnabled)` is caught too. A closed-beta or preview build
# must hold both, which also proves this check can see them; every other build (production web,
# the store releases) must hold neither. Every build must hold the study guide itself (its
# plugin's marker, studyGuideCodeMarker): the public edition of the series allowed publication.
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
# every check below pass for nothing. The beta's markers, then the study guide's own.
markers=(SHY-STUDY-BETA-BUILD data/study-beta/v1)
sources=(
  packages/feature_flags/lib/feature_flags.dart
  packages/study_guide/lib/src/data/published_study_source.dart
)
guide_marker=SHY-STUDY-GUIDE-PLUGIN-CODE
guide_source=packages/study_guide/lib/src/plugin/study_guide_plugin.dart
for i in "${!markers[@]}"; do
  if ! grep -qF "'${markers[$i]}'" "$root/${sources[$i]}"; then
    echo "::error::${sources[$i]} no longer defines '${markers[$i]}'; update verify_gate.sh with it."
    exit 1
  fi
done
if ! grep -qF "'$guide_marker'" "$root/$guide_source"; then
  echo "::error::$guide_source no longer defines '$guide_marker'; update verify_gate.sh with it."
  exit 1
fi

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

# Which of the beta's markers are in the given files: prints present (all of them), absent (none)
# or partial: <the ones found>; then, with "no study guide", if the guide's own marker is missing.
search() {
  local guide=""
  grep -aqF "$guide_marker" "$@" || guide=", no study guide"
  local found=()
  for m in "${markers[@]}"; do
    if grep -aqF "$m" "$@"; then found+=("$m"); fi
  done
  if [ "${#found[@]}" -eq "${#markers[@]}" ]; then
    echo "present$guide"
  elif [ "${#found[@]}" -eq 0 ]; then
    echo "absent$guide"
  else
    echo "partial: ${found[*]}$guide"
  fi
}

# Whether the study beta (and the study guide) is in the compiled code of one artifact (search's
# answer).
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
summary="### Study beta gate ($channel)"$'\n\n'"| Artifact | Study beta | Expected |"$'\n'"| --- | --- | --- |"
for artifact in "$@"; do
  found=$(scan "$artifact")
  summary+=$'\n'"| \`$artifact\` | $found | $expected |"
  if [ "$found" != "$expected" ]; then
    failed=1
    case "$found" in
      *"no study guide")
        echo "::error::$artifact has no study guide ($guide_marker): every build should have its public edition, and this check can no longer see it."
        ;;
    esac
    if [ "$expected" = absent ] && [ "${found%, no study guide}" != absent ]; then
      echo "::error::$artifact holds the study beta (${found%, no study guide}), which may ship only to the closed beta and branch previews (packages/feature_flags)."
    elif [ "$expected" = present ] && [ "${found%, no study guide}" != present ]; then
      echo "::error::$artifact is a $channel build without all of the study beta's markers (${found%, no study guide}): the flag didn't reach the build, or verify_gate.sh can no longer see them."
    fi
  else
    echo "$artifact: study beta $found, and the study guide, as expected for $channel."
  fi
done

if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  printf '%s\n' "$summary" >> "$GITHUB_STEP_SUMMARY"
fi
exit "$failed"
