# Whisper captions (English + Arabic)

```bash
$PY "$SK/scripts/transcribe.py" talk.mp4 --out out/talk [--language en|ar|auto] [--model small|medium|large-v3]
```
Writes `out/talk.srt`, `.vtt`, `.ass` (styled, active word highlighted), `.words.json` (word timings for Remotion), `.txt`.

Defaults: `--language auto`, model `small` for English and `medium` otherwise. Use `large-v3` for the best Arabic accuracy (slow on CPU: roughly real-time or slower). Gulf dialect and mixed Arabic/English speech are hardest: set `--language ar` when mostly Arabic.

Style options (for the .ass): `--font "Montserrat" --size 72 --color FFFFFF --highlight C9A227 --position bottom|middle --width 1080 --height 1920 --max-chars 28 --max-words 5`. Match `--width/--height` to the video you will burn into.

## Then
- **Simple burned captions**: `bash "$SK/scripts/burn_captions.sh" talk.mp4 out/talk.ass out/talk_captioned.mp4`
- **Animated pop captions** (nicer for reels): copy `talk.mp4` to `public/clips/` and `talk.words.json` to `public/captions/` of the Remotion template, set `captioned.json`, run `npm run render:captions`. Set `"rtl": true` for Arabic.
- **Platform subtitles** (YouTube, LinkedIn, Meta): upload the `.srt` instead of burning in.

## Always proofread
Whisper mishears proper nouns. Fix in all files (`.srt`, `.ass`, `.words.json`) before burning:
community names (Al Reem, Saadiyat, Yas, Al Raha, Masdar), developer names, prices ("4.2 million" vs "4,200,000"), phone numbers. Re-running the script re-transcribes, so fix the text in each output file with search/replace and leave the timestamps untouched.

Translation: Whisper can translate speech to English (`task="translate"` in faster-whisper) but not into Arabic. For Arabic subtitles of English speech, translate the `.srt` text line by line yourself and keep the timestamps.
