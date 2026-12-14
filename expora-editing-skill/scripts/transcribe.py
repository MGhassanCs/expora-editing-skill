#!/usr/bin/env python3
"""Transcribe a video/audio file with Whisper (faster-whisper) and write caption files.

Outputs next to --out prefix:
  <prefix>.srt          standard subtitles (short, reel-friendly lines)
  <prefix>.vtt          web subtitles
  <prefix>.words.json   every word with start/end (for Remotion captions)
  <prefix>.ass          styled captions with the active word highlighted (for burn_captions.sh)
  <prefix>.txt          plain transcript

Usage:
  python3 transcribe.py input.mp4 --out out/captions [--language en|ar|auto]
         [--model small] [--max-chars 28] [--max-words 5]
         [--font "DejaVu Sans"] [--size 64] [--color FFFFFF] [--highlight 00C2FF]
         [--position bottom|middle] [--width 1080 --height 1920]
"""
import argparse, json, os, re, subprocess, sys


def ts_srt(t):
    ms = int(round(t * 1000)); h, ms = divmod(ms, 3600000); m, ms = divmod(ms, 60000); s, ms = divmod(ms, 1000)
    return f"{h:02}:{m:02}:{s:02},{ms:03}"


def ts_vtt(t):
    return ts_srt(t).replace(",", ".")


def ts_ass(t):
    cs = int(round(t * 100)); h, cs = divmod(cs, 360000); m, cs = divmod(cs, 6000); s, cs = divmod(cs, 100)
    return f"{h}:{m:02}:{s:02}.{cs:02}"


def ass_color(hex_rgb):
    """RRGGBB -> &H00BBGGRR (ASS uses BGR)."""
    h = hex_rgb.lstrip("#")
    return f"&H00{h[4:6]}{h[2:4]}{h[0:2]}".upper()


def ass_escape(text):
    return text.replace("\\", "\\\\").replace("{", "(").replace("}", ")")


def is_rtl(text):
    return bool(re.search(r"[֐-ࣿיִ-﻿]", text))


def load_audio(src):
    """Decode with ffmpeg to 16 kHz mono float32 (avoids PyAV version clashes)."""
    import numpy as np
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-vn", "-ac", "1", "-ar", "16000", "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, dtype=np.float32).copy()


def transcribe(path, model_name, language):
    try:
        from faster_whisper import WhisperModel
    except ImportError:
        sys.exit("faster-whisper is not installed. Run scripts/setup.sh first (or: pip install faster-whisper).")
    model = WhisperModel(model_name, device="auto", compute_type="int8")
    segments, info = model.transcribe(path, language=None if language == "auto" else language,
                                      word_timestamps=True, vad_filter=True)
    words = []
    for seg in segments:
        for w in seg.words or []:
            txt = w.word.strip()
            if not txt:
                continue
            # pieces with no leading space ("-bedroom", "'s", ",") belong to the previous word
            if words and not w.word.startswith(" ") and (w.word[0] in "-'’.,!?%" or not txt[0].isalnum()):
                words[-1]["text"] += txt; words[-1]["end"] = round(w.end, 3)
            else:
                words.append({"text": txt, "start": round(w.start, 3), "end": round(w.end, 3)})
    return words, info.language


def chunk(words, max_chars, max_words, max_gap=0.6):
    """Group words into short caption lines; break on punctuation, pauses, length."""
    lines, cur = [], []
    for w in words:
        if cur:
            joined = " ".join(x["text"] for x in cur + [w])
            gap = w["start"] - cur[-1]["end"]
            if len(joined) > max_chars or len(cur) >= max_words or gap > max_gap:
                lines.append(cur); cur = []
        cur.append(w)
        if re.search(r"[.!?؟،,]$", w["text"]) and len(cur) >= 2:
            lines.append(cur); cur = []
    if cur:
        lines.append(cur)
    return lines


