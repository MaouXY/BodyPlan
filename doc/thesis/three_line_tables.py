# -*- coding: utf-8 -*-
"""把论文正文表格统一改为三线表。

三线表：顶线 1.5 磅、栏目线 0.75 磅、底线 1.5 磅；去掉所有内部横线与竖线，
左右外框不画。封面用的版式表格（前 6 个）保持原样。
"""
import os
from pathlib import Path

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = Path(os.environ.get("THESIS_DOCX") or
            (Path(__file__).parent / "个性化健身管理系统的设计与实现_论文初稿.docx"))
COVER_TABLES = 6          # 前 6 个是封面版式表（学院/专业/学号/姓名/指导教师/第二指导教师）
TOP_SZ, HEAD_SZ, BOTTOM_SZ = "12", "6", "12"


def edge(parent, tag, val, sz="0"):
    el = parent.find(qn(tag))
    if el is None:
        el = OxmlElement(tag)
        parent.append(el)
    el.set(qn("w:val"), val)
    el.set(qn("w:sz"), sz)
    el.set(qn("w:space"), "0")
    el.set(qn("w:color"), "auto")
    return el


def three_line(table):
    tblPr = table._tbl.tblPr
    borders = tblPr.find(qn("w:tblBorders"))
    if borders is None:
        borders = OxmlElement("w:tblBorders")
        # tblBorders 必须位于 shd/tblLayout/tblCellMar/tblLook 之前
        anchor = None
        for tag in ("w:shd", "w:tblLayout", "w:tblCellMar", "w:tblLook"):
            anchor = tblPr.find(qn(tag))
            if anchor is not None:
                break
        if anchor is not None:
            anchor.addprevious(borders)
        else:
            tblPr.append(borders)
    edge(borders, "w:top", "single", TOP_SZ)
    edge(borders, "w:bottom", "single", BOTTOM_SZ)
    edge(borders, "w:left", "nil")
    edge(borders, "w:right", "nil")
    edge(borders, "w:insideH", "nil")
    edge(borders, "w:insideV", "nil")

    # 表头下沿用 0.75 磅栏目线；末行补 1.5 磅底线；其余单元格不画线
    last = len(table.rows) - 1
    for ri, row in enumerate(table.rows):
        for cell in row.cells:
            tcPr = cell._tc.get_or_add_tcPr()
            tcb = tcPr.find(qn("w:tcBorders"))
            if tcb is None:
                tcb = OxmlElement("w:tcBorders")
                anchor = None
                for tag in ("w:shd", "w:noWrap", "w:tcMar", "w:textDirection",
                            "w:tcFitText", "w:vAlign", "w:hideMark"):
                    anchor = tcPr.find(qn(tag))
                    if anchor is not None:
                        break
                if anchor is not None:
                    anchor.addprevious(tcb)
                else:
                    tcPr.append(tcb)
            if ri == 0:
                edge(tcb, "w:top", "single", TOP_SZ)
                edge(tcb, "w:bottom", "single", HEAD_SZ if last else "nil")
                edge(tcb, "w:left", "nil")
                edge(tcb, "w:right", "nil")
            elif ri == last:
                edge(tcb, "w:bottom", "single", BOTTOM_SZ)
                edge(tcb, "w:top", "nil")
                edge(tcb, "w:left", "nil")
                edge(tcb, "w:right", "nil")
            else:
                for tag in ("w:top", "w:bottom", "w:left", "w:right"):
                    edge(tcb, tag, "nil")


def main():
    doc = Document(DOCX)
    changed = 0
    for i, t in enumerate(doc.tables):
        if i < COVER_TABLES:
            continue
        three_line(t)
        changed += 1
    doc.save(DOCX)
    print("改为三线表的表格:", changed)

    d2 = Document(DOCX)
    ok = 0
    for i, t in enumerate(d2.tables):
        if i < COVER_TABLES:
            continue
        b = t._tbl.tblPr.find(qn("w:tblBorders"))
        vals = {tag: (b.find(qn("w:" + tag)).get(qn("w:val")) if b.find(qn("w:" + tag)) is not None else None)
                for tag in ("top", "bottom", "insideH", "insideV")}
        if vals["top"] == "single" and vals["bottom"] == "single" \
                and vals["insideH"] == "nil" and vals["insideV"] == "nil":
            ok += 1
    print("校验通过的三线表:", ok, "/", changed)


if __name__ == "__main__":
    main()