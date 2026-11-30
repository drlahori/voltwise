# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 15 files · ~8,750 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 2, .plist 1)

## Summary
- 221 nodes · 455 edges · 14 communities (11 shown, 3 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 33 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `cee6229e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- Session
- DashboardView.swift
- View
- BatterySnapshot
- View
- BatteryCheck.swift
- Voltwise
- Voltwise
- Start a Voltwise session
- build-app.sh
- .claude/CLAUDE.md
- Package.swift
- Prefs

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 40 edges
2. `BatterySnapshot` - 31 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `Session` - 17 edges
6. `Prefs` - 17 edges
7. `BatteryCheckTab` - 13 edges
8. `MenuView` - 13 edges
9. `QuickCheck` - 13 edges
10. `HealthTab` - 10 edges

## Surprising Connections (you probably didn't know these)
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --calls--> `ContentUnavailable`  [INFERRED]
  Sources/Voltwise/BatteryCheck.swift → Sources/Voltwise/DashboardView.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.openSessionIndex` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (14 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.10
Nodes (12): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, SettingsTab, .body (+4 more)

### Community 1 - "Session"
Cohesion: 0.12
Nodes (17): Phase, chargingToFull, finished, paused, readyToUnplug, running, .recentSessions, SessionRow (+9 more)

### Community 2 - "DashboardView.swift"
Cohesion: 0.22
Nodes (10): BatteryCheckTab, .capacityTest, ContentUnavailable, .body, DashboardView, .body, HistoryTab, .body (+2 more)

### Community 3 - "View"
Cohesion: 0.23
Nodes (5): MenuView, .body, .levelChart, Fmt, DashboardWindow

### Community 4 - "BatterySnapshot"
Cohesion: 0.14
Nodes (8): BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, HealthTab, .body, .d

### Community 5 - "View"
Cohesion: 0.14
Nodes (14): .body, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated, .progress, .projectedWh (+6 more)

### Community 6 - "BatteryCheck.swift"
Cohesion: 0.10
Nodes (18): AppKit, Charts, ServiceManagement, Verdict, .color, .explanation, good, likeNew (+10 more)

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
Cohesion: 0.09
Nodes (18): Combine, Foundation, IOKit, IOKit.ps, HealthRecord, Prefs, .chargeLimit, .fullAlert (+10 more)

## Knowledge Gaps
- **46 isolated node(s):** `ServiceManagement`, `.body`, `.fileURL`, `.awakeDuration`, `.duration` (+41 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 86 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `Session`, `DashboardView.swift`, `View`, `BatterySnapshot`, `BatteryCheck.swift`, `Prefs`?**
  _High betweenness centrality (0.275) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `.body`, `.fileURL` to the rest of the system?**
  _46 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.10256410256410256 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `DashboardView.swift`, `View`, `View`, `Prefs`?**
  _High betweenness centrality (0.166) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `Session` be split into smaller, more focused modules?**
  _Cohesion score 0.11695906432748537 - nodes in this community are weakly interconnected._