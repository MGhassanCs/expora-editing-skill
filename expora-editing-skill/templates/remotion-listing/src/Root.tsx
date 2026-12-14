import React from "react";
import { Composition } from "remotion";
import { getVideoMetadata } from "@remotion/media-utils";
import { Listing, ListingProps, timing, FPS } from "./Listing";
import { CaptionedVideo, CaptionedProps } from "./CaptionedVideo";
import { loadWords, src } from "./util";
import listing from "../listing.json";
import captioned from "../captioned.json";

const listingMeta = async ({ props }: { props: ListingProps }) => {
  const _words = props.captions ? await loadWords(props.captions) : [];
  return { durationInFrames: timing(props).total, props: { ...props, _words } };
};

export const RemotionRoot: React.FC = () => (
  <>
    <Composition id="Listing" component={Listing} fps={FPS} width={1080} height={1920} durationInFrames={300}
      defaultProps={listing as ListingProps} calculateMetadata={listingMeta} />
    <Composition id="ListingSquare" component={Listing} fps={FPS} width={1080} height={1080} durationInFrames={300}
      defaultProps={listing as ListingProps} calculateMetadata={listingMeta} />
    <Composition id="ListingLandscape" component={Listing} fps={FPS} width={1920} height={1080} durationInFrames={300}
      defaultProps={listing as ListingProps} calculateMetadata={listingMeta} />
    <Composition id="CaptionedVideo" component={CaptionedVideo} fps={FPS} width={1080} height={1920} durationInFrames={300}
      defaultProps={captioned as CaptionedProps}
      calculateMetadata={async ({ props }) => {
        const m = await getVideoMetadata(src(props.video));
        const even = (n: number) => Math.round(n / 2) * 2;
        return { durationInFrames: Math.ceil(m.durationInSeconds * FPS), width: even(m.width), height: even(m.height),
                 props: { ...props, _words: await loadWords(props.captions) } };
      }} />
  </>
);
