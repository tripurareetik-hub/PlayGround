#!/usr/bin/env bash
set -euo pipefail

: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to the evidence output directory.}"

/usr/bin/time -p node --input-type=module <<'NODE'
import { createRequire } from 'node:module';
import { mkdir } from 'node:fs/promises';
import { join, resolve } from 'node:path';

const url = process.env.CAPTURE_URL;
const output = resolve(process.env.CAPTURE_DIR);
const runtime = join(process.env.HOME || '', '.local/share/omgithub-playwright');
let browser;
let exitCode = 1;
const infra = error => Object.assign(new Error(error?.message || String(error)), { exitCode: 75 });
try {
  if (!/^https?:\/\//i.test(url)) throw new Error('CAPTURE_URL must be an absolute HTTP(S) URL.');
  await mkdir(output, { recursive: true });
  const require = createRequire(join(runtime, 'package.json'));
  let chromium, config;
  try {
    ({ chromium } = require('playwright'));
    const configPath = join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json');
    config = (await import('node:fs/promises')).readFile(configPath, 'utf8').then(JSON.parse);
    config = await config;
  } catch (error) {
    throw infra(error);
  }
  if (process.platform === 'linux') {
    try {
      const display = await (await import('node:fs/promises')).readFile(join(runtime, 'display'), 'utf8');
      process.env.DISPLAY ||= ':' + display.trim();
    } catch (error) { throw infra(error); }
  }
  try {
    browser = await chromium.launch({ ...config.browser.launchOptions, timeout: 30000 });
  } catch (error) { throw infra(error); }
  const origin = new URL(url).origin;
  for (const [name, width, height] of [['desktop', 1280, 800], ['mobile', 390, 844]]) {
    let page;
    try {
      page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 1, isMobile: name === 'mobile', hasTouch: name === 'mobile' });
    } catch (error) { throw infra(error); }
    page.setDefaultTimeout(30000);
    const defects = [];
    page.on('pageerror', error => defects.push(`JavaScript error: ${error.message}`));
    page.on('response', response => {
      try {
        if (new URL(response.url()).origin === origin && response.status() >= 400) defects.push(`HTTP ${response.status()} for ${response.url()}`);
      } catch {}
    });
    let response;
    try {
      response = await page.goto(url, { waitUntil: 'domcontentloaded', timeout: 45000 });
    } catch (error) {
      await page.close().catch(() => {});
      throw infra(error);
    }
    if (!response) {
      await page.close().catch(() => {});
      throw infra(new Error(`Navigation returned no response for ${url}`));
    }
    if (response.status() >= 500 || response.status() === 408 || response.status() === 429) {
      await page.close().catch(() => {});
      throw infra(new Error(`Temporary preview response HTTP ${response.status()}`));
    }
    if (!response.ok()) {
      await page.close().catch(() => {});
      throw new Error(`Preview returned HTTP ${response.status()} for ${url}`);
    }
    try {
      await page.locator('body').waitFor({ state: 'visible', timeout: 15000 });
      await page.locator('canvas').waitFor({ state: 'visible', timeout: 15000 });
      await page.waitForFunction(() => {
        const canvas = document.querySelector('canvas');
        if (!canvas || canvas.width < 2 || canvas.height < 2) return false;
        const c = canvas.getContext('2d');
        if (!c) return false;
        const sample = c.getImageData(Math.floor(canvas.width / 2), Math.floor(canvas.height / 2), 1, 1).data;
        return sample[3] > 0 && document.title.includes('Crete');
      }, { timeout: 15000 });
      await page.waitForTimeout(900);
      if (defects.length) throw new Error(`${name} rendering defects: ${defects.join('; ')}`);
      const path = join(output, `final-${name}.png`);
      await page.screenshot({ path, fullPage: false, animations: 'disabled', timeout: 30000 });
      console.log(`Captured ${name} (${width}x${height}): ${path}`);
    } catch (error) {
      await page.close().catch(() => {});
      if (error.exitCode === 75) throw error;
      if (error.name === 'TimeoutError' && !browser.isConnected()) throw infra(error);
      throw error;
    }
    await page.close();
  }
  exitCode = 0;
} catch (error) {
  console.error(error);
  exitCode = error.exitCode || 1;
} finally {
  if (browser) {
    try { await browser.close(); }
    catch (error) { console.error(error); if (exitCode === 0) exitCode = 75; }
  }
}
process.exitCode = exitCode;
NODE
