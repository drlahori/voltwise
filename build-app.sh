#!/bin/bash
# Builds "Voltwise.app" into ./build
#
#   ./build-app.sh                          build for this Mac, ad-hoc signed (for you)
#   UNIVERSAL=1 ./build-app.sh              Apple silicon + Intel (needs full Xcode)
#   SIGN_ID="Developer ID Application: Your Name (TEAMID)" ./build-app.sh
#                                           signed for distribution to other people
set -euo pipefail
cd "$(dirname "$0")"

NAME="Voltwise"
APP="build/Voltwise.app"

ARCH_FLAGS=()
if [[ "${UNIVERSAL:-0}" == "1" ]]; then ARCH_FLAGS=(--arch arm64 --arch x86_64); fi

echo "▸ Compiling…"
swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"}
BIN_DIR=$(swift build -c release ${ARCH_FLAGS[@]+"${ARCH_FLAGS[@]}"} --show-bin-path)

echo "▸ Assembling app bundle…"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/$NAME" "$APP/Contents/MacOS/$NAME"
cp Resources/Info.plist "$APP/Contents/Info.plist"
if [[ -n "${RELEASE_VERSION:-}" ]]; then
  # Downloadable release (built by GitHub Actions): updates come from GitHub Releases.
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $RELEASE_VERSION" "$APP/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Add :VoltwiseChannel string release" "$APP/Contents/Info.plist"
else
  # Built from source: lets the app's Update button find this folder and know which version it is.
  /usr/libexec/PlistBuddy -c "Add :VoltwiseSourceDir string \"$(pwd)\"" "$APP/Contents/Info.plist"
  /usr/libexec/PlistBuddy -c "Add :VoltwiseCommit string $(git rev-parse HEAD 2>/dev/null || echo)" "$APP/Contents/Info.plist"
fi
if [[ -f Resources/AppIcon.icns ]]; then
  cp Resources/AppIcon.icns "$APP/Contents/Resources/"
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$APP/Contents/Info.plist"
fi

echo "▸ Signing…"
if [[ -n "${SIGN_ID:-}" ]]; then
  codesign --force --options runtime --timestamp --sign "$SIGN_ID" "$APP"
else
  codesign --force --sign - "$APP"   # ad-hoc: fine on your own Mac
fi

echo "▸ Zipping…"
rm -f "build/$NAME.zip"
ditto -c -k --keepParent "$APP" "build/$NAME.zip"

echo "✓ Done: $APP"
echo "  Run it:  open \"$APP\""
