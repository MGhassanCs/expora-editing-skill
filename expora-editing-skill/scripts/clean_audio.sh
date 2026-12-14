#!/usr/bin/env bash
# Clean a voice recording: rumble cut, noise reduction, gentle compression, loudness to social level.
# Usage: clean_audio.sh in.mp4 out.mp4 [target_LUFS=-14] [denoise=medium|light|strong|off]
# Video is stream-copied (no quality loss). Works on audio-only files too.
source "$(dirname "$0")/_common.sh"
[ $# -ge 2 ] || die "usage: clean_audio.sh in out [lufs] [denoise]"
IN=$1 OUT=$2 LUFS=${3:--14} DN=${4:-medium}
has_audio "$IN" || die "no audio stream in $IN"
case $DN in off) NR="";; light) NR="afftdn=nr=8:nf=-30,";; medium) NR="afftdn=nr=12:nf=-28,";; strong) NR="afftdn=nr=20:nf=-25,";; *) die "bad denoise";; esac
AF="highpass=f=80,${NR}acompressor=threshold=-20dB:ratio=3:attack=10:release=200:makeup=2,loudnorm=I=$LUFS:TP=-1.5:LRA=11"
if [ -n "$(ffprobe -v error -select_streams v -show_entries stream=index -of csv=p=0 "$IN")" ]; then
  ffmpeg -y -v error -i "$IN" -map 0:v -map 0:a -c:v copy -af "$AF" "${ENC_A[@]}" "${ENC_WEB[@]}" "$OUT"
else
  ffmpeg -y -v error -i "$IN" -af "$AF" "${ENC_A[@]}" "$OUT"
fi
echo "$OUT"
