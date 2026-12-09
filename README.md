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

Click **Open Dashboard…** in the panel. Five tabs, with a smooth animated switch between them.

#### History: how your battery level changed
Battery level over **24 hours, 7 days or 30 days**. Orange dots are time on battery, green dots are time plugged in.
Across the top: your typical drain rate, how long a full charge lasts *you*, your average and longest time unplugged,
and how many times you charged.

<p align="center"><img src="docs/images/dashboard-history.png" width="720" alt="History tab: battery level chart with drain and charge summary"></p>

#### Sessions: every unplug and every charge
Each time you unplug or plug in, Voltwise starts a new **session**. You can see how long it lasted, the battery
% at the start and end, how fast it drained or charged (% per hour), and the energy used or added (Wh).
Time asleep is left out, so the rates show real use. Filter by **On battery** or **Charging**, or
**Export CSV…** to open it in a spreadsheet.

<p align="center"><img src="docs/images/dashboard-sessions.png" width="720" alt="Sessions tab: list of on-battery and charging sessions"></p>

#### Health: how worn your battery is
- **Health %:** how much charge the battery holds now compared with when it was new. The bar shows the
  capacity in mAh, now vs. new.
- **Charge cycles:** against the ~1000 Apple rates Mac batteries for.
- **Temperature**, **voltage** and the **charger** you're using.

Voltwise saves one health reading a day, so **Health over time** shows the slow trend.

<p align="center"><img src="docs/images/dashboard-health.png" width="720" alt="Health tab: health percentage, capacity bar, cycles, temperature and trend chart"></p>

#### Battery Check: is this battery OK?
Great for checking a new or second-hand Mac.
- **Quick check:** an instant verdict (**Like new, Good, Worn** or **Service recommended**) with each
  point explained.
- **Capacity test:** charge to 100%, use the Mac down to 10%, and Voltwise measures how much energy the
  battery really delivered against its rating. Time asleep and time plugged in are left out.
- **Report:** a one-page battery report you can save as a PDF or copy as text, handy when selling or buying a Mac.

<p align="center"><img src="docs/images/dashboard-battery-check.png" width="720" alt="Battery Check tab: verdict, checklist and capacity bars"></p>

#### Settings: make it yours
- **Menu bar:** icon style, colour by battery level (with a key explaining the colours), show the %
  and/or time left, launch at login.
- **Notifications:** one switch to turn them all off, or pick them one by one.
- **Updates:** see whether you're up to date, or check now.
- **History:** how long to keep chart data, or clear it.

<p align="center"><img src="docs/images/dashboard-settings.png" width="720" alt="Settings tab: menu bar, notifications and updates"></p>

> The dashboard pictures are design previews, using example data for the charts and lists.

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
If you downloaded it, the button downloads and installs the new version for you.

### Private by design
Everything stays on your Mac, in `~/Library/Application Support/Voltwise/log.json`. Voltwise needs no admin
password and installs no helper tools. The only time macOS asks for your password is when you switch
Low Power Mode, because that's Apple's own setting. The only thing it fetches from the internet is the
update check on GitHub.

## Download

**Easiest — one line in Terminal** (opens straight away, no security warning):

```bash
curl -fsSL https://raw.githubusercontent.com/drlahori/voltwise/main/install.sh | bash
```

It downloads the newest release into Applications and opens it. Run it again any time to update.

**Or download the zip** from [Releases](https://github.com/drlahori/voltwise/releases/latest), unzip it and drag
**Voltwise.app** into Applications. This build isn't notarized by Apple yet, so the first time macOS blocks it:
open **System Settings → Privacy & Security**, scroll down, click **Open Anyway** next to Voltwise and confirm.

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
