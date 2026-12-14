// Renders Play Store screenshots (1080x1920) and the feature graphic (1024x500).
// Usage: node store-art.mjs   (reads ../store/raw, writes ../store/listing)
import puppeteer from 'puppeteer-core';
import { mkdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';

const root = resolve('..');
const raw = (f) => 'data:image/png;base64,' + readFileSync(`${root}/store/raw/${f}.png`).toString('base64');
const font = 'data:font/ttf;base64,' + readFileSync('NotoSansEthiopic.ttf').toString('base64');
const icon = 'data:image/png;base64,' + readFileSync(`${root}/store/icon-512.png`).toString('base64');
const out = `${root}/store/listing`;
mkdirSync(out, { recursive: true });

const GREEN = '#1A4D3C', GOLD = '#FFC554', CREAM = '#F6F3EC', RED = '#B04A3A';

const shots = [
  ['01-lobby', 'ሰላዩ ማነው?', 'A spy party game for 3 to 24 players', GREEN],
  ['03-cards', 'ሁሉም ተጫዋች ካርዱን በሚስጥር ያያል', 'Everyone checks their card in secret', GREEN],
  ['05-p1', 'ሚስጥራዊ ቃሉን ያስታውሱ', 'Remember the secret word', GREEN],
  ['05-p3', 'ወይስ ሰላዩ እርስዎ ነዎት?', 'Or are you the spy?', RED],
  ['07-clues', 'በየተራ አንድ ፍንጭ ይሰጣሉ', 'Take turns giving one clue', GREEN],
  ['09-result', 'ድምፅ ይስጡ፣ ሰላዩን ያግኙ', 'Vote and catch the spy', GREEN],
  ['02-cats', '404 ቃላት በ10 ምድቦች', 'Including 50 Bible words', GREEN],
  ['10-en-lobby', 'በአማርኛ ወይም በEnglish', 'Play in Amharic or English', GREEN],
];

const base = `@font-face{font-family:E;src:url(${font})}
*{margin:0;box-sizing:border-box}body{font-family:E,'Segoe UI',sans-serif;overflow:hidden}`;

const shotHtml = (file, am, en, bg) => `<style>${base}
body{width:1080px;height:1920px;background:${bg};position:relative;display:flex;flex-direction:column;align-items:center}
.glow{position:absolute;inset:0;background:radial-gradient(circle at 50% 18%,rgba(255,197,84,.22),transparent 55%)}
h1{position:relative;margin-top:110px;color:${GOLD};font-size:${am.length>20?62:76}px;white-space:nowrap;font-weight:800;text-align:center;line-height:1.25;padding:0 70px}
p{position:relative;margin-top:22px;color:${CREAM};font-size:42px;opacity:.9;text-align:center}
.phone{position:relative;margin-top:70px;width:760px;height:1560px;border-radius:64px;background:#111;padding:16px;
  box-shadow:0 40px 90px rgba(0,0,0,.45)}
.phone div{width:100%;height:100%;border-radius:50px;background:url(${raw(file)}) center ${file==='02-cats'?'bottom':'top'}/104% auto no-repeat}
</style><div class="glow"></div><h1>${am}</h1><p>${en}</p><div class="phone"><div></div></div>`;

const featureHtml = `<style>${base}
body{width:1024px;height:500px;background:${GREEN};position:relative;color:${CREAM}}
.glow{position:absolute;inset:0;background:radial-gradient(circle at 78% 50%,rgba(255,197,84,.28),transparent 50%)}
.ring{position:absolute;right:90px;top:50%;width:400px;height:400px;margin-top:-200px;border-radius:50%;
  border:2px solid rgba(255,197,84,.18);box-shadow:0 0 0 40px rgba(255,197,84,.05),0 0 0 80px rgba(255,197,84,.03)}
img{position:absolute;right:150px;top:110px;width:280px;height:280px;border-radius:64px;box-shadow:0 24px 60px rgba(0,0,0,.4)}
.t{position:absolute;left:70px;top:105px}
h1{color:${GOLD};font-size:104px;font-weight:800;line-height:1}
h2{font-size:44px;font-weight:700;margin-top:22px}
p{font-size:28px;opacity:.85;margin-top:16px}
</style><div class="glow"></div><div class="ring"></div><img src="${icon}">
<div class="t"><h1>ሰላዩ</h1><h2>ሰላዩ ማነው?</h2><p>Amharic spy party game · 3–24 players</p></div>`;

const browser = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe' });
const page = await browser.newPage();

for (const [i, [file, am, en, bg]] of shots.entries()) {
  await page.setViewport({ width: 1080, height: 1920 });
  await page.setContent(shotHtml(file, am, en, bg), { waitUntil: 'load' });
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({ path: `${out}/screenshot-${i + 1}.png` });
}
await page.setViewport({ width: 1024, height: 500 });
await page.setContent(featureHtml, { waitUntil: 'load' });
await page.evaluate(() => document.fonts.ready);
await page.screenshot({ path: `${out}/feature-graphic.png` });

await browser.close();
console.log('wrote', out);
