const { chromium } = require('playwright');
const fs = require('fs');

// Turn a design artboard into plain HTML (drop the canvas runtime wrappers).
function plain(file) {
  let h = fs.readFileSync(file, 'utf8');
  h = h.split('<script src="./support.js"></script>').join('');
  const s = h.indexOf('<script type="text/x-dc"');
  if (s >= 0) h = h.slice(0, s) + h.slice(h.indexOf('</script>', s) + 9);
  for (const t of ['<x-dc>', '</x-dc>', '<helmet>', '</helmet>']) h = h.split(t).join('');
  return h;
}

(async () => {
  const out = process.argv[2], dir = process.argv[3];
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: 960, height: 1100 }, deviceScaleFactor: 2 });

  await p.setContent(plain(dir + '/PanelText.dc.html'), { waitUntil: 'networkidle' });
  // The proposed panel is the box right after the "PROPOSED" label.
  const panel = await p.evaluateHandle(() => {
    const label = [...document.querySelectorAll('span')].find(e => e.textContent.trim() === 'PROPOSED');
    return label.nextElementSibling;
  });
  await panel.asElement().screenshot({ path: out + '/panel.png', omitBackground: true });

  await p.setViewportSize({ width: 960, height: 900 });
  await p.setContent(plain(dir + '/MenuBarStates.dc.html'), { waitUntil: 'networkidle' });
  await p.screenshot({ path: out + '/menubar-states.png' });
  await b.close();
})();
