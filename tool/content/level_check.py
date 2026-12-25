"""فحص مستوى المحتوى بقائمة CEFR-J المفتوحة.

لكل نص: نسبة الكلمات (بعد ردّها إلى أصلها) التي مستواها في مستوى الوحدة أو أدنى.
الهدف 95% فأكثر: عندها يكون النص «مفهوماً» ويُتعلَّم الباقي من السياق (Nation, Laufer).
ولكل عبارة: أعلى مستوى كلمة فيها، وتنبيه إن تجاوز مستوى الوحدة.

القائمة: The CEFR-J Wordlist Version 1.5, Yukio Tono, Tokyo University of Foreign Studies
(مجانية للبحث والاستعمال التجاري مع الإسناد)، وOctanove Vocabulary Profile C1/C2 (CC BY-SA 4.0).
لا تُحفظ في المستودع؛ تُنزَّل من GitHub:
  git clone --depth 1 https://github.com/openlanguageprofiles/olp-en-cefrj.git /tmp/cefrj/olp-en-cefrj

الاستعمال: python3 tool/content/level_check.py [مجلد القائمة]
"""
import csv
import glob
import json
import os
import re
import sys
from collections import Counter, defaultdict

from lemminflect import getAllLemmas

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
RANK = {"A1": 1, "A2": 2, "B1": 3, "B2": 4, "C1": 5, "C2": 6}
STAGE_CAP = {"pre_a1": 1, "a1": 1, "a2_1": 2, "a2_2": 2, "b1_1": 3, "b1_2": 3, "b2_1": 4, "b2_2": 4, "c1_1": 5, "c1_2": 5}
TARGET = 0.95
# اختصارات الإنجليزية: كلها من A1.
CONTRACTIONS = {"m": "am", "re": "are", "s": "is", "ve": "have", "ll": "will", "d": "would", "t": "not"}
# كلمات لا تحسب: أصوات وتعجبات وعملة محلية.
IGNORE = {"oclock", "mmm", "ka", "ma", "oh", "ok", "okay", "hmm", "wow", "ha", "yeah", "shekel", "shekels", "eid", "eidiyya", "ka'ak", "kaak",
          "maqluba", "musakhan", "falafel", "kunafa", "ma'amoul", "henna", "hummus", "mr", "mrs", "dr"}


def load_list(folder):
    levels = {}
    for name in ("cefrj-vocabulary-profile-1.5.csv", "octanove-vocabulary-profile-c1c2-1.0.csv"):
        with open(os.path.join(folder, name), encoding="utf-8") as fh:
            for row in csv.DictReader(fh):
                lv = RANK.get(row["CEFR"].strip()[:2])
                if not lv:
                    continue
                for w in row["headword"].split("/"):
                    w = w.strip().lower()
                    if w:
                        levels[w] = min(levels.get(w, 9), lv)
    return levels


def words(text, names):
    text = re.sub(r"\([^)]*\)", " ", text)  # إرشادات المشهد: (Later)
    text = re.sub(r"^\s*[A-Z][A-Za-z.]*(?: [A-Z][A-Za-z.]*)?:", " ", text, flags=re.M)  # «Sami:»
    out = []
    for sent in re.split(r"(?<=[.!?])\s+|\n", text):
        sent = sent.replace("o'clock", "oclock").replace("é", "e").replace("’", "'")
        toks = re.findall(r"[A-Za-z]+(?:'[A-Za-z]+)?", sent)
        for i, t in enumerate(toks):
            base, _, suf = t.partition("'")
            if base.lower() in names or (i > 0 and base[0].isupper() and base not in ("I",)):
                continue  # اسم علم
            if suf:
                out.append(CONTRACTIONS.get(suf.lower(), "is"))
                if suf.lower() == "t":
                    base = {"won": "will", "can": "can", "ca": "can", "don": "do", "doesn": "do", "didn": "do",
                            "isn": "is", "aren": "are", "wasn": "was", "weren": "were", "haven": "have",
                            "hasn": "have", "couldn": "could", "shouldn": "should", "wouldn": "would"}.get(base.lower(), base[:-1])
            out.append(base.lower())
    # حرف منفرد من تهجئة اسم (O-M-A-R) ليس كلمة.
    return [w for w in out if w not in IGNORE and (len(w) > 1 or w in ("a", "i"))]


