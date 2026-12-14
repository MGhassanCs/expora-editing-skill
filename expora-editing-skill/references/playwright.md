# Playwright page capture

```bash
node "$SK/scripts/capture_page.mjs" <url> <out_dir> [--mobile] [--scroll 8] [--wait 2000] [--hide ".cookie-banner,#chat-widget"]
```
Outputs `viewport.png`, `fullpage.png` and, with `--scroll N`, `scroll.mp4`: a smooth eased scroll from top to bottom, built frame by frame (sharp, no dropped frames). Mobile is 1080 wide (phone aspect ≈ 1080×2336); desktop is 1920 wide.

Uses:
- **Listing page walkthrough**: capture the listing on the Expora website (`--mobile --scroll 10`), then `reframe.sh scroll.mp4 out.mp4 9x16 crop` and add a voiceover / captions.
- **"Link in bio" reels**: phone-frame scroll of the website + captions.
- **Before/after or comparison** stills of portals and pages for presentations.

Notes:
- Hide cookie banners and chat bubbles with `--hide` (find selectors in the page HTML or just try common ones).
- Pages behind a login: don't capture other people's accounts or private data. For the agent's own logged-in pages, record their screen instead (macOS: Cmd+Shift+5) and edit that file.
- Respect third-party sites: capturing Expora's own pages is fine; for other brokers' or portals' listings ask the agent whether they have the right to use them.
- For custom browser automation (clicking through a gallery, opening a 360 tour), write a short Playwright script on the same pattern: launch → goto → interact → screenshot each step.
