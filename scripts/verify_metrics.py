# -*- coding: utf-8 -*-
"""Verify the headline metrics in the SQL report (stdlib only).

Run from the repository root:
    python scripts/verify_metrics.py
"""
import json
import sqlite3
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DB = ROOT / "data" / "标注分析.db"
AI = ROOT / "data" / "预标注数据.json"

con = sqlite3.connect(DB)
con.row_factory = sqlite3.Row
rows = [dict(r) for r in con.execute("SELECT * FROM annotations ORDER BY CAST(id AS INTEGER)")]

total = len(rows)
sentences = len({r["id"] for r in rows})
label_counts = {}
for r in rows:
    label_counts[r["label"]] = label_counts.get(r["label"], 0) + 1
correct = sum(1 for r in rows if r["qc_code"] == "OK")
errors = total - correct

# Kappa: 24 entity occurrences, simulated second annotator
A = [(r["id"], r["entity"], r["label"]) for r in rows]
B = []
for sid, ent, lab in A:
    if ent == "留学":
        B.append((sid, ent, "非实体"))
    elif ent == "淮安":
        B.append((sid, ent, "地名"))
    else:
        B.append((sid, ent, lab))
labels = ["人名", "地名", "组织机构", "非实体"]
n = len(A)
same = sum(a[2] == b[2] for a, b in zip(A, B))
po = same / n
pe = sum(
    (sum(1 for x in A if x[2] == lab) / n) * (sum(1 for x in B if x[2] == lab) / n)
    for lab in labels
)
kappa = (po - pe) / (1 - pe)

# AI pre-annotation exact match
ai = json.loads(AI.read_text(encoding="utf-8"))
gold = {
    "张三毕业于北京大学。": {"张三": "人名", "北京大学": "地名"},
    "李四在上海的阿里巴巴工作。": {"李四": "人名", "上海": "地名", "阿里巴巴": "组织机构"},
    "王五去过美国留学。": {"王五": "人名", "美国": "地名"},
    "赵六在淮安的公司上班。": {"赵六": "人名", "淮安": "地名"},
}
predicted = exact = wrong_label = non_entity = 0
for task in ai:
    expected = gold[task["data"]["text"]]
    for p in task["predictions"][0]["result"]:
        ent = p["value"]["text"]
        lab = p["value"]["labels"][0]
        predicted += 1
        if ent not in expected:
            non_entity += 1
        elif expected[ent] == lab:
            exact += 1
        else:
            wrong_label += 1
gold_spans = sum(len(v) for v in gold.values())
precision = exact / predicted
recall = exact / gold_spans
f1 = 2 * precision * recall / (precision + recall)

print(json.dumps({
    "total_annotations": total,
    "sentences": sentences,
    "entities_per_sentence": round(total / sentences, 2),
    "label_counts": label_counts,
    "correct": correct,
    "errors": errors,
    "accuracy": round(correct / total, 4),
    "kappa": {"n": n, "same": same, "po": round(po, 4), "pe": round(pe, 4), "kappa": round(kappa, 4)},
    "ai": {
        "predicted": predicted,
        "gold_spans": gold_spans,
        "exact": exact,
        "wrong_label": wrong_label,
        "non_entity": non_entity,
        "precision": round(precision, 4),
        "recall": round(recall, 4),
        "f1": round(f1, 4),
    },
}, ensure_ascii=False, indent=2))
