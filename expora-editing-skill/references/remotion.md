# Remotion listing template

`templates/remotion-listing` is a React/TypeScript video project driven by one JSON file. Copy it per job; never edit the original:

```bash
cp -r "$SK/templates/remotion-listing" ./villa-reel && cd villa-reel && npm install
```

## Compositions
| ID | Size | What |
|---|---|---|
| `Listing` | 1080×1920 | Reel: intro (hero photo, location, headline, price) → one scene per photo with a label → specs + highlights card → agent card with phone and CTA |
| `ListingSquare` | 1080×1080 | Same, square |
| `ListingLandscape` | 1920×1080 | Same, for YouTube / website / portals |
| `CaptionedVideo` | size of the input clip | Any talking-head clip + animated word-by-word captions + optional logo |

Length is automatic: intro 2.8s + secondsPerPhoto × (photos − 1) + specs 3s + outro 3.4s, minus crossfades.

## Fill in `listing.json`
- Put photos in `public/photos/` (hero/facade first), logo PNG in `public/brand/`, agent headshot anywhere in `public/`, music/voiceover in `public/audio/`. Paths in JSON are relative to `public/` (or full https URLs).
- `photoCaptions[i]` labels photo i (index 0 is the intro photo, its label is unused). Empty labels fall back to `highlights`.
- `brand`: `primary` (background), `accent` (price chip, highlights), `logo`, `font` (Montserrat and Cairo are bundled; others fall back to system fonts). Use Expora's real brand colours and logo; ask the agent for them if they're not in the project.
- `rtl: true` for an Arabic version (Arabic text in all fields; Cairo font is used).
- Voiceover with captions: `voiceover: "audio/vo.mp3"`, run transcribe.py on it, put the `.words.json` in `public/captions/`, set `captions`. Music auto-ducks to 45% when a voiceover is present.

## Render
```bash
npx remotion still Listing out/check.jpg --props=listing.json --frame=100   # check a frame first
npm run render:reel          # out/listing-reel.mp4
npm run render:landscape
npx remotion render ListingSquare out/listing-square.mp4 --props=listing.json
npm run render:captions      # CaptionedVideo with captioned.json
npm run studio               # live preview in the browser (agent's machine)
```
Add `--concurrency=2` on small machines. Renders take roughly 2-3× the video length on a laptop.

## Editing the design
- Scene components are in `src/Listing.tsx` (Intro, PhotoScene, Specs, Outro). Units are `u` = 1% of the short side, so layouts scale to every aspect.
- Timing constants: `timing()` in `Listing.tsx`; crossfade `FADE` frames.
- Captions look: `src/Captions.tsx` (words per page, colours, pop animation, position `bottom|middle|upper|top`).
- After any change: `npx tsc` then render stills at a few frames and look at them before a full render.
- Use only Remotion APIs (`useCurrentFrame`, `interpolate`, `spring`, `Sequence`). Never use CSS animations or `setTimeout`: they don't render frame-accurately.
