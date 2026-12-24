"""يبني stage.json و unit_01.json لمرحلة من مواصفة مختصرة (specs/<id>.py).

الكاتب يكتب المحتوى فقط: العبارات، والحواران، والمواقف، والأسئلة، والمهمة.
والسكربت يشتق ما بقي بالقالب نفسه لوحدة A2.1 المجرَّبة: الدروس الستة ودقائقها
(40 دقيقة لكل درس)، ومجموعات الملاحظة، وروابط العبارات بالنصوص، وسلّم التقييم.

الاستعمال من جذر المشروع:  python3 tool/content/build_unit.py pre_a1 a1 b1_1 b2_1
"""
import importlib.util
import json
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
NON_WORD = re.compile(r"[^\w']+", re.UNICODE)


def norm(s):
    return NON_WORD.sub(" ", s.lower().replace("’", "'").replace("_", " ")).strip()


def core(chunk):
    m = re.search(r"\.\.\.|…", chunk)
    return norm(chunk[: m.start()] if m else chunk)


def contains(text, chunk):
    c = core(chunk)
    return bool(c) and f" {c} " in f" {norm(text)} "


def rubric(rid, task_ar, fluency, accuracy, interaction):
    """سلّم من 4 معايير × 4 درجات؛ الأوصاف الخاصة بالمرحلة تأتي من المواصفة."""
    return {
        "id": rid,
        "criteria": [
            {"name_ar": "إنجاز المهمة", "levels": dict(zip("1234", task_ar))},
            {"name_ar": "الطلاقة", "levels": dict(zip("1234", fluency))},
            {"name_ar": "الدقة", "levels": dict(zip("1234", accuracy))},
            {"name_ar": "التفاعل", "levels": dict(zip("1234", interaction))},
        ],
    }


def load(name):
    path = os.path.join(os.path.dirname(__file__), "specs", f"{name}.py")
    if not os.path.exists(path):
        return None
    mod = importlib.util.spec_from_file_location(name, path)
    m = importlib.util.module_from_spec(mod)
    mod.loader.exec_module(m)
    return m


