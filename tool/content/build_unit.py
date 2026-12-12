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


def build(sid):
    spec_path = os.path.join(os.path.dirname(__file__), "specs", f"{sid}.py")
    mod = importlib.util.spec_from_file_location(sid, spec_path)
    s = importlib.util.module_from_spec(mod)
    mod.loader.exec_module(s)
    st, u = s.STAGE, s.UNIT
    uid = f"{sid}.u01"

    chunks = []
    for i, (en, ar, fn, cefr, band, example) in enumerate(u["chunks"], 1):
        chunks.append({
            "id": f"{uid}.c{i:02d}", "text_en": en, "meaning_ar": ar, "function": fn, "cefr": cefr,
            "freqBand": band, "audio": f"audio/{sid}/u01/c{i:02d}.opus", "image": None, "examples": [example],
        })
    texts = []
    for i, (title, transcript, dur) in enumerate(u["texts"], 1):
        texts.append({
            "id": f"{uid}.t{i}", "title_ar": title, "audio": f"audio/{sid}/u01/t{i}.opus", "durationSec": dur,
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
        raise SystemExit(f"{sid}: العبارات أقل من 25")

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
        lesson(1, "تعرّف", T1, groups[0], S1),
        lesson(2, "تكرار وتثبيت", T1, groups[1], S1),
        lesson(3, "تطبيق موجّه", T2, groups[2], S2),
        lesson(4, "تطبيق حر", T2, groups[3], S3),
        lesson(5, "تحليل وطلاقة", None, None, S3),
        lesson(6, "إنتاج ختامي", T2, groups[4], None, final=True),
    ]
    tk = u["task"]
    unit = {
        "schemaVersion": 1, "id": uid, "stageId": sid, "order": 1, "topic_ar": u["topic_ar"], "goals_ar": u["goals_ar"],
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
    g = st["gate"]
    stage = {
        "schemaVersion": 1, "id": sid, "code": st["code"], "title_ar": st["title_ar"],
        "levelMin": st["levelMin"], "levelMax": st["levelMax"],
        "units": [{"id": f"{sid}.u{i:02d}", "order": i, "topic_ar": t, "file": "unit_01.json" if i == 1 else None}
                  for i, t in enumerate(st["unit_topics"], 1)],
        "canDos": [{"id": f"{sid}.cd{i:02d}", "text_ar": t, "linkedTaskIds": [f"{uid}.task", f"{sid}.gate"] if i <= 2 else [f"{sid}.gate"]}
                   for i, t in enumerate(st["can_dos"], 1)],
        "gateTask": {
            "id": f"{sid}.gate", "type": "gate", "prompt_ar": g["prompt_ar"], "prompt_en": g["prompt_en"], "timeLimitSec": g["timeLimitSec"],
            "rubric": rubric(f"{sid}.gate.rubric", g["task_levels"], st["fluency_levels"], st["accuracy_levels"], st["interaction_levels"]),
        },
    }
    out = os.path.join(ROOT, "assets", "content", sid)
    os.makedirs(out, exist_ok=True)
    for name, obj in (("stage.json", stage), ("unit_01.json", unit)):
        with open(os.path.join(out, name), "w", encoding="utf-8") as fh:
            json.dump(obj, fh, ensure_ascii=False, indent=2)
            fh.write("\n")
    print(f"{sid}: {len(chunks)} عبارة، الحوار 1 يحوي {len(texts[0]['targetChunkIds'])}، والحوار 2 يحوي {len(texts[1]['targetChunkIds'])}")


if __name__ == "__main__":
    for sid in sys.argv[1:]:
        build(sid)
