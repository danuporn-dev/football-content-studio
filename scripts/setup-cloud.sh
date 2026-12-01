#!/usr/bin/env bash
# Reproducible setup for a fresh cloud session. Idempotent. Run: bash scripts/setup-cloud.sh
set -euo pipefail
cd "$(dirname "$0")/.."
echo "== system packages (Thai fonts, espeak-ng fallback TTS) =="
if ! fc-list :lang=th family | grep -q "Noto Sans Thai"; then
  apt-get update -qq && apt-get install -y -qq fonts-thai-tlwg fonts-noto-core espeak-ng && fc-cache -f
fi
echo "== edge-tts (free Thai neural TTS) =="
command -v edge-tts >/dev/null || pip install -q edge-tts==7.4.2 2>/dev/null || pip install -q edge-tts
echo "== npm deps (pinned via package-lock.json) =="
npm ci --no-audit --no-fund
echo "== checks =="
node -v; ffmpeg -version | head -1; ffprobe -version | head -1
CHROME=$(node -e "console.log(require('playwright').chromium.executablePath())")
[ -x "$CHROME" ] && echo "Chromium: $CHROME" || { echo "MISSING Chromium: $CHROME"; exit 1; }
fc-list :lang=th family | grep -q "Noto Sans Thai" && echo "Thai font OK"
for h in registry.npmjs.org pypi.org speech.platform.bing.com; do
  printf "%s -> " "$h"; curl -s -o /dev/null -m 8 -w "%{http_code}\n" "https://$h" || echo blocked
done
echo "Next: npm run smoke   (renders out/smoke.mp4)"
