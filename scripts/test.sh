#!/usr/bin/env bash
# Runs the tests. With only the Command Line Tools installed (no Xcode),
# swift-testing lives in a framework folder that SwiftPM doesn't search by default.
set -euo pipefail
cd "$(dirname "$0")/.."
FW="$(xcode-select -p)/Library/Developer/Frameworks"
LIB="$(xcode-select -p)/Library/Developer/usr/lib"
if [[ -d "$FW/Testing.framework" ]]; then
  exec swift test \
    -Xswiftc -F -Xswiftc "$FW" \
    -Xlinker -F -Xlinker "$FW" \
    -Xlinker -rpath -Xlinker "$FW" \
    -Xlinker -rpath -Xlinker "$LIB" "$@"
fi
exec swift test "$@"
