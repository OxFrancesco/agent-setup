#!/bin/zsh
# usage: green-screen.sh <input video> [max frames]
# Writes "<name> - Green Screen.mp4" and "<name> - Matte.mp4" next to the input, with the source audio.
set -euo pipefail
HERE=${0:A:h}
ROOT=${GSM_HOME:-$HOME/.cache/green-screen-matte}
IN=${1:A}
MAX=${2:-}
"$HERE/setup.sh" >/dev/null

DIR=${IN:h}; NAME=${IN:t:r}
GREEN="$DIR/$NAME - Green Screen.mp4"
MATTE="$DIR/$NAME - Matte.mp4"
TMP=$(mktemp -d "${TMPDIR:-/tmp}/gsm.XXXXXX")
trap 'rm -rf "$TMP"' EXIT

SRC=$IN
ROT=$(ffprobe -v error -select_streams v:0 -show_entries stream_side_data=rotation -of csv=p=0 "$IN" | head -1)
if [ -n "$ROT" ] && [ "$ROT" != "0" ]; then
  # Phone clips store portrait as landscape plus a rotation tag; bake the rotation in so the models see an upright person.
  echo "rotation tag $ROT, re-encoding upright"
  ffmpeg -v error -y -i "$IN" -map 0:v:0 -c:v h264_videotoolbox -b:v 80M -an "$TMP/upright.mp4"
  SRC="$TMP/upright.mp4"
fi

SIZE=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 "$SRC")
MODEL="$ROOT/models/rvm_resnet50_${SIZE}_fp16.mlpackage"
if [ ! -d "$MODEL" ]; then
  echo "converting RVM ResNet50 for $SIZE (one time, a few minutes)"
  GUARD_MB=${GUARD_MB:-6144} "$HERE/guard.sh" "$ROOT/venv/bin/python" "$HERE/convert.py" \
    "$ROOT/rvm" "$ROOT/models/rvm_resnet50.pth" ${SIZE%x*} ${SIZE#*x} "$MODEL"
fi

"$HERE/guard.sh" "$ROOT/matte" "$MODEL" "$SRC" "$TMP/green.mp4" "$TMP/matte.mp4" ${MAX:+$MAX}

for PAIR in "$TMP/green.mp4|$GREEN" "$TMP/matte.mp4|$MATTE"; do
  V=${PAIR%|*}; OUT=${PAIR#*|}
  if [ -z "$MAX" ]; then
    ffmpeg -v error -y -i "$V" -i "$IN" -map 0:v -map '1:a?' -c copy -movflags +faststart "$OUT"
  else
    ffmpeg -v error -y -i "$V" -i "$IN" -map 0:v -map '1:a?' -c copy -shortest -movflags +faststart "$OUT"
  fi
done

# Decode-count the source: trimmed files can carry hidden lead-in packets that the reader skips.
frames() { ffprobe -v error -count_frames -select_streams v:0 -show_entries stream=nb_read_frames -of csv=p=0 "$1"; }
echo "source frames $(frames "$SRC"), green $(frames "$GREEN"), matte $(frames "$MATTE")"
echo "$GREEN"
echo "$MATTE"
