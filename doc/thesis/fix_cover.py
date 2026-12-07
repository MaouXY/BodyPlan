# -*- coding: utf-8 -*-
"""修整封面：题目行间距、指导教师标签折行、第二指导教师行、日期排版、封面页眉。"""
import copy

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
R_ID = "{http://schemas.openxmlformats.org/officeDocument/2006/relationships}id"


def set_cell_text(cell, text, jc="center"):
    p = cell.paragraphs[0]
    for extra in cell.paragraphs[1:]:
        extra._p.getparent().remove(extra._p)
    runs = p.runs
    if runs:
        runs[0].text = text
        for r in runs[1:]:
            r._r.getparent().remove(r._r)
    else:
        p.add_run(text)
    pPr = p._p.get_or_add_pPr()
    for el in pPr.findall(qn("w:jc")):
        pPr.remove(el)
    j = OxmlElement("w:jc")
    j.set(qn("w:val"), jc)
    pPr.append(j)


def main():
    doc = Document(DOCX)

    # 1) 指导教师这一行的标签太窄，16 磅 11 个字放不下：加宽标签列
    t4 = doc.tables[4]
    grid = t4._tbl.find(qn("w:tblGrid")).findall(qn("w:gridCol"))
    for g, w in zip(grid, (3900, 2700)):
        g.set(qn("w:w"), str(w))
    for cell, w in zip(t4.rows[0].cells, (3900, 2700)):
        tcW = cell._tc.tcPr.find(qn("w:tcW"))
        if tcW is not None:
            tcW.set(qn("w:w"), str(w))
    set_cell_text(t4.rows[0].cells[0], "指导教师姓名（职称）：", "center")

    # 2) “第二指导教师”原本是普通段落，改成与上面同样的表格行
    para = None
    for p in doc.paragraphs:
        if p.text.strip().startswith("第二指导教师"):
            para = p
            break
    if para is not None:
        new_tbl = copy.deepcopy(t4._tbl)
        para._p.addprevious(new_tbl)
        from docx.table import Table
        nt = Table(new_tbl, doc.tables[0]._parent)
        set_cell_text(nt.rows[0].cells[0], "第二指导教师（职称）：", "center")
        set_cell_text(nt.rows[0].cells[1], "无", "center")
        para._p.getparent().remove(para._p)
        print("第二指导教师改为表格行")

    # 3) 题目行与上一行贴太近：加 12 磅段前距
    for p in doc.paragraphs:
        if p.text.strip().startswith("题 目"):
            pPr = p._p.get_or_add_pPr()
            sp = pPr.find(qn("w:spacing"))
            if sp is None:
                sp = OxmlElement("w:spacing")
                pPr.append(sp)
            sp.set(qn("w:before"), "240")
            print("题目行段前距 12 磅")
            break

    # 4) 日期：去掉多余空格、居中
    for p in doc.paragraphs:
        if "二〇二七" in p.text:
            for r in p.runs:
                if r.text:
                    r.text = r.text.replace("二〇二七年  五 月", "二〇二七年五月")
            p.alignment = 1
            pPr = p._p.get_or_add_pPr()
            ind = pPr.find(qn("w:ind"))
            if ind is not None:
                for attr in ("w:left", "w:firstLine", "w:firstLineChars", "w:leftChars"):
                    if ind.get(qn(attr)) is not None:
                        ind.set(qn(attr), "0")
            print("日期行:", repr(p.text))
            break

    # 5) 封面页不应该有页眉：把该节“首页页眉”指向一个空页眉部件
    sec = doc.sections[0]
    first = None
    for h in sec._sectPr.findall(qn("w:headerReference")):
        if h.get(qn("w:type")) == "first":
            first = h
    empty = None
    for rid, part in doc.part.related_parts.items():
        el = getattr(part, "element", None)
        if el is not None and el.tag == qn("w:hdr"):
            if not "".join(t.text or "" for t in el.iter(qn("w:t"))).strip():
                empty = rid
                break
    if first is not None and empty:
        first.set(R_ID, empty)
        print("封面首页页眉改指向空页眉:", empty)
    elif first is not None:
        # 没有现成的空页眉：清空当前首页页眉文字
        rid = first.get(R_ID)
        part = doc.part.related_parts[rid]
        for t in part.element.iter(qn("w:t")):
            t.text = ""
        print("已清空封面首页页眉文字:", rid)

    doc.save(DOCX)


if __name__ == "__main__":
    main()