#!/bin/bash
set -euo pipefail

app=${1:-dist/AppHotkeys.app}
arch=${2:-universal}
case "$arch" in
    universal) architectures=(arm64 x86_64) ;;
    arm64|x86_64) architectures=("$arch") ;;
    *) printf 'Expected universal, arm64 or x86_64.\n' >&2; exit 2 ;;
esac

binary="$app/Contents/MacOS/AppHotkeys"
plist="$app/Contents/Info.plist"
icon="$app/Contents/Resources/AppIcon.icns"
plist_value() { /usr/libexec/PlistBuddy -c "Print :$1" "$plist"; }

[[ -x "$binary" && -s "$icon" ]]
plutil -lint "$plist"
[[ $(plist_value CFBundleIdentifier) == io.github.candy-tong.AppHotkeys ]]
[[ $(plist_value CFBundleExecutable) == AppHotkeys ]]
[[ $(plist_value LSMinimumSystemVersion) == 11.0 ]]
[[ $(plist_value LSUIElement) == true ]]

expected=$(printf '%s\n' "${architectures[@]}" | LC_ALL=C sort | paste -sd ' ' -)
actual=$(xcrun lipo -archs "$binary" | tr ' ' '\n' | LC_ALL=C sort | paste -sd ' ' -)
if [[ "$expected" != "$actual" ]]; then
    printf 'Expected architectures %s. Found %s.\n' "$expected" "$actual" >&2
    exit 1
fi
for architecture in "${architectures[@]}"; do
    minos=$(xcrun vtool -arch "$architecture" -show-build "$binary" | awk '$1 == "minos" { print $2 }')
    if [[ "$minos" != 11.0 && "$minos" != 11.0.0 ]]; then
        printf 'Expected macOS 11.0 for %s. Found %s.\n' "$architecture" "$minos" >&2
        exit 1
    fi
    printf '%s: deployment target macOS %s\n' "$architecture" "$minos"
done
codesign --verify --strict --all-architectures "$app"
