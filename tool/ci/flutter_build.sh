#!/usr/bin/env bash
# The only place CI runs `flutter build` for the app (tool/ci/check_gate.sh fails a workflow that
# runs it anywhere else). It sets the build-time flags that packages/feature_flags reads, from the
# release channel alone, so no caller can turn the study guide on for a build that isn't the
# closed beta or a branch preview.
#
#   tool/ci/flutter_build.sh <channel> <flutter build arguments...>
#
# channel: production (master's web deploy, Play internal/beta/production, TestFlight), preview
# (branch previews: unlisted pages.dev URLs, with the study guide for the owner's review) or
# closed-beta (Play alpha, the TestFlight closed_beta lane).
# It runs in apps/shaar_hayichud, wherever it is called from.
#
# A preview build also takes STUDY_DATA_BASE from the environment, if set: the site to fetch the
# study guide's /data/study-beta/ from instead of the app's own (packages/feature_flags). Other
# channels ignore it.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "usage: $0 <production|preview|closed-beta> <flutter build arguments...>" >&2
  exit 2
fi

channel=$1
shift

# The study guide ships only to the closed beta, and to the branch previews for the owner's review,
# until permission is given (packages/feature_flags, "When permission is given" in
# apps/shaar_hayichud/README.md).
study_data_base=
case "$channel" in
  closed-beta) study_guide=true ;;
  preview)
    study_guide=true
    study_data_base=${STUDY_DATA_BASE:-}
    ;;
  production) study_guide=false ;;
  *)
    echo "::error::Unknown release channel '$channel': use production, preview or closed-beta."
    exit 1
    ;;
esac

# The flags come from here only: a caller passing its own would decide what the channel decides.
for arg in "$@"; do
  case "$arg" in
    *STUDY_GUIDE* | *RELEASE_CHANNEL* | *STUDY_DATA_BASE* | --dart-define-from-file*)
      echo "::error::flutter_build.sh sets the build flags itself; remove '$arg'."
      exit 1
      ;;
  esac
done

cd "$(dirname "$0")/../../apps/shaar_hayichud"
echo "Building for the $channel channel (study guide: $study_guide${study_data_base:+, from $study_data_base}): flutter build $*"
flutter build "$@" \
  --dart-define=RELEASE_CHANNEL="$channel" \
  --dart-define=STUDY_GUIDE="$study_guide" \
  --dart-define=STUDY_DATA_BASE="$study_data_base"
