const { createHash } = require('node:crypto');
const { createRequire } = require('node:module');
const fs = require('node:fs/promises');
const path = require('node:path');

// Resolve Playwright & Sharp from local node_modules or reuse 2.7.0's pinned install.
const localRequire = createRequire(__filename);
const fallbackRequire = createRequire(path.resolve(__dirname, '../../2.7.0/package.json'));

function loadDep(name) {
  try {
    return localRequire(name);
  } catch {
    return fallbackRequire(name);
  }
}

const { chromium } = loadDep('playwright');
const sharp = loadDep('sharp');

const repoRoot = path.resolve(__dirname, '../../../..');
const fontsDir = path.resolve(__dirname, '../../2.7.0/source/fonts');
const headerArtPath = path.resolve(__dirname, '../../2.7.0/source/header-art.png');
const exportsDir = path.join(__dirname, 'exports');

const TARGET_WIDTH = 1284;
const TARGET_HEIGHT = 2778;

const ICONS = {
  playlist:
    '<svg viewBox="0 0 16 16" fill="none"><path d="M2.5 4h11M2.5 8h7.5M2.5 12h5.5M12 9.2v4.3l3-2.15-3-2.15Z" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  spark:
    '<svg viewBox="0 0 16 16" fill="none"><path d="M8 2l1.4 3.8L13.2 7.2 9.4 8.6 8 12.4 6.6 8.6 2.8 7.2l3.8-1.4L8 2Z" stroke="currentColor" stroke-width="1.35" stroke-linejoin="round"/></svg>',
  calendar:
    '<svg viewBox="0 0 16 16" fill="none"><rect x="2.5" y="3.5" width="11" height="10" rx="2" stroke="currentColor" stroke-width="1.35"/><path d="M5.5 2v2.5M10.5 2v2.5M2.5 6.8h11" stroke="currentColor" stroke-width="1.35" stroke-linecap="round"/></svg>',
  cloud:
    '<svg viewBox="0 0 16 16" fill="none"><path d="M4.8 12.2h6.8a2.7 2.7 0 0 0 .4-5.37A3.8 3.8 0 0 0 4.6 5.9a2.6 2.6 0 0 0 .2 6.3Z" stroke="currentColor" stroke-width="1.35" stroke-linejoin="round"/></svg>',
  restore:
    '<svg viewBox="0 0 16 16" fill="none"><path d="M3.2 8a4.8 4.8 0 1 0 1.4-3.4L3 6.2M3 3v3.2h3.2" stroke="currentColor" stroke-width="1.35" stroke-linecap="round" stroke-linejoin="round"/></svg>',
  bell:
    '<svg viewBox="0 0 16 16" fill="none"><path d="M8 2.5a3.5 3.5 0 0 0-3.5 3.5v2.3L3.2 10.6h9.6l-1.3-2.3V6A3.5 3.5 0 0 0 8 2.5ZM6.5 12.2a1.7 1.7 0 0 0 3 0" stroke="currentColor" stroke-width="1.35" stroke-linecap="round" stroke-linejoin="round"/></svg>',
};

function escapeHtml(value) {
  return value
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;')
    .replaceAll('"', '&quot;');
}

function renderPills(rows) {
  return rows
    .map(
      row =>
        `<div class="pill-row">${row
          .map(pill => {
            const cls = pill.highlight ? 'pill highlight' : 'pill';
            const prefix = pill.icon ? ICONS[pill.icon] : '<span class="pill-dot"></span>';
            return `<span class="${cls}">${prefix}<span>${escapeHtml(pill.label)}</span></span>`;
          })
          .join('')}</div>`,
    )
    .join('\n');
}

