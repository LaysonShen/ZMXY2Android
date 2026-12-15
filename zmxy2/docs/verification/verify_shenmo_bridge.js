const http = require('http');
const fs = require('fs');
const path = require('path');
const os = require('os');
const { chromium } = require('../../../ZMXY1/node_modules/playwright-core');

const assetRoot = path.resolve(__dirname, '..', '..', 'apk', 'assets');
const chrome = path.resolve(__dirname, '..', '..', '..', 'ZMXY1', 'pw-browsers', 'chromium-1255', 'chrome-win64', 'chrome.exe');
const mime = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'application/javascript',
  '.wasm': 'application/wasm',
  '.swf': 'application/x-shockwave-flash'
};

const server = http.createServer((req, res) => {
  const pathname = (req.url || '/').split('?')[0];
  if (pathname === '/favicon.ico') {
    res.writeHead(204);
    res.end();
    return;
  }
  const rel = decodeURIComponent(pathname).replace(/^\/+/, '');
  const target = path.resolve(assetRoot, rel || 'player.html');
  if (!target.startsWith(assetRoot + path.sep)) {
    res.writeHead(403);
    res.end();
    return;
  }
  fs.readFile(target, (err, body) => {
    if (err) {
      res.writeHead(404);
      res.end(String(err));
      return;
    }
    res.writeHead(200, { 'Content-Type': mime[path.extname(target)] || 'application/octet-stream' });
    res.end(body);
  });
});

server.listen(0, '127.0.0.1', async () => {
  const port = server.address().port;
  const errors = [];
  const profileDir = path.resolve(__dirname, '..', '..', 'work', 'pw-shenmo-' + process.pid + '-' + Date.now());
  fs.mkdirSync(profileDir, { recursive: true });
  const context = await chromium.launchPersistentContext(profileDir, {
    executablePath: chrome,
    headless: true,
    viewport: { width: 940, height: 590 },
    args: ['--no-sandbox', '--disable-gpu', '--autoplay-policy=no-user-gesture-required']
  });
  try {
    const page = context.pages()[0] || await context.newPage();
    page.on('console', msg => {
      if (msg.type() === 'error') errors.push('console: ' + msg.text());
    });
    page.on('pageerror', e => errors.push('pageerror: ' + String(e)));
    page.on('response', res => {
      if (res.status() >= 400) errors.push('http ' + res.status() + ': ' + res.url());
    });
    await page.goto('http://127.0.0.1:' + port + '/player.html', { waitUntil: 'load' });
    await page.waitForSelector('#ruffle-player', { timeout: 20000 });
    await page.waitForTimeout(4000);

    let on = { ok: false, ack: '' };
    for (let i = 0; i < 24; i++) {
      on = await page.evaluate(() => ({
        ok: window.zmxyShenmo(true),
        ack: window.__zmxyShenmoAck
      }));
      if (on.ok && on.ack === '1') break;
      await page.waitForTimeout(500);
    }
    if (on.ack !== '1') throw new Error('on ack did not become 1: ' + JSON.stringify(on));

    await page.evaluate(() => window.zmxyShenmo(false));
    await page.waitForTimeout(500);
    const off = await page.evaluate(() => ({
      ack: window.__zmxyShenmoAck,
      getter: window.zmxyGetShenmo()
    }));
    if (off.ack !== '0' || off.getter !== '0') throw new Error('off state did not stick: ' + JSON.stringify(off));

    await page.screenshot({ path: path.join(__dirname, 'desktop-shenmo-bridge.png') });
    console.log(JSON.stringify({ ok: true, on, off, errors }, null, 2));
    if (errors.length) process.exitCode = 2;
    await context.close();
  } finally {
    server.close();
  }
});
