# Voltwise

A small native macOS menu bar app that shows your battery at a glance, keeps a log of
how you use it, and sends smart alerts to help the battery last longer.

Built with Swift + SwiftUI using only public Apple APIs. It needs no admin password,
no helper tools and no special permissions. Requires macOS 13 Ventura or later.

## Features

**Menu bar**
- Battery icon with percentage, plus optional time remaining (macOS's own icon can't show time)
- Click it for a panel showing: status, time to empty / time to charge target, health, cycle count,
  temperature, live watts in/out, charger wattage, time unplugged today, a 6-hour chart and recent sessions

**Log**
- Each time you unplug or plug in, a *session* is recorded: start and end time, start → end %,
  drain or charge rate (%/hour), and energy used or added (Wh)
- Time asleep is tracked separately, so drain rates reflect real use
- History chart (24 h / 7 days / 30 days) and a daily battery-health trend
- Export sessions to CSV

**Smart features**
- **Smarter time estimates:** based on how fast your battery is actually draining or charging in the
  last ~30 minutes. Falls back to macOS's estimate, then to your typical usage.
- **Unplug reminder** at a target you choose (default 80%) to reduce battery wear
- **Low battery** alert that includes how much time is left
- **Sleep drain detection:** alerts you if the Mac lost ≥5% while asleep, which usually
  means an app or accessory is keeping it awake
- **Overheating** alert (default 40 °C)
- **Your typical drain rate** and "a full charge lasts you about X hours"
- Launch at login

**Battery Check** (great for checking a new or used Mac)
- **Quick check:** instant verdict (Like new / Good / Worn / Service recommended) from cycle count,
  health, capacity in mAh vs. rated, condition, temperature and charging
- **Full capacity test:** charge to 100%, use the Mac down to 10%, and Voltwise measures the real
  energy delivered (Wh) against the rated capacity. Time asleep and time plugged in are left out.
- **Report:** one-page battery report, saved as PDF or copied as text

Data is stored locally in `~/Library/Application Support/Voltwise/log.json`.

## Build & run (on your Mac)

1. Install Xcode from the App Store (or just the command line tools: `xcode-select --install`).
2. In Terminal:

```bash
cd voltwise
./build-app.sh
open "build/Voltwise.app"
```

Drag `build/Voltwise.app` into `/Applications` to keep it. The first time it runs, allow
notifications when asked. On macOS 26 (Tahoe), you may also need to allow the icon under
**System Settings → Menu Bar**.

To work on the code in Xcode: `open Package.swift`.

## Letting other people install it

| Option | Cost | What users see |
|---|---|---|
| Send the `.zip` as-is | Free | macOS blocks it as an "unidentified developer". They must right-click → Open, or allow it in Privacy & Security. |
| **Developer ID + notarization** (recommended) | $99/yr Apple Developer Program | Opens normally after a double-click. Share it on your website or GitHub Releases. |
| Mac App Store | $99/yr | Easiest for users. Requires App Sandbox and Apple review. |

Notarized build:

```bash
SIGN_ID="Developer ID Application: Your Name (TEAMID)" UNIVERSAL=1 ./build-app.sh
xcrun notarytool submit build/Voltwise.zip --apple-id YOU@example.com --team-id TEAMID --wait
xcrun stapler staple "build/Voltwise.app"
```

(Then re-zip the stapled app for distribution.)

Also change `CFBundleIdentifier` in `Resources/Info.plist` to your own reverse-domain ID first.

## Project layout

```
Package.swift
Resources/Info.plist          menu-bar-only app (LSUIElement), bundle ID, version
build-app.sh                  builds, signs and zips the .app
Sources/Voltwise/
  VoltwiseApp.swift       app entry, menu bar icon, dashboard window
  BatteryReader.swift         reads the battery via IOKit
  BatteryMonitor.swift        live updates, session log, smart estimates, sleep tracking
  Notifier.swift              smart alerts
  BatteryCheck.swift          quick check, capacity test, PDF report
  Models.swift                data types, JSON storage, preferences
  MenuView.swift              the drop-down panel
  DashboardView.swift         History / Sessions / Health / Settings
```

## Ideas for later

- **Real charge limiting** (actually stop charging at 80%, like AlDente does). This needs a
  privileged helper that writes to the SMC, so it can't go in the Mac App Store.
- Show which apps are using the most energy
- Widgets for the desktop / Notification Center
- iCloud sync of history between Macs
- App icon (add `Resources/AppIcon.icns` and the build script will use it)

## Updating

Run `./update.sh` to quit Voltwise, pull the latest code, rebuild and reopen it in one step.
