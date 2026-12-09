#!/bin/bash
# Voltwise installer: downloads the newest release into /Applications and opens it.
# Files downloaded with curl aren't marked "from the internet", so macOS doesn't
# block the app the way it blocks a zip downloaded in a browser.
#   curl -fsSL https://raw.githubusercontent.com/drlahori/voltwise/main/install.sh | bash
set -euo pipefail

REPO="drlahori/voltwise"
DEST="/Applications"
[ -w "$DEST" ] || DEST="$HOME/Applications"
mkdir -p "$DEST"

echo "Finding the newest Voltwise…"
URL=$(curl -fsSL "https://api.github.com/repos/$REPO/releases/latest" \
  | grep -o '"browser_download_url": *"[^"]*Voltwise-[^"]*\.zip"' | head -1 | sed 's/.*"\(https[^"]*\)"/\1/')
[ -n "$URL" ] || { echo "Couldn't find a Voltwise download."; exit 1; }

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT
echo "Downloading $(basename "$URL")…"
curl -fsSL "$URL" -o "$TMP/Voltwise.zip"
ditto -x -k "$TMP/Voltwise.zip" "$TMP/unzipped"
APP=$(find "$TMP/unzipped" -maxdepth 2 -name "Voltwise.app" | head -1)
[ -n "$APP" ] || { echo "The download didn't contain Voltwise.app."; exit 1; }

osascript -e 'quit app "Voltwise"' >/dev/null 2>&1 || true
sleep 1
rm -rf "$DEST/Voltwise.app"
ditto "$APP" "$DEST/Voltwise.app"
xattr -dr com.apple.quarantine "$DEST/Voltwise.app" 2>/dev/null || true

open "$DEST/Voltwise.app"
echo "Voltwise is installed in $DEST and running (look for it in the menu bar)."
