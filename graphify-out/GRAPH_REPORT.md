# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 15 files · ~8,774 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 3 file(s) not represented in the graph (top: (none) 2, .plist 1)

## Summary
- 222 nodes · 455 edges · 13 communities (10 shown, 3 thin omitted)
- Extraction: 93% EXTRACTED · 7% INFERRED · 0% AMBIGUOUS · INFERRED: 33 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `b6a0abcb`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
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
- `.body` --calls--> `BatteryCheckTab`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryCheck.swift
- `.body` --references--> `BatteryMonitor`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryMonitor.swift
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --calls--> `ContentUnavailable`  [INFERRED]
  Sources/Voltwise/BatteryCheck.swift → Sources/Voltwise/DashboardView.swift
- `.currentSession` --references--> `LogData`  [INFERRED]
  Sources/Voltwise/BatteryMonitor.swift → Sources/Voltwise/Models.swift

## Import Cycles
- None detected.

## Communities (13 total, 3 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.10
Nodes (10): BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData, LogStore (+2 more)

### Community 2 - "BatteryCheck.swift"
Cohesion: 0.13
Nodes (16): AppKit, Charts, ServiceManagement, ContentUnavailable, .body, DashboardView, .body, HistoryTab (+8 more)

### Community 3 - "View"
Cohesion: 0.15
Nodes (10): MenuView, .body, .levelChart, Fmt, MenuBarLabel, .body, .suffix, .symbol (+2 more)

### Community 4 - "BatterySnapshot"
Cohesion: 0.14
Nodes (8): BatteryReader, BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, HealthTab, .body, .d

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
Cohesion: 0.33
Nodes (5): graphify, Next, Paused (2026-11-30), Status (2026-11-30), Voltwise

### Community 9 - "Start a Voltwise session"
Cohesion: 0.50
Nodes (3): Start a Voltwise session, Steps, Working rules

### Community 13 - "Prefs"
Cohesion: 0.06
Nodes (35): Combine, Foundation, IOKit, IOKit.ps, Phase, chargingToFull, finished, paused (+27 more)

## Knowledge Gaps
- **46 isolated node(s):** `ServiceManagement`, `.body`, `.body`, `.symbol`, `.fileURL` (+41 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 86 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **3 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `BatteryCheck.swift`, `View`, `BatterySnapshot`, `View`, `Prefs`?**
  _High betweenness centrality (0.279) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `ServiceManagement`, `.body`, `.body` to the rest of the system?**
  _46 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.10384615384615385 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Prefs`, `View`, `View`?**
  _High betweenness centrality (0.173) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `BatteryCheck.swift` be split into smaller, more focused modules?**
  _Cohesion score 0.13043478260869565 - nodes in this community are weakly interconnected._