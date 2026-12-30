#!/bin/bash
# Entitlements live in an app's signature, and `flutter build ipa --no-codesign` leaves none, so the
# export would sign an app without them: it takes them from the archive.
#   put <Runner.xcarchive> <Runner.entitlements>   signs the archive for nobody (ad hoc), with them
#   check <Runner.app or .ipa> <Runner.entitlements>   fails when a domain of theirs isn't in it
set -euo pipefail

domains() { /usr/libexec/PlistBuddy -c 'Print :com.apple.developer.associated-domains' "$1" | sed -n 's/^ *\(webcredentials:.*\)$/\1/p'; }

case "$1" in
  put)
    app="$2/Products/Applications/Runner.app"
    # What is inside an app is signed before it.
    find "$app/Frameworks" -maxdepth 1 \( -name '*.framework' -o -name '*.dylib' \) -exec codesign --force --sign - {} \;
    codesign --force --sign - --entitlements "$3" --generate-entitlement-der "$app"
    "$0" check "$app" "$3"
    ;;
  check)
    app="$2"
    tmp=$(mktemp -d)
    trap 'rm -rf "$tmp"' EXIT
    if [[ "$app" == *.ipa ]]; then
      unzip -q "$app" 'Payload/*' -d "$tmp"
      app="$tmp/Payload/Runner.app"
    fi
    codesign -d --entitlements "$tmp/found.plist" --xml "$app"
    wanted=$(domains "$3")
    [ -n "$wanted" ]
    while read -r domain; do
      if ! domains "$tmp/found.plist" | grep -qxF "$domain"; then
        echo "error: $app is signed without $domain. Is Associated Domains on for its App ID in the Apple developer account?" >&2
        exit 1
      fi
    done <<< "$wanted"
    echo "Signed with: $wanted"
    ;;
esac
