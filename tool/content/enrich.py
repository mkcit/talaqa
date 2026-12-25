"""إثراء الوحدات المكتوبة بعد توليدها (وتشمل الوحدة اليدوية A2.1 u01). آمن لإعادة التشغيل.

1. أسئلة فهم لكل نص من tool/content/extras/<stage>.json، بخيارات مخلوطة بترتيب ثابت لكل سؤال
   (حتى لا تكون الإجابة الصحيحة في الموضع نفسه دائماً).
2. تنبيه للمتعلم العربي لكل وحدة (note_ar).
3. خطوة «افهم القاعدة» في الدرسين 1 و3 بعد «تعلّم العبارات» (النمط الأول ثم الثاني)،
   تأخذ 4 دقائق من الإحماء والاستماع والمحادثة فيبقى الدرس 40 دقيقة.
4. معجم الكلمات الجديدة تحت النص (extras/glossary.json)، ومستوى العبارة الحقيقي
   حسب CEFR-J (extras/chunk_levels.json، يولّده level_check.py).
5. نص ثالث أطول ومن نوع مختلف (حديث فردي، تقرير، بودكاست...) من extras/<stage>_long.json،
   بأسئلته، يُستمع إليه في الدرس السادس قبل مهمة الوحدة.
6. تدوير: لكل محادثة 3 عبارات عامة من الوحدات الثلاث السابقة (ومن المستوى السابق لأول وحداته).

الاستعمال: python3 tool/content/enrich.py pre_a1 a1 a2_1 b1_1 b2_1
"""
import glob
import hashlib
import json
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
STAGES = ["pre_a1", "a1", "a2_1", "a2_2", "b1_1", "b1_2", "b2_1", "b2_2", "c1_1", "c1_2"]
# عبارات تصلح في أي موضوع، فتُدوَّر بين الوحدات.
GENERAL = {"asking", "reacting", "linking", "opinion", "closing", "repair", "time_gaining", "request", "advice", "greeting"}
GRAMMAR_MIN = 4
CUTS = {"srs_warmup": 2, "comprehensible_input": 1, "free_conversation": 1}


def seed(key: str) -> random.Random:
    return random.Random(int(hashlib.sha1(key.encode()).hexdigest()[:8], 16))


def units_of(sid):
    return [(f, json.load(open(f, encoding="utf-8"))) for f in sorted(glob.glob(os.path.join(ROOT, "assets", "content", sid, "unit_*.json")))]


def add_questions(u, extra):
    for t in u["inputTexts"]:
        qs = extra.get("questions", {}).get(t["id"]) or (t.get("questions") if t["id"].endswith(".t3") else None)
        if not qs:
            continue
        out = []
        for k, q in enumerate(qs):
            opts = list(enumerate(q["options"]))
            seed(f"{t['id']}.q{k}").shuffle(opts)
            out.append({"q": q["q"], "options": [o for _, o in opts],
                        "answer": [i for i, _ in opts].index(q["answer"])})
        t["questions"] = out
    if extra.get("note_ar"):
        u["note_ar"] = extra["note_ar"]


def add_levels(u, glossary, chunk_levels):
    for t in u["inputTexts"]:
        if t["id"] in glossary:
            t["glossary"] = glossary[t["id"]]
    for c in u["chunks"]:
        lv = chunk_levels.get(c["id"])
        if lv and lv > c["cefr"]:  # A1 < A2 < B1 أبجدياً أيضاً
            c["cefr"] = lv


# سرعة الكلام الطبيعية التقريبية لكل مستوى (لمدة النص التقديرية فقط).
WPM = {"pre_a1": 150, "a1": 160, "a2_1": 165, "a2_2": 168, "b1_1": 170, "b1_2": 172, "b2_1": 175, "b2_2": 178, "c1_1": 182, "c1_2": 185}


