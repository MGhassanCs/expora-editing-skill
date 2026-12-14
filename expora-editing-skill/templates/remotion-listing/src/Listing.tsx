import React from "react";
import {
  AbsoluteFill, Audio, Img, Sequence, interpolate, spring, useCurrentFrame, useVideoConfig, Easing,
} from "remotion";
import { Captions } from "./Captions";
import { fontStack, src, Word } from "./util";

export type ListingProps = {
  headline: string; location: string; price: string;
  specs: string[]; highlights: string[];
  photos: string[]; photoCaptions?: string[]; secondsPerPhoto?: number;
  agent: { name: string; title?: string; phone: string; photo?: string };
  brand: { primary: string; accent: string; text?: string; logo?: string; font?: string };
  cta?: string; music?: string; musicVolume?: number; voiceover?: string; captions?: string; rtl?: boolean;
  _words?: Word[];
};

export const FPS = 30;
const FADE = 12; // crossfade frames between scenes
export const timing = (p: ListingProps) => {
  const per = Math.round((p.secondsPerPhoto ?? 2.6) * FPS);
  const intro = Math.round(2.8 * FPS), specs = Math.round(3 * FPS), outro = Math.round(3.4 * FPS);
  const n = Math.max(0, p.photos.length - 1);
  return { per, intro, specs, outro, n, total: intro + n * per + specs + outro - (n + 2) * FADE };
};

/** Slow push-in / pan on a photo. */
const KenBurns: React.FC<{ s: string; dur: number; i: number; blur?: number }> = ({ s, dur, i, blur = 0 }) => {
  const f = useCurrentFrame();
  const k = interpolate(f, [0, dur], [0, 1], { extrapolateRight: "clamp" });
  const mode = i % 3;
  const scale = mode === 1 ? 1.16 - 0.12 * k : 1.04 + 0.12 * k;
  const x = mode === 2 ? interpolate(k, [0, 1], [-3, 3]) : 0;
  return (
    <AbsoluteFill style={{ overflow: "hidden" }}>
      <Img src={src(s)} style={{
        width: "100%", height: "100%", objectFit: "cover",
        transform: `scale(${scale}) translateX(${x}%)`, filter: blur ? `blur(${blur}px) brightness(.55)` : undefined,
      }} />
    </AbsoluteFill>
  );
};

const FadeIn: React.FC<{ children: React.ReactNode }> = ({ children }) => {
  const f = useCurrentFrame();
  return <AbsoluteFill style={{ opacity: interpolate(f, [0, FADE], [0, 1], { extrapolateRight: "clamp" }) }}>{children}</AbsoluteFill>;
};

const useRise = (delay: number) => {
  const f = useCurrentFrame(); const { fps } = useVideoConfig();
  const s = spring({ frame: f - delay, fps, config: { damping: 200 }, durationInFrames: 18 });
  return { opacity: s, transform: `translateY(${interpolate(s, [0, 1], [40, 0])}px)` };
};

const Logo: React.FC<{ p: ListingProps; w: number }> = ({ p, w }) =>
  p.brand.logo ? <Img src={src(p.brand.logo)} style={{ position: "absolute", top: "4.5%", left: "50%", transform: "translateX(-50%)", width: w }} /> : null;

