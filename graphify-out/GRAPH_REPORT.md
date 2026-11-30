# Graph Report - voltwise  (2026-11-30)

## Corpus Check
- 20 files · ~13,077 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 4 file(s) not represented in the graph (top: (none) 2, .icns 1, .plist 1)

## Summary
- 328 nodes · 659 edges · 17 communities (13 shown, 4 thin omitted)
- Extraction: 94% EXTRACTED · 6% INFERRED · 0% AMBIGUOUS · INFERRED: 40 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `ff56e802`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- BatteryMonitor
- Phase
- Updater
- AppKit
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
2. `BatteryMonitor` - 31 edges
3. `CapacityTest` - 22 edges
4. `LogData` - 19 edges
5. `Prefs` - 19 edges
6. `AppUsageMonitor` - 19 edges
7. `MenuView` - 18 edges
8. `Session` - 17 edges
9. `DashTab` - 14 edges
10. `QuickCheck` - 13 edges

## Surprising Connections (you probably didn't know these)
- `.body` --calls--> `Segment`  [INFERRED]
  Sources/Voltwise/BatteryCheck.swift → Sources/Voltwise/AnimatedTabs.swift
- `.body` --calls--> `AnimatedSegments`  [INFERRED]
  Sources/Voltwise/BatteryCheck.swift → Sources/Voltwise/AnimatedTabs.swift
- `.body` --calls--> `ContentUnavailable`  [INFERRED]
  Sources/Voltwise/BatteryCheck.swift → Sources/Voltwise/DashboardView.swift
- `.body` --calls--> `SessionRow`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/MenuView.swift
- `.body` --references--> `BatterySnapshot`  [INFERRED]
  Sources/Voltwise/DashboardView.swift → Sources/Voltwise/BatteryReader.swift

## Import Cycles
- None detected.

## Communities (17 total, 4 thin omitted)

### Community 0 - "BatteryMonitor"
Cohesion: 0.11
Nodes (11): BatteryMonitor, BatteryMonitor, .currentSession, Estimate, .openSessionIndex, .timeOnBatteryToday, .typicalDrainRate, LogData (+3 more)

### Community 1 - "Phase"
Cohesion: 0.33
Nodes (6): Phase, chargingToFull, finished, paused, readyToUnplug, running

### Community 2 - "Updater"
Cohesion: 0.12
Nodes (10): .updateBanner, Updater, .canUpdate, State, available, checking, failed, unknown (+2 more)

### Community 3 - "AppKit"
Cohesion: 0.12
Nodes (8): AppKit, Combine, Foundation, IOKit, IOKit.ps, BatteryReader, .d, UserNotifications

### Community 4 - "BatterySnapshot"
Cohesion: 0.17
Nodes (8): BatterySnapshot, .batteryWatts, .healthPercent, .precisePercent, MenuView, .body, .levelChart, .topApps

### Community 5 - "View"
Cohesion: 0.10
Nodes (23): BatteryCheckTab, .body, .capacityTest, BatteryReport, .modelIdentifier, CapacityTest, .averageVoltage, .percentOfRated (+15 more)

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
Cohesion: 0.08
Nodes (27): .recentSessions, SessionRow, .body, Fmt, HealthRecord, Prefs, .chargeLimit, .fullAlert (+19 more)

### Community 14 - "AppUsageMonitor"
Cohesion: 0.13
Nodes (6): Darwin, AppUsage, .impact, AppUsageMonitor, LowPowerMode, .lowPowerRow

### Community 15 - "MenuIconStyle"
Cohesion: 0.10
Nodes (13): DashboardWindow, MenuBarLabel, .body, MenuIconStyle, battery, gauge, .id, percentInside (+5 more)

### Community 16 - "DashTab"
Cohesion: 0.07
Nodes (30): Charts, ServiceManagement, AnimatedSegments, .body, AnyTransition, Segment, .id, ContentUnavailable (+22 more)

## Knowledge Gaps
- **70 isolated node(s):** `.id`, `.body`, `likeNew`, `good`, `worn` (+65 more)
  These have ≤1 connection - possible missing edges or undocumented components. (Counts symbols only; 124 node(s) total have ≤1 connection when file, concept and rationale nodes are included.)
- **4 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `BatteryMonitor` connect `BatteryMonitor` to `AppKit`, `BatterySnapshot`, `Prefs`, `AppUsageMonitor`, `MenuIconStyle`?**
  _High betweenness centrality (0.184) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatterySnapshot` (e.g. with `.rows()` and `.body`) actually correct?**
  _`BatterySnapshot` has 2 INFERRED edges - model-reasoned connections that need verification._
- **What connects `.id`, `.body`, `likeNew` to the rest of the system?**
  _70 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `BatteryMonitor` be split into smaller, more focused modules?**
  _Cohesion score 0.1064102564102564 - nodes in this community are weakly interconnected._
- **Why does `BatterySnapshot` connect `BatterySnapshot` to `BatteryMonitor`, `Updater`, `AppKit`, `View`, `DashTab`?**
  _High betweenness centrality (0.168) - this node is a cross-community bridge._
- **Are the 2 inferred relationships involving `BatteryMonitor` (e.g. with `Notifier` and `.body`) actually correct?**
  _`BatteryMonitor` has 2 INFERRED edges - model-reasoned connections that need verification._
- **Should `Updater` be split into smaller, more focused modules?**
  _Cohesion score 0.125 - nodes in this community are weakly interconnected._