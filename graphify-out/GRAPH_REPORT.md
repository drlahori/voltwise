# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 14 files · ~5,909 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 2, .plist 1)

## Summary
- 168 nodes · 318 edges · 13 communities (10 shown, 3 thin omitted)
- Extraction: 92% EXTRACTED · 8% INFERRED · 0% AMBIGUOUS · INFERRED: 25 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `4fa92d49`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- Prefs
- DashboardView.swift
- View
- BatterySnapshot
- Models.swift
- MenuBarLabel
- Voltwise
- Voltwise
- Start a Voltwise session
- build-app.sh
- .claude/CLAUDE.md
- Package.swift

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 35 edges
2. `BatterySnapshot` - 24 edges
3. `LogData` - 18 edges
4. `Session` - 17 edges
5. `Prefs` - 17 edges
6. `MenuView` - 13 edges
7. `Sample` - 8 edges
8. `MenuBarLabel` - 8 edges
9. `HealthTab` - 7 edges
10. `ContentUnavailable` - 7 edges

## Surprising Connections (you probably didn't know these)
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.openSessionIndex` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.typicalDrainRate` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.timeOnBatteryToday` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (13 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.12
Nodes (10): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, SettingsTab, .body (+2 more)

### Community 1 - "Prefs"
Cohesion: 0.09
Nodes (21): HealthRecord, Prefs, .chargeLimit, .fullAlert, .historyDays, Key, .limitAlert, .lowAlert (+13 more)

### Community 2 - "DashboardView.swift"
Cohesion: 0.13
Nodes (16): AppKit, Charts, ServiceManagement, ContentUnavailable, .body, DashboardView, .body, HealthTab (+8 more)

### Community 3 - "View"
Cohesion: 0.23
Nodes (7): MenuView, .body, .levelChart, .recentSessions, SessionRow, .body, Fmt

### Community 4 - "BatterySnapshot"
Cohesion: 0.17
Nodes (6): BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, .d

### Community 5 - "Models.swift"
Cohesion: 0.17
Nodes (7): Combine, Foundation, IOKit, IOKit.ps, LogStore, .fileURL, UserNotifications

### Community 6 - "MenuBarLabel"
Cohesion: 0.22
Nodes (6): MenuBarLabel, .body, .suffix, .symbol, VoltwiseApp, .body

### Community 7 - "Voltwise"
Cohesion: 0.29
Nodes (6): Build & run (on your Mac), Features, Ideas for later, Letting other people install it, Project layout, Voltwise

### Community 8 - "Voltwise"
Cohesion: 0.40
Nodes (4): graphify, Next, Status (2026-11-30), Voltwise

### Community 9 - "Start a Voltwise session"
Cohesion: 0.50
Nodes (3): Start a Voltwise session, Steps, Working rules

## Knowledge Gaps
- **29 isolated node(s):** `PackageDescription`, `Combine`, `IOKit`, `.batteryWatts`, `.healthPercent` (+24 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 66 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `Prefs`, `DashboardView.swift`, `View`, `BatterySnapshot`, `Models.swift`, `MenuBarLabel`?**
  _High betweenness centrality (0.342) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `PackageDescription`, `Combine`, `IOKit` to the rest of the system?**
  _29 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.11942959001782531 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Prefs`, `DashboardView.swift`, `View`, `Models.swift`?**
  _High betweenness centrality (0.171) - this node is a cross-community bridge._
- **Are the 9 inferred relationships involving `LogData` (e.g. with `.currentSession` and `.handleWake()`) actually correct?**
  _`LogData` has 9 INFERRED edges - model-reasoned connections that need verification._
- **Should `Prefs` be split into smaller, more focused modules?**
  _Cohesion score 0.08735632183908046 - nodes in this community are weakly interconnected._