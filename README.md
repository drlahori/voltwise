<p align="center">
  <img src="docs/images/icon.png" width="128" alt="Voltwise app icon">
</p>

<h1 align="center">Voltwise</h1>

<p align="center">
  <b>Your Mac's battery, at a glance.</b><br>
  A small, native macOS menu bar app that shows your battery, logs how you use it,
  and helps it last longer.
</p>

<p align="center">
  macOS 13 Ventura or later · Swift + SwiftUI · public Apple APIs only · MIT licence
</p>

---

<p align="center">
  <img src="docs/images/panel.png" width="360" alt="The Voltwise drop-down panel">
</p>

## Features

### In the menu bar
- **Your choice of icon:** a battery like macOS's (filled to the exact level), a battery with the % inside,
  the Voltwise gauge, or Apple's simple symbol
- **Colour by battery level (optional):** green at 50% or more or while charging, yellow below 50%,
  red at your low-battery level
- **Leaf** while Low Power Mode is on
- Optional time remaining next to the % (macOS's own icon can't show this)

<p align="center">
  <img src="docs/images/menubar-states.png" width="760" alt="Menu bar icon styles, colours and the Low Power Mode leaf">
</p>

### The drop-down panel
- Big battery %, status and a **smart time estimate** (based on how fast your battery is really draining)
- Health, cycle count, temperature, live power use, charger wattage and time unplugged today
- **Low Power Mode switch**
- A 6-hour battery chart
- **Using the most power:** the 3 apps working your Mac hardest right now (High / Medium / Low)
- Recent unplugged and charging sessions

### Dashboard
- **History:** battery level over 24 hours, 7 days or 30 days, typical drain rate and how long a full charge lasts you
- **Sessions:** every unplug and charge, with start → end %, drain or charge rate and energy used, exportable to CSV
- **Health:** health %, capacity now vs. when new, cycles (of ~1000 rated), temperature, voltage, charger, and a daily trend
- **Battery Check:** a quick verdict (Like new / Good / Worn / Service recommended), a full capacity test, and a one-page PDF report.
  Handy when buying a used Mac.
- **Settings:** icon style, colours, notifications, history length and launch at login
- Smooth, animated tabs

### Notifications (each one can be turned off, or all at once)
- Low battery, with time left
- Reminder to unplug at a level you choose (default 80%) to reduce battery wear
- Fully charged
- Battery too hot
- Unusual drain while asleep (usually an app or accessory keeping the Mac awake)
- Low Power Mode turned on or off
- **A Voltwise update is ready**, with what's new and an **Update now** button

### Updates without Terminal
Voltwise checks GitHub every 15 minutes. When there's a new version, you get a notification and an
**Update** button in the panel. If you built it from source, one click rebuilds it and reopens it about a minute later.
If you downloaded it, the button opens the download page for the new version.

### Private by design
Everything stays on your Mac, in `~/Library/Application Support/Voltwise/log.json`. Voltwise needs no admin
password and installs no helper tools. The only time macOS asks for your password is when you switch
Low Power Mode, because that's Apple's own setting. The only thing it fetches from the internet is the
update check on GitHub.

## Download

Get the latest **Voltwise-x.y.z.zip** from [Releases](https://github.com/drlahori/voltwise/releases/latest),
unzip it and drag **Voltwise.app** into Applications. This build isn't notarized by Apple yet, so the first time:
**System Settings → Privacy & Security → Open Anyway**. Downloaded copies tell you when a new version is out.

## Install from source (build it on your Mac)

1. Install Xcode from the App Store, or just the command line tools:
   ```bash
   xcode-select --install
   ```
2. Download and build:
   ```bash
   git clone https://github.com/drlahori/voltwise.git ~/Desktop/voltwise
   cd ~/Desktop/voltwise && ./build-app.sh && open build/Voltwise.app
   ```
3. Allow notifications when asked. To show only Voltwise's battery icon, turn off
   **System Settings → Control Centre → Battery → Show in Menu Bar**.

**Updating:** click **Update** in the Voltwise panel, or run `~/Desktop/voltwise/update.sh`.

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
build-app.sh                  builds, signs and zips the .app (and records its version for updates)
update.sh                     quit → download → rebuild → reopen
Resources/                    Info.plist, AppIcon.svg / AppIcon.icns
docs/images/                  pictures used in this README
Sources/Voltwise/
  VoltwiseApp.swift           app entry, menu bar icon styles, dashboard window
  MenuView.swift              the drop-down panel
  DashboardView.swift         History / Sessions / Health / Settings, animated tab bar
  AnimatedTabs.swift          the gliding tab switch and page slide
  BatteryCheck.swift          quick check, capacity test, PDF report
  BatteryReader.swift         reads the battery via IOKit
  BatteryMonitor.swift        live updates, session log, smart estimates, sleep tracking
  AppUsage.swift              which apps are using the most power
  LowPowerMode.swift          Low Power Mode status and switch
  Notifier.swift              notifications and the "Update now" button
  Updater.swift               checks GitHub for new versions and runs update.sh
  Models.swift                data types, JSON storage, preferences
```

## Ideas for later

- Desktop / Notification Centre widgets
- iCloud sync of history between Macs
- Real charge limiting (stop charging at 80%). It would need a privileged helper, so it's left out on purpose.

## Licence

MIT. See [LICENSE](LICENSE).
