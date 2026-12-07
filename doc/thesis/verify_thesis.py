# -*- coding: utf-8 -*-
"""Content-level self checks for the generated thesis."""
import io
import re
import sys
from collections import Counter

from docx import Document
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
W = "{http://schemas.openxmlformats.org/wordprocessingml/2006/main}"
A = "{http://schemas.openxmlformats.org/drawingml/2006/main}"


def main():
    d = Document(DOCX)
    body = d.element.body
    problems = []

    # walk body in order, record captions and the neighbouring element
    figs, tbls = [], []
    infos = []
    for el in body.iterchildren():
        tag = el.tag.split("}")[-1]
        if tag == "p":
            ppr = el.find(qn("w:pPr"))
            st = ppr.find(qn("w:pStyle")) if ppr is not None else None
            style = st.get(qn("w:val")) if st is not None else None
            text = "".join(t.text or "" for t in el.iter(qn("w:t")))
            has_img = bool(el.findall(".//" + A + "blip"))
            infos.append(("p", style, text, has_img))
        elif tag == "tbl":
            infos.append(("tbl", None, "", False))
        else:
            infos.append((tag, None, "", False))

    for i, (kind, style, text, has_img) in enumerate(infos):
        if kind != "p" or style != "6":
            continue
        m = re.match(r"图(\d+)\s", text)
        if m:
            after = infos[i - 1] if i else None
            figs.append((int(m.group(1)), text, bool(after and after[3])))
        m = re.match(r"表(\d+)\s", text)
        if m:
            nxt = infos[i + 1] if i + 1 < len(infos) else None
            tbls.append((int(m.group(1)), text, bool(nxt and nxt[0] == "tbl")))

    # 1. caption sequences
    if [f[0] for f in figs] != list(range(1, len(figs) + 1)):
        problems.append(f"figure numbers not sequential: {[f[0] for f in figs]}")
    if [t[0] for t in tbls] != list(range(1, len(tbls) + 1)):
        problems.append(f"table numbers not sequential: {[t[0] for t in tbls]}")

    # 2. every figure caption must directly follow an image paragraph
    for num, text, after_img in figs:
        if not after_img:
            problems.append(f"figure caption without image above: {text}")

    # 3. every table caption must directly precede a table
    for num, text, before_tbl in tbls:
        if not before_tbl:
            problems.append(f"table caption not followed by a table: {text}")

    # 4. references in text exist
    body_text = "".join(t.text or "" for t in body.iter(qn("w:t")))
    fig_refs = sorted({int(x) for x in re.findall(r"图(\d+)", body_text)})
    tbl_refs = sorted({int(x) for x in re.findall(r"表(\d+)", body_text)})
    fig_max = len(figs)
    tbl_max = len(tbls)
    bad_fig = [n for n in fig_refs if n > fig_max]
    bad_tbl = [n for n in tbl_refs if n > tbl_max]
    if bad_fig:
        problems.append(f"text references missing figures: {bad_fig}")
    if bad_tbl:
        problems.append(f"text references missing tables: {bad_tbl}")

    # 5. template leftovers
    for word in ("濒危", "动物管理", "轮播图", "论坛", "公告管理"):
        if word in body_text:
            problems.append(f"template text still present: {word}")

    # 6. reference list
    refs = re.findall(r"\[(\d+)\] ", body_text)
    if len(refs) < 10:
        problems.append(f"too few references: {len(refs)}")

    # 7. TOC entries carry page numbers
    sdt = body[32]
    toc_paras = []
    for p in sdt.iter(qn("w:p")):
        ppr = p.find(qn("w:pPr"))
        st = ppr.find(qn("w:pStyle")) if ppr is not None else None
        if st is not None and st.get(qn("w:val")) in ("14", "17", "8"):
            txt = "".join(t.text or "" for t in p.iter(qn("w:t")))
            toc_paras.append(txt)
    no_page = [t for t in toc_paras if not re.search(r"\d+$", t)]
    if no_page:
        problems.append(f"toc entries without page number: {no_page[:3]}")

    # 8. chapter count and abstract
    styles = Counter()
    for p in body.iter(qn("w:p")):
        ppr = p.find(qn("w:pPr"))
        st = ppr.find(qn("w:pStyle")) if ppr is not None else None
        styles[st.get(qn("w:val")) if st is not None else "none"] += 1
    if styles.get("2", 0) != 9:
        problems.append(f"expected 9 level-1 headings, got {styles.get('2')}")

    print("figures:", len(figs), "tables:", len(tbls), "toc entries:", len(toc_paras))
    print("figure refs:", fig_refs)
    print("table refs:", tbl_refs)
    print("heading counts: h1=%d h2=%d h3=%d" % (styles.get("2", 0), styles.get("3", 0), styles.get("4", 0)))
    print("chars:", len(body_text))
    if problems:
        print("\nPROBLEMS:")
        for p in problems:
            print(" -", p)
        sys.exit(1)
    print("\nall content checks passed")


if __name__ == "__main__":
    main()