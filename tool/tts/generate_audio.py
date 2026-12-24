"""يولّد المقاطع الصوتية الجاهزة للمحتوى بالصوت العصبي Kokoro (رخصة Apache 2.0)،
بسرعة كل مرحلة وصمتها كما في assets/config/speech.profiles.json، وبنسختين:
عادية و«ببطء».

الاستعمال من جذر المشروع:
  (cd packages/session_engine && dart run tool/speech_catalog.dart ../..) > /tmp/catalog.json
  python3 tool/tts/generate_audio.py /tmp/catalog.json <مجلد النموذج> assets/audio

مجلد النموذج فيه kokoro-v1.0.onnx و voices-v1.0.bin من:
  https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0

كيف نصيب السرعة: نقيس سرعة كل صوت مرة واحدة على فقرة معايرة (calibration.json)،
ثم نولّد بمعامل = الهدف ÷ سرعة الصوت، ونقيس الناتج (بعد قصّ الصمت في الطرفين)،
ونصحّح مرة إن ابتعد أكثر من 4٪. السرعة المقيسة تُحفظ في الفهرس ويختبرها
test/speech_clips_test.dart. الملف الموجود لا يُعاد توليده، واليتيم يُحذف.
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile

import numpy as np
import soundfile as sf
from kokoro_onnx import Kokoro

SR = 24000
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
CALIBRATION_TEXT = (
    "My name is Sami, and I live in a small flat near the market. Every morning I walk to work "
    "with my neighbour. We talk about the weather, our families and the news. In the evening I "
    "cook dinner, read a little and call my brother. On Fridays we visit our parents together."
)
MEASURE_MIN_WORDS = 8  # الجمل الأقصر لا تُقاس سرعتها بثقة
KOKORO_MIN_SPEED = 0.68  # أبطأ من هذا يفقد النموذج طبيعيته
KOKORO_MAX_SPEED = 1.15


def words(text):
    return len(re.findall(r"[A-Za-z0-9']+", text))


def trim(samples, threshold=0.01, margin=int(0.04 * SR)):
    loud = np.nonzero(np.abs(samples) > threshold)[0]
    if len(loud) == 0:
        return samples[:0]
    return samples[max(0, loud[0] - margin): loud[-1] + margin]


def main(catalog_path, model_dir, out_dir):
    voices = json.load(open(os.path.join(HERE, "voices.json"), encoding="utf-8"))
    profiles = json.load(open(os.path.join(ROOT, "assets/config/speech.profiles.json"), encoding="utf-8"))
    catalog = json.load(open(catalog_path, encoding="utf-8"))
    kokoro = Kokoro(os.path.join(model_dir, "kokoro-v1.0.onnx"), os.path.join(model_dir, "voices-v1.0.bin"))
    cal_path = os.path.join(HERE, "calibration.json")
    calibration = json.load(open(cal_path)) if os.path.exists(cal_path) else {}

    def voice_of(speaker):
        return voices["speakers"].get(speaker, voices["narrator"]) if speaker else voices["narrator"]

    cache = {}

    def synth(text, voice, speed):
        k = (text, voice, round(speed, 3))
        if k not in cache:
            samples, sr = kokoro.create(text, voice=voice, speed=float(speed), lang=voices["lang"])
            assert sr == SR
            cache[k] = trim(samples.astype(np.float32))
        return cache[k]

    def base_wpm(voice):
        key = f'{voices["engine"]}|{voice}'
        if key not in calibration:
            s = synth(CALIBRATION_TEXT, voice, 1.0)
            calibration[key] = round(words(CALIBRATION_TEXT) * 60 / (len(s) / SR), 1)
            json.dump(calibration, open(cal_path, "w"), indent=1, sort_keys=True)
        return calibration[key]

    def line_at(text, voice, target_wpm):
        # بالسرعة الطبيعية للنموذج فقط: لا تمطيط ولا وقفات داخل الجملة (كلاهما كسر الصوت).
        # الجملة الطويلة تُقاس وتُعدَّل سرعتها مرتين أو ثلاثاً، والقصيرة تُقدَّر من معايرة الصوت.
        speed = min(KOKORO_MAX_SPEED, max(KOKORO_MIN_SPEED, target_wpm / base_wpm(voice)))
        s = synth(text, voice, speed)
        n = words(text)
        if n < MEASURE_MIN_WORDS:
            return s
        for _ in range(3):
            got = n * 60 / (len(s) / SR)
            if abs(got - target_wpm) <= target_wpm * 0.03:
                break
            nxt = min(KOKORO_MAX_SPEED, max(KOKORO_MIN_SPEED, speed * target_wpm / got))
            if abs(nxt - speed) < 0.01:
                break
            speed = nxt
            s = synth(text, voice, speed)
        return s

    items, measured, kept = {}, {}, set()
    unit = None
    for i, item in enumerate(catalog, 1):
        # المقاطع تُعاد في النص الكامل للوحدة نفسها فقط: نفرّغ الذاكرة عند كل وحدة جديدة.
        if item["unitId"] != unit:
            unit = item["unitId"]
            cache.clear()
        prof = profiles["stages"][item["stageCode"]]
        lines = item["lines"]
        entry, wpm = {}, {}
        for variant, target in (("normal", prof["wpm"]), ("slow", prof["slowWpm"])):
            sig = "\n".join([voices["engine"], "natural-v2", item["stageCode"], variant, json.dumps(prof, sort_keys=True)]
                            + [f'{voice_of(l["speaker"])}|{l["text"]}' for l in lines])
            rel = f'{item["unitId"]}/{hashlib.sha1(sig.encode()).hexdigest()[:16]}.mp3'
            path = os.path.join(out_dir, rel)
            kept.add(os.path.normpath(path))
            entry[variant] = rel
            # القياسات خارج مجلد الأصول حتى لا تُضمَّن في التطبيق.
            meta = os.path.join(HERE, "measure", rel + ".json")
            os.makedirs(os.path.dirname(meta), exist_ok=True)
            if not (os.path.exists(path) and os.path.exists(meta)):
                parts, speech_sec, prev = [], 0.0, None
                for l in lines:
                    if prev is not None:
                        gap = prof["pauseSameSec"] if l["speaker"] == prev else prof["pauseChangeSec"]
                        parts.append(np.zeros(int(gap * SR), dtype=np.float32))
                    s = line_at(l["text"], voice_of(l["speaker"]), target)
                    speech_sec += len(s) / SR
                    parts.append(s)
                    prev = l["speaker"]
                pad = np.zeros(int(0.15 * SR), dtype=np.float32)
                audio = np.concatenate([pad, *parts, pad])
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
                    sf.write(tmp.name, audio, SR)
                    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp.name, "-ac", "1",
                                    "-b:a", voices["mp3Bitrate"], path], check=True)
                n = sum(words(l["text"]) for l in lines)
                json.dump({"words": n, "speechSec": round(speech_sec, 2)}, open(meta, "w"))
                print(f"{i}/{len(catalog)} {item['kind']} {variant}: {lines[0]['text'][:45]}", flush=True)
            kept.add(os.path.normpath(meta))
            m = json.load(open(meta))
            if m["words"] >= MEASURE_MIN_WORDS:
                wpm[variant] = round(m["words"] * 60 / m["speechSec"], 1)
        items[item["key"]] = entry
        if wpm:
            measured[item["key"]] = {"stage": item["stageCode"], **wpm}
        # مفتاح بلا متكلم لجمل الحوار، لمن يطلب الجملة دون أن يعرف قائلها.
        if item["kind"] == "segment":
            items.setdefault(re.sub(r"\s+", " ", lines[0]["text"].strip()), entry)

    if os.environ.get("TTS_PARTIAL") == "1":
        # عامل من عدة عمال على أجزاء الفهرس: لا حذف ولا بيان، يكتبهما تشغيل أخير على الفهرس كاملاً.
        print("partial run done:", len(items), "keys")
        return
    for d in (out_dir, os.path.join(HERE, "measure")):
        for root, _, files in os.walk(d):
            for f in files:
                p = os.path.normpath(os.path.join(root, f))
                if (f.endswith(".mp3") or f.endswith(".mp3.json")) and p not in kept:
                    os.remove(p)
    # حزمة صوت لكل مرحلة تُنزَّل عند اختيارها: حجمها وعدد ملفاتها وبصمتها (لمعرفة الحزمة القديمة).
    packs = {}
    for p in sorted(x for x in kept if x.endswith(".mp3") and not x.startswith(os.path.join(HERE, "measure"))):
        rel = os.path.relpath(p, out_dir)
        sid = rel.split(".u", 1)[0]
        pk = packs.setdefault(sid, {"files": 0, "bytes": 0, "sig": hashlib.sha1()})
        pk["files"] += 1
        pk["bytes"] += os.path.getsize(p)
        pk["sig"].update(rel.encode())
    for pk in packs.values():
        pk["version"] = pk.pop("sig").hexdigest()[:12]
    manifest = {"engine": voices["engine"], "packs": packs, "items": dict(sorted(items.items())),
                "measuredWpm": dict(sorted(measured.items()))}
    with open(os.path.join(out_dir, "manifest.json"), "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    print("manifest:", len(items), "keys,", len(measured), "measured")


if __name__ == "__main__":
    main(*sys.argv[1:4])
