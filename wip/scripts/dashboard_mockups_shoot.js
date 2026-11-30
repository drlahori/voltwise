const { chromium } = require('playwright');
const path = require('path');

(async () => {
  const [srcDir, outDir] = process.argv.slice(2);
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 860, height: 660 }, deviceScaleFactor: 2 });
  for (const name of ['history', 'sessions', 'health', 'battery-check', 'settings']) {
    await p.goto('file://' + path.join(srcDir, name + '.html'), { waitUntil: 'networkidle' });
    // Window plus its shadow margin, on a transparent background.
    await p.screenshot({ path: path.join(outDir, 'dashboard-' + name + '.png'), omitBackground: true,
                         clip: { x: 0, y: 0, width: 828, height: 636 } });
  }
  await b.close();
})();
