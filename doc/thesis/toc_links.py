# -*- coding: utf-8 -*-
"""给目录加可点击跳转：为每个标题建 _Toc 书签，并把目录条目包成内部超链接。

只改结构、不改文字；页码与字体保持原样。
"""
import re
from pathlib import Path

from docx import Document
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

DOCX = Path("个性化健身管理系统的设计与实现_论文初稿.docx")
BASE_ID = 20100
TOCBM = "_Toc{}"


def add_bookmark(p_el, name, bid):
    bs = OxmlElement("w:bookmarkStart")
    bs.set(qn("w:id"), str(bid))
    bs.set(qn("w:name"), name)
    be = OxmlElement("w:bookmarkEnd")
    be.set(qn("w:id"), str(bid))
    pPr = p_el.find(qn("w:pPr"))
    if pPr is not None:
        pPr.addnext(bs)
    else:
        p_el.insert(0, bs)
    p_el.append(be)


def wrap_in_hyperlink(p_el, anchor):
    runs = p_el.findall(qn("w:r"))
    body_runs = [r for r in runs
                 if r.find(qn("w:fldChar")) is None and r.find(qn("w:instrText")) is None]
    if not body_runs:
        return 0
    hl = OxmlElement("w:hyperlink")
    hl.set(qn("w:anchor"), anchor)
    hl.set(qn("w:history"), "1")
    body_runs[0].addprevious(hl)
    for r in body_runs:
        hl.append(r)
    return len(body_runs)


def main():
    doc = Document(DOCX)
    body = doc.element.body

    heads = [p for p in doc.paragraphs if p.style.name.startswith("Heading")]
    print("标题数:", len(heads))

    sdt = body.find(qn("w:sdt"))
    entries = []
    for p in sdt.find(qn("w:sdtContent")).findall(qn("w:p")):
        txt = "".join(t.text or "" for t in p.iter(qn("w:t"))).strip()
        m = re.match(r"^(.+?)(\d+)$", txt)
        if m:
            entries.append((p, m.group(1).strip()))
    print("目录条目数:", len(entries))

    if len(heads) != len(entries):
        raise SystemExit(f"标题与目录条数不一致: {len(heads)} vs {len(entries)}")

    # 清掉旧的 _Toc 书签（若有）
    for bs in list(body.iter(qn("w:bookmarkStart"))):
        if (bs.get(qn("w:name")) or "").startswith("_Toc"):
            bs.getparent().remove(bs)

    names = []
    for i, p in enumerate(heads, 1):
        name = TOCBM.format(BASE_ID + i)
        add_bookmark(p._p, name, BASE_ID + i)
        names.append(name)
    print("新建书签:", len(names))

    wrapped = 0
    for (p_el, _title), name in zip(entries, names):
        wrapped += 1 if wrap_in_hyperlink(p_el, name) else 0
    print("加超链接的条目:", wrapped)

    doc.save(DOCX)

    # 校验
    d2 = Document(DOCX)
    b2 = d2.element.body
    bms = {x.get(qn("w:name")) for x in b2.iter(qn("w:bookmarkStart"))}
    anchors = [h.get(qn("w:anchor")) for h in b2.iter(qn("w:hyperlink"))]
    print("超链接总数:", len(anchors), "| 悬空锚点:",
          len([a for a in anchors if a not in bms]))
    print("书签总数:", len(bms))


if __name__ == "__main__":
    main()