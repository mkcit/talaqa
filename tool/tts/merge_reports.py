"""يجمع ما رفضه الفاحص من كل الأجزاء في ملف واحد، الأسوأ أولاً، للمراجعة."""
import glob
import json
import os
import sys

rows = []
for f in sorted(glob.glob(os.path.join(sys.argv[1], "report-*.json"))):
    rows += json.load(open(f, encoding="utf-8"))
rows.sort(key=lambda r: (r["score"], r["text"]))
json.dump(rows, open(sys.argv[2], "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("rejected:", len(rows))