const Intro: React.FC<{ p: ListingProps; dur: number }> = ({ p, dur }) => {
  const { width, height } = useVideoConfig(); const v = height > width; const u = Math.min(width, height) / 100;
  const a = useRise(6), b = useRise(14), c = useRise(24);
  return (
    <AbsoluteFill>
      <KenBurns s={p.photos[0]} dur={dur} i={0} />
      <AbsoluteFill style={{ background: "linear-gradient(180deg, rgba(0,0,0,.35) 0%, rgba(0,0,0,0) 30%, rgba(0,0,0,0) 45%, rgba(0,0,0,.8) 100%)" }} />
      <Logo p={p} w={u * 28} />
      <AbsoluteFill style={{ justifyContent: "flex-end", padding: `0 ${u * 7}px ${v ? height * 0.14 : u * 9}px`, direction: p.rtl ? "rtl" : "ltr" }}>
        <div style={{ ...a, color: p.brand.accent, fontWeight: 700, fontSize: u * 4.2, letterSpacing: p.rtl ? 0 : u * 0.5, textTransform: "uppercase" }}>{p.location}</div>
        <div style={{ ...b, color: p.brand.text ?? "#fff", fontWeight: 800, fontSize: u * (v ? 10 : 8), lineHeight: 1.05, margin: `${u * 1.5}px 0 ${u * 3}px` }}>{p.headline}</div>
        <div style={{ ...c, alignSelf: "flex-start", background: p.brand.accent, color: p.brand.primary, fontWeight: 800, fontSize: u * 5.2, padding: `${u * 1.4}px ${u * 3}px`, borderRadius: u * 1.2 }}>{p.price}</div>
      </AbsoluteFill>
    </AbsoluteFill>
  );
};

const PhotoScene: React.FC<{ p: ListingProps; i: number; dur: number }> = ({ p, i, dur }) => {
  const { width, height } = useVideoConfig(); const u = Math.min(width, height) / 100;
  const label = p.photoCaptions?.[i] || p.highlights[(i - 1) % Math.max(1, p.highlights.length)] || "";
  const r = useRise(FADE);
  return (
    <AbsoluteFill>
      <KenBurns s={p.photos[i]} dur={dur} i={i} />
      <AbsoluteFill style={{ background: "linear-gradient(180deg, rgba(0,0,0,0) 60%, rgba(0,0,0,.6) 100%)" }} />
      {label ? (
        <AbsoluteFill style={{ justifyContent: "flex-end", alignItems: p.rtl ? "flex-end" : "flex-start", padding: `0 ${u * 7}px ${height > width ? height * 0.14 : u * 8}px` }}>
          <div style={{ ...r, display: "flex", alignItems: "center", gap: u * 2, background: "rgba(0,0,0,.45)", backdropFilter: "blur(8px)", color: "#fff", fontWeight: 700, fontSize: u * 4.6, padding: `${u * 1.4}px ${u * 3}px`, borderRadius: u * 10, direction: p.rtl ? "rtl" : "ltr" }}>
            <span style={{ width: u * 1.6, height: u * 1.6, borderRadius: "50%", background: p.brand.accent }} />{label}
          </div>
        </AbsoluteFill>
      ) : null}
    </AbsoluteFill>
  );
};

const Specs: React.FC<{ p: ListingProps; dur: number }> = ({ p, dur }) => {
  const { width, height } = useVideoConfig(); const u = Math.min(width, height) / 100; const v = height > width;
  const f = useCurrentFrame();
  return (
    <AbsoluteFill>
      <KenBurns s={p.photos[p.photos.length - 1]} dur={dur} i={1} blur={u * 1.2} />
      <AbsoluteFill style={{ justifyContent: "center", alignItems: "center", gap: u * 4, direction: p.rtl ? "rtl" : "ltr" }}>
        <div style={{ display: "flex", flexDirection: v ? "column" : "row", gap: u * 3 }}>
          {p.specs.map((s, i) => {
            const k = spring({ frame: f - FADE - i * 5, fps: FPS, config: { damping: 200 }, durationInFrames: 16 });
            return <div key={i} style={{ opacity: k, transform: `scale(${0.9 + 0.1 * k})`, minWidth: u * 52, textAlign: "center", border: `${u * 0.35}px solid ${p.brand.accent}`, color: "#fff", fontWeight: 800, fontSize: u * 6.4, padding: `${u * 2.4}px ${u * 4}px`, borderRadius: u * 2, background: "rgba(0,0,0,.35)" }}>{s}</div>;
          })}
        </div>
        <div style={{ display: "flex", flexWrap: "wrap", justifyContent: "center", gap: u * 2, maxWidth: width * 0.86 }}>
          {p.highlights.map((h, i) => {
            const k = spring({ frame: f - FADE - (p.specs.length + i) * 5, fps: FPS, config: { damping: 200 }, durationInFrames: 16 });
            return <div key={i} style={{ opacity: k, color: p.brand.accent, fontWeight: 700, fontSize: u * 4.4 }}>{i ? "·  " : ""}{h}</div>;
          })}
        </div>
      </AbsoluteFill>
    </AbsoluteFill>
  );
};

