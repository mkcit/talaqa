"""يولّد المقاطع الصوتية الجاهزة للمحتوى بالصوت العصبي Kokoro (رخصة Apache 2.0)،
بسرعة كل مرحلة وصمتها كما في assets/config/speech.profiles.json، وبنسختين: عادية و«ببطء».

الاستعمال من جذر المشروع:
  (cd packages/session_engine && dart run tool/speech_catalog.dart ../..) > /tmp/catalog.json
  python3 tool/tts/generate_audio.py /tmp/catalog.json <مجلد النموذج> assets/audio

مجلد النموذج فيه kokoro-v1.0.onnx و voices-v1.0.bin من:
  https://github.com/thewh1teagle/kokoro-onnx/releases/tag/model-files-v1.0
والفحص (TTS_CHECK=مجلد النموذج) يستعمل sherpa-onnx-nemo-parakeet-tdt-0.6b-v2-int8 من:
  https://github.com/k2-fsa/sherpa-onnx/releases/tag/asr-models

كل جملة تُولَّد بسرعة المرحلة، ثم يستمع إليها الفاحص (check.py). إن لم يسمعها مطابقة تماماً تُجرَّب نهاية
أقصر أو أطول وسرعة أعلى قليلاً، ثم صوت آخر من النوع نفسه إن رُفضت، ويُختار الأفضل. المرفوض يُكتب في TTS_REPORT.
التوليد الكامل يعمل على خوادم GitHub بالتوازي: .github/workflows/audio.yml.
الملف الموجود لا يُعاد توليده، واليتيم يُحذف.
"""
import hashlib
import json
import os
import re
import subprocess
import sys
import tempfile
import zlib

import numpy as np
import soundfile as sf

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
from engine import ENDINGS, SR, Engine  # noqa: E402

CALIBRATION_TEXT = (
    "My name is Sami, and I live in a small flat near the market. Every morning I walk to work "
    "with my neighbour. We talk about the weather, our families and the news. In the evening I "
    "cook dinner, read a little and call my brother. On Fridays we visit our parents together."
)
OTHER_ENDINGS = [(3.0, 1.6, 1.4), (1.5, 1.0, 1.0)]  # أقصر ثم أطول من نهاية المحرك المعتادة
ALONE_MAX_WORDS = 2  # كلمة أو كلمتان وحدهما: النموذج أضعف فيهما، فتُجرَّب طرائق أكثر
MEASURE_MIN_WORDS = 8  # الجمل الأقصر لا تُقاس سرعتها بثقة


def words(text):
    return len(re.findall(r"[A-Za-z0-9']+", text))


def pick_voice(cfg, item, line):
    """اسم صوت السطر: صوت الشخصية في الحوار، وإلا بالتناوب. الاختيار ثابت للنص نفسه في كل توليد."""
    kind, key = item["kind"], item["key"]
    turn = lambda name: cfg["rotations"][name][zlib.crc32(key.encode()) % len(cfg["rotations"][name])]
    if kind.startswith("kids_"):
        return turn(kind)
    if kind != "prompt" and line["speaker"]:
        return cfg["speakers"][line["speaker"]]
    young = kind in ("chunk", "example") and item["stageCode"] in cfg["youngStages"]
    if young and not re.search(cfg["notForChildren"], line["text"], re.I):
        return turn("young")
    return turn("adult")


# عند رفض الفاحص: أصوات من النوع نفسه، وصوت الطفل يخلفه الطفل الآخر ثم المرأة.
FALLBACK = {
    "girl": ["boy", "woman"], "boy": ["girl", "woman"], "grandma": ["woman2"], "grandpa": ["man"],
    **{f"woman{n}": ["woman"] for n in ("2", "3", "4", "5", "6")}, "woman": ["woman2"],
    "man": ["man3"], "man2": ["man4"], "man3": ["man"], "man4": ["man3"], "man5": ["man"],
}


