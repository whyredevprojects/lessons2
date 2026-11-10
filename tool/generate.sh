#!/bin/bash
# Generates the build_runner outputs (*.g.dart, *.freezed.dart), which are not
# committed. Run from anywhere after `dart pub get` (or `melos bootstrap`).
#
# Hive's field-index lock (packages/*/lib/hive/hive_adapters.g.yaml) IS
# committed: it fixes the field numbers stored on users' devices. If
# generation changed it, the adapters no longer match stored data (or the
# generator ran without the code it reads), so fail; a deliberate model
# change commits the updated lock.
set -euo pipefail
cd "$(dirname "$0")/.."
dart run melos run build_runner
if ! git diff --quiet -- '*hive_adapters.g.yaml'; then
  git --no-pager diff -- '*hive_adapters.g.yaml'
  echo "::error::Code generation changed a Hive field-index lock (hive_adapters.g.yaml). Run tool/generate.sh locally, review and commit the change if it is intended." >&2
  exit 1
fi
