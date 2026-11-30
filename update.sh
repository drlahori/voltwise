#!/bin/bash
# One command to get the latest Voltwise: quit it, download changes, rebuild, reopen.
#   ~/Desktop/voltwise/update.sh
set -euo pipefail
cd "$(dirname "$0")"

echo "▸ Quitting Voltwise (if running)…"
osascript -e 'quit app "Voltwise"' 2>/dev/null || true
sleep 1

echo "▸ Downloading changes…"
git pull --ff-only

./build-app.sh

echo "▸ Opening Voltwise…"
open build/Voltwise.app