def build(sid):
    """الوحدة 1 في specs/<sid>.py مع وصف المرحلة، والوحدات 2–8 في specs/<sid>_uNN.py."""
    base = load(sid)
    out = os.path.join(ROOT, "assets", "content", sid)
    if getattr(base, "UNIT", None) is None:
        # مرحلة كُتبت وحدتها الأولى وملف مرحلتها يدوياً: نُبقيهما، ونأخذ أوصاف السلّم من الوحدة الأولى.
        return build_keeping_unit_01(sid, out)
    st = base.STAGE
    written = {1: base.UNIT}
    for n in range(2, 9):
        m = load(f"{sid}_u{n:02d}")
        if m is not None:
            written[n] = m.UNIT
    os.makedirs(out, exist_ok=True)
    for n, u in written.items():
        unit = build_unit(sid, n, st, u)
        with open(os.path.join(out, f"unit_{n:02d}.json"), "w", encoding="utf-8") as fh:
            json.dump(unit, fh, ensure_ascii=False, indent=2)
            fh.write("\n")
    stage = build_stage(sid, st, written)
    with open(os.path.join(out, "stage.json"), "w", encoding="utf-8") as fh:
        json.dump(stage, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    print(f"{sid}: الوحدات المكتوبة {sorted(written)}")


def build_keeping_unit_01(sid, out):
    with open(os.path.join(out, "stage.json"), encoding="utf-8") as fh:
        stage = json.load(fh)
    with open(os.path.join(out, "unit_01.json"), encoding="utf-8") as fh:
        crit = json.load(fh)["finalTask"]["rubric"]["criteria"]
    st = {k: [c["levels"][x] for x in "1234"] for k, c in
          zip(["fluency_levels", "accuracy_levels", "interaction_levels"], crit[1:4])}
    written = []
    for n in range(2, 9):
        m = load(f"{sid}_u{n:02d}")
        if m is None:
            continue
        with open(os.path.join(out, f"unit_{n:02d}.json"), "w", encoding="utf-8") as fh:
            json.dump(build_unit(sid, n, st, m.UNIT), fh, ensure_ascii=False, indent=2)
            fh.write("\n")
        written.append(n)
    for u in stage["units"]:
        if u["order"] in written:
            u["file"] = f"unit_{u['order']:02d}.json"
    with open(os.path.join(out, "stage.json"), "w", encoding="utf-8") as fh:
        json.dump(stage, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    print(f"{sid}: الوحدة 1 كما هي، والمكتوبة الآن {written}")


def build_unit(sid, n, st, u):
    uid = f"{sid}.u{n:02d}"
    un = f"u{n:02d}"

    chunks = []
    for i, (en, ar, fn, cefr, band, example) in enumerate(u["chunks"], 1):
        chunks.append({
            "id": f"{uid}.c{i:02d}", "text_en": en, "meaning_ar": ar, "function": fn, "cefr": cefr,
            "freqBand": band, "audio": f"audio/{sid}/{un}/c{i:02d}.opus", "image": None, "examples": [example],
        })
    texts = []
    for i, (title, transcript, dur) in enumerate(u["texts"], 1):
        texts.append({
            "id": f"{uid}.t{i}", "title_ar": title, "audio": f"audio/{sid}/{un}/t{i}.opus", "durationSec": dur,
            "transcript": transcript,
            "targetChunkIds": [c["id"] for c in chunks if contains(transcript, c["text_en"])],
        })
    scenarios = []
    for i, (persona, setting, goal, idx, turns) in enumerate(u["scenarios"], 1):
        scenarios.append({
            "id": f"{uid}.s{i}", "persona": persona, "setting_ar": setting, "learnerGoal_ar": goal,
            "targetChunkIds": [chunks[k - 1]["id"] for k in idx], "maxTurns": turns,
        })

    # مجموعات الملاحظة: عبارات الحوار الأول للدرسين 1–2، والثاني للدرسين 3–4، والباقي للدرس 6.
    in1 = [c["id"] for c in chunks if c["id"] in texts[0]["targetChunkIds"]]
    in2 = [c["id"] for c in chunks if c["id"] in texts[1]["targetChunkIds"] and c["id"] not in in1]
    rest = [c["id"] for c in chunks if c["id"] not in in1 and c["id"] not in in2]
    pool = in1 + in2 + rest
    groups = [pool[i * 5:(i + 1) * 5] for i in range(5)]
    if any(len(g) < 5 for g in groups):
        raise SystemExit(f"{uid}: العبارات أقل من 25")

    p = u["prompts"]
    T1, T2, S1, S2, S3 = texts[0]["id"], texts[1]["id"], scenarios[0]["id"], scenarios[1]["id"], scenarios[2]["id"]

    def lesson(n, title, text, notice, scen, final=False):
        steps = [{"type": "srs_warmup", "minutes": 7}]
        if n == 5:
            steps.append({"type": "fluency_432", "minutes": 13, "prompt": u["fluency_prompt"]})
        else:
            steps += [{"type": "comprehensible_input", "minutes": 8, "ref": text},
                      {"type": "noticing", "minutes": 5, "refs": notice}]
        steps += [{"type": "shadowing", "minutes": 5, "ref": T1 if n == 5 else text},
                  {"type": "guided_production", "minutes": 5, "prompts": p[n - 1]}]
        steps.append({"type": "final_task", "minutes": 8, "ref": f"{uid}.task"} if final
                     else {"type": "free_conversation", "minutes": 8, "ref": scen})
        steps.append({"type": "reflection", "minutes": 2})
        return {"id": f"{uid}.l{n}", "order": n, "bloomLevel": n, "title_ar": title, "steps": steps}

    lessons = [
        lesson(1, "تعرّف على العبارات", T1, groups[0], S1),
        lesson(2, "ثبّت ما تعلّمته", T1, groups[1], S1),
        lesson(3, "تدرّب في موقف", T2, groups[2], S2),
        lesson(4, "تحدّث بحرية", T2, groups[3], S3),
        lesson(5, "طلاقة أسرع", None, None, S3),
        lesson(6, "مهمة الوحدة", T2, groups[4], None, final=True),
    ]
    tk = u["task"]
    return {
        "schemaVersion": 1, "id": uid, "stageId": sid, "order": n, "topic_ar": u["topic_ar"], "goals_ar": u["goals_ar"],
        "patterns": [
            {"id": f"{uid}.p{i}", "name_ar": n, "formula": f, "explanation_ar": e, "examples": ex}
            for i, (n, f, e, ex) in enumerate(u["patterns"], 1)
        ],
        "chunks": chunks, "inputTexts": texts, "scenarios": scenarios, "lessons": lessons,
        "finalTask": {
            "id": f"{uid}.task", "type": "final", "prompt_ar": tk["prompt_ar"], "prompt_en": tk["prompt_en"],
            "timeLimitSec": tk["timeLimitSec"],
            "rubric": rubric(f"{uid}.rubric", tk["task_levels"], st["fluency_levels"], st["accuracy_levels"], st["interaction_levels"]),
        },
    }


def build_stage(sid, st, written):
    g = st["gate"]
    stage = {
        "schemaVersion": 1, "id": sid, "code": st["code"], "title_ar": st["title_ar"],
        "levelMin": st["levelMin"], "levelMax": st["levelMax"],
        "units": [{"id": f"{sid}.u{i:02d}", "order": i, "topic_ar": t, "file": f"unit_{i:02d}.json" if i in written else None}
                  for i, t in enumerate(st["unit_topics"], 1)],
        "canDos": [{"id": f"{sid}.cd{i:02d}", "text_ar": t, "linkedTaskIds": [f"{sid}.u01.task", f"{sid}.gate"] if i <= 2 else [f"{sid}.gate"]}
                   for i, t in enumerate(st["can_dos"], 1)],
        "gateTask": {
            "id": f"{sid}.gate", "type": "gate", "prompt_ar": g["prompt_ar"], "prompt_en": g["prompt_en"], "timeLimitSec": g["timeLimitSec"],
            "rubric": rubric(f"{sid}.gate.rubric", g["task_levels"], st["fluency_levels"], st["accuracy_levels"], st["interaction_levels"]),
        },
    }
    return stage


if __name__ == "__main__":
    import enrich  # بجانب هذا الملف
    for sid in sys.argv[1:]:
        build(sid)
    # الأسئلة والتنبيهات وخطوة القاعدة والتدوير تُضاف بعد التوليد، بترتيب المستويات.
    for sid in [s for s in enrich.STAGES if s in sys.argv[1:]]:
        enrich.enrich(sid)
    import placement_listening  # نصوص الاستماع في اختبار المستوى تتبع المحتوى
    placement_listening.main()