def level_of(w, levels):
    # الأدنى بين الكلمة نفسها وأصلها: working (صفة B1) هي غالباً work (فعل A1).
    cands = [levels[w]] if w in levels else []
    cands += [levels[l] for lem in getAllLemmas(w).values() for l in lem if l in levels]
    return min(cands) if cands else None


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else "/tmp/cefrj/olp-en-cefrj"
    levels = load_list(folder)
    voices = json.load(open(os.path.join(ROOT, "tool", "tts", "voices.json")))
    names = {n.lower() for k in voices["speakers"] for n in k.split()} | {
        "gaza", "rafah", "nablus", "cairo", "amman", "jordan", "petra", "turkey", "istanbul", "qatar", "jerusalem",
        "khan", "younis", "deir", "balah", "nuseirat", "ramadan", "friday", "saturday"}
    report = {"source": "CEFR-J Wordlist 1.5 + Octanove C1/C2", "target": TARGET, "stages": {}}
    print(f"{'المستوى':8} {'نصوص':>4} {'التغطية الخام':>12} {'مع المعلَّم':>14} {'نصوص تحت 95%':>12} {'عبارات أعلى':>16}")
    for sid, cap in STAGE_CAP.items():
        if not glob.glob(os.path.join(ROOT, "assets", "content", sid, "unit_*.json")):
            continue  # مرحلة لم تُكتب بعد
        stage = {"texts": [], "chunks_above": [], "words_above": Counter(), "unknown": Counter()}
        for f in sorted(glob.glob(os.path.join(ROOT, "assets", "content", sid, "unit_*.json"))):
            u = json.load(open(f, encoding="utf-8"))
            # كلمات عبارات الوحدة تُعلَّم قبل النص ومعه (مبرزة فيه، ومعناها بلمسة)، فتُحسب معروفة.
            taught = {w for c in u["chunks"] for w in words(c["text_en"] + " " + " ".join(c.get("examples", [])), names)}
            for t in u["inputTexts"]:
                ws = words(t["transcript"], names)
                lv = [level_of(w, levels) for w in ws]
                ok = sum(1 for x in lv if x is not None and x <= cap)
                ok_taught = sum(1 for w, x in zip(ws, lv) if (x is not None and x <= cap) or w in taught)
                untaught = sorted({w for w, x in zip(ws, lv) if not ((x is not None and x <= cap) or w in taught)})
                above = [w for w, x in zip(ws, lv) if x is not None and x > cap]
                unknown = [w for w, x in zip(ws, lv) if x is None]
                stage["words_above"].update(above)
                stage["unknown"].update(unknown)
                stage["texts"].append({"id": t["id"], "tokens": len(ws), "coverage": round(ok / max(1, len(ws)), 3),
                                       "coverage_taught": round(ok_taught / max(1, len(ws)), 3), "untaught": untaught,
                                       "above": sorted(set(above)), "unknown": sorted(set(unknown))})
            for c in u["chunks"]:
                cw = [w for w in words(c["text_en"], names) if w not in ("...",)]
                lvls = [level_of(w, levels) for w in cw]
                top = max([x for x in lvls if x], default=1)
                if top > cap:
                    stage["chunks_above"].append({"id": c["id"], "text": c["text_en"], "level": [k for k, v in RANK.items() if v == top][0],
                                                  "words": [w for w, x in zip(cw, lvls) if x and x > cap]})
        cov = [t["coverage"] for t in stage["texts"]]
        cov2 = [t["coverage_taught"] for t in stage["texts"]]
        below = [t for t in stage["texts"] if t["coverage_taught"] < TARGET]
        print(f"{sid:8} {len(cov):>4} {sum(cov)/len(cov):>12.1%} {sum(cov2)/len(cov2):>14.1%} {len(below):>12} {len(stage['chunks_above']):>16}")
        stage["words_above"] = stage["words_above"].most_common()
        stage["unknown"] = stage["unknown"].most_common()
        report["stages"][sid] = stage
    # مستوى العبارة الحقيقي حين يعلو وسمها؛ يطبّقه enrich.py.
    raised = {c["id"]: c["level"] for st in report["stages"].values() for c in st["chunks_above"]}
    json.dump({"_doc": "مستوى العبارة حسب أعلى كلمة فيها في CEFR-J، حين يعلو وسمها الأصلي. يولّده level_check.py.",
               "levels": raised}, open(os.path.join(HERE, "extras", "chunk_levels.json"), "w", encoding="utf-8"),
              ensure_ascii=False, indent=1)
    out = os.path.join(HERE, "reports", "level_check.json")
    json.dump(report, open(out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print("التقرير:", os.path.relpath(out, ROOT))


if __name__ == "__main__":
    main()
