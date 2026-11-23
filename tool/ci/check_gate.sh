#!/usr/bin/env bash
# Lints the closed-beta gate (ci.yml runs it on every pull request): it fails a change that would
# let a build other than the closed beta or a branch preview turn the study beta (every study
# series, not only the public ones) on, or skip the check that it's off.
# See "Closed beta" in apps/shaar_hayichud/README.md for the rules it keeps.
#
#   tool/ci/check_gate.sh        (from anywhere in the repository)
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 1

failed=0
fail() {
  echo "::error::$*"
  failed=1
}
# Lines of the given files that aren't YAML or shell comments.
code_lines() { grep -HnE "$1" "${@:2}" 2>/dev/null | grep -vE '^[^:]+:[0-9]+:[[:space:]]*#'; }

ci_files=$(find .github -type f \( -name '*.yml' -o -name '*.yaml' \) | sort)

# 1. The app is built only through tool/ci/flutter_build.sh, which sets the flags from the channel.
# shellcheck disable=SC2086
if hits=$(code_lines 'flutter[[:space:]]+build' $ci_files); then
  fail "Run flutter build through tool/ci/flutter_build.sh, not directly:"$'\n'"$hits"
fi
# shellcheck disable=SC2086
if hits=$(code_lines 'STUDY_BETA|STUDY_GUIDE|RELEASE_CHANNEL|dart-define' $ci_files); then
  fail "Workflows never pass build flags; tool/ci/flutter_build.sh sets them from the channel:"$'\n'"$hits"
fi

# 2. Every workflow or action that builds the app checks the build afterwards.
for f in $ci_files; do
  if grep -q 'flutter_build\.sh' "$f" && ! grep -q 'verify_gate\.sh' "$f"; then
    fail "$f builds the app (flutter_build.sh) but never checks it with tool/ci/verify_gate.sh."
  fi
done

# 3. Only the closed-beta callers and the reusable workflows name the closed-beta channel.
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -e "$f" ] || continue
  case "$(basename "$f")" in
    *-closed-beta.yml | _*.yml) continue ;;
  esac
  if hits=$(code_lines 'closed-beta' "$f"); then
    fail "Only the *-closed-beta.yml workflows may build the closed-beta channel:"$'\n'"$hits"
  fi
done

# 3b. The preview channel has the study beta too (for the owner's review), so only the branch
# previews (unlisted pages.dev URLs) may build it.
for f in .github/workflows/*.yml .github/workflows/*.yaml; do
  [ -e "$f" ] || continue
  [ "$(basename "$f")" = branch-preview.yml ] && continue
  if hits=$(code_lines '(channel|CHANNEL)[^#]*preview' "$f"); then
    fail "Only branch-preview.yml may build the preview channel, which has the study beta:"$'\n'"$hits"
  fi
done

# 4. The flags are read in packages/feature_flags/lib only.
dart_files=$(find apps packages -name '*.dart' -not -path '*/build/*' -not -path '*/.dart_tool/*' \
  -not -path 'packages/feature_flags/lib/*' | sort)
# shellcheck disable=SC2086
if hits=$(grep -HnE "fromEnvironment\(\s*['\"](STUDY_BETA|STUDY_GUIDE|RELEASE_CHANNEL|STUDY_DATA_BASE)" $dart_files); then
  fail "Read the build flags through package:feature_flags only:"$'\n'"$hits"
fi

# 5. The study guide's package is used by the app alone, and ships no assets (assets are bundled
# in every build, so beta guides there would reach production).
# shellcheck disable=SC2086
if hits=$(grep -HnE "package:study_guide/" $dart_files | grep -vE '^(apps/shaar_hayichud|packages/study_guide)/'); then
  fail "Only apps/shaar_hayichud may import package:study_guide:"$'\n'"$hits"
fi
for pubspec in $(find apps packages -name pubspec.yaml -not -path '*/build/*' | sort); do
  case "$pubspec" in
    apps/shaar_hayichud/pubspec.yaml | packages/study_guide/pubspec.yaml) continue ;;
  esac
  if grep -qE '^[[:space:]]+study_guide:' "$pubspec"; then
    fail "$pubspec depends on study_guide; only apps/shaar_hayichud may."
  fi
done
if [ -f packages/study_guide/pubspec.yaml ] && grep -qE '^[[:space:]]+assets:' packages/study_guide/pubspec.yaml; then
  fail "packages/study_guide/pubspec.yaml declares assets, which every build would bundle; ship its content from the network or as Dart constants."
fi

if [ "$failed" -eq 0 ]; then
  echo "The closed-beta gate is intact."
fi
exit "$failed"
