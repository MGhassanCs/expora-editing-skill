#!/usr/bin/env bash
# Reframe a video to a social aspect ratio.
# Usage: reframe.sh in.mp4 out.mp4 <9x16|1x1|4x5|16x9> [blur|crop|pad] [pad_color]
#   blur (default): fit the full frame, blurred copy fills the background (no content lost)
#   crop: fill the frame, centre-crop the overflow (use when the subject is centred)
#   pad:  fit with solid bars (pad_color, default black)
source "$(dirname "$0")/_common.sh"
[ $# -ge 3 ] || die "usage: reframe.sh in out aspect [blur|crop|pad] [color]"
IN=$1 OUT=$2; read W H < <(aspect_wh "$3"); MODE=${4:-blur}; COL=${5:-black}
case $MODE in
  crop) VF="scale=$W:$H:force_original_aspect_ratio=increase,crop=$W:$H,setsar=1";;
  pad)  VF="scale=$W:$H:force_original_aspect_ratio=decrease,pad=$W:$H:(ow-iw)/2:(oh-ih)/2:$COL,setsar=1";;
  blur) VF="split[a][b];[a]scale=$((W/4)):$((H/4)):force_original_aspect_ratio=increase,crop=$((W/4)):$((H/4)),boxblur=10:2,scale=$W:$H,eq=brightness=-0.06[bg];[b]scale=$W:$H:force_original_aspect_ratio=decrease[fg];[bg][fg]overlay=(W-w)/2:(H-h)/2,setsar=1";;
  *) die "mode must be blur|crop|pad";;
esac
ffmpeg -y -v error -i "$IN" -filter_complex "[0:v]$VF[v]" -map "[v]" -map 0:a? "${ENC_V[@]}" "${ENC_A[@]}" "${ENC_WEB[@]}" "$OUT"
echo "$OUT"
