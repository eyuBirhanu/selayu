// Renders scene.html to a 1080x1920 MP4 at 30 fps.
// Usage: node render.mjs [out.mp4] [--preview t1,t2,...]
import puppeteer from 'puppeteer-core';
import { spawn } from 'node:child_process';
import { pathToFileURL } from 'node:url';
import path from 'node:path';

const FPS = 30, DURATION = 28;
const args = process.argv.slice(2);
const previewAt = args.includes('--preview') ? args[args.indexOf('--preview') + 1].split(',').map(Number) : null;
const out = args.find(a => a.endsWith('.mp4')) ?? 'selayu-promo.mp4';

const browser = await puppeteer.launch({
  executablePath: 'C:/Program Files/Google/Chrome/Application/chrome.exe',
  args: ['--allow-file-access-from-files', '--force-device-scale-factor=1'],
});
const page = await browser.newPage();
await page.setViewport({ width: 1080, height: 1920 });
await page.goto(pathToFileURL(path.resolve('scene.html')).href, { waitUntil: 'networkidle0' });
await page.evaluate(() => document.fonts.ready);
// Warm every screenshot so no frame catches an image mid-decode.
await page.evaluate(async () => {
  for (let t = 0; t < 28; t += 0.5) { render(t); await new Promise(r => requestAnimationFrame(() => r())); }
});

if (previewAt) {
  for (const t of previewAt) {
    await page.evaluate(t => render(t), t);
    await page.screenshot({ path: `preview-${t}.png` });
  }
} else {
  const ff = spawn('ffmpeg', ['-y', '-loglevel', 'error', '-f', 'image2pipe', '-framerate', String(FPS), '-i', '-',
    '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '18', '-preset', 'slow', '-movflags', '+faststart', out],
    { stdio: ['pipe', 'inherit', 'inherit'] });
  const frames = FPS * DURATION;
  for (let i = 0; i < frames; i++) {
    await page.evaluate(t => render(t), i / FPS);
    const buf = await page.screenshot({ type: 'png' });
    if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r));
    if (i % 90 === 0) console.log(`frame ${i}/${frames}`);
  }
  ff.stdin.end();
  await new Promise(r => ff.on('close', r));
  console.log('wrote', out);
}
await browser.close();
