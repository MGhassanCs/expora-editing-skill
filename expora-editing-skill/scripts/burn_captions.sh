#!/usr/bin/env bash
# Burn captions (.ass from transcribe.py keeps the word highlight; .srt also works) into a video.
# Usage: burn_captions.sh in.mp4 captions.ass out.mp4 [fonts_dir]
# Arabic: make sure an Arabic font (e.g. Noto Sans Arabic) is installed or pass its folder as fonts_dir.
source "$(dirname "$0")/_common.sh"
[ $# -ge 3 ] || die "usage: burn_captions.sh in subs out [fontsdir]"
abs(){ case "$1" in /*) echo "$1";; *) echo "$PWD/$1";; esac; }
IN=$(abs "$1") SUB=$(abs "$2") OUT=$(abs "$3") FD=${4:+$(abs "$4")}
EXT=${SUB##*.}; TMP=$(mktemp -d); cp "$SUB" "$TMP/subs.$EXT"
# run from the temp dir so the subtitles filter gets a path with no special characters
OPT="subtitles=subs.$EXT"; [ -n "$FD" ] && { cp -r "$FD" "$TMP/fonts"; OPT="$OPT:fontsdir=fonts"; }
( cd "$TMP" && ffmpeg -y -v error -i "$IN" -vf "$OPT" -map 0:v -map 0:a? "${ENC_V[@]}" -c:a copy "${ENC_WEB[@]}" "$OUT" )
rm -rf "$TMP"; echo "$OUT"
