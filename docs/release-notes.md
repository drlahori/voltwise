A native macOS menu bar app that shows your Mac's battery at a glance. Requires macOS 13 Ventura or later; runs on Apple silicon and Intel Macs.

### New in 0.3.1
- **No more security warning when installing:** install with one line in Terminal (see Install below) and Voltwise opens straight away
- **Update button installs the new version by itself** (no download page, no warning)
- **Health now matches System Settings** (uses Apple's own Maximum Capacity figure)

### New in 0.3.0
- **Hover on any chart** to see the time and battery % at that moment (panel, History and Health charts)
- **Opens by itself when you log in** (Settings → Startup; on by default)
- **Low Power Mode without the password every time:** turn on Settings → Low Power Mode → "Switch without asking for my password". macOS asks for your password once. Voltwise then has permission for one thing only: turning Low Power Mode on or off. Everything stays on your Mac; nothing is sent anywhere. Turn the setting off to remove the permission.

### Highlights
- Menu bar icon in 4 styles, optional colour by battery level, and a leaf when Low Power Mode is on
- Drop-down panel: smart time estimate, health, cycles, temperature, power use, 6-hour chart, Low Power Mode switch, and the apps using the most power
- Dashboard: history, sessions (CSV export), health trend, Battery Check with PDF report, and settings
- Notifications for low battery, unplug reminder, full charge, overheating, drain while asleep, Low Power Mode and new versions (each can be turned off)

### Install
**Easiest:** open Terminal and paste this line. It installs Voltwise in Applications and opens it, with no security warning:
```
curl -fsSL https://raw.githubusercontent.com/drlahori/voltwise/main/install.sh | bash
```

**Or by hand:**
1. Download **Voltwise-x.y.z.zip** below and double-click it to unzip.
2. Drag **Voltwise.app** into your **Applications** folder.
3. Open it. This build isn't notarized by Apple yet, so the first time macOS will say it can't check it:
   - Open **System Settings → Privacy & Security**, scroll down and click **Open Anyway** next to Voltwise, then confirm (enter your Mac password if asked). This only tells macOS you trust the app; Voltwise only reads battery information that is already on your Mac and sends nothing anywhere.
4. Allow notifications when asked. To show only Voltwise's battery icon, turn off **System Settings → Control Centre → Battery → Show in Menu Bar**.

When a newer version comes out, Voltwise tells you and its **Update** button installs it for you.
