"""ينسخ نصوص الاستماع لاختبار تحديد المستوى من آخر وحدة في كل مستوى (النص الثاني) إلى placement.json.

آخر وحدة لأن المتعلم لا يصل إليها قبل نهاية المستوى، فلا يكون قد سمعها. والنص منسوخ حرفياً
حتى يُشغَّل مقطعه الصوتي الموجود. يُشغَّل بعد enrich.py (الأسئلة بخياراتها المخلوطة).
"""
import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
LEVELS = [("pre_a1", "Pre-A1"), ("a1", "A1"), ("a2_1", "A2.1"), ("b1_1", "B1.1"), ("b2_1", "B2.1")]


def main():
    p = os.path.join(ROOT, "assets", "config", "placement.json")
    cfg = json.load(open(p, encoding="utf-8"))
    items = []
    for sid, code in LEVELS:
        u = json.load(open(os.path.join(ROOT, "assets", "content", sid, "unit_08.json"), encoding="utf-8"))
        t = u["inputTexts"][1]
        items.append({"stage": code, "source": t["id"], "transcript": t["transcript"], "questions": t["questions"]})
    cfg["listening"] = items
    cfg["listeningPassMin"] = 2
    cfg["stageOrder"] = ["Pre-A1", "A1", "A2.1", "A2.2", "B1.1", "B1.2", "B2.1", "B2.2"]
    # المفردات: Pre-A1 لمن يعرف أقل من 400 كلمة شائعة.
    if cfg["stageByVocab"][0]["stage"] != "Pre-A1":
        cfg["stageByVocab"] = [{"min": 0, "stage": "Pre-A1"}, {"min": 400, "stage": "A1"}] + cfg["stageByVocab"][1:]
    cfg["_doc_listening"] = ("الاستماع: نص من آخر وحدة في كل مستوى (من الأسهل)، 3 أسئلة، والنص مفهوم بإجابتين صحيحتين. "
                             "يتوقف عند أول نص لم يُفهم. البداية المقترحة = الأدنى بين المفردات والاستماع.")
    with open(p, "w", encoding="utf-8") as fh:
        json.dump(cfg, fh, ensure_ascii=False, indent=2)
        fh.write("\n")
    print("listening items:", [i["stage"] for i in items])


if __name__ == "__main__":
    main()
