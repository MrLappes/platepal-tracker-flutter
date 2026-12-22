// Renders the selectable launcher icons (icons.mjs) into Android resources and
// the previews for the picker. Needs playwright-core and a Chromium:
//   CHROMIUM=/path/to/chrome-headless-shell node tool/app_icons/build.mjs
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { createRequire } from 'node:module';
import { icons } from './icons.mjs';
import { svg } from './lib.mjs';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../..');
const res = path.join(root, 'android/app/src/main/res');
const { chromium } = createRequire(import.meta.url)(process.env.PLAYWRIGHT || 'playwright-core');

const visible = '72 72 288 288'; // the 72dp a launcher mask can show

const browser = await chromium.launch({ executablePath: process.env.CHROMIUM });
const page = await browser.newPage();
async function render(content, box, size, file) {
  await page.setViewportSize({ width: size, height: size });
  await page.setContent(`<body style="margin:0;background:transparent"><div style="width:${size}px;height:${size}px;overflow:hidden">${
    svg(content, box).replace('<svg ', `<svg style="display:block" width="${size}" height="${size}" `)}</div></body>`);
  fs.mkdirSync(path.dirname(file), { recursive: true });
  await page.screenshot({ path: file, omitBackground: true });
}

for (const { id, bg, fg, mono } of icons) {
  const name = `ic_launcher_${id}`;
  for (const [layer, content] of Object.entries({ background: bg, foreground: fg, monochrome: mono })) {
    await render(content, '0 0 432 432', 432, path.join(res, 'drawable-xxxhdpi', `${name}_${layer}.png`));
  }
  fs.mkdirSync(path.join(res, 'mipmap-anydpi-v26'), { recursive: true });
  fs.writeFileSync(path.join(res, 'mipmap-anydpi-v26', `${name}.xml`), `<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@drawable/${name}_background"/>
  <foreground android:drawable="@drawable/${name}_foreground"/>
  <monochrome android:drawable="@drawable/${name}_monochrome"/>
</adaptive-icon>
`);
  await render(bg + fg, visible, 288, path.join(root, 'assets/app_icons', `${id}.png`));
}
await browser.close();