def main(catalog_path, model_dir, out_dir):
    cfg = json.load(open(os.path.join(HERE, "voices.json"), encoding="utf-8"))
    profiles = json.load(open(os.path.join(ROOT, "assets/config/speech.profiles.json"), encoding="utf-8"))
    catalog = json.load(open(catalog_path, encoding="utf-8"))
    cal_path = os.path.join(HERE, "calibration.json")
    calibration = json.load(open(cal_path)) if os.path.exists(cal_path) else {}
    report, tools = [], {}

    def engine():
        if "engine" not in tools:
            tools["engine"] = Engine(model_dir, cfg["lang"])
            if os.environ.get("TTS_CHECK"):
                from check import Checker
                tools["check"] = Checker(os.environ["TTS_CHECK"], tools["engine"], threads=os.cpu_count() or 1)
        return tools["engine"]

    def base_wpm(name):
        key = f'{cfg["engine"]}|{name}'
        if key not in calibration:
            s = engine().say(CALIBRATION_TEXT, cfg["voices"][name], 1.0)
            calibration[key] = round(words(CALIBRATION_TEXT) * 60 / (len(s) / SR), 1)
            json.dump(calibration, open(cal_path, "w"), indent=1, sort_keys=True)
        return calibration[key]

    cache = {}

    def line_at(text, name, target_wpm, variant, same_voice):
        if not words(text):
            # سطر من نقاط فقط: صمت المتكلم، لا شيء يُنطق.
            return np.zeros(int(0.4 * SR), dtype=np.float32)
        k = (text, name, target_wpm, variant)
        if k in cache:
            return cache[k]
        if f"{name}|{text}" in cfg["recipes"]:
            v, s, e, m = cfg["recipes"][f"{name}|{text}"]
            cache[k] = engine().say(text, cfg["voices"][v], s, tuple(e), m)
            return cache[k]
        low, high = cfg["minSpeed"][variant], cfg["maxSpeed"]
        clamp = lambda v: min(high, max(low, v))
        n = words(text)

        def make(voice, speed, endings=ENDINGS, manner="plain"):
            s = engine().say(text, cfg["voices"][voice], speed, endings, manner)
            if n >= MEASURE_MIN_WORDS and speed == first:
                # الجملة الطويلة تُقاس وتُصحَّح سرعتها مرة.
                got = n * 60 / (len(s) / SR)
                if abs(got - target_wpm) > target_wpm * 0.04 and abs(clamp(speed * target_wpm / got) - speed) >= 0.02:
                    s = engine().say(text, cfg["voices"][voice], clamp(speed * target_wpm / got), endings, manner)
            return s

        first = clamp(target_wpm / base_wpm(name))
        best = make(name, first)
        check = tools.get("check")
        if check:
            ok, score, heard = check.judge(text, best, cfg["voices"][name])
            # محاولات تحسين بالصوت نفسه وإن قُبل الأول، ثم محاولات إنقاذ للمرفوض وحده.
            better = [(name, first, e, "plain") for e in OTHER_ENDINGS]
            if n <= ALONE_MAX_WORDS:
                better = [(name, s, ENDINGS, m) for s in (first, first + 0.12) for m in ("again", "calm", "plain")
                          if (s, m) != (first, "plain")] + better
            rescue = [(name, s, ENDINGS, "plain") for s in (0.85, 0.95, 1.0) if s > first + 0.03]
            if n <= ALONE_MAX_WORDS:
                rescue += [(name, 1.0, ENDINGS, m) for m in ("again", "calm")]
                rescue += [(name, s, e, "plain") for s in (0.9, 1.1) for e in OTHER_ENDINGS]
            if not same_voice:
                rescue += [(v, max(first, s), ENDINGS, m) for v in FALLBACK[name]
                           for s, m in ((0.85, "plain"), (1.0, "plain"), (0.85, "again"))[: 3 if n <= ALONE_MAX_WORDS else 2]]
            for i, (v, s, e, m) in enumerate(better + rescue):
                # الكلمة المنفردة يستمر البحث لها حتى تُسمع وحدها مطابقة تماماً.
                if score == 1 or (ok and i >= len(better) and n > ALONE_MAX_WORDS):
                    break
                other = make(v, s, e, m)
                ok2, score2, heard2 = check.judge(text, other, cfg["voices"][v])
                if score2 > score:
                    best, ok, score, heard = other, ok2, score2, heard2
            if not ok:
                report.append({"text": text, "voice": name, "variant": variant, "score": round(score, 2), "heard": heard})
        cache[k] = best
        return best

    items, measured, kept = {}, {}, set()
    unit = None
    for i, item in enumerate(catalog, 1):
        # المقاطع تُعاد في النص الكامل للوحدة نفسها فقط: نفرّغ الذاكرة عند كل وحدة جديدة.
        if item["unitId"] != unit:
            unit = item["unitId"]
            cache.clear()
        prof = profiles["stages"][item["stageCode"]]
        lines = item["lines"]
        names = [pick_voice(cfg, item, l) for l in lines]
        entry, wpm = {}, {}
        for variant, target in (("normal", prof["wpm"]), ("slow", prof["slowWpm"])):
            sig = "\n".join([cfg["engine"], item["stageCode"], variant, str(cfg["minSpeed"][variant]),
                             json.dumps(prof, sort_keys=True)]
                            + [f'{json.dumps(cfg["voices"][v], sort_keys=True)}|{l["text"]}' + (f'|{cfg["retakes"][l["text"]]}' if l["text"] in cfg["retakes"] else "")
                               + (f'|{json.dumps(cfg["recipes"][v + "|" + l["text"]])}' if v + "|" + l["text"] in cfg["recipes"] else "")
                               for v, l in zip(names, lines)])
            rel = f'{item["unitId"]}/{hashlib.sha1(sig.encode()).hexdigest()[:16]}.mp3'
            path = os.path.join(out_dir, rel)
            kept.add(os.path.normpath(path))
            entry[variant] = rel
            # القياسات خارج مجلد الأصول حتى لا تُضمَّن في التطبيق.
            meta = os.path.join(HERE, "measure", rel + ".json")
            os.makedirs(os.path.dirname(meta), exist_ok=True)
            if not (os.path.exists(path) and os.path.exists(meta)):
                engine()
                parts, speech_sec, prev = [], 0.0, None
                for v, l in zip(names, lines):
                    if prev is not None:
                        gap = prof["pauseSameSec"] if v == prev else prof["pauseChangeSec"]
                        parts.append(np.zeros(int(gap * SR), dtype=np.float32))
                    # شخصية الحوار لا يتغير صوتها بين جملة وأخرى، حتى إن طلب الفاحص بديلاً.
                    s = line_at(l["text"], v, target, variant, same_voice=bool(l["speaker"]) and item["kind"] in ("segment", "full_text"))
                    speech_sec += len(s) / SR
                    parts.append(s)
                    prev = v
                pad = np.zeros(int(0.15 * SR), dtype=np.float32)
                audio = np.concatenate([pad, *parts, pad])
                os.makedirs(os.path.dirname(path), exist_ok=True)
                with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
                    sf.write(tmp.name, audio, SR)
                    subprocess.run(["ffmpeg", "-loglevel", "error", "-y", "-i", tmp.name, "-ac", "1",
                                    "-b:a", cfg["mp3Bitrate"], path], check=True)
                n = sum(words(l["text"]) for l in lines)
                json.dump({"words": n, "speechSec": round(speech_sec, 2)}, open(meta, "w"))
                print(f"{i}/{len(catalog)} {item['kind']} {names[0]} {variant}: {lines[0]['text'][:45]}", flush=True)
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

    if os.environ.get("TTS_REPORT"):
        json.dump(report, open(os.environ["TTS_REPORT"], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
        print("rejected lines:", len(report))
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
    manifest = {"engine": cfg["engine"], "packs": packs, "items": dict(sorted(items.items())),
                "measuredWpm": dict(sorted(measured.items()))}
    with open(os.path.join(out_dir, "manifest.json"), "w", encoding="utf-8") as fh:
        json.dump(manifest, fh, ensure_ascii=False, indent=1)
        fh.write("\n")
    print("manifest:", len(items), "keys,", len(measured), "measured")


if __name__ == "__main__":
    main(*sys.argv[1:4])
