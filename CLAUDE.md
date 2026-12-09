# Voltwise

Native macOS menu bar battery app (Swift + SwiftUI, Swift Package, macOS 13+). Public repo, MIT licence.
Build on a Mac with `./build-app.sh`. To update on the Mac, the user runs ONE command: `~/Desktop/voltwise/update.sh` (quits app, git pull, build, reopen). Always give the user just that command. See README.md for features and layout.
Design mockup + logo (claude.ai canvas): https://claude.ai/artifact/BvjWt3U9Pj144x6comh8Qr
Logo source: `Resources/AppIcon.svg` (blue rounded square, charge gauge, yellow bolt).

## Status (2026-11-30)
- Full app code written (menu bar icon, drop-down panel, dashboard, session log, smart alerts).
- Renamed from "Battery Buddy" (name taken by another Mac app) to **Voltwise** (no app found with that name; not a trademark check).
- Battery Check added to the code (Dashboard → Battery Check tab): quick check verdict, capacity test (energy integrated while discharging, sleep/plugged-in gaps excluded), PDF report via ImageRenderer.
- First Mac build succeeded with no errors (2026-11-30). Mac folder: ~/Desktop/voltwise.
- First run works: menu bar panel shows %, time left, health, cycles, temp, watts, chart, recent.
- Fixed after first run: charts now always span the full range (6 h panel, 24h/7d/30d dashboard) instead of shrinking to the data; reopening the app within 10 min continues the current session, and sessions under 1 min are dropped (was showing "On battery 0m").
- Health tab redesigned (not yet built): summary card with big health %, colour bar (capacity now vs new), 4 tiles (cycles "of ~1000 rated", temperature Normal/Warm/Hot, voltage, charger), compact "Today: x%" note until the trend chart has 2+ days.
- Dashboard window is now a fixed 780×560 (not resizable; green zoom button disabled).
- App icon done: `Resources/AppIcon.icns` made from AppIcon.svg (824px artwork on 1024 canvas + soft shadow, 16–1024 px sizes); build script adds it automatically.
- Menu bar item: first try (custom image inside Text) showed no battery. Now the whole item is drawn as ONE template image (MenuBarRenderer in VoltwiseApp.swift). Settings → Menu bar → Icon style: Battery (like macOS, exact fill, bolt when plugged in), Battery with % inside, Voltwise gauge, Simple symbol. User hides the Mac's own battery icon via Control Centre → Battery. Not yet built.
- Added (not yet built): (1) Update button: build-app.sh writes VoltwiseSourceDir + VoltwiseCommit into Info.plist; Updater.swift compares with GitHub main every 6 h, panel banner "A new version is ready → Update" runs update.sh in background (quit, pull, build, reopen; on failure reopens old app + notification, log in build/update.log). Settings → Updates has Check now. (2) Low Power Mode switch in panel (LowPowerMode.swift, pmset via admin prompt each switch). (3) "Using the most power": top 3 apps by CPU time every 20 s, helpers grouped into their .app (AppUsage.swift, libproc), High/Medium/Low.
- Panel fixes (not yet built): watts use InstantAmperage (Amperage read 0 → "Power in 0.0 W" on battery; 0 now shows "–"); time-left falls back to this session's drain rate after waking (was stuck on "Estimating…"); Low Power switch right-aligned; 6 h chart labels every 2nd even hour, none at the clipped edges; top-apps list skips /System/Library apps (loginwindow) and Voltwise itself, impact shown as coloured pill; empty Recent block removed. Panel stats are now 3 equal-width centred tiles (was bunched left).
- Bigger panel text (approved on canvas artboard PanelText): panel 360 wide, % 46 pt, status 16/14, stat names 12, values 18, rows/buttons 14, section titles 12; stat tiles have 10 pt inner side padding and "Today unplugged" renamed "Unplugged" (tooltip: total time on battery today). Not yet built.
- Option "Colour icon by battery level" (Settings → Menu bar, off by default): level part green ≥50 / yellow <50 / red ≤ low-alert level, green when plugged in; image then non-template, text white/black from Light/Dark mode (ThemeWatcher). Not yet built.
- Approved mockup MenuBarStates built (not yet compiled): leaf.fill before the % in the menu bar while Low Power Mode is on (yellow when colour option on); Settings legend (green/yellow/red + leaf); panel big % takes the icon colour when colour option on; "Low Power Mode on" line under status.
- Notifications: Settings → "Notifications" master switch "Allow Voltwise notifications" (Prefs.notificationsOn gates Notifier.post); warning + Open Settings button if macOS blocks them; "Notify me when…" list (low, unplug reminder, full, hot, sleep drain, NEW Low Power Mode on/off — only fires for changes made outside Voltwise).
- Animations (not yet compiled): dashboard TabView replaced by custom AnimatedSegments bar (AnimatedTabs.swift) — highlight capsule glides (matchedGeometryEffect, spring), pages slide in from the direction of travel + fade. Same glide for History range (24h/7d/30d, chart animates) and Battery Check sections.
- Gauge ring thicker (line 3.2, r 6.0). Updater checks every 15 min (GitHub JSON: sha + first line of message), panel banner shows "what's new", one notification per new version with "Update now" action (NotificationHandler delegate; banners shown even while app active); toggle "A Voltwise update is ready".
- README rewritten for GitHub with icon, panel and menu bar images in docs/images (rendered from mockup artboards PanelText + MenuBarStates). Repo description + topics: user adds on GitHub (session proxy blocks settings writes). Swap mockup images for real screenshots later.
- Releases: .github/workflows/release.yml builds a universal app on macos-15 and publishes Voltwise-x.y.z.zip (ad-hoc signed, not notarized). Start via Actions → Release → Run workflow (version input) or a v* tag (this session can't push tags: proxy 403). Release builds (RELEASE_VERSION) set CFBundleShortVersionString + VoltwiseChannel=release; their Updater checks releases/latest and Update opens the release page. Notes text: docs/release-notes.md.
- v0.2.0 released 2026-11-30: https://github.com/drlahori/voltwise/releases/tag/v0.2.0 (Voltwise-0.2.0.zip, universal). CI build succeeded, so all code up to here compiles.
- v0.3.0 released 2026-12-06 (CI build passed): https://github.com/drlahori/voltwise/releases/tag/v0.3.0. Contains: hover on all charts (panel 6 h: title line becomes time · % · state; History + Health: line, dot and bubble with time, %, watts / mAh, cycles) via ChartHover.swift. Settings → Startup "Open Voltwise when I log in" (LaunchAtLogin.swift, on by default at first launch, re-registers after rebuilds, Open Settings button if macOS needs approval). Settings → Low Power Mode "Switch without asking for my password": one admin prompt installs /etc/sudoers.d/voltwise allowing only `pmset -a lowpowermode 0/1`; switch then uses sudo -n.
- Mockup canvas: menu bar panel, dashboard (4 tabs), alerts, Battery Check screen, logo.

- Gatekeeper block ("Apple could not verify Voltwise", needs Privacy & Security → Open Anyway) explained 2026-12-09: release zip isn't notarized. Added install.sh: one-line Terminal install (curl, no quarantine → no warning), README + release notes updated. Only real fix: Developer ID + notarization ($99/yr Apple Developer Program), then sign+notarize in release.yml.
- Health % now uses Apple's own MaxCapacity % (Apple silicon) so it matches System Settings (was raw mAh ÷ design: 87% vs Apple 92%). Not yet built.
- v0.3.1 released 2026-12-09 (CI passed): https://github.com/drlahori/voltwise/releases/tag/v0.3.1 — health matches Apple, install.sh one-liner, Update button in release copies runs install.sh (no browser download → no Gatekeeper block). Double-click zip still warns until notarized.

## Paused (2026-12-06)
- **Doing:** adding the features the user asked for after testing v0.2.0 on the Mac.
- **Done this session:**
  - Hover readouts on all three charts.
  - Open at login (on by default).
  - Low Power Mode switch without a password each time (opt-in, one password prompt).
  - Release notes; v0.3.0 released (CI build passed).
- **Stopped at:** waiting for the user to run update.sh and test.
- **Next step:** fix whatever the user reports from testing.
- **Open questions for user:**
  - Exact text or a screenshot of the warning shown when the app starts.
  - Do hover, login item and the password-free Low Power switch work?
  - Real screenshots for the README; GitHub About description + topics.
  - Old graphify rebuild still not done (graphify isn't installed in the cloud session).
- **Branch:** main (all work pushed; claude/vigilant-allen-k7gsbx mirrors it).

## Next
1. User tests v0.3.0 on the Mac (hover, login item, Low Power without password, plus the earlier animations, leaf, colours, notifications) and sends screenshots; fix issues.
2. Swap README mockup images for real screenshots (README has panel, menu bar states and 5 dashboard tab previews in docs/images, generated as static HTML from the current code layout with example data).
3. User adds repo About description + topics on GitHub.
4. Decide on Apple Developer Program ($99/yr) for notarized releases (removes the security warning).
5. When stable: release 1.0 (Actions → Release → Run workflow).

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
