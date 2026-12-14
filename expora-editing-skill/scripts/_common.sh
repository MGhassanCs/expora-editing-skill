# Shared helpers. Sourced by the other scripts.
set -euo pipefail
die(){ echo "ERROR: $*" >&2; exit 1; }
need(){ command -v "$1" >/dev/null 2>&1 || die "$1 not found. Run scripts/setup.sh first."; }
need ffmpeg; need ffprobe
dur(){ ffprobe -v error -show_entries format=duration -of csv=p=0 "$1"; }
has_audio(){ [ -n "$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "$1")" ]; }
dims(){ ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=p=0:s=x "$1"; }
# aspect -> W H
aspect_wh(){ case "$1" in
  9x16|9:16|reel|story) echo "1080 1920";; 1x1|1:1|square) echo "1080 1080";;
  4x5|4:5|portrait) echo "1080 1350";; 16x9|16:9|landscape|youtube) echo "1920 1080";;
  *) die "unknown aspect '$1' (use 9x16, 1x1, 4x5, 16x9)";; esac; }
ENC_V=(-c:v libx264 -preset medium -crf 19 -pix_fmt yuv420p)
ENC_A=(-c:a aac -b:a 192k -ar 48000)
ENC_WEB=(-movflags +faststart)
