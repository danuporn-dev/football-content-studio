#!/usr/bin/env bash
# Render the 5s 720x1280 smoke test and validate it with ffprobe.
set -euo pipefail
cd "$(dirname "$0")/.."
bash scripts/tts.sh smoke/phrases.txt smoke/public
mkdir -p out
npx remotion render smoke/src/index.ts Smoke out/smoke.mp4 --config smoke/remotion.config.ts --public-dir smoke/public --log=warn
ffprobe -v error -show_entries stream=codec_name,codec_type,width,height,pix_fmt,r_frame_rate,duration -show_entries format=duration,size -of default=nw=1 out/smoke.mp4
# iPad/Safari friendliness: H.264 yuv420p + AAC, moov atom at start (faststart)
ffmpeg -nostdin -v error -y -i out/smoke.mp4 -c copy -movflags +faststart out/smoke-ipad.mp4
python3 -I - <<'P'
d=open('out/smoke-ipad.mp4','rb').read(65536); print('faststart(moov before mdat):', d.find(b'moov')!=-1 and d.find(b'moov')<d.find(b'mdat') if b'mdat' in d else d.find(b'moov')!=-1)
P
ffmpeg -nostdin -i out/smoke-ipad.mp4 -af volumedetect -vn -f null - 2>&1 | grep -E "mean_volume|max_volume"
