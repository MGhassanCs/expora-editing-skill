---
name: expora-editing-skill
description: Video and photo editing toolkit for Expora sales agents (FFmpeg, Remotion, Whisper, Higgsfield, Playwright, Node.js, Homebrew). Use for any request to edit, cut, caption, subtitle, reframe, clean audio, add music, colour grade, stabilize, watermark, join, export or thumbnail a video, turn listing photos into a reel, make a property listing video, record a website or listing page, or animate photos with AI.
---

# Expora Editing Skill

A complete editing toolchain for real estate sales content: listing reels, agent talking-head clips, property walkthroughs, website/listing screen recordings, captions in English and Arabic, and AI motion from photos.

Everything here is tested. Prefer the scripts over hand-written ffmpeg commands: they already handle encoding settings, aspect ratios, audio levels and Arabic text.

## 0. Locate the skill and check the tools (always do this first)

```bash
SK=$(dirname "$(find / -path '*expora-editing-skill/SKILL.md' -not -path '*/node_modules/*' 2>/dev/null | head -1)")
bash "$SK/scripts/doctor.sh"
```

If anything shows MISSING, run `bash "$SK/scripts/setup.sh"` (installs into `~/.expora-editing`; on a Mac it uses Homebrew). Then put `~/.expora-editing/bin` on PATH, and use `~/.expora-editing/venv/bin/python` for the Python scripts if that venv exists. Read `references/setup.md` if setup fails.

## 1. Pick the tool

| The agent wants... | Use | Read |
|---|---|---|
| Cut, trim, join, reframe to 9:16 / 1:1 / 4:5 / 16:9, compress, export | `scripts/*.sh` (FFmpeg) | `references/ffmpeg.md` |
| Captions / subtitles / transcript (EN or AR) | `scripts/transcribe.py` → `burn_captions.sh`, or Remotion `CaptionedVideo` for animated captions | `references/whisper.md` |
| Remove pauses / dead air from talking-head | `scripts/cut_silence.sh` | `references/ffmpeg.md` |
| Fix bad / quiet / noisy audio | `scripts/clean_audio.sh` | `references/ffmpeg.md` |
| Background music that dips under the voice | `scripts/duck_music.sh` | `references/ffmpeg.md` |
| Shaky phone footage | `scripts/stabilize.sh` | `references/ffmpeg.md` |
| Washed-out / over-bright iPhone HDR clips | `scripts/hdr_to_sdr.sh` (run first on phone footage) | `references/ffmpeg.md` |
| Dark interiors / colour look | `scripts/grade.sh` (bright, warm, crisp, cinematic, vivid, or a .cube LUT) | `references/ffmpeg.md` |
| Logo on video, intro/outro | `scripts/watermark.sh`, `scripts/join.py` | `references/ffmpeg.md` |
| Listing photos → quick slideshow reel | `scripts/photos_to_video.py` | `references/recipes.md` |
| Branded listing reel (price, specs, agent card, captions) | Remotion template `templates/remotion-listing` | `references/remotion.md` |
| Screen recording / screenshots of a listing page or website | `scripts/capture_page.mjs` (Playwright) | `references/playwright.md` |
| Animate a still photo, upscale, remove background, AI voice | Higgsfield connector (paid credits) | `references/higgsfield.md` |
| Cover image / thumbnail | `scripts/thumbnail.sh` | `references/ffmpeg.md` |
| Check an edit visually | `scripts/contact_sheet.sh` | `references/quality-checklist.md` |

For full end-to-end jobs (listing reel, agent intro, walkthrough, client WhatsApp video) follow `references/recipes.md`.

## 2. How to work

1. **Ask only what you can't infer.** For a listing video you need photos or footage, price, location, beds/baths/size, agent name and phone. Default to a 9:16 reel unless told otherwise.
2. **Work on copies.** Never overwrite the agent's original files. Write outputs to a new `out/` folder.
3. **Check stills before long renders.** Grab one frame with the filter applied (`ffmpeg -ss 3 -i in.mp4 -frames:v 1 -vf "..." check.jpg`) or `npx remotion still ...`, look at it, then render once.
4. **Order of operations** for footage: hdr_to_sdr (phone footage) → stabilize → cut silence → clean audio → grade → reframe → captions → music → logo → export. Each script re-encodes once at high quality; `export.sh` makes the final delivery size.
5. **QA before delivering**: run `contact_sheet.sh` on the final file, look at it, and run the checks in `references/quality-checklist.md`.
6. **Deliver** the final file(s), saying length, aspect and size in one line. Offer the other aspect ratios or a WhatsApp-size version if relevant.

## 3. Rules for property content

- Never add, remove or alter physical features of a property with AI (no fake pools, views, furniture, sky swaps that change what the buyer gets) unless the agent explicitly asks, and then tell them it must be labelled as AI-enhanced/virtually staged and checked against Expora's advertising rules before posting.
- Price, size, permit or reference numbers and contact details come only from the agent. Never invent or "round" them.
- Use only music the agent is licensed to use (their own library, platform music added at posting time, or royalty-free tracks they provide).
- Captions must match what was said. Read the transcript back for names of communities, developers and prices, which Whisper often mishears, and fix them in the .srt/.ass/.words.json before burning.
- Higgsfield costs credits: always check the balance and estimate the cost, and get a yes before generating.
