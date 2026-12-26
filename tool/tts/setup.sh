#!/usr/bin/env bash
# أدوات توليد الصوت ونماذجه في المجلد المعطى. الإصدارات مثبّتة حتى يخرج الصوت نفسه كل مرة.
set -euo pipefail
dir="$1"; mkdir -p "$dir"
pip install -q kokoro-onnx==0.6.1 onnx==1.24.0 onnxruntime==1.29.0 soxr==1.2.0 soundfile==0.14.0 sherpa-onnx==2.0.4
command -v ffmpeg >/dev/null || (sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg)
kokoro=https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0
asr=https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models
for f in kokoro-v1.0.onnx voices-v1.0.bin; do [ -f "$dir/$f" ] || curl -fsSL --retry 5 -o "$dir/$f" "$kokoro/$f"; done
[ -d "$dir/sherpa-onnx-whisper-base.en" ] || curl -fsSL --retry 5 "$asr/sherpa-onnx-whisper-base.en.tar.bz2" | tar xj -C "$dir"