def main():
    p = argparse.ArgumentParser()
    p.add_argument("input")
    p.add_argument("--out", required=True, help="output path prefix, e.g. out/captions")
    p.add_argument("--language", default="auto")
    p.add_argument("--model", default=None, help="tiny|base|small|medium|large-v3 (default: small for English, medium for Arabic/auto)")
    p.add_argument("--max-chars", type=int, default=28)
    p.add_argument("--max-words", type=int, default=5)
    p.add_argument("--font", default=None)
    p.add_argument("--size", type=int, default=None)
    p.add_argument("--color", default="FFFFFF")
    p.add_argument("--highlight", default="00C2FF")
    p.add_argument("--outline", default="000000")
    p.add_argument("--position", default="bottom", choices=["bottom", "middle"])
    p.add_argument("--width", type=int, default=1080)
    p.add_argument("--height", type=int, default=1920)
    a = p.parse_args()

    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    model = a.model or ("small" if a.language == "en" else "medium")
    words, lang = transcribe(load_audio(a.input), model, a.language)
    if not words:
        sys.exit("No speech detected.")

    lines = chunk(words, a.max_chars, a.max_words)
    rtl = lang == "ar" or is_rtl(" ".join(w["text"] for w in words[:20]))
    font = a.font or ("Noto Sans Arabic" if rtl else "DejaVu Sans")
    size = a.size or max(36, a.height // 28)

    with open(a.out + ".words.json", "w", encoding="utf-8") as f:
        json.dump({"language": lang, "words": words}, f, ensure_ascii=False, indent=1)
    with open(a.out + ".txt", "w", encoding="utf-8") as f:
        f.write(" ".join(w["text"] for w in words) + "\n")
    with open(a.out + ".srt", "w", encoding="utf-8") as f:
        for i, ln in enumerate(lines, 1):
            f.write(f"{i}\n{ts_srt(ln[0]['start'])} --> {ts_srt(ln[-1]['end'])}\n{' '.join(w['text'] for w in ln)}\n\n")
    with open(a.out + ".vtt", "w", encoding="utf-8") as f:
        f.write("WEBVTT\n\n")
        for ln in lines:
            f.write(f"{ts_vtt(ln[0]['start'])} --> {ts_vtt(ln[-1]['end'])}\n{' '.join(w['text'] for w in ln)}\n\n")

    # ASS with active-word highlight: one event per word, whole line shown, current word coloured.
    align = 2 if a.position == "bottom" else 5
    margin_v = int(a.height * 0.16) if a.position == "bottom" else 0
    hdr = f"""[Script Info]
ScriptType: v4.00+
PlayResX: {a.width}
PlayResY: {a.height}
WrapStyle: 0
ScaledBorderAndShadow: yes

[V4+ Styles]
Format: Name, Fontname, Fontsize, PrimaryColour, SecondaryColour, OutlineColour, BackColour, Bold, Italic, Underline, StrikeOut, ScaleX, ScaleY, Spacing, Angle, BorderStyle, Outline, Shadow, Alignment, MarginL, MarginR, MarginV, Encoding
Style: Cap,{font},{size},{ass_color(a.color)},{ass_color(a.highlight)},{ass_color(a.outline)},&H80000000,-1,0,0,0,100,100,0,0,1,{max(3, size // 12)},2,{align},60,60,{margin_v},1

[Events]
Format: Layer, Start, End, Style, Name, MarginL, MarginR, MarginV, Effect, Text
"""
    hi = ass_color(a.highlight)
    with open(a.out + ".ass", "w", encoding="utf-8") as f:
        f.write(hdr)
        for ln in lines:
            for i, w in enumerate(ln):
                start = w["start"]
                end = ln[i + 1]["start"] if i + 1 < len(ln) else ln[-1]["end"]
                parts = []
                for j, x in enumerate(ln):
                    t = ass_escape(x["text"])
                    parts.append(f"{{\\c{hi}\\fscx108\\fscy108}}{t}{{\\r}}" if j == i else t)
                f.write(f"Dialogue: 0,{ts_ass(start)},{ts_ass(end)},Cap,,0,0,0,,{' '.join(parts)}\n")

    print(json.dumps({"language": lang, "words": len(words), "lines": len(lines), "font": font,
                      "files": [a.out + e for e in (".srt", ".vtt", ".ass", ".words.json", ".txt")]}, ensure_ascii=False))


if __name__ == "__main__":
    main()
