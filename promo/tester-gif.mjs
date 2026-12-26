// Draws the looping "become a tester" animation: MP4 for Telegram, GIF for everywhere else.
// Usage: cd promo && node tester-gif.mjs   (needs ffmpeg)
import puppeteer from 'puppeteer-core';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';

const SIZE = 1080, FPS = 25, SECONDS = 10, PAGES = 3;
const out = resolve('../store/raw');
mkdirSync(out, { recursive: true });
const font = `data:font/ttf;base64,${readFileSync('NotoSansEthiopic.ttf').toString('base64')}`;
const INK = '#30253E', GOLD = '#FFC554', GREEN = '#1F7A57', CORAL = '#F0907B', LILAC = '#8E74C4', RED = '#C4472F';

const TEXT = {
  am: { same: 'ሁሉም አንድ ቃል ያገኛል', except: 'ከሰላዩ በስተቀር!', word: 'እንጀራ', spy: 'ሰላዩ እርስዎ ነዎት!', spySize: 82, title: 'ሰላዩ ማነው?', titleSize: 156,
    say: 'እኔ አይደለሁም!', name: 'ሰላዩ 1.3.0', sub: 'አዲስ ገጽታ', button: 'ሞካሪ ይሁኑ' },
  en: { same: 'Everyone gets the same word', except: 'Except the spy!', word: 'Injera', spy: 'You’re the spy!', spySize: 80, title: 'Who’s the spy?', titleSize: 128,
    say: 'Not me!', name: 'Selayu 1.3.0', sub: 'A whole new look', button: 'Become a tester' },
};

const pot = (id, color, spy = false) => `<svg id="${id}" viewBox="8 -4 82 98">
  <ellipse class="shadow" cx="50" cy="90" rx="25" ry="2.8" fill="${INK}" opacity=".16"/>
  <g class="body"><path d="M58 45C83 27 92 56 68 66" fill="none" stroke="${color}" stroke-width="6.5" stroke-linecap="round"/>
  <path d="M41 25 57 23C54 33 55 40 62 46C71 52 77 60 74 70C72 81 62 88 49 87C35 86 26 78 25 67C24 60 26 55 29 52L13 37Q12 35 15 35L22 36 36 46C46 41 46 33 41 25Z" fill="${color}"/>
  <path d="M38 25Q38 21 45 19Q45 13 49 13Q53 13 53 18Q59 18 60 22L60 24 39 27Z" fill="${color}"/>
  <path d="M40.5 26 58.5 23.5" stroke="${spy ? GOLD : '#fff'}" stroke-width="2"/>
  <g class="plain"><g class="eyes"><circle cx="41" cy="62" r="6.4" fill="#fff"/><circle cx="59" cy="60" r="6.4" fill="#fff"/>
    <g class="pupils"><circle cx="41" cy="62" r="3.1" fill="${INK}"/><circle cx="59" cy="60" r="3.1" fill="${INK}"/></g></g>
    <ellipse cx="50" cy="75" rx="3.4" ry="4" fill="${spy ? '#E2705A' : INK}"/></g>
  <g class="mask"><path d="M27 60C39 59 57 55 72 54L71 62Q64 72 52 64Q46 74 35 69Z" fill="#FFEFC8"/>
    <path d="M33 62 45 61Q41 68 33 62Z" fill="${INK}"/><path d="M56 60 67 56.8Q65 64 56 60Z" fill="${INK}"/></g>
  <path class="smile" d="M38 78Q48 84 58 79" fill="none" stroke="#E2705A" stroke-width="2.4" stroke-linecap="round"/></g></svg>`;

