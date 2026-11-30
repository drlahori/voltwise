# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 15 files · ~9,059 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 224 nodes · 460 edges · 16 communities (13 shown, 3 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 33 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b8cf2e3d`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- MenuBarLabel
- BatteryCheck.swift
- View
- BatterySnapshot
- View
- Verdict
- Voltwise
- Voltwise
- Start a Voltwise session
- build-app.sh
- .claude/CLAUDE.md
- Package.swift
- Prefs
- AppKit
- Phase

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 40 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `Prefs` - 17 edges
6. `Session` - 17 edges
7. `MenuView` - 13 edges
8. `BatteryCheckTab` - 13 edges
9. `QuickCheck` - 13 edges
10. `HealthTab` - 10 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `MenuView`  [INFERRED]
  Sources/Voltwise/VoltwiseApp.swift → Sources/Voltwise/MenuView.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.openSessionIndex` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.timeOnBatteryToday` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (16 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.07
Nodes (22): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, SettingsTab, .body (+14 more)

### Community 1 - "MenuBarLabel"
Cohesion: 0.14
Nodes (8): BatteryIcon, DashboardWindow, MenuBarLabel, .body, .prefix, VoltwiseApp, .body, SwiftUI

### Community 2 - "BatteryCheck.swift"
Cohesion: 0.15
Nodes (12): ServiceManagement, ContentUnavailable, .body, DashboardView, .body, HealthTab, .body, HistoryTab (+4 more)

### Community 3 - "View"
Cohesion: 0.20
Nodes (8): Charts, MenuView, .body, .levelChart, .recentSessions, SessionRow, .body, Fmt

### Community 4 - "BatterySnapshot"
Cohesion: 0.17
Nodes (6): BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, .d

### Community 5 - "View"
Cohesion: 0.13
Nodes (16): BatteryCheckTab, .body, .capacityTest, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated (+8 more)

### Community 6 - "Verdict"
Cohesion: 0.29
Nodes (7): Verdict, .color, .explanation, good, likeNew, service, worn

### Community 7 - "Voltwise"
Cohesion: 0.29
Nodes (6): Build & run (on your Mac), Features, Ideas for later, Letting other people install it, Project layout, Voltwise

### Community 8 - "Voltwise"
Cohesion: 0.33
Nodes (5): graphify, Next, Paused (2026-11-30), Status (2026-11-30), Voltwise

### Community 9 - "Start a Voltwise session"
Cohesion: 0.50
Nodes (3): Start a Voltwise session, Steps, Working rules

### Community 13 - "Prefs"
Cohesion: 0.14
Nodes (11): Prefs, .chargeLimit, .fullAlert, .historyDays, Key, .limitAlert, .lowAlert, .lowThreshold (+3 more)

### Community 14 - "AppKit"
Cohesion: 0.25
Nodes (6): AppKit, Combine, Foundation, IOKit, IOKit.ps, UserNotifications

### Community 15 - "Phase"
Cohesion: 0.33
Nodes (6): Phase, chargingToFull, finished, paused, readyToUnplug, running

## Knowledge Gaps
- **44 isolated node(s):** `.fileURL`, `PackageDescription`, `Combine`, `IOKit`, `chargingToFull` (+39 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 85 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `MenuBarLabel`, `BatteryCheck.swift`, `View`, `BatterySnapshot`, `View`, `AppKit`?**
  _High betweenness centrality (0.280) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.fileURL`, `PackageDescription`, `Combine` to the rest of the system?**
  _44 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.07467532467532467 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `BatteryCheck.swift`, `View`, `View`, `AppKit`?**
  _High betweenness centrality (0.171) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `MenuBarLabel` be split into smaller, more focused modules?**
  _Cohesion score 0.14166666666666666 - nodes in this community are weakly interconnected._