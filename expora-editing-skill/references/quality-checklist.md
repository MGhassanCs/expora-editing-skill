# Quality checklist (run before delivering)

```bash
ffprobe -v error -show_entries format=duration,size:stream=codec_name,width,height,r_frame_rate,pix_fmt -of compact final.mp4
ffmpeg -i final.mp4 -af ebur128=framelog=quiet -f null - 2>&1 | grep -A2 "Integrated loudness"
bash "$SK/scripts/contact_sheet.sh" final.mp4 qa.jpg 4 3     # then look at qa.jpg
```

Check:
- [ ] Right aspect and resolution (reel 1080×1920, square 1080×1080, landscape 1920×1080), `yuv420p`, h264 + aac.
- [ ] Loudness about -14 LUFS for social (-16 web), no clipping, music not louder than the voice.
- [ ] First frame is a strong image (not black, not a blink) since it becomes the default cover on some platforms.
- [ ] No text in the outer ~10% top/bottom of reels, where platform UI (username, caption, buttons) covers it.
- [ ] Captions proofread: names, communities, numbers, phone. Arabic shows connected letters, right-to-left.
- [ ] Price, specs, phone exactly as the agent gave them.
- [ ] No AI-altered property features unless requested and labelled.
- [ ] Length fits the platform and the agent's brief: keep listing reels tight (cut anything that doesn't show the property or the offer).
- [ ] File size reasonable: use `export.sh whatsapp` for sending to clients.
