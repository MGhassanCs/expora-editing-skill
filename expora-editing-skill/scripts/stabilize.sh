#!/usr/bin/env bash
# Stabilize shaky handheld footage (two-pass vid.stab). Slight zoom hides moving edges.
# Usage: stabilize.sh in.mp4 out.mp4 [smoothing=15] [zoom_percent=3]
source "$(dirname "$0")/_common.sh"
[ $# -ge 2 ] || die "usage: stabilize.sh in out [smoothing] [zoom]"
FILTERS=$(ffmpeg -hide_banner -filters 2>/dev/null); grep -q vidstabdetect <<<"$FILTERS" || die "this ffmpeg has no vid.stab; on Mac: brew install ffmpeg (includes it)"
IN=$1 OUT=$2 S=${3:-15} Z=${4:-3}
TRF=$(mktemp -t stabXXXX).trf
ffmpeg -y -v error -i "$IN" -vf "vidstabdetect=shakiness=6:accuracy=12:result=$TRF" -f null -
ffmpeg -y -v error -i "$IN" -vf "vidstabtransform=input=$TRF:smoothing=$S:zoom=$Z,unsharp=5:5:0.6" -map 0:v -map 0:a? "${ENC_V[@]}" -c:a copy "${ENC_WEB[@]}" "$OUT"
rm -f "$TRF"; echo "$OUT"
