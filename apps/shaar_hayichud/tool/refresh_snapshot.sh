#!/bin/bash
# Refresh the bundled data snapshot from a shaar-hayichud-sections checkout
# whose data build has run (cd data/tools && yarn build-data).
#   tool/refresh_snapshot.sh /path/to/shaar-hayichud-sections
# Run before a release; commit the result.
set -euo pipefail
src="${1:?usage: $0 /path/to/shaar-hayichud-sections}/data/dist/v1"
here="$(cd "$(dirname "$0")/.." && pwd)"
[ -f "$src/catalog.json" ] || { echo "No $src/catalog.json: run yarn build-data there first" >&2; exit 1; }
cp "$src/catalog.json" "$here/assets/catalog.json"
for d in chapters alignments/chapters; do
  rm -rf "$here/assets/data/v1/$d"
  mkdir -p "$here/assets/data/v1/$d"
  cp "$src/$d"/*.json "$here/assets/data/v1/$d/"
done
# Identifies this snapshot; the app drops network copies cached under an
# older one (they could be older than the new bundle).
echo "$(git -C "$1" rev-parse --short HEAD 2>/dev/null || echo unknown) $(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  > "$here/assets/data/v1/snapshot.txt"
echo "Snapshot refreshed from $src"
