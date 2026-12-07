# -*- coding: utf-8 -*-
"""给正文分节的首页补上页眉引用（指向相邻分节在用的页眉部件）。"""
import re

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
R_ID = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"


def text_of(part):
    el = getattr(part, "element", None)
    if el is None:
        return ""
    return "".join(t.text or "" for t in el.iter(qn("w:t")))


def main():
    doc = Document(DOCX)
    sectPrs = list(doc.element.body.iter(qn("w:sectPr")))
    target = sectPrs[-1]

    # 找一个含“毕业论文”的页眉部件
    rid = None
    for sp in sectPrs:
        for h in sp.findall(qn("w:headerReference")):
            r = h.get(R_ID)
            if r and "毕业论文" in text_of(doc.part.related_parts[r]):
                rid = r
                break
        if rid:
            break
    print("选用的页眉部件:", rid, "|", text_of(doc.part.related_parts[rid]) if rid else None)
    if not rid:
        raise SystemExit("没找到页眉部件")

    existing = {h.get(qn("w:type")): h for h in target.findall(qn("w:headerReference"))}
    el = existing.get("first")
    if el is None:
        el = OxmlElement("w:headerReference")
        el.set(qn("w:type"), "first")
        anchor = target.find(qn("w:headerReference"))
        if anchor is None:
            anchor = target.find(qn("w:footerReference"))
        if anchor is not None:
            anchor.addprevious(el)
        else:
            target.insert(0, el)
    el.set(R_ID, rid)
    doc.save(DOCX)

    d2 = Document(DOCX)
    t2 = list(d2.element.body.iter(qn("w:sectPr")))[-1]
    print("正文分节引用:", [(e.tag.split('}')[-1], e.get(qn("w:type")), e.get(R_ID))
                            for e in t2 if e.tag in (qn("w:headerReference"), qn("w:footerReference"))])


if __name__ == "__main__":
    main()