# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 19 files · ~11,645 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 294 nodes · 593 edges · 16 communities (13 shown, 3 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 38 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `51a2a638`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- BatteryCheck.swift
- Updater
- View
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
- View

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 41 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `AppUsageMonitor` - 19 edges
5. `LogData` - 19 edges
6. `MenuView` - 17 edges
7. `Prefs` - 17 edges
8. `Session` - 17 edges
9. `BatteryCheckTab` - 13 edges
10. `QuickCheck` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/BatteryMonitor.swift
- `.openSessionIndex` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.typicalDrainRate` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (16 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.14
Nodes (8): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData, Notifier

### Community 1 - "BatteryCheck.swift"
Cohesion: 0.12
Nodes (13): AppKit, Charts, Combine, Foundation, IOKit.ps, ServiceManagement, MenuBarLabel, .body (+5 more)

### Community 2 - "Updater"
Cohesion: 0.09
Nodes (13): .body, LowPowerMode, .lowPowerRow, .updateBanner, Updater, .canUpdate, State, available (+5 more)

### Community 3 - "View"
Cohesion: 0.17
Nodes (6): MenuView, .body, .levelChart, .topApps, Fmt, DashboardWindow

### Community 4 - "BatterySnapshot"
Cohesion: 0.17
Nodes (7): IOKit, BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, .d

### Community 5 - "View"
Cohesion: 0.08
Nodes (27): .body, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated, Phase, chargingToFull (+19 more)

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
Cohesion: 0.07
Nodes (28): SessionsTab, .body, .recentSessions, SessionRow, .body, HealthRecord, LogStore, .fileURL (+20 more)

### Community 14 - "AppUsageMonitor"
Cohesion: 0.19
Nodes (4): Darwin, AppUsage, .impact, AppUsageMonitor

### Community 15 - "View"
Cohesion: 0.15
Nodes (12): BatteryCheckTab, .capacityTest, ContentUnavailable, .body, DashboardView, .body, HealthTab, .body (+4 more)

## Knowledge Gaps
- **60 isolated node(s):** `Darwin`, `.impact`, `Combine`, `IOKit`, `.batteryWatts` (+55 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 112 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `BatteryCheck.swift`, `Updater`, `View`, `BatterySnapshot`, `Prefs`, `View`?**
  _High betweenness centrality (0.295) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `Darwin`, `.impact`, `Combine` to the rest of the system?**
  _60 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.13636363636363635 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Updater`, `View`, `View`, `View`?**
  _High betweenness centrality (0.154) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `BatteryCheck.swift` be split into smaller, more focused modules?**
  _Cohesion score 0.11857707509881422 - nodes in this community are weakly interconnected._