// Adds music and sound effects to the silent render.
// Usage: node mix.mjs [silent.mp4] [final.mp4]
import { spawnSync } from 'node:child_process';

const [src = 'selayu-promo-silent.mp4', out = 'selayu-promo.mp4'] = process.argv.slice(2);
const DURATION = 28;

// [seconds, effect, volume]. Whooshes start a little early so they peak on the cut.
const cues = [
  [0.05, 'pop', 0.7], [0.65, 'pop', 0.35],
  [3.0, 'whoosh', 0.55],
  [7.3, 'whoosh', 0.35], [8.55, 'click', 0.9],
  [8.8, 'whoosh', 0.35], [9.75, 'click', 0.9],
  [10.0, 'whoosh', 0.6], [12.1, 'whoosh', 0.6],
  [14.0, 'whoosh', 0.35], [16.4, 'whoosh', 0.35],
  [17.4, 'click', 0.9], [18.4, 'click', 0.9],
  [18.85, 'whoosh', 0.4], [19.05, 'chime', 0.55],
  [22.45, 'whoosh', 0.5], [23.2, 'pop', 0.7],
  [24.3, 'pop', 0.4], [24.48, 'pop', 0.4], [24.66, 'pop', 0.4], [24.84, 'pop', 0.4],
  [25.3, 'pop', 0.6],
];

const args = ['-y', '-loglevel', 'error', '-i', src, '-i', 'audio/music.mp3'];
for (const [, fx] of cues) args.push('-i', `audio/${fx}.wav`);

const parts = [
  `[1:a]atrim=0:${DURATION},asetpts=PTS-STARTPTS,volume=0.5,afade=t=in:d=0.4,afade=t=out:st=${DURATION - 2}:d=2[m]`,
  ...cues.map(([t, , v], i) => {
    const ms = Math.round(t * 1000);
    return `[${i + 2}:a]aresample=44100,aformat=channel_layouts=stereo,volume=${v},adelay=${ms}|${ms}[c${i}]`;
  }),
  `[m]${cues.map((_, i) => `[c${i}]`).join('')}amix=inputs=${cues.length + 1}:duration=first:normalize=0,` +
    `alimiter=limit=0.95,loudnorm=I=-14:TP=-1.5:LRA=11[a]`,
];
args.push('-filter_complex', parts.join(';'), '-map', '0:v', '-map', '[a]',
  '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-ar', '48000', '-t', String(DURATION), '-movflags', '+faststart', out);

const r = spawnSync('ffmpeg', args, { stdio: 'inherit' });
if (r.status !== 0) process.exit(r.status ?? 1);
console.log('wrote', out);
