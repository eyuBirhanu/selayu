// Renders every still graphic from the real game screens.
// Usage: flutter test tool/screens_test.dart, then: cd promo && node store-art.mjs
// Add part of a file name to draw only that, e.g. node store-art.mjs feature-graphic
import puppeteer from 'puppeteer-core';
import { copyFileSync, mkdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const root = resolve('..');
const listing = `${root}/store/listing`;
const site = `${root}/docs/site`;
for (const dir of ['en', 'am']) mkdirSync(`${listing}/${dir}`, { recursive: true });

const data = (type, file) => `data:${type};base64,${readFileSync(file).toString('base64')}`;
const screen = (name) => data('image/png', `${root}/store/raw/screens/${name}.png`);
const font = data('font/ttf', 'NotoSansEthiopic.ttf');

const INK = '#30253E', GOLD = '#FFC554', GREEN = '#1F7A57', MINT = '#7CC6A6', CORAL = '#F0907B', LILAC = '#B9A5DB';

/** The jebena. Without a mask it is an ordinary player looking at the spy. */
function pot({ color = INK, masked = true, look = 0, tilt = 0 }) {
  const face = masked
    ? `<path d="M27 60C39 59 57 55 72 54L71 62Q64 72 52 64Q46 74 35 69Z" fill="#FFEFC8"/>
       <path d="M33 62 45 61Q41 68 33 62Z" fill="${INK}"/><path d="M56 60 67 56.8Q65 64 56 60Z" fill="${INK}"/>
       <path d="M38 78Q48 84 58 79" fill="none" stroke="#E2705A" stroke-width="2.4" stroke-linecap="round"/>`
    : `<circle cx="41" cy="62" r="6.4" fill="#fff"/><circle cx="59" cy="60" r="6.4" fill="#fff"/>
       <circle cx="${41 + look}" cy="62.4" r="3.1" fill="${INK}"/><circle cx="${59 + look}" cy="60.4" r="3.1" fill="${INK}"/>
       <ellipse cx="50" cy="75" rx="3.4" ry="4" fill="${INK}"/>`;
  return `<svg viewBox="8 8 82 86"><ellipse cx="50" cy="90" rx="25" ry="2.8" fill="${INK}" opacity=".16"/>
    <g transform="rotate(${tilt} 50 88)"><path d="M58 45C83 27 92 56 68 66" fill="none" stroke="${color}" stroke-width="6.5" stroke-linecap="round"/>
    <path d="M41 25 57 23C54 33 55 40 62 46C71 52 77 60 74 70C72 81 62 88 49 87C35 86 26 78 25 67C24 60 26 55 29 52L13 37Q12 35 15 35L22 36 36 46C46 41 46 33 41 25Z" fill="${color}"/>
    <path d="M38 25Q38 21 45 19Q45 13 49 13Q53 13 53 18Q59 18 60 22L60 24 39 27Z" fill="${color}"/>
    <path d="M40.5 26 58.5 23.5" stroke="${masked ? GOLD : '#fff'}" stroke-width="2"/>${face}</g></svg>`;
}

/** Three ordinary players and the one everybody is looking at. */
const lineup = (colors) => `<div class="line">${[
  pot({ color: colors[0], masked: false, look: 2.6, tilt: 3 }),
  pot({ color: colors[1], masked: false, look: 2.6 }),
  `<div class="say">እኔ አይደለሁም!</div>${pot({ tilt: -5 })}`,
  pot({ color: colors[2], masked: false, look: -2.6, tilt: -2 }),
].map((p) => `<div>${p}</div>`).join('')}</div>`;

const base = `<meta charset="utf-8"><style>@font-face{font-family:E;src:url(${font});font-weight:100 900}
*{margin:0;box-sizing:border-box}body{font-family:E;color:${INK};overflow:hidden;position:relative}
h1,h2,p{line-height:1.18}h1{font-weight:900}svg{display:block}.line{display:flex}.line{gap:1.2%}.line>div{flex:1;min-width:0;position:relative}
.phone{background:${INK};border-radius:72px;padding:17px}.phone img{display:block;width:100%;border-radius:56px}
.tab{background:${INK};border-radius:44px;padding:20px}.tab img{display:block;width:100%;border-radius:26px}
.say{position:absolute;left:50%;bottom:calc(100% + 14px);transform:translateX(-50%);background:#fff;border-radius:26px;font-weight:800;white-space:nowrap}
.say::after{content:"";position:absolute;left:50%;bottom:-13px;width:30px;height:30px;margin-left:-15px;background:#fff;transform:rotate(45deg);border-radius:5px}</style>`;

const phone = (name, style = '') => `<div class="phone" style="${style}"><img src="${screen(name)}"></div>`;

const slides = [
  ['home', GOLD, INK, 'Who’s the spy?', 'A party game for 3 to 24 friends', 'ሰላዩ ማነው?', 'ከ3 እስከ 24 ሆናችሁ ተጫወቱ'],
  ['word', LILAC, INK, 'Learn the secret word', 'Look at your card in private', 'ሚስጥራዊ ቃሉን እዩ', 'ሁሉም ካርዱን በሚስጥር ያያል'],
  ['spy', CORAL, INK, 'Or be the spy', 'You don’t know it, so bluff', 'ወይስ ሰላዩ እርስዎ ነዎት?', 'ቃሉን እንደሚያውቁ ያስመስሉ'],
  ['clue', MINT, INK, 'Give one clue', 'Don’t say the word', 'አንድ ፍንጭ ስጡ', 'ቃሉን ግን አትናገሩ'],
  ['vote', '#FFF1CC', INK, 'Vote together', 'Who sounded suspicious?', 'ድምፅ ስጡ', 'ማንን ጠረጠራችሁ?'],
  ['result', GREEN, '#fff', 'Catch the spy!', 'Then play another round', 'ሰላዩን ያዙት!', 'ከዚያ ሌላ ዙር ተጫወቱ'],
  ['packs', LILAC, INK, '404 words', 'Food, animals, culture, Bible and more', '404 ቃላት', 'በ10 ምድቦች፣ መጽሐፍ ቅዱስን ጨምሮ'],
];

const slideHtml = (lang, [name, bg, fg, en, enSub, am, amSub]) => {
  const [title, sub] = lang === 'en' ? [en, enSub] : [am, amSub];
  return `${base}<style>body{width:1080px;height:1920px;background:${bg};color:${fg};text-align:center;padding-top:104px}
  h1{font-size:${title.length > 16 ? 76 : 104}px;white-space:nowrap}p{font-size:45px;font-weight:600;margin:20px 0 66px;opacity:.86}
  .phone{width:792px;margin:0 auto}</style><h1>${title}</h1><p>${sub}</p>${phone(`phone-${lang}-${name}`)}`;
};

const bothHtml = (lang) => `${base}<style>body{width:1080px;height:1920px;background:${INK};color:${GOLD};text-align:center;padding-top:104px}
  h1{font-size:98px}p{font-size:45px;font-weight:600;margin-top:20px;color:#fff;opacity:.9}.phone{position:absolute;width:600px;background:#fff}</style>
  <h1>${lang === 'en' ? 'አማርኛ or English' : 'አማርኛ ወይም English'}</h1><p>${lang === 'en' ? 'Switch any time, no internet needed' : 'ያለ ኢንተርኔት ይሠራል'}</p>
  ${phone(`phone-${lang === 'en' ? 'am' : 'en'}-vote`, 'left:478px;top:600px;transform:rotate(7deg)')}
  ${phone(`phone-${lang}-home`, 'left:-2px;top:470px;transform:rotate(-7deg)')}`;

const tabletHtml = (lang, [name, bg, fg, en, enSub, am, amSub]) => {
  const [title, sub] = lang === 'en' ? [en, enSub] : [am, amSub];
  return `${base}<style>body{width:1920px;height:1080px;background:${bg};color:${fg};text-align:center;padding-top:54px}
  h1{font-size:82px;display:inline}p{font-size:38px;font-weight:600;margin:8px 0 34px;opacity:.86}.tab{width:1290px;margin:0 auto}</style>
  <h1>${title}</h1><p>${sub}</p><div class="tab"><img src="${screen(`tablet-${lang}-${name}`)}"></div>`;
};

const COLORS = [GREEN, CORAL, '#8E74C4'];
const featureHtml = (title, sub, subSize) => `${base}<style>body{width:1024px;height:500px;background:${GOLD}}
  .t{position:absolute;left:56px;top:46px;display:flex;align-items:baseline;gap:22px}h1{font-size:104px;line-height:1;white-space:nowrap}h2{font-size:${subSize}px;font-weight:800;white-space:nowrap}
  .line{position:absolute;left:52px;right:52px;bottom:6px}.say{font-size:29px;padding:11px 24px}</style>
  <div class="t"><h1>${title}</h1><h2>${sub}</h2></div>${lineup(COLORS)}`;

const shareHtml = `${base}<style>body{width:1200px;height:630px;background:${GOLD}}
  h1{position:absolute;left:64px;top:44px;font-size:122px;line-height:1.05}h2{position:absolute;left:68px;top:182px;font-size:42px;font-weight:800}
  .line{position:absolute;left:64px;right:64px;bottom:10px}.say{font-size:34px;padding:13px 28px}</style>
  <h1>ሰላዩ</h1><h2>The Amharic spy party game</h2>${lineup(COLORS)}`;

const posterHtml = `${base}<style>body{width:1080px;height:1350px;background:${GOLD};text-align:center;padding-top:84px}
  h1{font-size:250px;line-height:1}h2{font-size:66px;font-weight:800;margin-top:14px}.line{position:absolute;left:20px;right:20px;bottom:236px}
  .say{font-size:42px;padding:20px 34px;bottom:calc(100% + 24px)}.f{position:absolute;inset:auto 0 0;background:${GREEN};color:#fff;height:206px;padding-top:42px}
  .f b{display:block;font-size:48px;font-weight:800}.f span{font-size:34px;font-weight:600}</style>
  <h1>ሰላዩ</h1><h2>ሰላዩ ማነው?</h2>${lineup(COLORS)}
  <div class="f"><b>Selayu · Amharic edition</b><span>3–24 players · Amharic and English · Works offline</span></div>`;

const browser = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe' });
const page = await browser.newPage();
async function render(html, width, height, path, options = {}) {
  if (process.argv[2] && !path.includes(process.argv[2])) return;
  await page.setViewport({ width, height });
  await page.setContent(html, { waitUntil: 'load' });
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path, ...options });
}

