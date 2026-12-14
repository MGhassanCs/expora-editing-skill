#!/usr/bin/env node
// Capture a web page with Playwright: full-page screenshot, viewport screenshot, and an optional
// smooth, sharp scroll-through video (1080 wide on mobile, 1920 on desktop) (for "here's the listing" / website walkthrough clips).
//
// Usage: node capture_page.mjs <url> <out_dir> [--mobile] [--scroll 8] [--wait 2000] [--hide ".cookie,.chat-widget"]
//   --mobile   iPhone-sized viewport (390x844 @3x) instead of desktop 1440x900
//   --scroll N record an N-second smooth scroll video (out_dir/scroll.mp4, needs ffmpeg)
//   --hide     CSS selectors to hide before capture (cookie banners, chat bubbles)
import { createRequire } from 'node:module';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os';

function loadPlaywright() {
  const homes = [process.cwd(), process.env.EXPORA_HOME || path.join(os.homedir(), '.expora-editing')];
  for (const h of homes) { try { return createRequire(path.join(h, 'noop.js'))('playwright'); } catch {} }
  console.error('playwright not found. Run scripts/setup.sh first.'); process.exit(1);
}
const args = process.argv.slice(2);
const url = args[0], out = args[1];
if (!url || !out) { console.error('usage: capture_page.mjs <url> <out_dir> [--mobile] [--scroll N] [--wait ms] [--hide sel]'); process.exit(1); }
const opt = (k, d) => { const i = args.indexOf(k); return i < 0 ? d : (args[i + 1] && !args[i + 1].startsWith('--') ? args[i + 1] : true); };
const mobile = args.includes('--mobile'), scroll = Number(opt('--scroll', 0)), wait = Number(opt('--wait', 2000)), hide = opt('--hide', '');
fs.mkdirSync(out, { recursive: true });
const vp = mobile ? { width: 390, height: 844 } : { width: 1440, height: 900 };
const { chromium } = loadPlaywright();
const browser = await chromium.launch();
const ctx = await browser.newContext({ viewport: vp, deviceScaleFactor: mobile ? 3 : 2, isMobile: mobile, hasTouch: mobile });
const page = await ctx.newPage();
await page.goto(url, { waitUntil: 'networkidle', timeout: 60000 }).catch(() => page.goto(url, { waitUntil: 'load', timeout: 60000 }));
await page.waitForTimeout(wait);
if (hide) await page.addStyleTag({ content: `${hide} { display: none !important; }` });
// trigger lazy-loaded images
await page.evaluate(async () => { for (let y = 0; y < document.body.scrollHeight; y += 600) { window.scrollTo(0, y); await new Promise(r => setTimeout(r, 120)); } window.scrollTo(0, 0); });
await page.waitForTimeout(800);
await page.screenshot({ path: path.join(out, 'viewport.png') });
await page.screenshot({ path: path.join(out, 'fullpage.png'), fullPage: true });
if (scroll) {
  // Step the scroll position frame by frame and screenshot each one: sharp, high-DPI, no dropped frames.
  const fps = 30, n = Math.round(scroll * fps), fdir = fs.mkdtempSync(path.join(os.tmpdir(), 'scroll-'));
  const max = await page.evaluate(() => document.documentElement.scrollHeight - innerHeight);
  for (let i = 0; i < n; i++) {
    const k = i / (n - 1), e = k < .5 ? 2 * k * k : 1 - Math.pow(-2 * k + 2, 2) / 2;   // ease in-out
    await page.evaluate(y => window.scrollTo(0, y), Math.round(max * e));
    await page.screenshot({ path: path.join(fdir, String(i).padStart(5, '0') + '.jpg'), type: 'jpeg', quality: 90 });
  }
  const mp4 = path.join(out, 'scroll.mp4'), w = mobile ? 1080 : 1920;
  execFileSync('ffmpeg', ['-y', '-v', 'error', '-framerate', String(fps), '-i', path.join(fdir, '%05d.jpg'),
    '-vf', `scale=${w}:-2:flags=lanczos`, '-c:v', 'libx264', '-crf', '18', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', mp4]);
  fs.rmSync(fdir, { recursive: true, force: true }); console.log(mp4);
}
await ctx.close(); await browser.close();
console.log(path.join(out, 'viewport.png')); console.log(path.join(out, 'fullpage.png'));
