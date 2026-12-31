#!/bin/sh
# Builds the app for the web, into build/web, as it is deployed. Everything it runs on comes with it: by default the
# engine is fetched from Google's www.gstatic.com, which filtered connections may block, and then nothing opens.
set -e
cd "$(dirname "$0")/.."
flutter build web --release --wasm --base-href=/ --no-web-resources-cdn
# For reading the engine's stack traces; nobody downloads them.
find build/web -name '*.symbols' -delete
