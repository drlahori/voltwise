# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 19 files · ~12,102 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 297 nodes · 605 edges · 18 communities (15 shown, 3 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 38 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b628cc6e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- Verdict
- Updater
- LowPowerMode
- String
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
- BatterySnapshot
- Phase

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 41 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `AppUsageMonitor` - 19 edges
6. `MenuView` - 17 edges
7. `Prefs` - 17 edges
8. `Session` - 17 edges
9. `MenuIconStyle` - 13 edges
10. `BatteryCheckTab` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `MenuView`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/MenuView.swift
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --references--> `Session`  [INFERRED]
  Sources/Voltwise/MenuView.swift → Sources/Voltwise/Models.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/BatteryMonitor.swift

## Import Cycles
- None detected.

## Communities (18 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.08
Nodes (20): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, HealthRecord, LogData (+12 more)

### Community 1 - "Verdict"
Cohesion: 0.29
Nodes (7): Verdict, .color, .explanation, good, likeNew, service, worn

### Community 2 - "Updater"
Cohesion: 0.12
Nodes (11): .body, .updateBanner, Updater, .canUpdate, State, available, checking, failed (+3 more)

### Community 3 - "LowPowerMode"
Cohesion: 0.22
Nodes (3): LowPowerMode, .lowPowerRow, ThemeWatcher

### Community 4 - "String"
Cohesion: 0.20
Nodes (8): MenuView, .body, .levelChart, .recentSessions, .topApps, SessionRow, .body, Fmt

### Community 5 - "View"
Cohesion: 0.13
Nodes (14): .body, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated, .progress, .projectedWh (+6 more)

### Community 6 - ".image"
Cohesion: 0.18
Nodes (8): MenuBarRenderer, MenuIconStyle, battery, gauge, .id, percentInside, symbol, .title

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
Cohesion: 0.10
Nodes (13): BatteryReader, Prefs, .chargeLimit, .d, .fullAlert, .historyDays, Key, .limitAlert (+5 more)

### Community 14 - "AppUsageMonitor"
Cohesion: 0.19
Nodes (4): Darwin, AppUsage, .impact, AppUsageMonitor

### Community 15 - "MenuIconStyle"
Cohesion: 0.10
Nodes (15): AppKit, Charts, Combine, Foundation, IOKit, IOKit.ps, ServiceManagement, DashboardWindow (+7 more)

### Community 16 - "BatterySnapshot"
Cohesion: 0.11
Nodes (18): BatteryCheckTab, .capacityTest, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, ContentUnavailable, .body (+10 more)

### Community 17 - "Phase"
Cohesion: 0.33
Nodes (6): Phase, chargingToFull, finished, paused, readyToUnplug, running

## Knowledge Gaps
- **60 isolated node(s):** `.topApps`, `.fileURL`, `PackageDescription`, `chargingToFull`, `finished` (+55 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 113 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `Updater`, `LowPowerMode`, `String`, `MenuIconStyle`, `BatterySnapshot`?**
  _High betweenness centrality (0.277) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.topApps`, `.fileURL`, `PackageDescription` to the rest of the system?**
  _60 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.07896575821104122 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Updater`, `String`, `View`, `Prefs`, `MenuIconStyle`?**
  _High betweenness centrality (0.147) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `Updater` be split into smaller, more focused modules?**
  _Cohesion score 0.11695906432748537 - nodes in this community are weakly interconnected._