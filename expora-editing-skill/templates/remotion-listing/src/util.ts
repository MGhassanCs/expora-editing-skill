import { continueRender, delayRender, staticFile } from "remotion";
// Fonts are bundled from npm (no internet needed at render time).
import "@fontsource/montserrat/500.css";
import "@fontsource/montserrat/700.css";
import "@fontsource/montserrat/800.css";
import "@fontsource/cairo/600.css";
import "@fontsource/cairo/800.css";

// Make sure the fonts are loaded before the first frame is captured.
if (typeof document !== "undefined") {
  const h = delayRender("Loading fonts");
  Promise.all(["500 20px Montserrat", "700 20px Montserrat", "800 20px Montserrat", "600 20px Cairo", "800 20px Cairo"]
    .map((f) => document.fonts.load(f, "Aa مرحبا"))).then(() => continueRender(h), () => continueRender(h));
}

/** "photos/1.jpg" -> file in public/, "https://..." -> used as is. */
export const src = (s: string) => (/^(https?:|data:)/.test(s) ? s : staticFile(s));

export const fontStack = (font: string | undefined, rtl?: boolean) =>
  rtl ? `Cairo, ${font ?? "Montserrat"}, "Noto Sans Arabic", Arial, sans-serif`
      : `${font ?? "Montserrat"}, Cairo, "Helvetica Neue", Arial, sans-serif`;

export type Word = { text: string; start: number; end: number };

export async function loadWords(path?: string): Promise<Word[]> {
  if (!path) return [];
  const res = await fetch(src(path));
  if (!res.ok) throw new Error(`Could not load captions ${path}`);
  const j = await res.json();
  return (j.words ?? j) as Word[];
}
