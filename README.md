# expora-editing-skill

One Claude skill that gives Expora sales agents a full video editing studio: listing reels, talking-head clips with captions (English and Arabic), property walkthroughs, website/listing screen recordings, AI photo animation, and export for Instagram, TikTok, YouTube and WhatsApp.

Agents describe what they want ("make a reel from these 8 photos, price 4.2M, my number is ..."), and Claude does the editing.

## What's inside

| Capability | Built on |
|---|---|
| Cut, trim, join with crossfades, reframe 9:16 / 1:1 / 4:5 / 16:9, export presets | FFmpeg |
| Remove pauses and dead air (jump cuts) | auto-editor |
| Audio cleanup: noise, rumble, loudness to social level | FFmpeg |
| Background music that dips under the voice | FFmpeg sidechain |
| Stabilize shaky phone footage, fix iPhone HDR | FFmpeg (vid.stab, zscale) |
| Colour looks (bright, warm, crisp, cinematic, vivid, .cube LUTs) | FFmpeg |
| Captions/subtitles in English + Arabic, active word highlighted | Whisper (faster-whisper) + libass |
| Branded listing reels (price, specs, agent card) + animated captions | Remotion (React) |
| Photo slideshow reels with Ken Burns motion | FFmpeg |
| Website / listing page screenshots and smooth scroll videos | Playwright + Node.js |
| Animate photos, upscale, remove backgrounds, AI voice | Higgsfield (Claude connector) |
| Thumbnails / covers, logo watermark, QA contact sheets | ImageMagick + FFmpeg |
| One-command install on Mac | Homebrew |

## Install for an agent

1. Download `expora-editing-skill.zip` from the latest release (or build it: `bash build.sh` → `dist/`).
2. **Claude app (claude.ai / desktop):** upload the zip in Claude's Skills settings.
   **Claude Code:** unzip into `~/.claude/skills/` so the path is `~/.claude/skills/expora-editing-skill/SKILL.md`.
3. Optional: enable the Higgsfield connector in Claude for AI features (uses Higgsfield credits).
4. First time, ask Claude: "check my editing setup". It runs `doctor.sh` and `setup.sh`. On a Mac without Homebrew, the agent installs Homebrew once (it asks for the Mac password).

## Example requests
- "Make a vertical reel from these photos. 3BR villa, Al Raha Beach, AED 4.2M, 3 beds 4 baths 3,450 sq ft, pool and sea view. Agent: Sara, +971 ..."
- "Clean up this selfie video, cut the pauses, add Arabic captions and our logo."
- "Record a scroll-through of this listing page for a reel."
- "Make a small version of this video I can send the client on WhatsApp."
- "Turn this landscape walkthrough into 9:16 and 1:1 with music."

## Repo layout
```
expora-editing-skill/            <- the skill (this folder is what gets zipped)
  SKILL.md                       <- entry point Claude reads
  references/                    <- per-tool guides + end-to-end recipes + QA checklist
  scripts/                       <- tested helper scripts (bash, python, node)
  templates/remotion-listing/    <- Remotion project: listing reels + animated captions
build.sh                         <- packages dist/expora-editing-skill.zip
```

## Updating
Edit files in `expora-editing-skill/`, run `bash build.sh`, and send agents the new zip (they replace the old skill with it).

## Notes
- Fonts bundled in the Remotion template (Montserrat, Cairo) are under the SIL Open Font License.
- Set Expora's real brand colours and logo in `templates/remotion-listing/listing.json` (`brand`) before rolling out, so every agent's reel is on-brand by default.
