#!/usr/bin/env bash
# Final export presets. Does not change aspect ratio (use reframe.sh first).
# Usage: export.sh in.mp4 out.ext <preset>
#   reel      1080 wide, 30fps, high quality H.264 (Instagram/TikTok/Shorts)
#   youtube   up to 1920 wide, 30fps, very high quality
#   whatsapp  720 wide, smaller file for sending to clients on WhatsApp
#   web       1280 wide, small, for website / listing portal uploads
#   gif       480 wide animated GIF preview (out.gif)
#   audio     voice-only m4a
source "$(dirname "$0")/_common.sh"
[ $# -ge 3 ] || die "usage: export.sh in out preset"
IN=$1 OUT=$2 P=$3
case $P in
  reel)     ffmpeg -y -v error -i "$IN" -vf "scale=1080:-2:flags=lanczos,fps=30" -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p -profile:v high "${ENC_A[@]}" "${ENC_WEB[@]}" "$OUT";;
  youtube)  ffmpeg -y -v error -i "$IN" -vf "scale='min(1920,iw)':-2:flags=lanczos,fps=30" -c:v libx264 -preset slow -crf 17 -pix_fmt yuv420p "${ENC_A[@]}" "${ENC_WEB[@]}" "$OUT";;
  whatsapp) ffmpeg -y -v error -i "$IN" -vf "scale=720:-2,fps=30" -c:v libx264 -preset medium -crf 27 -maxrate 2M -bufsize 4M -pix_fmt yuv420p -c:a aac -b:a 96k "${ENC_WEB[@]}" "$OUT";;
  web)      ffmpeg -y -v error -i "$IN" -vf "scale=1280:-2,fps=30" -c:v libx264 -preset medium -crf 24 -pix_fmt yuv420p -c:a aac -b:a 128k "${ENC_WEB[@]}" "$OUT";;
  gif)      ffmpeg -y -v error -i "$IN" -vf "fps=12,scale=480:-1:flags=lanczos,split[a][b];[a]palettegen=stats_mode=diff[p];[b][p]paletteuse=dither=bayer:bayer_scale=4" "$OUT";;
  audio)    ffmpeg -y -v error -i "$IN" -vn -c:a aac -b:a 160k "$OUT";;
  *) die "unknown preset $P";;
esac
echo "$OUT  $(du -h "$OUT" | cut -f1)"
