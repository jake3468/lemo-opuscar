#!/bin/sh
# Check a finished reel and make its cover (REELS.md §9).
#   sh reels/finish.sh films/<name> <name> [cover-second=1]
# Run from the library root, after mux.sh has written films/<name>/<name>.mp4.
set -e
P="$1"; N="$2"; T="${3:-1}"
[ -n "$P" ] && [ -n "$N" ] || { echo "usage: sh reels/finish.sh films/<name> <name> [cover-second]"; exit 1; }
F="$P/$N.mp4"; [ -f "$F" ] || { echo "✗ not found: $F"; exit 1; }
PY="$(dirname "$0")/../.venv/bin/python"

v=$(ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height,pix_fmt,r_frame_rate -of csv=p=0 "$F")
a=$(ffprobe -v error -select_streams a:0 -show_entries stream=codec_name,sample_rate -of csv=p=0 "$F")
d=$(ffprobe -v error -show_entries format=duration -of csv=p=0 "$F")
echo "video: $v"; echo "audio: $a"; echo "length: ${d}s"
warn=0
echo "$v" | grep -q '^h264,1080,1920,' || { echo "! expected h264 1080x1920"; warn=1; }
echo "$v" | grep -q 'yuv420p' || { echo "! pixel format is not yuv420p (use LEMO_COLOR=bt709 with mux.sh)"; warn=1; }
echo "$a" | grep -q '^aac' || { echo "! audio is not AAC"; warn=1; }
awk "BEGIN{exit !($d > 90)}" && { echo "! longer than 90 s: fine for TikTok/Shorts/Reels, but past the usual reel sweet spot"; warn=1; }

L=$(ffmpeg -hide_banner -nostats -i "$F" -af ebur128=peak=true -f null - 2>&1 | grep -E '^\s+(I:|Peak:)' | tail -2 | tr -s ' ' | tr '\n' ' ')
echo "loudness:$L"

ffmpeg -hide_banner -loglevel error -y -ss "$T" -i "$F" -frames:v 1 -q:v 2 "$P/cover.jpg"
ffmpeg -hide_banner -loglevel error -y -i "$P/cover.jpg" -vf "crop=1080:1350:0:285" -q:v 2 "$P/cover_grid.jpg"
"$PY" "$(dirname "$0")/safezone.py" "$P/cover.jpg" >/dev/null
echo "cover: $P/cover.jpg  ·  grid crop: $P/cover_grid.jpg  ·  safe-zone check: $P/cover_safe.jpg"
[ $warn = 0 ] && echo "✓ ready to post" || echo "! fix the warnings above"
