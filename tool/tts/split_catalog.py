"""يقسم فهرس المقاطع أجزاءً متقاربة لأعمال متوازية، والوحدة الواحدة لا تنقسم (نصها الكامل يعيد استعمال جملها)."""
import json
import os
import sys

PARTS = 20

catalog = json.load(open(sys.argv[1], encoding="utf-8"))
units = {}
for item in catalog:
    units.setdefault(item["unitId"], []).append(item)
size = lambda items: sum(len(l["text"]) + 40 for i in items if i["kind"] != "full_text" for l in i["lines"])
bins = [[0, []] for _ in range(PARTS)]
for unit in sorted(units.values(), key=size, reverse=True):
    b = min(bins, key=lambda b: b[0])
    b[0] += size(unit)
    b[1] += unit
os.makedirs(sys.argv[2], exist_ok=True)
names = []
for n, (_, items) in enumerate(bins):
    names.append(f"{n:02d}")
    json.dump(items, open(os.path.join(sys.argv[2], f"{n:02d}.json"), "w", encoding="utf-8"), ensure_ascii=False)
print("parts=" + json.dumps(names))
