const { chromium } = require('playwright');
const fs = require('fs');
(async () => {
  const svg = fs.readFileSync(process.argv[2], 'utf8')
    .replace(/<svg[^>]*>/, '<svg xmlns="http://www.w3.org/2000/svg" width="824" height="824" viewBox="0 0 100 100">');
  const html = `<html><body style="margin:0;background:transparent">
  <div style="width:1024px;height:1024px;display:flex;align-items:center;justify-content:center">
   <div style="width:824px;height:824px;border-radius:185px;filter:drop-shadow(0 10px 14px rgba(0,0,0,.35))">${svg}</div></div></body></html>`;
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1024, height: 1024 } });
  await p.setContent(html);
  await p.screenshot({ path: 'icon_1024.png', omitBackground: true });
  await b.close();
})();