const Outro: React.FC<{ p: ListingProps }> = ({ p }) => {
  const { width, height } = useVideoConfig(); const u = Math.min(width, height) / 100;
  const a = useRise(FADE), b = useRise(FADE + 8), c = useRise(FADE + 16);
  return (
    <AbsoluteFill style={{ background: p.brand.primary, justifyContent: "center", alignItems: "center", gap: u * 3, direction: p.rtl ? "rtl" : "ltr", textAlign: "center" }}>
      {p.agent.photo ? <Img src={src(p.agent.photo)} style={{ ...a, width: u * 34, height: u * 34, borderRadius: "50%", objectFit: "cover", border: `${u * 0.6}px solid ${p.brand.accent}` }} /> : null}
      <div style={{ ...a, color: "#fff", fontWeight: 800, fontSize: u * 7 }}>{p.agent.name}</div>
      {p.agent.title ? <div style={{ ...a, color: "rgba(255,255,255,.7)", fontWeight: 500, fontSize: u * 4 }}>{p.agent.title}</div> : null}
      <div style={{ ...b, color: p.brand.accent, fontWeight: 800, fontSize: u * 7, direction: "ltr" }}>{p.agent.phone}</div>
      {p.cta ? <div style={{ ...c, marginTop: u * 2, background: p.brand.accent, color: p.brand.primary, fontWeight: 800, fontSize: u * 5, padding: `${u * 2}px ${u * 6}px`, borderRadius: u * 10 }}>{p.cta}</div> : null}
      {p.brand.logo ? <Img src={src(p.brand.logo)} style={{ ...c, position: "absolute", bottom: "6%", width: u * 30 }} /> : null}
    </AbsoluteFill>
  );
};

export const Listing: React.FC<ListingProps> = (p) => {
  const t = timing(p);
  const { fps } = useVideoConfig();
  let at = 0; const seq: React.ReactNode[] = [];
  seq.push(<Sequence key="intro" from={0} durationInFrames={t.intro}><Intro p={p} dur={t.intro} /></Sequence>);
  at = t.intro - FADE;
  for (let i = 1; i <= t.n; i++) {
    seq.push(<Sequence key={`p${i}`} from={at} durationInFrames={t.per}><FadeIn><PhotoScene p={p} i={i} dur={t.per} /></FadeIn></Sequence>);
    at += t.per - FADE;
  }
  seq.push(<Sequence key="specs" from={at} durationInFrames={t.specs}><FadeIn><Specs p={p} dur={t.specs} /></FadeIn></Sequence>);
  at += t.specs - FADE;
  seq.push(<Sequence key="outro" from={at} durationInFrames={t.outro}><FadeIn><Outro p={p} /></FadeIn></Sequence>);
  const vol = p.musicVolume ?? 0.35;
  return (
    <AbsoluteFill style={{ backgroundColor: p.brand.primary, fontFamily: fontStack(p.brand.font, p.rtl) }}>
      {seq}
      {p.music ? <Audio src={src(p.music)} loop volume={(f) => vol * (p.voiceover ? 0.45 : 1) *
        interpolate(f, [0, fps, t.total - 2 * fps, t.total], [0, 1, 1, 0], { extrapolateLeft: "clamp", extrapolateRight: "clamp", easing: Easing.inOut(Easing.ease) })} /> : null}
      {p.voiceover ? <Sequence from={Math.round(0.3 * fps)}><Audio src={src(p.voiceover)} /></Sequence> : null}
      {p._words?.length ? <Captions words={p._words} rtl={p.rtl} offsetSec={0.3} style={{ highlight: p.brand.accent, font: p.brand.font, position: "upper", size: Math.round(Math.min(1080, 1920) * 0.062) }} /> : null}
    </AbsoluteFill>
  );
};
