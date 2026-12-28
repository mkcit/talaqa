#!/usr/bin/env bash
# أدوات توليد الصوت ونماذجه في المجلد المعطى. الإصدارات مثبّتة حتى يخرج الصوت نفسه كل مرة.
set -euo pipefail
dir="$1"; mkdir -p "$dir"
pip install -q kokoro-onnx==0.6.1 onnx==1.24.0 onnxruntime==1.29.0 soxr==1.2.0 soundfile==0.14.0 sherpa-onnx==2.0.4 misaki==0.7.4 num2words==0.5.14 spacy==3.8.21
pip install -q https://github.com/explosion/spacy-models/releases/download/en_core_web_sm-3.8.0/en_core_web_sm-3.8.0-py3-none-any.whl
command -v ffmpeg >/dev/null || (sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg)
kokoro=https://github.com/thewh1teagle/kokoro-onnx/releases/download/model-files-v1.0
asr=https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models
for f in kokoro-v1.0.onnx voices-v1.0.bin; do [ -f "$dir/$f" ] || curl -fsSL --retry 5 -o "$dir/$f" "$kokoro/$f"; done
listener=sherpa-onnx-nemo-parakeet-tdt-0.6b-v2-int8
[ -d "$dir/$listener" ] || curl -fsSL --retry 5 "$asr/$listener.tar.bz2" | tar xj -C "$dir"
