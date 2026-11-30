---
name: "voltwise"
description: "Start a Voltwise work session: load the repo and its notes, then show current status and next steps. Use when the user types /voltwise or says 'voltwise notes'."
---

# Start a Voltwise session

Voltwise is the user's own native macOS menu bar battery app (Swift + SwiftUI, Swift Package, macOS 13+): menu bar battery icon, drop-down panel, dashboard, session log, smart alerts, and a planned Battery Check feature. Public repo, MIT licence: drlahori/voltwise. Design mockup and logo: https://claude.ai/artifact/BvjWt3U9Pj144x6comh8Qr

## Steps
1. Attach and clone the repo: `add_repo` drlahori/voltwise with access "push", then `git clone --depth 1` it to the path add_repo gives and register it. Its CLAUDE.md holds the Status and Next sections.
2. Make sure Graphify (the code-map tool the repo uses) is installed: if `graphify` is not on PATH, run `uv tool install graphifyy` (or `pipx install graphifyy`). After code changes, run `graphify update .` and commit `graphify-out/`.
3. If the user's message names a task, start on it right away. Otherwise reply in a few lines:
   - **Status:** 2–4 bullets from the Status section.
   - **Next:** the top items from the Next section.
   - One short question: what to work on.

## Working rules
- Brief, direct, plain-language replies (the user is not a programmer).
- Show design changes on the mockup canvas before building them, when it's a visible change.
- The app can only be compiled on the user's Mac; ask them to run `./build-app.sh` and paste any errors.
- Only public Apple APIs; no admin password or helper tools unless the user agrees.
- At the end of a task, update Status and Next in the repo's CLAUDE.md, commit and push.
