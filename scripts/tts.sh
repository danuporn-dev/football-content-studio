#!/usr/bin/env bash
# Usage: scripts/tts.sh phrases.txt outdir [voice]
# One phrase per line -> outdir/voice.mp3 + outdir/captions.json (exact timings from ffprobe).
# Uses free edge-tts (needs speech.platform.bing.com; proxy passed via --proxy).
set -euo pipefail
export LC_ALL=C.UTF-8 PYTHONUTF8=1   # Thai argv must decode as UTF-8
IN=$1; OUT=$2; VOICE=${3:-th-TH-NiwatNeural}
PROXY=${HTTPS_PROXY:-${https_proxy:-}}
mkdir -p "$OUT"; T=$(mktemp -d); : > "$T/list.txt"; i=0
while IFS= read -r line; do
  [ -z "$line" ] && continue
  edge-tts -v "$VOICE" ${PROXY:+--proxy "$PROXY"} -t "$line" --write-media "$T/$i.mp3" >/dev/null </dev/null
  ffmpeg -nostdin -v error -y -i "$T/$i.mp3" -ar 44100 -ac 2 "$T/$i.wav"
  echo "file '$T/$i.wav'" >> "$T/list.txt"; i=$((i+1))
done < "$IN"
ffmpeg -v error -y -f concat -safe 0 -i "$T/list.txt" -c:a libmp3lame -q:a 3 "$OUT/voice.mp3"
python3 -I - "$IN" "$T" "$OUT/captions.json" <<'P'
import sys,json,subprocess
lines=[l.strip() for l in open(sys.argv[1],encoding='utf8') if l.strip()]
t=0.0;caps=[]
for i,l in enumerate(lines):
    d=float(subprocess.check_output(['ffprobe','-v','error','-show_entries','format=duration','-of','csv=p=0',f'{sys.argv[2]}/{i}.wav']))
    caps.append({'text':l,'start':round(t,3),'end':round(t+d,3)}); t+=d
json.dump(caps,open(sys.argv[3],'w'),ensure_ascii=False,indent=1)
P
echo "ok: $OUT/voice.mp3"
