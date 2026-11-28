#!/bin/bash
set -euo pipefail

project=$(cd "$(dirname "$0")/.." && pwd)
cd "$project"
developer=$(xcode-select -p)
frameworks="$developer/Library/Developer/Frameworks"
if [[ -d "$frameworks/Testing.framework" && -f "$developer/Library/Developer/usr/lib/lib_TestingInterop.dylib" ]]; then
    # Some standalone Command Line Tools installations do not add these search paths.
    set -- -Xswiftc -F -Xswiftc "$frameworks" \
        -Xlinker -rpath -Xlinker "$frameworks" \
        -Xlinker -rpath -Xlinker "$developer/Library/Developer/usr/lib" "$@"
fi
exec swift test --disable-xctest -Xswiftc -warnings-as-errors "$@"
