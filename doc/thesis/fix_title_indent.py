# -*- coding: utf-8 -*-
"""封面的「题目」改成悬挂缩进：第一行是标签，折行后与题目正文左对齐。"""
from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
LEFT = 1871        # 题目正文起始位置（twips，约 3.3 cm）
HANG = 1320        # 标签宽度（约 2.33 cm），首行回退这么多


def main():
    doc = Document(DOCX)
    target = None
    for p in doc.paragraphs[:12]:
        if p.text.strip().startswith("题"):
            target = p
            break
    if target is None:
        raise SystemExit("没找到题目段落")

    p = target
    p.alignment = 1                     # 左对齐（靠缩进控制位置）
    pPr = p._p.get_or_add_pPr()

    # 缩进：左 3.3cm，悬挂 2.33cm
    ind = pPr.find(qn("w:ind"))
    if ind is None:
        ind = OxmlElement("w:ind")
        pPr.append(ind)
    for attr in ("w:firstLine", "w:firstLineChars", "w:leftChars", "w:right", "w:rightChars"):
        if ind.get(qn(attr)) is not None:
            del ind.attrib[qn(attr)]
    ind.set(qn("w:left"), str(LEFT))
    ind.set(qn("w:hanging"), str(HANG))

    # 制表位对齐到题目起始位置
    tabs = pPr.find(qn("w:tabs"))
    if tabs is None:
        tabs = OxmlElement("w:tabs")
        ind.addprevious(tabs)
    for t in list(tabs):
        tabs.remove(t)
    tab = OxmlElement("w:tab")
    tab.set(qn("w:val"), "left")
    tab.set(qn("w:pos"), str(LEFT))
    tabs.append(tab)

    # 文本：标签 + 制表符 + 题目
    runs = p.runs
    title = ""
    for r in runs:
        if "基于" in (r.text or ""):
            title = r.text.strip()
    if not title:
        raise SystemExit("没找到题目正文")
    runs[0].text = "题　目"
    if len(runs) > 1:
        runs[1].text = "\t"
    else:
        runs[0].text = "题　目\t"
    if len(runs) > 2:
        runs[2].text = title
        for r in runs[3:]:
            r.text = ""

    doc.save(DOCX)
    print("题目段落已改为悬挂缩进 | 标签:", repr(runs[0].text), "| 题目:", title[:20], "…")
    d2 = Document(DOCX)
    for q in d2.paragraphs[:12]:
        if q.text.strip().startswith("题"):
            print("校验:", repr(q.text[:40]), "| 对齐:", q.alignment)
            break


if __name__ == "__main__":
    main()