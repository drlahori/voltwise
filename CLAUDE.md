# Voltwise

Native macOS menu bar battery app (Swift + SwiftUI, Swift Package, macOS 13+). Public repo, MIT licence.
Build on a Mac with `./build-app.sh`. See README.md for features and layout.
Design mockup + logo (claude.ai canvas): https://claude.ai/artifact/BvjWt3U9Pj144x6comh8Qr
Logo source: `Resources/AppIcon.svg` (blue rounded square, charge gauge, yellow bolt).

## Status (2026-11-30)
- Full app code written (menu bar icon, drop-down panel, dashboard, session log, smart alerts). Not yet compiled — needs a Mac.
- Renamed from "Battery Buddy" (name taken by another Mac app) to **Voltwise** (no app found with that name; not a trademark check).
- Mockup canvas: menu bar panel, dashboard (4 tabs), alerts, Battery Check screen, logo.

## Next
1. User renames the GitHub repo `battery-buddy` → `voltwise` (Settings → General).
2. Turn `Resources/AppIcon.svg` into `AppIcon.icns` (build script picks it up automatically).
3. Add Battery Check (quick check, capacity test, PDF report) to the app code.
4. Build on the Mac and fix compiler errors.
