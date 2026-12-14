#!/usr/bin/env bash
# List scene-change timestamps (to find cut points, or to split raw footage into shots).
# Usage: scenes.sh in.mp4 [threshold=0.3]   -> prints one timestamp (seconds) per line
# Split at them:  ffmpeg -i in.mp4 -f segment -segment_times "$(scenes.sh in.mp4 | paste -sd,)" -reset_timestamps 1 -c:v libx264 -crf 19 shot_%03d.mp4
source "$(dirname "$0")/_common.sh"
[ $# -ge 1 ] || die "usage: scenes.sh in [threshold]"
ffmpeg -v info -i "$1" -an -vf "select='gt(scene,${2:-0.3})',showinfo" -f null - 2>&1 | grep -o 'pts_time:[0-9.]*' | cut -d: -f2
