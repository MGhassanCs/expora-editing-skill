import React from "react";
import { AbsoluteFill, Img, OffthreadVideo } from "remotion";
import { Captions, CaptionStyle } from "./Captions";
import { src, Word } from "./util";

export type CaptionedProps = {
  video: string; captions: string; style?: CaptionStyle; logo?: string; rtl?: boolean;
  _words?: Word[];
};

/** Any talking-head clip + animated word-by-word captions (+ optional logo). Size/length come from the clip. */
export const CaptionedVideo: React.FC<CaptionedProps> = ({ video, style, logo, rtl, _words = [] }) => (
  <AbsoluteFill style={{ backgroundColor: "black" }}>
    <OffthreadVideo src={src(video)} style={{ width: "100%", height: "100%", objectFit: "cover" }} />
    <Captions words={_words} style={style} rtl={rtl} />
    {logo ? <Img src={src(logo)} style={{ position: "absolute", top: "4%", right: "5%", width: "18%" }} /> : null}
  </AbsoluteFill>
);
