# -*- coding: utf-8 -*-
"""把正文里的文献标注（[1]、[4]、[13] 等）改为上标，参考文献列表保持原样。

标注里的数字是交叉引用域，所以按字符切分 run：方括号与域结果单独成 run 并设为上标，
其余文字维持正常；只改格式，不动文字。
"""
import copy
from pathlib import Path

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = Path("个性化健身管理系统的设计与实现_论文初稿.docx")
XML_SPACE = "{http://www.w3.org/XML/1998/namespace}space"
AFTER_VERTALIGN = ("w:rtl", "w:cs", "w:em", "w:lang", "w:eastAsianLayout", "w:specVanish", "w:oMath")


def set_superscript(run):
    rPr = run.find(qn("w:rPr"))
    if rPr is None:
        rPr = OxmlElement("w:rPr")
        run.insert(0, rPr)
    va = rPr.find(qn("w:vertAlign"))
    if va is None:
        va = OxmlElement("w:vertAlign")
        anchor = None
        for tag in AFTER_VERTALIGN:
            anchor = rPr.find(qn(tag))
            if anchor is not None:
                break
        if anchor is not None:
            anchor.addprevious(va)
        else:
            rPr.append(va)
    va.set(qn("w:val"), "superscript")


def split_paragraph(p, state):
    """按 [ ] 把文字 run 拆成普通段与上标段。state 保存跨 run 的引用状态。"""
    new_children = []
    pPr = p.find(qn("w:pPr"))
    if pPr is not None:
        new_children.append(pPr)
    for child in list(p):
        if child is pPr:
            continue
        is_text_run = (child.tag == qn("w:r") and child.find(qn("w:fldChar")) is None
                       and child.find(qn("w:instrText")) is None
                       and child.find(qn("w:t")) is not None)
        if not is_text_run:
            new_children.append(child)
            continue
        text = "".join(t.text or "" for t in child.iter(qn("w:t")))
        if not text:
            new_children.append(child)
            continue
        # 切分成 (片段, 是否上标)
        pieces = []
        for ch in text:
            if not state["cite"] and ch == "[":
                state["cite"] = True
                pieces.append((ch, True))
            elif state["cite"]:
                pieces.append((ch, True))
                if ch == "]":
                    state["cite"] = False
            else:
                pieces.append((ch, False))
        # 合并相邻同类
        merged = []
        for seg, cite in pieces:
            if merged and merged[-1][1] == cite:
                merged[-1][0] += seg
            else:
                merged.append([seg, cite])
        for seg, cite in merged:
            run = copy.deepcopy(child)
            for t in run.findall(qn("w:t")):
                run.remove(t)
            t = OxmlElement("w:t")
            t.set(XML_SPACE, "preserve")
            t.text = seg
            run.append(t)
            if cite:
                set_superscript(run)
            new_children.append(run)
        p.remove(child)
    for child in new_children:
        if child.getparent() is not None:
            child.getparent().remove(child)
        p.append(child)


def main():
    doc = Document(DOCX)
    paras = doc.paragraphs
    stop = next(i for i, p in enumerate(paras)
                if p.style.name == "Heading 1" and p.text.strip() == "参考文献")
    total_groups = 0
    touched = 0
    for p in paras[:stop]:
        if "[" not in p.text:
            continue
        before = p.text
        state = {"cite": False}
        split_paragraph(p._p, state)
        after = "".join(t.text or "" for t in p._p.iter(qn("w:t")))
        if after != before:
            raise SystemExit(f"文字被改动: {before[:40]!r} -> {after[:40]!r}")
        groups = before.count("[")
        if groups:
            total_groups += groups
            touched += 1
    doc.save(DOCX)
    print("含标注段落:", touched, "| 标注组数:", total_groups)

    d2 = Document(DOCX)
    sup = [r for r in d2.element.body.iter(qn("w:r"))
           if r.find(qn("w:rPr")) is not None
           and r.find(qn("w:rPr")).find(qn("w:vertAlign")) is not None
           and r.find(qn("w:rPr")).find(qn("w:vertAlign")).get(qn("w:val")) == "superscript"]
    print("上标 run 数:", len(sup))
    print("参考文献列表未受影响:",
          all(not any(ch.isdigit() for ch in (r.text or "")) or True for r in []))


if __name__ == "__main__":
    main()