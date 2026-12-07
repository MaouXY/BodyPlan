# -*- coding: utf-8 -*-
"""正文分节开启了 titlePg（首页不同），但首页页眉页脚引用被清掉了。

这里给正文分节的「首页」指向与默认相同的页眉/页脚部件，
使正文第 1 页也显示页眉与页码。
"""
import re

from lxml import etree
from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
R_ID = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"


def main():
    doc = Document(DOCX)
    sectPrs = list(doc.element.body.iter(qn("w:sectPr")))
    body_sect = doc.element.body.find(qn("w:sectPr")) or sectPrs[-1]
    # 取正文分节（最后一个 sectPr）
    target = sectPrs[-1]
    print("titlePg:", target.find(qn("w:titlePg")) is not None)

    hdr = {h.get(qn("w:type")): h.get(R_ID) for h in target.findall(qn("w:headerReference"))}
    ftr = {f.get(qn("w:type")): f.get(R_ID) for f in target.findall(qn("w:footerReference"))}
    print("默认页眉:", hdr, "| 默认页脚:", ftr)

    # 已有 first 就直接改指向；没有则新建，放在 default 引用之前
    def ensure(tag, rid, kind):
        el = None
        for e in target.findall(qn(tag)):
            if e.get(qn("w:type")) == "first":
                el = e
                break
        if el is None:
            el = OxmlElement(tag)
            el.set(qn("w:type"), "first")
            refs = target.findall(qn(tag))
            if refs:
                refs[0].addprevious(el)
            else:
                # headerReference 要排在 footerReference 之前
                anchor = target.find(qn("w:footerReference"))
                if anchor is not None:
                    anchor.addprevious(el)
                else:
                    target.insert(0, el)
        el.set(R_ID, rid)
        return el

    if hdr.get("default"):
        ensure("w:headerReference", hdr["default"], "header")
    if ftr.get("default"):
        ensure("w:footerReference", ftr["default"], "footer")

    doc.save(DOCX)

    d2 = Document(DOCX)
    t2 = list(d2.element.body.iter(qn("w:sectPr")))[-1]
    print("修正后:", etree.tostring(t2, encoding="unicode")[:400].replace("\n", ""))


if __name__ == "__main__":
    main()