def add_long_text(u, sid, long):
    from build_unit import contains  # المطابقة نفسها التي يستعملها المولّد
    item = long.get(u["id"])
    if not item:
        return
    tid = f"{u['id']}.t3"
    words = len(item["transcript"].split())
    text = {
        "id": tid, "title_ar": item["title_ar"], "audio": f"audio/{sid}/{u['id'].split('.')[1]}/t3.opus",
        "durationSec": round(words / WPM[sid] * 60),
        "transcript": item["transcript"],
        "targetChunkIds": [c["id"] for c in u["chunks"] if contains(item["transcript"], c["text_en"])],
        "questions": item["questions"],
    }
    u["inputTexts"] = [t for t in u["inputTexts"] if t["id"] != tid] + [text]
    # الدرس السادس يستمع إلى النص الطويل قبل مهمة الوحدة.
    for st in u["lessons"][5]["steps"]:
        if st["type"] == "comprehensible_input":
            st["ref"] = tid


def add_grammar(u):
    for lesson, pat in ((u["lessons"][0], u["patterns"][0]), (u["lessons"][2], u["patterns"][1])):
        steps = lesson["steps"]
        if any(s["type"] == "grammar" for s in steps):
            continue
        for s in steps:
            s["minutes"] -= CUTS.get(s["type"], 0)
        at = next(i for i, s in enumerate(steps) if s["type"] == "noticing") + 1
        steps.insert(at, {"type": "grammar", "minutes": GRAMMAR_MIN, "ref": pat["id"]})
        assert sum(s["minutes"] for s in steps) == 40, lesson["id"]


def add_recycling(u, earlier):
    own = {c["text_en"].lower() for c in u["chunks"]}
    pool = [c for c in earlier if c["function"] in GENERAL and c["text_en"].lower() not in own]
    # بلا تكرار داخل المجموعة، والأحدث أولاً حتى يبقى التدوير قريباً مما تعلّمه.
    seen, uniq = set(), []
    for c in reversed(pool):
        if c["text_en"].lower() not in seen:
            seen.add(c["text_en"].lower())
            uniq.append(c)
    for s in u["scenarios"]:
        pick = seed(s["id"]).sample(uniq, min(3, len(uniq))) if uniq else []
        s["recycled"] = [{"text_en": c["text_en"], "meaning_ar": c["meaning_ar"]} for c in pick]


def enrich(sid):
    extras_path = os.path.join(HERE, "extras", f"{sid}.json")
    extras = json.load(open(extras_path, encoding="utf-8"))["units"] if os.path.exists(extras_path) else {}
    prev_stage = STAGES[STAGES.index(sid) - 1] if STAGES.index(sid) > 0 else None
    prev_units = [u for _, u in units_of(prev_stage)] if prev_stage else []
    units = units_of(sid)
    glossary = json.load(open(os.path.join(HERE, "extras", "glossary.json"), encoding="utf-8"))["texts"]
    levels_path = os.path.join(HERE, "extras", "chunk_levels.json")
    chunk_levels = json.load(open(levels_path, encoding="utf-8"))["levels"] if os.path.exists(levels_path) else {}
    long_path = os.path.join(HERE, "extras", f"{sid}_long.json")
    long = json.load(open(long_path, encoding="utf-8"))["units"] if os.path.exists(long_path) else {}
    done = []
    for f, u in units:
        add_long_text(u, sid, long)  # قبل الأسئلة: أسئلته تُخلط معها
        add_questions(u, extras.get(u["id"], {}))
        add_grammar(u)
        add_levels(u, glossary, chunk_levels)
        history = (prev_units + [x for _, x in units])  # كل ما قبل هذه الوحدة
        before = history[: len(prev_units) + done.__len__()]
        add_recycling(u, [c for x in before[-3:] for c in x["chunks"]])
        with open(f, "w", encoding="utf-8") as fh:
            json.dump(u, fh, ensure_ascii=False, indent=2)
            fh.write("\n")
        done.append(u["id"])
    print(f"{sid}: أُثريت {len(done)} وحدات")


if __name__ == "__main__":
    for sid in sys.argv[1:]:
        enrich(sid)
