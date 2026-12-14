#!/usr/bin/env bash
# Add background music that automatically dips under the voice (sidechain ducking), loops to length, fades out.
# Usage: duck_music.sh video.mp4 music.mp3 out.mp4 [music_volume=0.30] [fade_out_s=2]
# Use only music the team is licensed to use.
source "$(dirname "$0")/_common.sh"
[ $# -ge 3 ] || die "usage: duck_music.sh video music out [vol] [fade]"
V=$1 MU=$2 OUT=$3 VOL=${4:-0.30} FO=${5:-2}
D=$(dur "$V"); ST=$(awk -v d="$D" -v f="$FO" 'BEGIN{s=d-f; if(s<0)s=0; print s}')
if has_audio "$V"; then
  FC="[1:a]volume=$VOL,afade=t=in:d=1,afade=t=out:st=$ST:d=$FO[m];[0:a]asplit=2[v1][v2];[m][v1]sidechaincompress=threshold=0.02:ratio=10:attack=15:release=350[md];[v2][md]amix=inputs=2:duration=first:normalize=0,alimiter=limit=0.95[a]"
else
  FC="[1:a]volume=$VOL,afade=t=in:d=1,afade=t=out:st=$ST:d=$FO,alimiter=limit=0.95[a]"
fi
ffmpeg -y -v error -i "$V" -stream_loop -1 -i "$MU" -filter_complex "$FC" -map 0:v -map "[a]" -c:v copy "${ENC_A[@]}" -t "$D" "${ENC_WEB[@]}" "$OUT"
echo "$OUT"
