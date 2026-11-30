# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 19 files · ~12,070 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 298 nodes · 605 edges · 17 communities (13 shown, 4 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 38 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f0bb78ca`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- .duration
- Updater
- LowPowerMode
- BatterySnapshot
- View
- .image
- Voltwise
- Voltwise
- Start a Voltwise session
- build-app.sh script
- .claude/CLAUDE.md
- Package.swift
- Prefs
- AppUsageMonitor
- MenuIconStyle
- Verdict

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 41 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `AppUsageMonitor` - 19 edges
6. `MenuView` - 17 edges
7. `Session` - 17 edges
8. `Prefs` - 17 edges
9. `MenuIconStyle` - 13 edges
10. `BatteryCheckTab` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `BatteryCheckTab`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryCheck.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --references--> `BatterySnapshot`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryReader.swift
- `.body` --calls--> `MenuView`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/MenuView.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (17 total, 4 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.12
Nodes (10): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData, LogStore (+2 more)

### Community 1 - ".duration"
Cohesion: 0.43
Nodes (3): HistoryTab, .body, Fmt

### Community 2 - "Updater"
Cohesion: 0.11
Nodes (11): .body, .updateBanner, Updater, .canUpdate, State, available, checking, failed (+3 more)

### Community 3 - "LowPowerMode"
Cohesion: 0.22
Nodes (3): LowPowerMode, .lowPowerRow, ThemeWatcher

### Community 4 - "BatterySnapshot"
Cohesion: 0.10
Nodes (13): Combine, IOKit, IOKit.ps, BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent (+5 more)

### Community 5 - "View"
Cohesion: 0.12
Nodes (18): BatteryCheckTab, .body, .capacityTest, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated (+10 more)

### Community 7 - "Voltwise"
Cohesion: 0.25
Nodes (7): Build & run (on your Mac), Features, Ideas for later, Letting other people install it, Project layout, Updating, Voltwise

### Community 8 - "Voltwise"
Cohesion: 0.33
Nodes (5): graphify, Next, Paused (2026-11-30), Status (2026-11-30), Voltwise

### Community 9 - "Start a Voltwise session"
Cohesion: 0.50
Nodes (3): Start a Voltwise session, Steps, Working rules

### Community 13 - "Prefs"
Cohesion: 0.06
Nodes (34): Foundation, Phase, chargingToFull, finished, paused, readyToUnplug, running, SessionsTab (+26 more)

### Community 14 - "AppUsageMonitor"
Cohesion: 0.19
Nodes (4): Darwin, AppUsage, .impact, AppUsageMonitor

### Community 15 - "MenuIconStyle"
Cohesion: 0.09
Nodes (18): AppKit, Charts, ServiceManagement, DashboardView, DashboardWindow, MenuBarLabel, .body, MenuIconStyle (+10 more)

### Community 16 - "Verdict"
Cohesion: 0.14
Nodes (12): Verdict, .color, .explanation, good, likeNew, service, worn, .body (+4 more)

## Knowledge Gaps
- **60 isolated node(s):** `ServiceManagement`, `.updateText`, `.body`, `.topApps`, `onBattery` (+55 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 113 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `.duration`, `Updater`, `LowPowerMode`, `BatterySnapshot`, `View`, `Prefs`, `MenuIconStyle`, `Verdict`?**
  _High betweenness centrality (0.290) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `.updateText`, `.body` to the rest of the system?**
  _60 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.12100840336134454 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Updater`, `View`, `Prefs`, `Verdict`?**
  _High betweenness centrality (0.151) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `Updater` be split into smaller, more focused modules?**
  _Cohesion score 0.11052631578947368 - nodes in this community are weakly interconnected._