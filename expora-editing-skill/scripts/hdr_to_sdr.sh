#!/usr/bin/env bash
# Convert iPhone/Android HDR video (HLG or PQ / Dolby Vision base) to normal SDR so colours don't look
# washed out or blown out after editing. Run this FIRST on any phone .mov/.mp4. Does nothing harmful to SDR files (copies them).
# Usage: hdr_to_sdr.sh in.mov out.mp4
source "$(dirname "$0")/_common.sh"
[ $# -ge 2 ] || die "usage: hdr_to_sdr.sh in out"
IN=$1 OUT=$2
TRC=$(ffprobe -v error -select_streams v:0 -show_entries stream=color_transfer -of csv=p=0 "$IN")
case "$TRC" in
  arib-std-b67) TIN=arib-std-b67;; smpte2084) TIN=smpte2084;;
  *) echo "not HDR (transfer=${TRC:-unknown}); copying"; ffmpeg -y -v error -i "$IN" -map 0:v -map 0:a? -c copy "${ENC_WEB[@]}" "$OUT"; echo "$OUT"; exit 0;;
esac
grep -q zscale <<<"$(ffmpeg -hide_banner -filters 2>/dev/null)" || die "ffmpeg lacks zscale (Homebrew ffmpeg has it)"
VF="zscale=tin=$TIN:pin=bt2020:min=bt2020nc:t=linear:npl=203,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p"
ffmpeg -y -v error -i "$IN" -vf "$VF" -map 0:v -map 0:a? "${ENC_V[@]}" -color_primaries bt709 -color_trc bt709 -colorspace bt709 "${ENC_A[@]}" "${ENC_WEB[@]}" "$OUT"
echo "$OUT (tonemapped from $TIN)"