const SLIDES = [
  {
    filename: '01-byo-m3u-zh.png',
    tag: 'zh-Hans',
    lang: 'zh',
    theme: 'theme-1',
    title: 'XPlayer · 导入自有 M3U',
    eyebrow: '纯播放器 · 不含内置源',
    headline1: '导入自有 M3U',
    headline2: '即刻流畅直播',
    subcopy: '纯播放器 · 不含内置频道 · 支持一键体验示例源',
    screenshotPath: path.join(repoRoot, 'screenshots/player.png'),
    cleanPlayerFrame: true,
    playerBadge: 'LIVE · Big Buck Bunny · 1080p HLS',
    pills: [
      [
        { icon: 'playlist', label: 'M3U / M3U8' },
        { icon: 'spark', label: '一键示例源', highlight: true },
        { icon: 'calendar', label: 'XMLTV 节目单' },
      ],
    ],
  },
  {
    filename: '01-byo-m3u-en.png',
    tag: 'en-US',
    lang: 'en',
    theme: 'theme-1',
    title: 'XPlayer · Bring Your Own M3U',
    eyebrow: 'Pure M3U Player · No Built-In Channels',
    headline1: 'Bring Your Own M3U.',
    headline2: 'Watch Live.',
    subcopy: 'Pure M3U player · No built-in channels\nInstant sample demo',
    screenshotPath: path.join(repoRoot, 'screenshots/player.png'),
    cleanPlayerFrame: true,
    playerBadge: 'LIVE · Big Buck Bunny · 1080p HLS',
    pills: [
      [
        { icon: 'playlist', label: 'M3U / M3U8' },
        { icon: 'spark', label: '1-Tap Sample', highlight: true },
        { icon: 'calendar', label: 'XMLTV EPG' },
      ],
    ],
  },
  {
    filename: '02-cross-device-zh.png',
    tag: 'zh-Hans',
    lang: 'zh',
    theme: 'theme-2',
    title: 'XPlayer · 多设备同步与远程推源',
    eyebrow: '局域网同步 · 远程输入推源',
    headline1: '手机一键传源',
    headline2: '同步多台设备',
    subcopy: 'iPhone / iPad / Mac 同一局域网\n一键同步配置或推送链接到客厅电视',
    screenshotPath: path.join(repoRoot, 'website/public/screenshots/remote-zh.png'),
    pills: [
      [{ label: 'iPhone' }, { label: 'iPad' }, { label: 'Mac' }],
      [
        { label: '局域网同步', highlight: true },
        { label: '远程推源', highlight: true },
        { label: '智能电视', highlight: true },
      ],
    ],
  },
  {
    filename: '02-cross-device-en.png',
    tag: 'en-US',
    lang: 'en',
    theme: 'theme-2',
    title: 'XPlayer · Sync & Push Playlists Over Wi-Fi',
    eyebrow: 'LAN Sync · Phone-to-TV Remote Push',
    headline1: 'Push Playlists to',
    headline2: 'TV & Devices',
    subcopy: 'Sync playlists & send URLs from iPhone\nto Mac & local smart TVs over Wi-Fi',
    screenshotPath: path.join(repoRoot, 'website/public/screenshots/remote-en.png'),
    pills: [
      [{ label: 'iPhone' }, { label: 'iPad' }, { label: 'Mac' }],
      [
        { label: 'LAN Sync', highlight: true },
        { label: 'Remote Push', highlight: true },
        { label: 'Smart TV', highlight: true },
      ],
    ],
  },
  {
    filename: '03-pro-sync-epg-zh.png',
    tag: 'zh-Hans',
    lang: 'zh',
    theme: 'theme-3',
    title: 'XPlayer Pro · iCloud 多端快照与节目追踪',
    eyebrow: 'XPlayer Pro · 跨端工作流',
    headline1: 'iCloud 多端快照',
    headline2: '与节目追踪',
    subcopy: '多版本选择性恢复 · 跨列表检索与关键词追踪',
    screenshotPath: path.join(repoRoot, 'design/app-store/2.8.0/review/studio-following.png'),
    pills: [
      [
        { icon: 'cloud', label: 'iCloud 快照', highlight: true },
        { icon: 'restore', label: '选择性恢复' },
        { icon: 'bell', label: '关键词追踪' },
      ],
    ],
  },
  {
    filename: '03-pro-sync-epg-en.png',
    tag: 'en-US',
    lang: 'en',
    theme: 'theme-3',
    title: 'XPlayer Pro · Cloud Snapshots & Show Tracking',
    eyebrow: 'XPlayer Pro · Cross-Device Workflow',
    headline1: 'Cloud Snapshots &',
    headline2: 'Show Tracking',
    subcopy: 'Versioned backup & restore\nCross-list search & keyword alerts',
    screenshotPath: path.join(repoRoot, 'design/app-store/2.8.0/review/studio-following.png'),
    pills: [
      [
        { icon: 'cloud', label: 'iCloud Snapshots', highlight: true },
        { icon: 'restore', label: 'Selective Restore' },
        { icon: 'bell', label: 'Show Alerts' },
      ],
    ],
  },
];

async function buildFontFaces() {
  const weights = [
    { weight: 400, file: 'NotoSansSC-400.ttf' },
    { weight: 600, file: 'NotoSansSC-600.ttf' },
  ];
  const rules = [];
  for (const { weight, file } of weights) {
    const ttf = await fs.readFile(path.join(fontsDir, file));
    rules.push(`
      @font-face {
        font-family: "Noto Sans SC";
        font-style: normal;
        font-weight: ${weight};
        src: url("data:font/ttf;base64,${ttf.toString('base64')}") format("truetype");
      }
    `);
  }
  return rules.join('\n');
}

async function writeOpaqueSrgbPng(buffer, outPath) {
  await sharp(buffer)
    .resize(TARGET_WIDTH, TARGET_HEIGHT, { fit: 'fill', kernel: 'lanczos3' })
    .removeAlpha()
    .toColourspace('srgb')
    .withIccProfile('srgb')
    .png({ compressionLevel: 9 })
    .toFile(outPath);

  const meta = await sharp(outPath).metadata();
  if (
    meta.format !== 'png' ||
    meta.width !== TARGET_WIDTH ||
    meta.height !== TARGET_HEIGHT ||
    meta.channels !== 3 ||
    meta.space !== 'srgb' ||
    meta.hasAlpha ||
    !meta.icc
  ) {
    throw new Error(`Invalid output PNG spec for ${outPath}: ${JSON.stringify(meta)}`);
  }
}

