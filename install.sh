#!/usr/bin/env bash
# Installs the skill for Claude Code / Claude desktop on this computer, then installs the editing tools.
# Run from the repo root:  bash install.sh
set -euo pipefail
cd "$(dirname "$0")"
DEST="$HOME/.claude/skills/expora-editing-skill"
mkdir -p "$HOME/.claude/skills"
rm -rf "$DEST" && cp -R expora-editing-skill "$DEST"
rm -rf "$DEST/templates/remotion-listing/node_modules" "$DEST/templates/remotion-listing/out"
echo "Skill installed to $DEST"
bash "$DEST/scripts/setup.sh" || true
bash "$DEST/scripts/doctor.sh" || echo "Some tools are missing: see the lines marked MISSING above."
