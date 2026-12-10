// Loads a URL as a phone would (Pixel 7) and says whether the page comes alive: how long until it loads, whether two
// screenshots 3 s apart differ (something is animating), console errors and failed requests. A 200 from curl doesn't
// show any of this: a dev server can answer 200 and still sit frozen for a minute on a phone.
// Usage: bun check.mjs <url> [screenshot.png]
const url = process.argv[2];
const shot = process.argv[3];
if (!url) throw new Error("usage: bun check.mjs <url> [screenshot.png]");

const { existsSync } = await import("node:fs");
const { join } = await import("node:path");
const home = process.env.HOME;
const candidates = [
  join(process.cwd(), "node_modules/playwright-core/index.mjs"),
  join(process.cwd(), "node_modules/playwright/index.mjs"),
  // `mise use -g playwright`
  join(home, ".local/share/mise/installs/playwright/latest/node_modules/playwright/index.mjs")
];
const lib = candidates.find((path) => existsSync(path));
if (!lib) throw new Error("no playwright-core found; run from a project that has it, or `mise use -g playwright`");
const { chromium, devices } = await import(lib);

// A system Chromium works on every arch; else Playwright's own download.
const system = ["/usr/bin/chromium", "/usr/bin/chromium-browser", "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"].find((p) => existsSync(p));
const browser = await chromium.launch(system ? { executablePath: system } : {});
const page = await (await browser.newContext({ ...devices["Pixel 7"] })).newPage();
const problems = [];
page.on("pageerror", (error) => problems.push(`pageerror: ${error.message.slice(0, 160)}`));
page.on("console", (message) => message.type() === "error" && problems.push(`console: ${message.text().slice(0, 160)}`));
page.on("requestfailed", (request) => {
  const reason = request.failure()?.errorText ?? "";
  // Media the browser cancels on purpose shows up as aborted; it isn't a failure.
  if (!reason.includes("ERR_ABORTED")) problems.push(`failed: ${request.url().slice(0, 120)} ${reason}`);
});

const started = Date.now();
const response = await page.goto(url, { waitUntil: "load", timeout: 120_000 });
const loadedMs = Date.now() - started;
await page.waitForTimeout(2000);
const first = await page.screenshot();
await page.waitForTimeout(3000);
const second = await page.screenshot({ path: shot });
const moving = Buffer.compare(first, second) !== 0;

console.log(JSON.stringify({ status: response?.status(), loadedMs, moving, screenshot: shot ?? null, problems: problems.slice(0, 10) }, null, 2));
await browser.close();
