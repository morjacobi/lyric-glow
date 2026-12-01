#!/usr/bin/env bash
# Builds the app and packages it as build/LyricGlow-<version>.dmg (drag-to-Applications layout).
set -euo pipefail
cd "$(dirname "$0")/.."

VERSION="${VERSION:-$(tr -d '[:space:]' < version.txt)}"
export VERSION
scripts/bundle.sh

STAGE=build/dmg-stage
DMG="build/LyricGlow-${VERSION}.dmg"
rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
cp -R build/LyricGlow.app "$STAGE/"
ln -s /Applications "$STAGE/Applications"

hdiutil create -volname "LyricGlow ${VERSION}" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
rm -rf "$STAGE"
(cd build && shasum -a 256 "LyricGlow-${VERSION}.dmg" > "LyricGlow-${VERSION}.dmg.sha256")
echo "Created $DMG"
