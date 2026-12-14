# FFmpeg scripts and recipes

All scripts: `bash "$SK/scripts/<name>.sh" ...`. They print the output path. Output is H.264 / AAC, yuv420p, `+faststart` (plays everywhere: iPhone, WhatsApp, Instagram, browsers).

| Script | Usage | Notes |
|---|---|---|
| reframe.sh | `in out 9x16|1x1|4x5|16x9 [blur|crop|pad] [color]` | `blur` keeps the whole frame with a blurred fill (safe default for landscape → reel). `crop` fills the frame (use when the subject is centred). |
| clean_audio.sh | `in out [LUFS=-14] [light|medium|strong|off]` | Rumble filter + denoise + compression + loudness. -14 LUFS suits social; use -16 for YouTube/web. Video is stream-copied. |
| cut_silence.sh | `in out [margin=0.15] [threshold=0.04]` | auto-editor jump cuts. If words get clipped raise margin to 0.25; if it cuts too little raise threshold. |
| duck_music.sh | `video music out [vol=0.30] [fade=2]` | Music loops to length, dips under speech, fades out. |
| stabilize.sh | `in out [smoothing=15] [zoom=3]` | Two-pass vid.stab. Higher smoothing = floatier; more zoom hides edges. |
| grade.sh | `in out bright|warm|crisp|cinematic|vivid|look.cube [intensity]` | `bright` for dark interiors. Check a still first. |
| watermark.sh | `in logo.png out [tr|tl|br|bl|center] [width%=18] [opacity=0.9]` | Logo should be a transparent PNG. |
| burn_captions.sh | `in captions.ass|.srt out [fonts_dir]` | Use the `.ass` from transcribe.py for the highlighted-word style. |
| export.sh | `in out reel|youtube|whatsapp|web|gif|audio` | Final delivery. `whatsapp` = 720p small file for sending to clients. |
| thumbnail.sh | `in out.jpg [time] ["TITLE"] ["subtitle"] [font]` | Title wraps automatically. |
| contact_sheet.sh | `in out.jpg [cols=4] [rows=3]` | Grid of frames with timestamps, for QA. |
| scenes.sh | `in [threshold=0.3]` | Prints shot-change times. |
| hdr_to_sdr.sh | `in.mov out.mp4` | Run first on phone footage. Tonemaps HLG/PQ HDR to SDR; copies SDR files unchanged. |
| join.py | `out clip1 clip2 ... [--fade 0.5] [--aspect 9x16]` | Mixed sizes/fps/no-audio clips are normalized. |
| photos_to_video.py | `out p1.jpg p2.jpg ... [--aspect 9x16] [--per 3] [--fade 0.6] [--music m.mp3]` | Ken Burns slideshow. |

## Handy one-liners
```bash
# Trim (re-encode = frame accurate)
ffmpeg -ss 00:00:05 -to 00:00:20 -i in.mp4 -c:v libx264 -crf 19 -c:a aac out.mp4
# Speed up 2x (timelapse-style walkthrough), keep audio pitch
ffmpeg -i in.mp4 -filter_complex "[0:v]setpts=0.5*PTS[v];[0:a]atempo=2[a]" -map "[v]" -map "[a]" out.mp4
# Slow motion 0.5x with frame blending (smoother on 30fps footage)
ffmpeg -i in.mp4 -vf "minterpolate=fps=60,setpts=2*PTS" -an out.mp4
# Hold the last frame for 2 extra seconds (room for an end card)
ffmpeg -i in.mp4 -vf "tpad=stop_mode=clone:stop_duration=2" -af "apad=pad_dur=2" -c:v libx264 -crf 19 out.mp4
# Text overlay (simple lower third)
ffmpeg -i in.mp4 -vf "drawtext=text='3BR Villa · AED 4.2M':fontfile=/path/Font.ttf:fontsize=56:fontcolor=white:box=1:boxcolor=black@0.5:boxborderw=20:x=(w-tw)/2:y=h*0.78" out.mp4
# Replace audio with a voiceover
ffmpeg -i video.mp4 -i vo.m4a -map 0:v -map 1:a -c:v copy -c:a aac -shortest out.mp4
# Extract audio for transcription / editing
ffmpeg -i in.mp4 -vn -ac 1 -ar 16000 audio.wav
# Rotate a sideways phone video
ffmpeg -i in.mp4 -vf "transpose=1" out.mp4   # 1 = 90° clockwise, 2 = 90° counter-clockwise
# Split by scene changes
ffmpeg -i in.mp4 -f segment -segment_times "$(bash scripts/scenes.sh in.mp4 | paste -sd,)" -reset_timestamps 1 -c:v libx264 -crf 19 shot_%03d.mp4
```

## Rules of thumb
- Probe first: `ffprobe -v error -show_entries format=duration:stream=codec_type,width,height,r_frame_rate -of compact in.mp4`
- iPhone `.mov` files are often HDR (HLG/Dolby Vision): run `hdr_to_sdr.sh` first (it detects HDR itself).
- Re-encode as few times as possible: apply filters in one pass where you can.
- `-ss` before `-i` = fast seek (use for stills); after `-i` = exact (slow).