const html = (t) => {
  const turn = (i, bg, color) => `<section id="s${i}" style="left:${i * SIZE}px;background:${bg}"><div class="zoom">
    <h3>${i === 3 ? t.except : t.same}</h3><div class="who">${pot(`t${i}`, color, i === 3)}</div>
    <div class="card"><div class="back">${pot(`b${i}`, INK, true)}</div><div class="front" style="${i === 3 ? `color:${RED};font-size:${t.spySize}px` : ''}">${i === 3 ? t.spy : t.word}</div></div>
  </div></section>`;
  return `<meta charset="utf-8"><style>
  @font-face{font-family:E;src:url(${font});font-weight:100 900}*{margin:0;box-sizing:border-box}
  body{width:${SIZE}px;height:${SIZE}px;overflow:hidden;font-family:E;color:${INK};position:relative;text-align:center;font-weight:800;white-space:nowrap}
  svg{display:block;overflow:visible}.strip{position:absolute;inset:0}section{position:absolute;top:0;width:${SIZE}px;height:${SIZE}px;overflow:hidden}
  .zoom{position:absolute;inset:0;transform-origin:50% 62%}h3{position:absolute;left:0;right:0;top:84px;font-size:66px;font-weight:900;color:#fff}
  #s0 h3,#s1 h3,#s2 h3{color:${INK}}.who{position:absolute;left:260px;top:196px;width:560px}
  .card{position:absolute;left:190px;top:706px;width:700px;height:290px}.card>div{position:absolute;inset:0;border-radius:52px;display:grid;place-items:center;box-shadow:0 14px 0 rgba(48,37,62,.22)}
  .back{background:${GREEN};border:14px solid #fff}.back svg{width:150px}.front{background:#fff;font-size:124px;font-weight:900}
  .layer{position:absolute;inset:0}.guess{background:${GOLD}}h1{position:absolute;left:0;right:0;top:124px;font-size:${t.titleSize}px;font-weight:900;line-height:1.15}
  .line{position:absolute;left:22px;right:22px;bottom:170px;display:flex;gap:6px}.line>div{flex:1;min-width:0}
  .say{position:absolute;left:660px;bottom:512px;translate:-50% 0;transform-origin:50% 120%;background:#fff;border-radius:42px;font-size:62px;padding:20px 44px}
  .say::after{content:"";position:absolute;left:50%;bottom:-18px;width:42px;height:42px;margin-left:-21px;background:#fff;transform:rotate(45deg);border-radius:7px}
  .end{background:${GREEN};color:#fff}.end .big{position:absolute;left:355px;top:56px;width:370px}
  .end h2{position:absolute;left:0;right:0;top:500px;font-size:124px;font-weight:900;line-height:1.15}.end p{position:absolute;left:0;right:0;top:650px;font-size:54px;font-weight:600}
  .btn{position:absolute;left:50%;top:762px;translate:-50% 0;background:${GOLD};color:${INK};border-radius:40px;padding:22px 72px;font-size:66px;box-shadow:0 12px 0 #D99A22}
  .url{position:absolute;left:0;right:0;top:942px;font-size:52px;font-weight:700}</style>
  <div class="strip">${turn(0, '#7CC6A6', GREEN)}${turn(1, '#FFD9CC', '#E2705A')}${turn(2, '#CFC0EA', LILAC)}${turn(3, RED, INK)}</div>
  <div class="layer guess"><h1>${t.title}</h1><div class="line"><div>${pot('p0', GREEN)}</div><div>${pot('p1', CORAL)}</div><div>${pot('p2', INK, true)}</div><div>${pot('p3', LILAC)}</div></div><div class="say">${t.say}</div></div>
  <div class="layer end"><div class="big">${pot('big', INK, true)}</div><h2>${t.name}</h2><p>${t.sub}</p><div class="btn">${t.button}</div><div class="url">selayu.eyubirhanu.site</div></div>`;
};

