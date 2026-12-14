#!/usr/bin/env bash
# Put a logo (PNG with transparency) on a video.
# Usage: watermark.sh in.mp4 logo.png out.mp4 [corner=tr|tl|br|bl|center] [width_pct=18] [opacity=0.9]
source "$(dirname "$0")/_common.sh"
[ $# -ge 3 ] || die "usage: watermark.sh in logo out [corner] [width_pct] [opacity]"
IN=$1 LOGO=$2 OUT=$3 C=${4:-tr} PCT=${5:-18} OP=${6:-0.9}
read VW VH < <(dims "$IN" | tr x ' ')
LW=$(( VW * PCT / 100 )); M=$(( VW * 4 / 100 ))
case $C in tl) XY="$M:$M";; tr) XY="W-w-$M:$M";; bl) XY="$M:H-h-$M";; br) XY="W-w-$M:H-h-$M";; center) XY="(W-w)/2:(H-h)/2";; *) die "bad corner";; esac
ffmpeg -y -v error -i "$IN" -i "$LOGO" -filter_complex "[1:v]scale=$LW:-1,format=rgba,colorchannelmixer=aa=$OP[l];[0:v][l]overlay=$XY,format=yuv420p[v]" -map "[v]" -map 0:a? "${ENC_V[@]}" -c:a copy "${ENC_WEB[@]}" "$OUT"
echo "$OUT"
