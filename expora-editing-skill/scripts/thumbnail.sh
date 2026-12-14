#!/usr/bin/env bash
# Make a cover / thumbnail: frame from the video + bold title on a dark gradient.
# Usage: thumbnail.sh in.mp4 out.jpg [time_s=1] ["TITLE TEXT"] ["subtitle"] [font=Anton]
source "$(dirname "$0")/_common.sh"
[ $# -ge 2 ] || die "usage: thumbnail.sh in out [time] [title] [subtitle] [font]"
IN=$1 OUT=$2 T=${3:-1} TITLE=${4:-} SUBT=${5:-} FONT=${6:-Anton}
FR=$(mktemp -t thumbXXXX).png
ffmpeg -y -v error -ss "$T" -i "$IN" -frames:v 1 "$FR"
if [ -z "$TITLE" ]; then cp "$FR" "${OUT}"; rm -f "$FR"; echo "$OUT"; exit 0; fi
IM=$(command -v magick || command -v convert || true); [ -n "$IM" ] || die "ImageMagick not found (setup.sh installs it)"
if command -v magick >/dev/null; then ID=(magick identify); else ID=(identify); fi
W=$("${ID[@]}" -format "%w" "$FR"); H=$("${ID[@]}" -format "%h" "$FR")
# resolve font names to files (ImageMagick needs a path or its own font name)
ff(){ [ -f "$1" ] && { echo "$1"; return; }; command -v fc-match >/dev/null && fc-match -f '%{file}' "$1" || echo "$1"; }
TF=$(ff "$FONT"); SF=$(ff "DejaVu Sans")
PS=$(( W / 10 )); SS=$(( W / 26 )); TW=$(( W * 88 / 100 ))
TL=$(mktemp -t tlXXXX).png
"$IM" -background none -font "$TF" -fill white -stroke 'rgba(0,0,0,0.55)' -strokewidth 2 -size ${TW}x -pointsize $PS -gravity center caption:"$TITLE" "$TL"
SL=$(mktemp -t slXXXX).png
if [ -n "$SUBT" ]; then "$IM" -background none -font "$SF" -fill '#E8E8E8' -size ${TW}x -pointsize $SS -gravity center caption:"$SUBT" "$SL"; else "$IM" -size 1x1 xc:none "$SL"; fi
"$IM" "$FR" \( -size ${W}x$((H/2)) gradient:'rgba(0,0,0,0)'-'rgba(0,0,0,0.85)' \) -gravity south -composite \
  "$SL" -gravity south -geometry +0+$(( H*6/100 )) -composite \
  "$TL" -gravity south -geometry +0+$(( H*6/100 + SS*2 )) -composite -quality 92 "$OUT"
rm -f "$TL" "$SL"
rm -f "$FR"; echo "$OUT"
