# -*- coding: utf-8 -*-
"""把届数改为 2027 届，并清掉失效的首页页眉页脚引用。

要点：
* 只改段落与页眉/页脚部件里的文字，不通过 sec.header / sec.footer 访问，
  否则 python-docx 会给没有页眉页脚的分节新建空白部件，导致正文首页
  页眉页脚整体消失。
* 文档没有 titlePg，type="first" 的页眉页脚引用属于残留：其页眉写死
  “2025届”、页脚写死“35”，LibreOffice 会采用它们。
"""
import re

from docx import Document
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"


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
        elif s <= start < e:
            out.append(t[: start - s] + new + (t[end - s:] if end <= e else ""))
        elif s < end <= e:
            out.append(t[end - s:])
        else:
            out.append("")
    for r, t in zip(runs, out):
        if (r.text or "") != t:
            r.text = t
    return 1


def replace_in_texts(nodes, old, new):
    """在若干 w:t 节点上做跨节点替换（页眉里的 '2025' 常被拆成 '20'+'2'+'5'）。"""
    texts = [(n.text or "") for n in nodes]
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
        elif s <= start < e:
            out.append(t[: start - s] + new + (t[end - s:] if end <= e else ""))
        elif s < end <= e:
            out.append(t[end - s:])
        else:
            out.append("")
    for n, t in zip(nodes, out):
        if (n.text or "") != t:
            n.text = t
    return 1


def main():
    doc = Document(DOCX)
    hits = 0
    for p in doc.paragraphs:
        while replace_in_paragraph(p, "2025", "2027"):
            hits += 1
        while replace_in_paragraph(p, "二〇二五", "二〇二七"):
            hits += 1
    print("正文替换:", hits)

    # 页眉页脚部件里的文字（跨 w:t 节点处理）
    part_fixed = 0
    for part in doc.part.related_parts.values():
        el = getattr(part, "element", None)
        if el is None or el.tag not in (qn("w:hdr"), qn("w:ftr")):
            continue
        for p in el.iter(qn("w:p")):
            nodes = [t for t in p.iter(qn("w:t"))]
            if nodes:
                while replace_in_texts(nodes, "2025", "2027"):
                    part_fixed += 1
    print("页眉页脚文字替换:", part_fixed)

    removed = 0
    for sec in doc.sections:
        sp = sec._sectPr
        for tag in ("w:headerReference", "w:footerReference"):
            for el in list(sp.findall(qn(tag))):
                if el.get(qn("w:type")) == "first":
                    sp.remove(el)
                    removed += 1
    print("移除 first 引用:", removed)

    doc.save(DOCX)

    d2 = Document(DOCX)
    for i, sec in enumerate(d2.sections, 1):
        sp = sec._sectPr
        print(f"节{i}: header={[h.get(qn('w:type')) for h in sp.findall(qn('w:headerReference'))]}"
              f" footer={[f.get(qn('w:type')) for f in sp.findall(qn('w:footerReference'))]}")
    for part in d2.part.related_parts.values():
        el = getattr(part, "element", None)
        if el is not None and el.tag == qn("w:hdr"):
            print(" 页眉文本:", [t.text for t in el.iter(qn("w:t")) if t.text])


if __name__ == "__main__":
    main()