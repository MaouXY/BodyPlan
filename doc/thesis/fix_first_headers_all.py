# -*- coding: utf-8 -*-
"""给每个分节的「首页页眉」补上与默认页眉相同的引用。

分节都开启了 titlePg（首页不同），原先的首页页眉引用被清掉后，
摘要、目录、正文第 1 页都没有页眉了。这里按“沿用上一节默认页眉”的规则补齐。
"""
from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
R_ID = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"


def main():
    doc = Document(DOCX)
    sps = list(doc.element.body.iter(qn("w:sectPr")))
    effective = None
    report = []
    for idx, sp in enumerate(sps, 1):
        own = None
        for h in sp.findall(qn("w:headerReference")):
            if h.get(qn("w:type")) == "default":
                own = h.get(R_ID)
        if own:
            effective = own
        if idx == 1 or effective is None:      # 封面保持无页眉
            report.append((idx, own, None))
            continue

        first = None
        for h in sp.findall(qn("w:headerReference")):
            if h.get(qn("w:type")) == "first":
                first = h
        if first is None:
            first = OxmlElement("w:headerReference")
            first.set(qn("w:type"), "first")
            anchor = sp.find(qn("w:headerReference"))
            if anchor is None:
                anchor = sp.find(qn("w:footerReference"))
            if anchor is not None:
                anchor.addprevious(first)
            else:
                sp.insert(0, first)
        first.set(R_ID, effective)
        report.append((idx, own, effective))

    doc.save(DOCX)
    for idx, own, eff in report:
        print(f"节{idx}: 自身默认页眉={own} -> 首页页眉={eff}")


if __name__ == "__main__":
    main()