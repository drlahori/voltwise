#!/bin/bash
# One command to get the latest Voltwise: quit it, download changes, rebuild, reopen.
#   ~/Desktop/voltwise/update.sh
set -euo pipefail
cd "$(dirname "$0")"

# If anything goes wrong, reopen the old copy and say so, so Voltwise never just disappears.
on_error() {
  osascript -e 'display notification "Update failed. Details: build/update.log" with title "Voltwise"' 2>/dev/null || true
  [[ -d build/Voltwise.app ]] && open build/Voltwise.app
}
trap on_error ERR

echo "▸ Quitting Voltwise (if running)…"
osascript -e 'quit app "Voltwise"' 2>/dev/null || true
sleep 1

echo "▸ Downloading changes…"
git pull --ff-only

./build-app.sh

echo "▸ Opening Voltwise…"
open build/Voltwise.app
