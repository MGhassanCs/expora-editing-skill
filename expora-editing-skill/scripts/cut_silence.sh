#!/usr/bin/env bash
# Remove dead air / pauses from talking-head footage (jump-cut style) using auto-editor.
# Usage: cut_silence.sh in.mp4 out.mp4 [margin_seconds=0.15] [threshold=0.04]
#   lower threshold = keeps quieter speech; bigger margin = less choppy
source "$(dirname "$0")/_common.sh"
[ $# -ge 2 ] || die "usage: cut_silence.sh in out [margin] [threshold]"
command -v auto-editor >/dev/null || die "auto-editor not found. Run scripts/setup.sh (pip install auto-editor)."
IN=$1 OUT=$2 M=${3:-0.15} T=${4:-0.04}
BEFORE=$(dur "$IN")
auto-editor "$IN" --edit "audio:threshold=$T" --margin "${M}sec" --no-open -o "$OUT"
echo "cut $(printf %.1f "$BEFORE")s -> $(printf %.1f "$(dur "$OUT")")s : $OUT"
