#!/usr/bin/env bash
# QA: tile evenly spaced frames from a video into one image so you can check the edit at a glance.
# Usage: contact_sheet.sh in.mp4 out.jpg [cols=4] [rows=3]
source "$(dirname "$0")/_common.sh"
[ $# -ge 2 ] || die "usage: contact_sheet.sh in out [cols] [rows]"
IN=$1 OUT=$2 C=${3:-4} R=${4:-3}; N=$((C*R)); D=$(dur "$IN")
TMP=$(mktemp -d)
for i in $(seq 0 $((N-1))); do
  t=$(awk -v d="$D" -v i="$i" -v n="$N" 'BEGIN{printf "%.3f", d*(i+0.5)/n}')
  ffmpeg -v error -ss "$t" -i "$IN" -frames:v 1 -vf "scale=360:-2,drawtext=text='$(printf %.1f "$t")s':x=8:y=8:fontsize=22:fontcolor=white:box=1:boxcolor=black@0.6" "$TMP/$(printf %03d "$i").jpg" 2>/dev/null \
  || ffmpeg -v error -ss "$t" -i "$IN" -frames:v 1 -vf "scale=360:-2" "$TMP/$(printf %03d "$i").jpg"
done
ffmpeg -y -v error -framerate 1 -i "$TMP/%03d.jpg" -vf "tile=${C}x${R}:padding=6:margin=6" -frames:v 1 "$OUT"
rm -rf "$TMP"; echo "$OUT"
