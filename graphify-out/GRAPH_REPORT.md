# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 15 files · ~9,744 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 241 nodes · 507 edges · 14 communities (10 shown, 4 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 34 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ec7bf994`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- MenuIconStyle
- BatteryCheck.swift
- View
- BatterySnapshot
- View
- .image
- Voltwise
- Voltwise
- Start a Voltwise session
- build-app.sh
- .claude/CLAUDE.md
- Package.swift
- Prefs

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 41 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `Session` - 17 edges
6. `Prefs` - 17 edges
7. `MenuIconStyle` - 13 edges
8. `MenuView` - 13 edges
9. `BatteryCheckTab` - 13 edges
10. `QuickCheck` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --references--> `BatterySnapshot`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryReader.swift
- `.body` --references--> `Session`  [INFERRED]
  Sources/Voltwise/MenuView.swift → Sources/Voltwise/Models.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (14 total, 4 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.12
Nodes (10): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData, LogStore (+2 more)

### Community 1 - "MenuIconStyle"
Cohesion: 0.09
Nodes (17): AppKit, Charts, Combine, IOKit.ps, DashboardWindow, MenuBarLabel, .body, MenuIconStyle (+9 more)

### Community 2 - "BatteryCheck.swift"
Cohesion: 0.12
Nodes (17): ServiceManagement, BatteryCheckTab, .body, .capacityTest, ContentUnavailable, .body, DashboardView, .body (+9 more)

### Community 3 - "View"
Cohesion: 0.23
Nodes (7): MenuView, .body, .levelChart, .recentSessions, SessionRow, .body, Fmt

### Community 4 - "BatterySnapshot"
Cohesion: 0.16
Nodes (7): IOKit, BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, .d

### Community 5 - "View"
Cohesion: 0.08
Nodes (26): BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated, Phase, chargingToFull, finished (+18 more)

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
Cohesion: 0.08
Nodes (23): Foundation, HealthRecord, Prefs, .chargeLimit, .fullAlert, .historyDays, Key, .limitAlert (+15 more)

## Knowledge Gaps
- **50 isolated node(s):** `ServiceManagement`, `.body`, `onBattery`, `pluggedIn`, `.duration` (+45 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 91 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `MenuIconStyle`, `BatteryCheck.swift`, `View`, `BatterySnapshot`, `View`, `Prefs`?**
  _High betweenness centrality (0.262) - this node is a cross-community bridge._
- **Are the 3 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 3 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `.body`, `onBattery` to the rest of the system?**
  _50 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.11711711711711711 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `BatteryCheck.swift`, `View`, `View`?**
  _High betweenness centrality (0.159) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `MenuIconStyle` be split into smaller, more focused modules?**
  _Cohesion score 0.09 - nodes in this community are weakly interconnected._