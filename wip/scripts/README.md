# Helper scripts (not part of the app)

Used to make the README pictures and the app icon. Each runs on Linux with Playwright and Chromium.

- `dashboard_mockups_gen.py OUT_DIR` writes HTML previews of the 5 dashboard tabs. Then
  `node dashboard_mockups_shoot.js OUT_DIR docs/images` renders them to `docs/images/dashboard-*.png`.
- `canvas_artboards_shoot.js docs/images CANVAS/project` renders `panel.png` and `menubar-states.png`
  from the mockup canvas artboards (PanelText, MenuBarStates).
- `app_icon_render.js Resources/AppIcon.svg` renders `icon_1024.png`. The icon sizes are then made with
  ImageMagick and packed into `Resources/AppIcon.icns`.

Replace the dashboard previews with real screenshots once the app has been tested on a Mac.
