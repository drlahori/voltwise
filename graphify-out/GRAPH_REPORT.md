# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 19 files · ~11,350 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 289 nodes · 590 edges · 16 communities (13 shown, 3 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 38 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `86a4f31e`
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
- Verdict

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 41 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `AppUsageMonitor` - 19 edges
5. `LogData` - 19 edges
6. `Prefs` - 17 edges
7. `Session` - 17 edges
8. `MenuView` - 16 edges
9. `MenuIconStyle` - 13 edges
10. `BatteryCheckTab` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `BatteryCheckTab`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryCheck.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/BatteryMonitor.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (16 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.12
Nodes (11): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, HealthRecord, LogData (+3 more)

### Community 1 - "BatteryCheck.swift"
Cohesion: 0.10
Nodes (17): AppKit, Charts, Combine, Foundation, IOKit, IOKit.ps, ServiceManagement, DashboardView (+9 more)

### Community 2 - "Updater"
Cohesion: 0.09
Nodes (13): .body, LowPowerMode, .lowPowerRow, .updateBanner, Updater, .canUpdate, State, available (+5 more)

### Community 3 - "View"
Cohesion: 0.20
Nodes (6): MenuView, .body, .levelChart, .topApps, VoltwiseApp, .body

### Community 4 - "BatterySnapshot"
Cohesion: 0.13
Nodes (8): BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, HealthTab, .body, .d

### Community 5 - "View"
Cohesion: 0.12
Nodes (18): BatteryCheckTab, .body, .capacityTest, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated (+10 more)

### Community 6 - ".image"
Cohesion: 0.16
Nodes (10): MenuBarLabel, .body, MenuBarRenderer, MenuIconStyle, battery, gauge, .id, percentInside (+2 more)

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
Nodes (32): Phase, chargingToFull, finished, paused, readyToUnplug, running, HistoryTab, .body (+24 more)

### Community 14 - "AppUsageMonitor"
Cohesion: 0.21
Nodes (4): Darwin, AppUsage, .impact, AppUsageMonitor

### Community 15 - "Verdict"
Cohesion: 0.29
Nodes (7): Verdict, .color, .explanation, good, likeNew, service, worn

## Knowledge Gaps
- **61 isolated node(s):** `Darwin`, `.impact`, `ServiceManagement`, `.updateText`, `.body` (+56 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 110 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `BatteryCheck.swift`, `Updater`, `View`, `BatterySnapshot`, `View`, `.image`, `Prefs`?**
  _High betweenness centrality (0.292) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `Darwin`, `.impact`, `ServiceManagement` to the rest of the system?**
  _61 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.11861861861861862 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `BatteryCheck.swift`, `Updater`, `View`, `View`?**
  _High betweenness centrality (0.156) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `BatteryCheck.swift` be split into smaller, more focused modules?**
  _Cohesion score 0.09852216748768473 - nodes in this community are weakly interconnected._