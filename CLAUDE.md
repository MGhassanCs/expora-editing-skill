# Instructions for Claude (expora-editing-skill repo)

This repo is a Claude skill for Expora sales agents to make property videos.

If the user asks to install / set up this repo or the skill:
1. Run `bash install.sh` from the repo root. It copies the skill to `~/.claude/skills/expora-editing-skill` and installs the tools (Homebrew packages on Mac: ffmpeg, node, imagemagick, python; Whisper, auto-editor, Playwright).
2. If it stops because Homebrew is missing, tell the user to paste the Homebrew install command it printed into Terminal (it asks for their Mac password), then run `bash install.sh` again.
3. Show the `doctor.sh` result in plain words: what's ready, what's missing.
4. Tell them it's ready and give 2-3 example requests from README.md. Mention that AI photo animation needs the Higgsfield connector enabled in Claude.

If the user asks to make or edit a video, follow `expora-editing-skill/SKILL.md`.
