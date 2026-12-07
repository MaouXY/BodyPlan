# -*- coding: utf-8 -*-
"""清理失效的「首页页眉页脚」引用，并把页眉里的届数改为 2027。

文档没有设置 titlePg（奇偶页/首页不同都未开启），但残留了 type="first" 的
页眉页脚引用：其中首页页脚里写死了「35」，首页页眉里写死了「2025届」。
LibreOffice 会采用它们，导致正文第 1 页页码显示 35、页眉显示 2025。
"""
import re

from docx import Document
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
R_ID = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"


def main():
    doc = Document(DOCX)
    removed = 0
    for sec in doc.sections:
        sp = sec._sectPr
        for tag in ("w:headerReference", "w:footerReference"):
            for el in list(sp.findall(qn(tag))):
                if el.get(qn("w:type")) == "first":
                    sp.remove(el)
                    removed += 1
    print("移除首页页眉页脚引用:", removed)

    # 逐个 header 部件修文本
    fixed = 0
    for rid, part in list(doc.part.related_parts.items()):
        if not hasattr(part, "element"):
            continue
        el = part.element
        if el.tag != qn("w:hdr"):
            continue
        for t in el.iter(qn("w:t")):
            if t.text and "2025" in t.text:
                t.text = t.text.replace("2025", "2027")
                fixed += 1
    print("页眉文本替换:", fixed)

    doc.save(DOCX)

    d2 = Document(DOCX)
    for i, sec in enumerate(d2.sections, 1):
        sp = sec._sectPr
        print(f"节{i} headerRefs:", [h.get(qn("w:type")) for h in sp.findall(qn("w:headerReference"))],
              "| footerRefs:", [f.get(qn("w:type")) for f in sp.findall(qn("w:footerReference"))])
    for rid, part in d2.part.related_parts.items():
        if getattr(part, "element", None) is not None and part.element.tag == qn("w:hdr"):
            texts = [t.text for t in part.element.iter(qn("w:t")) if t.text]
            print("页眉部件:", texts)


if __name__ == "__main__":
    main()