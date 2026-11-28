#!/bin/bash
set -euo pipefail

: "${APPHOTKEYS_SIGN_IDENTITY:?Set APPHOTKEYS_SIGN_IDENTITY to a Developer ID Application identity.}"
: "${APPHOTKEYS_NOTARY_PROFILE:?Set APPHOTKEYS_NOTARY_PROFILE to an existing notarytool keychain profile.}"

case "$APPHOTKEYS_SIGN_IDENTITY" in
    'Developer ID Application: '*) ;;
    *) printf 'A Developer ID Application identity is required.\n' >&2; exit 2 ;;
esac

project=$(cd "$(dirname "$0")/.." && pwd)
cd "$project"
./scripts/build-app.sh
staging=$(mktemp -d "$project/dist/.notary.XXXXXXXX")
trap 'rm -rf "$staging"' EXIT
app="$staging/AppHotkeys.app"
ditto dist/AppHotkeys.app "$app"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$app/Contents/Info.plist")
archive="AppHotkeys-$version-universal.zip"
if [[ -e "dist/$archive" || -e "dist/$archive.sha256" ]]; then
    printf 'Found existing release files for version %s.\n' "$version" >&2
    exit 1
fi

codesign --force --timestamp --options runtime --sign "$APPHOTKEYS_SIGN_IDENTITY" "$app"
./scripts/verify-app.sh "$app"
ditto -c -k --keepParent "$app" "$staging/submission.zip"
xcrun notarytool submit "$staging/submission.zip" --keychain-profile "$APPHOTKEYS_NOTARY_PROFILE" --wait
xcrun stapler staple "$app"
xcrun stapler validate "$app"
spctl --assess --type execute --verbose=2 "$app"
ditto -c -k --keepParent "$app" "$staging/$archive"
(cd "$staging" && shasum -a 256 "$archive" > "$archive.sha256")
mv "$staging/$archive" "$staging/$archive.sha256" dist/
printf 'Created dist/%s and its checksum.\n' "$archive"
