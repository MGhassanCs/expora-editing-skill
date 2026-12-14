# End-to-end recipes

Set up once per job:
```bash
SK=<skill dir>; PY=$HOME/.expora-editing/venv/bin/python; [ -x "$PY" ] || PY=python3
mkdir -p out
```

## A. Branded listing reel from photos (most common)
Needs: 5-12 photos (hero first), headline, location, price, 3 specs, 2-4 highlights, agent name + phone, brand colours/logo.
1. Copy the Remotion template, put photos in `public/photos/`, fill `listing.json` (`references/remotion.md`).
2. Optional voiceover: record or generate, `transcribe.py` it, set `voiceover` + `captions`.
3. `npx remotion still Listing out/check.jpg --props=listing.json --frame=100` → look → `npm run render:reel`.
4. Square + landscape versions if wanted, `thumbnail.sh` for the cover, `export.sh ... whatsapp` for a client-sendable copy.

Quick version without branding: `$PY $SK/scripts/photos_to_video.py out/reel.mp4 photos/*.jpg --aspect 9x16 --per 2.5 --music track.mp3`.

## B. Agent talking-head reel (phone selfie video)
```bash
bash $SK/scripts/cut_silence.sh raw.mov out/1_cut.mp4
bash $SK/scripts/clean_audio.sh out/1_cut.mp4 out/2_audio.mp4
bash $SK/scripts/grade.sh out/2_audio.mp4 out/3_grade.mp4 bright          # if dim
bash $SK/scripts/reframe.sh out/3_grade.mp4 out/4_916.mp4 9x16 crop       # skip if already vertical
$PY $SK/scripts/transcribe.py out/4_916.mp4 --out out/caps                 # proofread!
bash $SK/scripts/burn_captions.sh out/4_916.mp4 out/caps.ass out/5_caps.mp4
bash $SK/scripts/watermark.sh out/5_caps.mp4 logo.png out/6_logo.mp4 tr 16
bash $SK/scripts/export.sh out/6_logo.mp4 out/final_reel.mp4 reel
```
Hook check: the first 2 seconds must say the point ("3-bed villa with a private pool, under 4.5M"). If it starts with "Hi guys", trim the start (`ffmpeg -ss`).

## C. Property walkthrough (handheld footage)
stabilize → (optional) `scenes.sh` to split shots and drop bad ones → speed up corridors 1.5-2× → `grade.sh warm|bright` → `join.py --fade 0.3` with an intro photo clip and an outro (Remotion `Listing` with 1 photo works as a branded outro) → `duck_music.sh` → captions/labels → export.

## D. Listing page / website walkthrough
`capture_page.mjs URL out/cap --mobile --scroll 10 --hide ".cookie"` → `reframe.sh out/cap/scroll.mp4 out/walk.mp4 9x16 crop` → add voiceover (replace audio one-liner in ffmpeg.md) → captions → export.

## E. Video for one client on WhatsApp
Take any finished video → `export.sh final.mp4 client.mp4 whatsapp`. Add a personal 3-5s intro clip from the agent with `join.py` if they recorded one.

## F. Arabic + English versions
Make the English edit first. For Arabic: Remotion with `rtl: true` and Arabic text fields; for talking-head, transcribe with `--language ar --model medium` (or `large-v3`) and burn the `.ass`. Keep both files named `*_en.mp4` / `*_ar.mp4`.

## G. Repurpose one video into all formats
```bash
for a in 9x16 1x1 16x9; do bash $SK/scripts/reframe.sh master.mp4 out/master_$a.mp4 $a blur; done
bash $SK/scripts/export.sh master.mp4 out/preview.gif gif
bash $SK/scripts/thumbnail.sh master.mp4 out/cover.jpg 1.5 "HEADLINE" "AED price · Area"
```
