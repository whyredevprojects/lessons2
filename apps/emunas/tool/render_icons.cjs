// Draws the launcher icons' source images (assets/icon/) and the store
// pictures from store/logo.svg and store/feature-graphic.svg.
//
//   node tool/render_icons.cjs            (needs Playwright's Chromium)
//   dart run icons_launcher:create        (then: every platform's sizes)
const fs = require('node:fs');
const path = require('node:path');
const { chromium } = require('playwright');

const app = path.join(__dirname, '..');
const logo = fs.readFileSync(path.join(app, 'store/logo.svg'), 'utf8');
const navy = '#072138';

// The mark's bounding box and the smallest circle around it, in logo.svg's
// units. A launcher that crops to a circle needs the circle centered.
const box = { x: 624, y: 625 };
const circle = { x: 624, y: 663, r: 563 };

/** An icon with the mark's point `at` in its center, at `scale` px per unit. */
function icon({ size = 1024, scale, at = box, background, style = '' }) {
  const view = size / scale;
  const mark = logo.replace(
    'viewBox="0 0 1254 1254"',
    `viewBox="${at.x - view / 2} ${at.y - view / 2} ${view} ${view}" ` +
      `width="${size}" height="${size}" style="display:block;${style}"`,
  );
  return { html: mark, width: size, height: size, background };
}

// The mark's circle as a share of the icon's half: Android shows at least the
// middle 66 of 108 dp of an adaptive icon, the web the middle 80% of a
// maskable one.
const within = (share) => ({ at: circle, scale: (512 * share) / circle.r });
const full = 1024 / 1254;
const white = 'filter:brightness(0) invert(1);';

const pictures = {
  'assets/icon/icon.png': icon({ scale: full, background: navy }),
  'assets/icon/icon-dark.png': icon({ scale: full, background: '#030f1a' }),
  'assets/icon/icon-tinted.png': icon({
    scale: full,
    background: '#000',
    style: 'filter:grayscale(1);',
  }),
  'assets/icon/icon-foreground.png': icon(within(66 / 108)),
  'assets/icon/icon-monochrome.png': icon({
    ...within(66 / 108),
    style: white,
  }),
  'assets/icon/icon-maskable.png': icon({ ...within(0.8), background: navy }),
  // Larger in its tile: it is shown at 16 px.
  'assets/icon/icon-favicon.png': icon({ scale: 1, background: navy }),
  'metadata/android/en-US/images/icon.png': icon({
    size: 512,
    scale: full / 2,
    background: navy,
  }),
};

// The feature graphic's words are in Georgia: draw it only where that is
// installed (`--feature-graphic`).
if (process.argv.includes('--feature-graphic')) {
  pictures['metadata/android/en-US/images/featureGraphic.png'] = {
    html: fs.readFileSync(path.join(app, 'store/feature-graphic.svg'), 'utf8'),
    width: 1024,
    height: 500,
    background: navy,
  };
}

(async () => {
  const browser = await chromium.launch();
  for (const [file, p] of Object.entries(pictures)) {
    const page = await browser.newPage({
      viewport: { width: p.width, height: p.height },
    });
    const background = p.background ?? 'transparent';
    await page.setContent(
      `<body style="margin:0;background:${background}">${p.html}</body>`,
    );
    await page.screenshot({
      path: path.join(app, file),
      omitBackground: !p.background,
    });
    await page.close();
  }
  await browser.close();
})();