/** Runs in the page: puts everything where it belongs at time t. */
function draw(t) {
  const $ = (s) => document.querySelector(s);
  const span = (a, b) => Math.max(0, Math.min(1, (t - a) / (b - a)));
  const smooth = (x) => x * x * (3 - 2 * x);
  const pop = (x) => (x <= 0 ? 0 : x >= 1 ? 1 : 1 + 2.7 * (x - 1) ** 3 + 1.7 * (x - 1) ** 2);
  const hop = (a, d = 0.42) => Math.sin(Math.PI * span(a, a + d));
  const pass = [1.25, 2.1, 2.85]; // when the phone moves on to the next player
  const arrive = [0, 1.45, 2.3, 3.05];
  const GUESS = 5.0, SAY = 5.95, END = 7.2, BACK = 9.55, DONE = 10;
  const face = (id, { up = 0, tilt = 0, squash = 0, x = 0, y = 0, wide = 1, mask = 0 }) => {
    const q = (s) => $(`#${id} ${s}`);
    q('.body').setAttribute('transform', `translate(0 ${-up}) rotate(${tilt} 50 88) translate(50 88) scale(${1 + squash} ${1 - squash}) translate(-50 -88)`);
    q('.shadow').setAttribute('transform', `translate(50 90) scale(${1 - up / 40}) translate(-50 -90)`);
    q('.pupils').setAttribute('transform', `translate(${x} ${y})`);
    q('.eyes').setAttribute('transform', `translate(50 61) scale(${Math.max(1, wide)} ${wide}) translate(-50 -61)`);
    q('.mask').style.display = mask > 0 ? '' : 'none';
    q('.mask').setAttribute('transform', `translate(0 ${-70 * (1 - mask)})`);
    q('.smile').style.display = mask === 1 ? '' : 'none';
    q('.plain').style.display = mask === 1 ? 'none' : '';
  };

  // 1. The phone goes round: same word, same word, same word, spy.
  // Behind the end card it goes back to the start, ready for the loop.
  const now = t;
  if (now > END + 0.6) t = 0;
  const strip = pass.reduce((v, a) => v + smooth(span(a, a + 0.26)), 0);
  $('.strip').style.transform = `translateX(${-1080 * strip}px)`;
  for (let i = 0; i < 4; i++) {
    const at = arrive[i] + (i === 3 ? 0.4 : i === 0 ? 0.3 : 0.08);
    const flip = span(at, at + 0.26);
    const closed = flip < 0.5;
    $(`#s${i} .card`).style.transform = `translateY(${-26 * hop(at, 0.3)}px) scaleX(${Math.max(0.02, Math.abs(Math.cos(Math.PI * smooth(flip))))})`;
    $(`#s${i} .back`).style.visibility = closed ? 'visible' : 'hidden';
    $(`#s${i} .front`).style.visibility = closed ? 'hidden' : 'visible';
    const read = smooth(span(at + 0.12, at + 0.24));
    if (i < 3) face(`t${i}`, { up: 3 * hop(at + 0.2, 0.3), y: 3 * read, wide: 1 - 0.9 * hop(at + 0.5, 0.14) });
    else {
      const m = smooth(span(at + 0.55, at + 0.78));
      face('t3', { y: 3 * read * (1 - span(at + 0.4, at + 0.5)), wide: 1 + 0.25 * smooth(span(at + 0.2, at + 0.32)), mask: m, squash: 0.08 * hop(at + 0.76, 0.24), tilt: 3 * Math.sin((t - at - 1) * 9) * hop(at + 1, 0.6) });
      const hit = hop(at + 0.13, 0.36);
      $('#s3 .zoom').style.transform = `scale(${1 + 0.05 * smooth(span(at + 0.1, at + 0.3))}) translate(${9 * hit * Math.sin(t * 90)}px, 0)`;
    }
    face(`b${i}`, { mask: 1 });
  }

  t = now;

  // 2. Who is it? Everybody looks around, then at the one who speaks first.
  const ring = (el, a, x, y, close) => {
    const r = 1300 * (smooth(span(a, a + 0.42)) - (close ? smooth(span(BACK, DONE - 0.05)) : 0));
    $(el).style.clipPath = `circle(${Math.max(0, r)}px at ${x}px ${y}px)`;
  };
  ring('.guess', GUESS, 540, 560, false);
  $('.guess').style.display = t < END + 0.6 ? '' : 'none';
  $('h1').style.transform = `scale(${0.7 + 0.3 * pop(span(GUESS + 0.1, GUESS + 0.45))})`;
  [0, 1, 2, 3].forEach((i) => {
    if (i === 2) return face('p2', { mask: 1, squash: 0.08 * hop(SAY, 0.25), tilt: 5 * Math.sin((t - SAY) * 13) * hop(SAY + 0.1, 1) });
    const stare = smooth(span(SAY + 0.1, SAY + 0.24));
    const about = Math.sin((t - GUESS) * 7 + i * 2) > 0 ? 2.8 : -2.8;
    const spySide = i === 3 ? -2.8 : 2.8;
    face(`p${i}`, { x: about * (1 - stare) + spySide * stare, up: 8 * hop(GUESS + 0.25 + i * 0.12, 0.36) + 11 * hop(SAY + 0.12, 0.36), tilt: (i === 3 ? 4 : -4) * stare });
  });
  const say = pop(span(SAY, SAY + 0.28));
  $('.say').style.transform = `scale(${say})`;
  $('.say').style.visibility = say > 0 ? 'visible' : 'hidden';

  // 3. The invitation, which closes back onto the first frame.
  ring('.end', END, 540, 600, true);
  face('big', { mask: 1, up: 6 * hop(END + 0.4), tilt: 4 * Math.sin((t - 8) * 5) * span(8, 8.2) * (1 - span(9.1, 9.4)) });
  $('.btn').style.transform = `scale(${pop(span(END + 0.25, END + 0.6)) * (1 + 0.05 * hop(8.5, 0.4))})`;
}

const browser = await puppeteer.launch({ executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe' });
await Promise.all(Object.entries(TEXT).map(async ([lang, text]) => {
  const frames = mkdtempSync(join(tmpdir(), 'selayu-gif-'));
  const total = FPS * SECONDS;
  let next = 0;
  await Promise.all(Array.from({ length: PAGES }, async () => {
    const page = await (await browser.createBrowserContext()).newPage();
    await page.setViewport({ width: SIZE, height: SIZE });
    await page.setContent(html(text), { waitUntil: 'load' });
    await page.evaluate(() => document.fonts.ready);
    while (next < total) {
      const f = next++;
      await page.evaluate(draw, f / FPS);
      await page.screenshot({ path: join(frames, `${String(f).padStart(4, '0')}.png`), optimizeForSpeed: true });
    }
  }));
  const input = ['-y', '-loglevel', 'error', '-framerate', `${FPS}`, '-i', join(frames, '%04d.png')];
  execFileSync('ffmpeg', [...input, '-c:v', 'libx264', '-crf', '17', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', join(out, `Selayu-tester-${lang}.mp4`)]);
  execFileSync('ffmpeg', [...input, '-vf', 'scale=600:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=none', '-loop', '0', join(out, `Selayu-tester-${lang}.gif`)]);
  rmSync(frames, { recursive: true });
}));
await browser.close();
console.log('done');
