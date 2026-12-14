#!/usr/bin/env python3
"""Join clips (intro + body + outro, or several shots) into one video, with optional crossfades.
All clips are scaled/padded to the first clip's size (or --aspect) and 30fps; missing audio is filled with silence.

Usage: join.py out.mp4 clip1.mp4 clip2.mp4 [...] [--fade 0.5] [--aspect 9x16]
"""
import argparse, json, subprocess

SIZES = {"9x16": (1080, 1920), "1x1": (1080, 1080), "4x5": (1080, 1350), "16x9": (1920, 1080)}


def probe(p):
    j = json.loads(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration:stream=codec_type,width,height",
                                   "-of", "json", p], capture_output=True, text=True, check=True).stdout)
    v = next(s for s in j["streams"] if s["codec_type"] == "video")
    return float(j["format"]["duration"]), v["width"], v["height"], any(s["codec_type"] == "audio" for s in j["streams"])


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out"); ap.add_argument("clips", nargs="+")
    ap.add_argument("--fade", type=float, default=0.0, help="crossfade seconds (0 = hard cut)")
    ap.add_argument("--aspect", choices=SIZES.keys())
    a = ap.parse_args()
    info = [probe(c) for c in a.clips]
    W, H = SIZES[a.aspect] if a.aspect else (info[0][1] // 2 * 2, info[0][2] // 2 * 2)
    args, fc = ["ffmpeg", "-y", "-v", "error"], []
    for c in a.clips:
        args += ["-i", c]
    for i, (d, _, _, has_a) in enumerate(info):
        fc.append(f"[{i}:v]scale={W}:{H}:force_original_aspect_ratio=decrease,pad={W}:{H}:(ow-iw)/2:(oh-ih)/2,setsar=1,fps=30,format=yuv420p,settb=AVTB[v{i}]")
        if has_a:
            fc.append(f"[{i}:a]aformat=sample_rates=48000:channel_layouts=stereo,asetpts=PTS-STARTPTS[a{i}]")
        else:
            fc.append(f"anullsrc=r=48000:cl=stereo,atrim=0:{d:.3f}[a{i}]")
    n = len(a.clips)
    if a.fade <= 0 or n == 1:
        fc.append("".join(f"[v{i}][a{i}]" for i in range(n)) + f"concat=n={n}:v=1:a=1[v][a]")
    else:
        f, off, pv, pa = a.fade, 0.0, "v0", "a0"
        for i in range(1, n):
            off += info[i - 1][0] - f
            nv, na = ("v" if i == n - 1 else f"vx{i}"), ("a" if i == n - 1 else f"ax{i}")
            fc.append(f"[{pv}][v{i}]xfade=transition=fade:duration={f}:offset={off:.3f}[{nv}]")
            fc.append(f"[{pa}][a{i}]acrossfade=d={f}[{na}]")
            pv, pa = nv, na
    args += ["-filter_complex", ";".join(fc), "-map", "[v]", "-map", "[a]", "-c:v", "libx264", "-preset", "medium",
             "-crf", "19", "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k", "-movflags", "+faststart", a.out]
    subprocess.run(args, check=True)
    print(a.out)


if __name__ == "__main__":
    main()
