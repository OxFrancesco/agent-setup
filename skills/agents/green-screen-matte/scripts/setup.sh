#!/bin/zsh
# One-time setup: RVM source and weights, a conversion venv, and the compiled Swift binary.
# Everything lives in $GSM_HOME (default ~/.cache/green-screen-matte). Safe to re-run; finished steps are skipped.
set -euo pipefail
HERE=${0:A:h}
ROOT=${GSM_HOME:-$HOME/.cache/green-screen-matte}
mkdir -p "$ROOT/models"

if [ ! -d "$ROOT/rvm" ]; then
  git clone --depth 1 https://github.com/PeterL1n/RobustVideoMatting.git "$ROOT/rvm"
fi
if [ ! -s "$ROOT/models/rvm_resnet50.pth" ]; then
  curl -fL -o "$ROOT/models/rvm_resnet50.pth.part" \
    https://github.com/PeterL1n/RobustVideoMatting/releases/download/v1.0.0/rvm_resnet50.pth
  mv "$ROOT/models/rvm_resnet50.pth.part" "$ROOT/models/rvm_resnet50.pth"
fi
if [ ! -x "$ROOT/venv/bin/python" ]; then
  # coremltools 9.0 traces reliably with torch 2.5.1; newer torch versions are not supported by it.
  uv venv --python 3.12 "$ROOT/venv"
  uv pip install --python "$ROOT/venv/bin/python" torch==2.5.1 torchvision==0.20.1 coremltools==9.0
fi
if [ ! -x "$ROOT/matte" ] || [ "$HERE/matte.swift" -nt "$ROOT/matte" ]; then
  swiftc -O "$HERE/matte.swift" -o "$ROOT/matte"
fi
echo "ready: $ROOT"
