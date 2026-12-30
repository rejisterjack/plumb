// Independent layout smoke test. Supply Playwright through a temporary NODE_PATH.
const assert = require("node:assert/strict");
const http = require("node:http");
const fs = require("node:fs");
const path = require("node:path");
const { once } = require("node:events");
const { chromium, firefox, webkit } = require("playwright");

const engines = { chromium, firefox, webkit };
const root = path.resolve(__dirname, "../web");
const assets = new Map([
  ["/", ["index.html", "text/html; charset=utf-8"]],
  ["/favicon.svg", ["favicon.svg", "image/svg+xml"]],
  ["/styles.css", ["styles.css", "text/css"]],
]);

async function verify(engine, origin) {
  const browser = await engine.launch();
  try {
    const page = await browser.newPage({ reducedMotion: "reduce" });
    const errors = [];
    page.on("pageerror", error => errors.push(error.message));
    page.on("response", r => {
      if (r.status() >= 400) errors.push(r.url());
    });
    await page.route("**/*", route => {
      const url = new URL(route.request().url());
      return url.origin === origin ? route.continue() : route.abort();
    });
    const response = await page.goto(origin);
    assert.equal(response.status(), 200);
    assert.equal((await page.request.get(origin + "/favicon.svg")).status(), 200);
    for (const width of [320, 360, 390, 430, 768, 1024, 1280, 1440, 1920]) {
      await page.setViewportSize({ width, height: 870 });
      const state = await page.evaluate(() => ({
        overflow: document.documentElement.scrollWidth > innerWidth,
        headings: document.querySelectorAll("h1").length,
        broken: Array.from(document.querySelectorAll('a[href^="#"]'))
          .map(a => a.hash.slice(1)).filter(id => !document.getElementById(id)),
      }));
      assert.deepEqual(state, { overflow: false, headings: 1, broken: [] },
        engine.name() + " at " + width + "px: " + JSON.stringify(state));
    }
    assert.deepEqual(errors, []);
    console.log(engine.name(), "9 viewports passed");
  } finally {
    await browser.close();
  }
}

async function main() {
  const names = process.argv.length > 2 ? process.argv.slice(2) : Object.keys(engines);
  for (const name of names) assert(Object.hasOwn(engines, name), "Unknown browser " + name);
  const server = http.createServer((req, res) => {
    const asset = assets.get(req.url);
    if (!asset) return res.writeHead(404).end();
    res.setHeader("Content-Type", asset[1]);
    res.end(fs.readFileSync(path.join(root, asset[0])));
  });
  server.listen(0, "127.0.0.1");
  await once(server, "listening");
  try {
    for (const name of names) await verify(engines[name], "http://127.0.0.1:" + server.address().port);
  } finally {
    server.close();
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
