# -*- coding: utf-8 -*-
"""把论文里的届数从 2025 届改为 2027 届（含封面、日期与页眉）。

run 被拆成 '202' + '5' + '届...' 这种形式，所以按跨 run 的方式替换，
保留各 run 原有格式。
"""
from docx import Document

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
PAIRS = [("2025", "2027"), ("二〇二五", "二〇二七")]


def replace_in_paragraph(p, old, new):
    runs = list(p.runs)
    if not runs:
        return 0
    texts = [r.text or "" for r in runs]
    full = "".join(texts)
    pos = full.find(old)
    if pos < 0:
        return 0
    start, end = pos, pos + len(old)
    offsets, acc = [], 0
    for t in texts:
        offsets.append(acc)
        acc += len(t)
    out = []
    for i, t in enumerate(texts):
        s, e = offsets[i], offsets[i] + len(t)
        if e <= start or s >= end:
            out.append(t)
            continue
        if s <= start < e:
            left = t[: start - s]
            right = t[end - s:] if end <= e else ""
            out.append(left + new + right)
        elif s < end <= e:
            out.append(t[end - s:])
        else:
            out.append("")
    for r, t in zip(runs, out):
        if (r.text or "") != t:
            r.text = t
    return 1


def main():
    doc = Document(DOCX)
    hits = []
    for p in doc.paragraphs:
        for old, new in PAIRS:
            while replace_in_paragraph(p, old, new):
                hits.append((old, new, p.text[:36]))
    for sec in doc.sections:
        for part in (sec.header, sec.footer):
            for p in part.paragraphs:
                for old, new in PAIRS:
                    while replace_in_paragraph(p, old, new):
                        hits.append((old, new, "页眉: " + p.text[:36]))
    doc.save(DOCX)
    print("替换次数:", len(hits))
    for h in hits:
        print("  ", h[0], "->", h[1], "|", h[2])

    d2 = Document(DOCX)
    import re
    left = [(i, p.text) for i, p in enumerate(d2.paragraphs)
            if re.search(r"2025|二〇二五", p.text)]
    for sec in d2.sections:
        for p in sec.header.paragraphs:
            if re.search(r"2025|二〇二五", p.text):
                left.append(("页眉", p.text))
    print("仍含 2025 的位置:", left)


if __name__ == "__main__":
    main()