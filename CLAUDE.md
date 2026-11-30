# Voltwise

Native macOS menu bar battery app (Swift + SwiftUI, Swift Package, macOS 13+). Public repo, MIT licence.
Build on a Mac with `./build-app.sh`. See README.md for features and layout.
Design mockup + logo (claude.ai canvas): https://claude.ai/artifact/BvjWt3U9Pj144x6comh8Qr
Logo source: `Resources/AppIcon.svg` (blue rounded square, charge gauge, yellow bolt).

## Status (2026-11-30)
- Full app code written (menu bar icon, drop-down panel, dashboard, session log, smart alerts). Not yet compiled — needs a Mac.
- Renamed from "Battery Buddy" (name taken by another Mac app) to **Voltwise** (no app found with that name; not a trademark check).
- Battery Check added to the code (Dashboard → Battery Check tab): quick check verdict, capacity test (energy integrated while discharging, sleep/plugged-in gaps excluded), PDF report via ImageRenderer.
- First Mac build succeeded with no errors (2026-11-30). Mac folder: ~/Desktop/voltwise.
- Mockup canvas: menu bar panel, dashboard (4 tabs), alerts, Battery Check screen, logo.

## Paused (2026-11-30)
- **Doing:** first real run of Voltwise on the Mac.
- **Done this session:** renamed to Voltwise, logo, GitHub repo, /voltwise shortcut, Graphify, Battery Check feature, first successful build.
- **Stopped at:** build OK; user hasn't yet run `open build/Voltwise.app`.
- **Next step:** user opens the app, checks the menu bar icon and numbers (vs System Settings → Battery) and Battery Check, sends screenshots; fix anything off. Then make AppIcon.icns.
- **Open questions:** does everything display correctly; do the numbers match macOS?

## Next
1. Turn `Resources/AppIcon.svg` into `AppIcon.icns` (build script picks it up automatically).
2. Test the running app on the Mac and fix any issues the user reports.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- When graphify-out/graph.json exists, run `graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.
