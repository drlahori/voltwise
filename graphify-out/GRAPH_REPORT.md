# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 15 files · ~8,265 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 2, .plist 1)

## Summary
- 218 nodes · 443 edges · 13 communities (10 shown, 3 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 33 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `0f075ee7`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- Prefs
- DashboardView.swift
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

## God Nodes (most connected - your core abstractions)
1. `BatteryMonitor` - 40 edges
2. `BatterySnapshot` - 29 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `Session` - 17 edges
6. `Prefs` - 17 edges
7. `QuickCheck` - 13 edges
8. `BatteryCheckTab` - 13 edges
9. `MenuView` - 13 edges
10. `Verdict` - 10 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `BatteryCheckTab`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryCheck.swift
- `.body` --calls--> `ContentUnavailable`  [INFERRED]
  Sources/Voltwise/BatteryCheck.swift → Sources/Voltwise/DashboardView.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.openSessionIndex` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (13 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.12
Nodes (8): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData, Notifier

### Community 1 - "Prefs"
Cohesion: 0.07
Nodes (29): Phase, chargingToFull, finished, paused, readyToUnplug, running, HealthRecord, LogStore (+21 more)

### Community 2 - "DashboardView.swift"
Cohesion: 0.12
Nodes (18): AppKit, Charts, ServiceManagement, ContentUnavailable, .body, DashboardView, .body, HealthTab (+10 more)

### Community 3 - "View"
Cohesion: 0.13
Nodes (13): MenuView, .body, .levelChart, .recentSessions, SessionRow, .body, Fmt, MenuBarLabel (+5 more)

### Community 4 - "BatterySnapshot"
Cohesion: 0.11
Nodes (11): Combine, Foundation, IOKit, IOKit.ps, BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent (+3 more)

### Community 5 - "View"
Cohesion: 0.12
Nodes (16): BatteryCheckTab, .body, .capacityTest, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated (+8 more)

### Community 6 - "Verdict"
Cohesion: 0.25
Nodes (7): Verdict, .color, .explanation, good, likeNew, service, worn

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
- **46 isolated node(s):** `likeNew`, `good`, `worn`, `service`, `.color` (+41 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 85 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `Prefs`, `DashboardView.swift`, `View`, `BatterySnapshot`, `View`?**
  _High betweenness centrality (0.282) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `likeNew`, `good`, `worn` to the rest of the system?**
  _46 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.11904761904761904 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `DashboardView.swift`, `View`, `View`?**
  _High betweenness centrality (0.168) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `Prefs` be split into smaller, more focused modules?**
  _Cohesion score 0.06882591093117409 - nodes in this community are weakly interconnected._