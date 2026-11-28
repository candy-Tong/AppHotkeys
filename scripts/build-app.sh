#!/bin/bash
set -euo pipefail

usage() {
    printf 'Usage: %s [--native]\nBuilds dist/AppHotkeys.app. The default builds arm64 and x86_64.\n' "$0"
}

case "${1:-}" in
    '') architectures=(arm64 x86_64) ;;
    --native) architectures=("$(uname -m)") ;;
    --help|-h) usage; exit 0 ;;
    *) usage >&2; exit 2 ;;
esac
if [[ $# -gt 1 ]]; then usage >&2; exit 2; fi

project=$(cd "$(dirname "$0")/.." && pwd)
cd "$project"
output="$project/dist"
mkdir -p "$output"
lock="$output/.build-lock"
if ! mkdir "$lock"; then
    printf 'Another build owns dist. If it was interrupted, remove dist/.build-lock and retry.\n' >&2
    exit 1
fi
staging=''
cleanup() {
    if [[ -n "$staging" ]]; then rm -rf "$staging"; fi
    rmdir "$lock"
}
trap cleanup EXIT
staging=$(mktemp -d "$output/.apphotkeys.XXXXXXXX")
app="$staging/AppHotkeys.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp Resources/Info.plist "$app/Contents/Info.plist"
cp Resources/AppIcon.icns "$app/Contents/Resources/AppIcon.icns"

binaries=()
for architecture in "${architectures[@]}"; do
    build=(swift build --configuration release --triple "${architecture}-apple-macosx11.0" \
        --scratch-path "$project/.build/package-$architecture")
    "${build[@]}" --product AppHotkeys
    binary_path=$("${build[@]}" --show-bin-path)
    binaries+=("$binary_path/AppHotkeys")
done

if [[ ${#binaries[@]} -eq 1 ]]; then
    cp "${binaries[0]}" "$app/Contents/MacOS/AppHotkeys"
else
    xcrun lipo -create "${binaries[@]}" -output "$app/Contents/MacOS/AppHotkeys"
fi
chmod 0755 "$app/Contents/MacOS/AppHotkeys"
codesign --force --sign - "$app"
if [[ ${#architectures[@]} -eq 1 ]]; then
    "$project/scripts/verify-app.sh" "$app" "${architectures[0]}"
else
    "$project/scripts/verify-app.sh" "$app"
fi

if [[ -e "$output/AppHotkeys.app" ]]; then
    mv "$output/AppHotkeys.app" "$staging/previous.app"
fi
if ! mv "$app" "$output/AppHotkeys.app"; then
    if [[ -e "$staging/previous.app" ]]; then mv "$staging/previous.app" "$output/AppHotkeys.app"; fi
    exit 1
fi
printf 'Built %s\n' "$output/AppHotkeys.app"
