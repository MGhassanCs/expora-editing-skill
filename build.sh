#!/usr/bin/env bash
# Package the skill into dist/expora-editing-skill.zip (and .skill, same file) for uploading to Claude.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf dist && mkdir -p dist
zip -qr dist/expora-editing-skill.zip expora-editing-skill \
  -x '*/node_modules/*' '*/out/*' '*/__pycache__/*' '*.DS_Store'
cp dist/expora-editing-skill.zip dist/expora-editing-skill.skill
unzip -l dist/expora-editing-skill.zip | tail -1
echo "dist/expora-editing-skill.zip"
