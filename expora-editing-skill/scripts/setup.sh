#!/usr/bin/env bash
# One-time setup of the editing toolchain. Safe to re-run (skips what is already installed).
#   macOS : Homebrew -> ffmpeg, node, imagemagick, python, fonts ; pip -> faster-whisper, auto-editor ; npm -> playwright
#   Linux : apt (if root/sudo) -> ffmpeg, imagemagick, fonts ; same pip/npm steps
# Tools live in ~/.expora-editing (override with EXPORA_HOME). Nothing is installed globally except brew/apt packages.
set -euo pipefail
EH=${EXPORA_HOME:-$HOME/.expora-editing}; mkdir -p "$EH"
say(){ printf "\n==> %s\n" "$*"; }
OS=$(uname -s)

if [ "$OS" = "Darwin" ]; then
  if ! command -v brew >/dev/null; then
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do [ -x "$p" ] && eval "$($p shellenv)"; done
  fi
  if ! command -v brew >/dev/null; then
    echo "Homebrew is not installed. Install it yourself in Terminal (it asks for your Mac password):"
    echo '  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    echo "then run this script again."; exit 2
  fi
  say "Homebrew packages"
  for f in ffmpeg node imagemagick python@3.12; do brew list --formula "$f" >/dev/null 2>&1 || brew install "$f"; done
  for c in font-noto-sans-arabic font-anton; do brew list --cask "$c" >/dev/null 2>&1 || brew install --cask "$c" || true; done
  PY=$(brew --prefix python@3.12)/bin/python3.12
elif [ "$OS" = "Linux" ]; then
  SUDO=""; [ "$(id -u)" = 0 ] || { command -v sudo >/dev/null && SUDO=sudo; }
  if command -v apt-get >/dev/null && { [ "$(id -u)" = 0 ] || [ -n "$SUDO" ]; }; then
    say "apt packages"
    NEED=""; for b in ffmpeg:ffmpeg convert:imagemagick fc-list:fontconfig; do command -v "${b%%:*}" >/dev/null || NEED="$NEED ${b#*:}"; done
    grep -qi "Noto Sans Arabic" <<<"$(fc-list)" || NEED="$NEED fonts-noto-core"
    [ -n "$NEED" ] && { $SUDO apt-get update -qq && $SUDO apt-get install -y -qq $NEED || echo "apt install failed for:$NEED (continuing)"; }
  fi
  command -v node >/dev/null || echo "WARNING: Node.js not found. Install Node 18+ (https://nodejs.org) for Remotion and Playwright."
  PY=$(command -v python3)
else
  echo "Windows: use WSL (Ubuntu) and run this script inside it."; exit 2
fi

say "Python tools (Whisper captions, silence cutting) in $EH/venv"
if [ ! -x "$EH/venv/bin/python" ]; then "$PY" -m venv "$EH/venv" 2>/dev/null || true; fi
if [ -x "$EH/venv/bin/python" ]; then
  "$EH/venv/bin/pip" install -q --upgrade pip
  "$EH/venv/bin/pip" install -q faster-whisper auto-editor
  mkdir -p "$EH/bin"; ln -sf "$EH/venv/bin/auto-editor" "$EH/bin/auto-editor"
else  # sandboxes without venv support
  "$PY" -m pip install -q --break-system-packages faster-whisper auto-editor 2>/dev/null || "$PY" -m pip install -q faster-whisper auto-editor
fi

if command -v npm >/dev/null; then
  say "Playwright (page capture) in $EH"
  cd "$EH"; [ -f package.json ] || echo '{"name":"expora-editing-tools","private":true}' > package.json
  npm install --silent playwright >/dev/null
  npx --yes playwright install chromium >/dev/null 2>&1 || npx --yes playwright install chromium-headless-shell
fi

say "Done. Add this to your shell profile so the tools are found:"
echo "  export PATH=\"$EH/bin:\$PATH\""
echo "Check everything with: bash $(cd "$(dirname "$0")" && pwd)/doctor.sh"
