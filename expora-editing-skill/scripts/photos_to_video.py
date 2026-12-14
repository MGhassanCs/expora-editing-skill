#!/usr/bin/env python3
"""Turn listing photos into a smooth Ken Burns slideshow video (no Remotion needed).
Alternates slow zoom-in / zoom-out with pans, crossfades between photos, optional music.

Usage: photos_to_video.py out.mp4 photo1.jpg photo2.jpg ... [--aspect 9x16] [--per 3.0] [--fade 0.6] [--music track.mp3]
Tip: put the hero shot (facade/view) first and the best interior second.
"""
import argparse, subprocess

SIZES = {"9x16": (1080, 1920), "1x1": (1080, 1080), "4x5": (1080, 1350), "16x9": (1920, 1080)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("out"); ap.add_argument("photos", nargs="+")
    ap.add_argument("--aspect", default="9x16", choices=SIZES.keys())
    ap.add_argument("--per", type=float, default=3.0, help="seconds per photo")
    ap.add_argument("--fade", type=float, default=0.6)
    ap.add_argument("--music"); ap.add_argument("--music-volume", type=float, default=0.8)
    ap.add_argument("--fps", type=int, default=30)
    a = ap.parse_args()
    W, H = SIZES[a.aspect]; fps = a.fps; n = len(a.photos)
    frames = int(round(a.per * fps))
    args = ["ffmpeg", "-y", "-v", "error"]
    for p in a.photos:
        args += ["-loop", "1", "-t", f"{a.per}", "-i", p]
    fc = []
    moves = [  # (zoom expr, x expr, y expr)
        ("1+0.12*on/{F}", "iw/2-(iw/zoom/2)", "ih/2-(ih/zoom/2)"),                 # zoom in centre
        ("1.12-0.12*on/{F}", "iw/2-(iw/zoom/2)", "ih/2-(ih/zoom/2)"),              # zoom out centre
        ("1.10", "(iw-iw/zoom)*on/{F}", "ih/2-(ih/zoom/2)"),                       # pan left->right
        ("1.10", "(iw-iw/zoom)*(1-on/{F})", "ih/2-(ih/zoom/2)"),                   # pan right->left
    ]
    for i in range(n):
        z, x, y = (m.format(F=frames) for m in moves[i % len(moves)])
        # upscale first (2x) so zoompan movement is smooth, fill the frame, then animate
        fc.append(f"[{i}:v]scale={W*2}:{H*2}:force_original_aspect_ratio=increase,crop={W*2}:{H*2},setsar=1,"
                  f"zoompan=z='{z}':x='{x}':y='{y}':d={frames}:s={W}x{H}:fps={fps},format=yuv420p,settb=AVTB[p{i}]")
    if n == 1:
        fc.append("[p0]null[v]")
    else:
        prev, off = "p0", 0.0
        for i in range(1, n):
            off += a.per - a.fade
            nxt = "v" if i == n - 1 else f"x{i}"
            fc.append(f"[{prev}][p{i}]xfade=transition=fade:duration={a.fade}:offset={off:.3f}[{nxt}]")
            prev = nxt
    total = n * a.per - (n - 1) * a.fade if n > 1 else a.per
    maps = ["-map", "[v]"]
    if a.music:
        args += ["-stream_loop", "-1", "-i", a.music]
        fc.append(f"[{n}:a]volume={a.music_volume},afade=t=in:d=0.8,afade=t=out:st={max(0, total-1.5):.2f}:d=1.5[a]")
        maps += ["-map", "[a]", "-c:a", "aac", "-b:a", "192k"]
    args += ["-filter_complex", ";".join(fc)] + maps + ["-t", f"{total:.3f}", "-c:v", "libx264", "-preset", "medium",
             "-crf", "19", "-pix_fmt", "yuv420p", "-movflags", "+faststart", a.out]
    subprocess.run(args, check=True)
    print(f"{a.out} ({total:.1f}s, {n} photos)")


if __name__ == "__main__":
    main()