for (const lang of ['en', 'am']) {
  for (const [i, slide] of slides.entries()) await render(slideHtml(lang, slide), 1080, 1920, `${listing}/${lang}/phone-${i + 1}.png`);
  await render(bothHtml(lang), 1080, 1920, `${listing}/${lang}/phone-8.png`);
  const tablet = ['home', 'word', 'vote', 'result'].map((name) => slides.find((s) => s[0] === name));
  for (const [i, slide] of tablet.entries()) await render(tabletHtml(lang, slide), 1920, 1080, `${listing}/${lang}/tablet-${i + 1}.png`);
  // Website: plain screens, small enough for a phone connection.
  for (const name of ['word', 'spy', 'vote']) {
    await render(`${base}<img style="display:block;width:100%" src="${screen(`phone-${lang}-${name}`)}">`, 540, 1140, `${site}/${name}-${lang}.webp`, { type: 'webp', quality: 82 });
  }
}
await render(featureHtml('ሰላዩ', 'Who’s the spy?', 43), 1024, 500, `${listing}/feature-graphic.png`);
await render(featureHtml('ሰላዩ ማነው?', 'የአማርኛ የፓርቲ ጨዋታ', 34), 1024, 500, `${listing}/am/feature-graphic.png`);
await render(shareHtml, 1200, 630, `${site}/share.png`);
await render(posterHtml, 1080, 1350, `${root}/docs/screenshots/Selayu-Launch-Poster.png`);
await browser.close();

const readme = { '01-Game-Setup': 'home', '02-Player-Cards': 'cards', '03-Covered-Card': 'pass', '04-Revealed-Word': 'word' };
for (const [file, name] of Object.entries(readme)) {
  copyFileSync(`${root}/store/raw/screens/phone-am-${name}.png`, `${root}/docs/screenshots/${file}.png`);
}
console.log('done');
