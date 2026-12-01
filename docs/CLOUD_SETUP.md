# Cloud setup (football educational video production)

Quick start in a fresh cloud session:

```bash
bash scripts/setup-cloud.sh   # fonts, edge-tts, npm ci, environment checks
npm run smoke                 # TTS + 5s 720x1280 H.264 render + ffprobe validation
```

## Verified environment (2026-12-01)
| Item | Version / status |
|---|---|
| Node / npm | 22.23.5 / 10.9.9 |
| FFmpeg / FFprobe | 6.1.1 (libx264, aac, libmp3lame) |
| Chromium | Playwright 1.63.0 build 1243: `/opt/pw-browsers/chromium-1243/chrome-linux64/chrome` (detected at runtime) |
| Remotion | `remotion` + `@remotion/cli` **4.0.548** (exact pin, `package-lock.json`) |
| React / TypeScript | 19.2.0 / 5.9.3 |
| Thai fonts (apt) | `fonts-noto-core` (Noto Sans Thai), `fonts-thai-tlwg` (Loma, Garuda...) |
| TTS | `edge-tts` 7.4.2, voice `th-TH-NiwatNeural` (male), free; `espeak-ng` as robotic fallback |
| Skills | 14 official Remotion skills in `.claude/skills/` (source: remotion-dev/skills @ 10b5cd0, reviewed: markdown only) |

## How it is wired
- `smoke/remotion.config.ts` points Remotion at the Playwright Chromium (override with `CHROME_EXECUTABLE`), uses `swangle` GL, PNG frames (gives `yuv420p`; JPEG gives non-standard `yuvj420p`).
- `scripts/tts.sh phrases.txt outdir` synthesises one phrase per line, concatenates, and writes `captions.json` with exact timings from ffprobe, so captions are in sync by construction. edge-tts needs `--proxy "$HTTPS_PROXY"` (its websocket ignores proxy env vars); the script does this.
- Thai fonts come from the OS (no network), referenced as `'Noto Sans Thai', 'Loma'`.
- Scripts use `LC_ALL=C.UTF-8` and `ffmpeg -nostdin`; without them Thai text in a `while read` loop gets corrupted.

## Network (retested)
Reachable: registry.npmjs.org, registry.yarnpkg.com, pypi.org, api.github.com, raw.githubusercontent.com, fonts.googleapis.com (CSS), speech.platform.bing.com (edge-tts), upload.wikimedia.org, apt, public git clones.
Blocked/unavailable: cdn.jsdelivr.net, unpkg.com, storage.googleapis.com/chrome-for-testing-public (so Remotion cannot download its own Chrome), github.com web (use git), huggingface.co, elevenlabs, www.google.com, youtube.

## Limitations
- edge-tts is an unofficial endpoint; it may change or be blocked. It returns only sentence-level timing for Thai, hence per-phrase synthesis. Fallback: `espeak-ng -v th` (poor quality) or recorded voice-over.
- Remotion requires a company license for commercial use (see `remotion-license` skill).
- Cloud containers are ephemeral: re-run `setup-cloud.sh`; commit outputs you need.
- Remotion logs a harmless CGroup memory warning in this container.
- Playwright (node) is provided globally by the image, not by `package.json`.
- iPad: smoke output is H.264 yuv420p + AAC with faststart (Safari-compatible). Actual playback on a physical iPad could not be tested from the cloud.
