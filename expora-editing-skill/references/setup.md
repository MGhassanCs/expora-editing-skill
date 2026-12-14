# Setup and troubleshooting

`scripts/setup.sh` is idempotent: run it again any time something is missing. `scripts/doctor.sh` reports status.

## What gets installed where
| Tool | macOS | Linux / Claude cloud workspace |
|---|---|---|
| Homebrew | must be installed by the agent once (needs their Mac password): `/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"` | not used |
| FFmpeg, ImageMagick | `brew install ffmpeg imagemagick` | `apt-get install ffmpeg imagemagick` (if root/sudo) |
| Node.js | `brew install node` | usually preinstalled; otherwise nodejs.org (Node 18+) |
| Python | `brew install python@3.12` | system python3 |
| Whisper (faster-whisper), auto-editor | venv in `~/.expora-editing/venv` | same, or `pip install --break-system-packages` if venv is unavailable |
| Playwright + Chromium | `~/.expora-editing/node_modules` | same |
| Fonts | Noto Sans Arabic + Anton casks | `fonts-noto-core` |
| Remotion | per project: `npm install` inside `templates/remotion-listing` (copy the folder first) | same |
| Higgsfield | Claude connector, enable it in Claude's connector settings. Nothing to install | same |

Homebrew on Apple Silicon lives in `/opt/homebrew/bin`; if `brew` is "not found" after installing, run `eval "$(/opt/homebrew/bin/brew shellenv)"` (and add it to `~/.zprofile`).

## Running scripts
```bash
export PATH="$HOME/.expora-editing/bin:$PATH"
PY=$HOME/.expora-editing/venv/bin/python; [ -x "$PY" ] || PY=python3
$PY "$SK/scripts/transcribe.py" in.mp4 --out out/captions
node "$SK/scripts/capture_page.mjs" https://example.com out/capture --mobile --scroll 8
```

## Common problems
- **`faster-whisper` model download fails**: the first run downloads the model from Hugging Face (small ≈ 480 MB, medium ≈ 1.5 GB). Needs internet once; after that it's cached in `~/.cache/huggingface`. In a restricted sandbox, try `--model base`, or transcribe on the agent's own machine.
- **`open() got an unexpected keyword argument 'metadata_errors'`**: PyAV version clash. `transcribe.py` already avoids it by decoding with ffmpeg; if you call faster-whisper yourself, pass a numpy array, not a path.
- **Arabic captions show boxes**: no Arabic font. Install Noto Sans Arabic (setup.sh does it) or pass a fonts folder to `burn_captions.sh`.
- **`vid.stab` missing**: the ffmpeg build lacks it. Homebrew's ffmpeg includes it; on Linux use a static build or skip stabilization.
- **Remotion render hangs on "Fetching font"**: the template bundles its fonts (`@fontsource`). If someone added a Google Fonts loader, it needs internet; remove it or raise `--timeout`.
- **Remotion "browser not found"**: run `npx remotion browser ensure` once (downloads Chrome Headless Shell).
- **Playwright "Executable doesn't exist"**: `cd ~/.expora-editing && npx playwright install chromium`.
