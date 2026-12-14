#!/usr/bin/env bash
# Colour grade with a preset or a .cube LUT.
# Usage: grade.sh in.mp4 out.mp4 <preset|path/to/look.cube> [intensity 0-1 for LUTs, default 1]
# Presets: bright   (lift exposure, interiors shot too dark)
#          warm     (golden, inviting: villas, sunsets)
#          crisp    (clean, neutral, sharper: modern apartments)
#          cinematic(soft contrast, teal shadows / warm highlights)
#          vivid    (punchier colour for social)
# Check a still first:  ffmpeg -ss 3 -i in.mp4 -frames:v 1 -vf "<same filter>" check.jpg
source "$(dirname "$0")/_common.sh"
[ $# -ge 3 ] || die "usage: grade.sh in out preset|lut.cube [intensity]"
IN=$1 OUT=$2 P=$3 K=${4:-1}
case $P in
  bright)    VF="eq=brightness=0.05:contrast=1.05:saturation=1.08:gamma=1.12,unsharp=5:5:0.4";;
  warm)      VF="colorbalance=rs=0.04:gs=0.01:bs=-0.05:rm=0.04:bm=-0.03:rh=0.03:bh=-0.03,eq=saturation=1.12:contrast=1.04";;
  crisp)     VF="eq=contrast=1.08:saturation=1.03:gamma=1.04,unsharp=5:5:0.8";;
  cinematic) VF="curves=preset=medium_contrast,colorbalance=bs=0.06:gs=0.01:rh=0.05:bh=-0.04,eq=saturation=0.95";;
  vivid)     VF="eq=saturation=1.3:contrast=1.08,vibrance=intensity=0.2";;
  *.cube)    [ -f "$P" ] || die "LUT not found: $P"
             VF="split[o][g];[g]lut3d=file='$P'[l];[o][l]blend=all_expr='A*(1-$K)+B*$K'";;
  *) die "unknown preset $P";;
esac
ffmpeg -y -v error -i "$IN" -filter_complex "[0:v]$VF,format=yuv420p[v]" -map "[v]" -map 0:a? "${ENC_V[@]}" -c:a copy "${ENC_WEB[@]}" "$OUT"
echo "$OUT"
