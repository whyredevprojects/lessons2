#!/usr/bin/env bash
# The only place CI runs `flutter build` for the app (tool/ci/check_gate.sh fails a workflow that
# runs it anywhere else). It sets the build-time flags that packages/feature_flags reads, from the
# release channel alone, so no caller can turn the study guide on for a build that isn't the
# closed beta.
#
#   tool/ci/flutter_build.sh <channel> <flutter build arguments...>
#
# channel: production (master's web deploy, Play internal/beta/production, TestFlight), preview
# (branch previews, which are public) or closed-beta (Play alpha, the TestFlight closed_beta lane).
# It runs in apps/shaar_hayichud, wherever it is called from.
set -euo pipefail

if [ "$#" -lt 2 ]; then
  echo "usage: $0 <production|preview|closed-beta> <flutter build arguments...>" >&2
  exit 2
fi

channel=$1
shift

# The study guide ships only to the closed beta until permission is given (packages/feature_flags,
# "When permission is given" in apps/shaar_hayichud/README.md).
case "$channel" in
  closed-beta) study_guide=true ;;
  production | preview) study_guide=false ;;
  *)
    echo "::error::Unknown release channel '$channel': use production, preview or closed-beta."
    exit 1
    ;;
esac

# The flags come from here only: a caller passing its own would decide what the channel decides.
for arg in "$@"; do
  case "$arg" in
    *STUDY_GUIDE* | *RELEASE_CHANNEL* | --dart-define-from-file*)
      echo "::error::flutter_build.sh sets the build flags itself; remove '$arg'."
      exit 1
      ;;
  esac
done

cd "$(dirname "$0")/../../apps/shaar_hayichud"
echo "Building for the $channel channel (study guide: $study_guide): flutter build $*"
flutter build "$@" \
  --dart-define=RELEASE_CHANNEL="$channel" \
  --dart-define=STUDY_GUIDE="$study_guide"