async function loadScreenPng(slide) {
  if (!slide.cleanPlayerFrame) {
    return fs.readFile(slide.screenshotPath);
  }
  // Mask out the original third-party 16:9 TV frame (y=513..873) and corner station watermark
  // (y=1201..1269) with pure #000000 while keeping the real status bar and 6 bottom controls intact.
  const base = sharp(slide.screenshotPath);
  const { width, height } = await base.metadata();
  const maskSvg = Buffer.from(
    `<svg width="${width}" height="${height}" xmlns="http://www.w3.org/2000/svg">` +
      `<rect x="0" y="504" width="${width}" height="380" fill="#000000"/>` +
      `<rect x="0" y="1188" width="160" height="88" fill="#000000"/>` +
      `</svg>`,
  );
  return base.composite([{ input: maskSvg, blend: 'over' }]).png().toBuffer();
}

async function renderSlide(browser, template, fontFaces, headerArtDataUrl, slide) {
  const page = await browser.newPage({
    viewport: { width: 428, height: 926 },
    deviceScaleFactor: 3,
  });

  try {
    const rawPng = await loadScreenPng(slide);
    const screenshot = 'data:image/png;base64,' + rawPng.toString('base64');

    const screenOverlayHtml = slide.cleanPlayerFrame
      ? `<div class="player-video-slot">` +
        `<img src="${headerArtDataUrl}" alt="">` +
        `<div class="player-live-badge"><span class="player-live-dot"></span><span>${escapeHtml(slide.playerBadge)}</span></div>` +
        `</div>`
      : '';

    const replacements = {
      tag: escapeHtml(slide.tag),
      lang: escapeHtml(slide.lang),
      theme: escapeHtml(slide.theme),
      title: escapeHtml(slide.title),
      eyebrow: escapeHtml(slide.eyebrow),
      headline1: escapeHtml(slide.headline1),
      headline2: escapeHtml(slide.headline2),
      subcopy: escapeHtml(slide.subcopy).replaceAll('\n', '<br>'),
      screenshot,
      screenOverlayHtml,
      fontFaces,
      pillsHtml: renderPills(slide.pills),
    };

    const html = template.replace(/{{(\w+)}}/g, (_, key) => {
      if (!(key in replacements)) throw new Error(`Unknown template key: ${key}`);
      return replacements[key];
    });

    await page.setContent(html, { waitUntil: 'load' });
    const layoutMetrics = await page.evaluate(async () => {
      await Promise.all([...document.images].map(img => img.decode()));
      await document.fonts.ready;

      const rect = selector => {
        const el = document.querySelector(selector);
        const r = el.getBoundingClientRect();
        return {
          top: Math.round(r.top),
          bottom: Math.round(r.bottom),
          left: Math.round(r.left),
          right: Math.round(r.right),
          width: Math.round(r.width),
          height: Math.round(r.height),
        };
      };

      const overflowPills = [...document.querySelectorAll('.pill')].filter(el => {
        const r = el.getBoundingClientRect();
        return r.left < 12 || r.right > 416;
      }).length;

      return {
        header: rect('.header'),
        pills: rect('.pills-wrap'),
        phone: rect('.phone-stage'),
        overflowPills,
      };
    });

    if (layoutMetrics.overflowPills > 0) {
      throw new Error(`${slide.filename}: pills overflow horizontal safe bounds`);
    }
    if (layoutMetrics.pills.bottom > layoutMetrics.phone.top - 10) {
      throw new Error(
        `${slide.filename}: pills bottom (${layoutMetrics.pills.bottom}) too close to phone top (${layoutMetrics.phone.top})`,
      );
    }

    const rawShot = await page.screenshot({ type: 'png', animations: 'disabled' });
    const outPath = path.join(exportsDir, slide.filename);
    await writeOpaqueSrgbPng(rawShot, outPath);
    const sha256 = createHash('sha256').update(await fs.readFile(outPath)).digest('hex');

    console.log(
      `✓ ${slide.filename} (${TARGET_WIDTH}x${TARGET_HEIGHT} RGB sRGB) | pills bottom=${layoutMetrics.pills.bottom} phone top=${layoutMetrics.phone.top}`,
    );
    return { filename: slide.filename, sha256 };
  } finally {
    await page.close();
  }
}

async function main() {
  await fs.mkdir(exportsDir, { recursive: true });
  const [template, fontFaces, headerArtPng] = await Promise.all([
    fs.readFile(path.join(__dirname, 'template.html'), 'utf8'),
    buildFontFaces(),
    fs.readFile(headerArtPath),
  ]);
  const headerArtDataUrl = 'data:image/png;base64,' + headerArtPng.toString('base64');

  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const checksums = [];
    for (const slide of SLIDES) {
      checksums.push(await renderSlide(browser, template, fontFaces, headerArtDataUrl, slide));
    }
    const shaFile = checksums.map(item => `${item.sha256}  ${item.filename}`).join('\n') + '\n';
    await fs.writeFile(path.join(exportsDir, 'SHA256SUMS'), shaFile, 'utf8');
    console.log(`Wrote ${checksums.length} PNGs and SHA256SUMS to ${exportsDir}`);
  } finally {
    await browser.close();
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
