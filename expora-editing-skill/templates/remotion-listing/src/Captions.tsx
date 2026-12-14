import React from "react";
import { AbsoluteFill, interpolate, spring, useCurrentFrame, useVideoConfig } from "remotion";
import { fontStack, Word } from "./util";

export type CaptionStyle = {
  font?: string; size?: number; color?: string; highlight?: string;
  position?: "bottom" | "middle" | "top" | "upper"; wordsPerPage?: number;
};

/** Pages of a few words; the word being spoken pops and takes the highlight colour. */
export const Captions: React.FC<{ words: Word[]; style?: CaptionStyle; rtl?: boolean; offsetSec?: number }> = ({
  words, style = {}, rtl, offsetSec = 0,
}) => {
  const frame = useCurrentFrame();
  const { fps, width, height } = useVideoConfig();
  const t = frame / fps - offsetSec;
  const per = style.wordsPerPage ?? 4;
  if (!words.length) return null;

  // build pages: break on count, punctuation, or pauses > 0.6s
  const pages: Word[][] = [];
  let cur: Word[] = [];
  words.forEach((w, i) => {
    if (cur.length && (cur.length >= per || w.start - cur[cur.length - 1].end > 0.6)) { pages.push(cur); cur = []; }
    cur.push(w);
    if (/[.!?؟]$/.test(w.text) && i < words.length - 1) { pages.push(cur); cur = []; }
  });
  if (cur.length) pages.push(cur);

  const page = pages.find((p, i) => t >= p[0].start - 0.05 && t < (pages[i + 1]?.[0].start ?? p[p.length - 1].end + 0.4));
  if (!page) return null;

  const size = style.size ?? Math.round(Math.min(width, height) * 0.072);
  const pos = style.position ?? "bottom";
  const top = pos === "top" ? height * 0.1 : pos === "upper" ? height * 0.17 : pos === "middle" ? height * 0.45 : height * 0.7;
  const enter = spring({ frame: Math.round((t - page[0].start) * fps), fps, config: { damping: 200 }, durationInFrames: 6 });

  return (
    <AbsoluteFill style={{ top, height: "auto", alignItems: "center" }}>
      <div style={{
        display: "flex", flexWrap: "wrap", justifyContent: "center", columnGap: size * 0.38, rowGap: size * 0.08, maxWidth: width * 0.86,
        direction: rtl ? "rtl" : "ltr", fontFamily: fontStack(style.font, rtl), fontWeight: 800, fontSize: size,
        lineHeight: 1.15, textTransform: rtl ? "none" : "uppercase", opacity: enter,
        transform: `translateY(${interpolate(enter, [0, 1], [20, 0])}px)`,
      }}>
        {page.map((w, i) => {
          const active = t >= w.start && t < (page[i + 1]?.start ?? w.end + 0.3);
          const pop = active ? spring({ frame: Math.round((t - w.start) * fps), fps, durationInFrames: 5, config: { damping: 12 } }) : 0;
          return (
            <span key={i} style={{
              color: active ? style.highlight ?? "#C9A227" : style.color ?? "#fff",
              transform: `scale(${1 + 0.07 * pop})`, display: "inline-block",
              textShadow: "0 4px 18px rgba(0,0,0,.55), 0 0 3px rgba(0,0,0,.9)",
            }}>{w.text}</span>
          );
        })}
      </div>
    </AbsoluteFill>
  );
};
