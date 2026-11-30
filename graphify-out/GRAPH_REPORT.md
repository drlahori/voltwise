# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 20 files · ~13,416 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 343 nodes · 676 edges · 16 communities (12 shown, 4 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 38 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `7d484b0c`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- Updater
- Notifier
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
- DashTab

## God Nodes (most connected - your core abstractions)
1. `BatterySnapshot` - 32 edges
2. `BatteryMonitor` - 26 edges
3. `CapacityTest` - 22 edges
4. `Prefs` - 20 edges
5. `LogData` - 19 edges
6. `AppUsageMonitor` - 19 edges
7. `MenuView` - 18 edges
8. `Session` - 17 edges
9. `DashTab` - 14 edges
10. `Updater` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --references--> `BatterySnapshot`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryReader.swift
- `.body` --calls--> `MenuView`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/MenuView.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.openSessionIndex` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (16 total, 4 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.15
Nodes (8): BatteryMonitor, BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData

### Community 2 - "Updater"
Cohesion: 0.08
Nodes (16): AppKit, Combine, Foundation, IOKit.ps, LowPowerMode, .lowPowerRow, Updater, .canUpdate (+8 more)

### Community 3 - "Notifier"
Cohesion: 0.11
Nodes (4): .updateBanner, NotificationHandler, Notifier, UserNotifications

### Community 4 - "BatterySnapshot"
Cohesion: 0.10
Nodes (11): IOKit, BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, MenuView, .body (+3 more)

### Community 5 - "View"
Cohesion: 0.08
Nodes (26): BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated, Phase, chargingToFull, finished (+18 more)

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
Nodes (30): .recentSessions, SessionRow, .body, Fmt, HealthRecord, LogStore, .fileURL, Prefs (+22 more)

### Community 14 - "AppUsageMonitor"
Cohesion: 0.19
Nodes (4): Darwin, AppUsage, .impact, AppUsageMonitor

### Community 15 - "MenuIconStyle"
Cohesion: 0.12
Nodes (12): DashboardWindow, MenuBarLabel, .body, MenuIconStyle, battery, gauge, .id, percentInside (+4 more)

### Community 16 - "DashTab"
Cohesion: 0.07
Nodes (33): Charts, ServiceManagement, AnimatedSegments, .body, AnyTransition, Segment, .id, BatteryCheckTab (+25 more)

## Knowledge Gaps
- **71 isolated node(s):** `ServiceManagement`, `history`, `sessions`, `health`, `check` (+66 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 132 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Updater`, `Notifier`, `View`, `DashTab`?**
  _High betweenness centrality (0.183) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `history`, `sessions` to the rest of the system?**
  _71 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Updater` be split into smaller, more focused modules?**
  _Cohesion score 0.07661290322580645 - nodes in this community are weakly interconnected._
- **Why does `BatteryMonitor` connect `BatteryMonitor` to `Updater`, `Notifier`, `BatterySnapshot`, `Prefs`?**
  _High betweenness centrality (0.133) - this node is a cross-community bridge._
- **Should `Notifier` be split into smaller, more focused modules?**
  _Cohesion score 0.10822510822510822 - nodes in this community are weakly interconnected._
- **Why does `Session` connect `Prefs` to `BatteryMonitor`, `DashTab`, `View`?**
  _High betweenness centrality (0.085) - this node is a cross-community bridge._