#!/usr/bin/env bash
# Report which editing tools are ready. Run before starting a job; fix anything marked MISSING with setup.sh.
EH=${EXPORA_HOME:-$HOME/.expora-editing}; export PATH="$EH/bin:$EH/venv/bin:$PATH"
ok(){ printf "  %-14s OK       %s\n" "$1" "$2"; }; miss(){ printf "  %-14s MISSING  %s\n" "$1" "$2"; FAIL=1; }
FAIL=0; echo "Expora editing toolchain ($(uname -s))"
[ "$(uname -s)" = Darwin ] && { command -v brew >/dev/null && ok homebrew "$(brew --version | head -1)" || miss homebrew "see setup.sh"; }
command -v ffmpeg >/dev/null && ok ffmpeg "$(ffmpeg -version | head -1 | cut -d' ' -f3)" || miss ffmpeg "brew install ffmpeg / apt install ffmpeg"
if command -v ffmpeg >/dev/null; then
  for f in subtitles vidstabdetect zscale lut3d loudnorm; do ffmpeg -hide_banner -filters 2>/dev/null | grep -q " $f " && ok "  +$f" "" || printf "  %-14s absent   (related script won't work)\n" "  +$f"; done
fi
command -v node >/dev/null && ok node "$(node -v)" || miss node "needed for Remotion + Playwright"
command -v npx >/dev/null && ok npx "" || miss npx ""
{ command -v magick || command -v convert; } >/dev/null 2>&1 && ok imagemagick "" || miss imagemagick "thumbnails"
PYB="$EH/venv/bin/python"; [ -x "$PYB" ] || PYB=python3
"$PYB" -c "import faster_whisper" 2>/dev/null && ok whisper "faster-whisper ($PYB)" || miss whisper "pip install faster-whisper"
command -v auto-editor >/dev/null && ok auto-editor "" || miss auto-editor "pip install auto-editor"
( cd "$EH" 2>/dev/null && node -e "require('playwright')" 2>/dev/null ) || node -e "require('playwright')" 2>/dev/null && ok playwright "" || miss playwright "run setup.sh"
fc-list 2>/dev/null | grep -qi "Noto Sans Arabic\|Noto Naskh Arabic\|Noto Kufi Arabic\|Geeza\|Arial" && ok arabic-font "" || printf "  %-14s check    install Noto Sans Arabic for Arabic captions\n" arabic-font
echo "  higgsfield     -        Claude connector, not a local tool: check that the Higgsfield connector is enabled in Claude"
echo "  remotion       -        per-project (npm install inside templates/remotion-listing)"
exit $FAIL
