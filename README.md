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

**Claude Code (or Claude desktop with a local folder):** clone/download this repo, open it in Claude and say **"install it"**. Claude reads `CLAUDE.md`, runs `install.sh` (copies the skill to `~/.claude/skills/` and installs ffmpeg, Node, Whisper, Playwright, etc. via Homebrew), and reports what's ready.

**Claude app (claude.ai / desktop chat):** the repo can't install itself there. Upload `dist/expora-editing-skill.zip` (build with `bash build.sh`) in Claude's Skills settings once. Then say "install the editing tools" and Claude sets up its workspace.

On a Mac without Homebrew, the agent pastes one command into Terminal once (it asks for the Mac password). For AI photo animation, enable the Higgsfield connector in Claude.

## Then: just send the materials
Send the photos/clips plus the listing details and say what you want. Claude asks once for anything missing, then makes the video.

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
