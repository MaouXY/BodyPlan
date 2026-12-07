# -*- coding: utf-8 -*-
"""Dump cover, abstract runs, TOC structure and table row XML for the builder."""
import sys
from lxml import etree
from docx import Document

W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
DOC = r"C:\Users\lys\Desktop\论文参考模版.docx"


def qn(tag):
    return W + tag


d = Document(DOC)
body = d.element.body
kids = list(body.iterchildren())

out = []
out.append("=========== COVER PARAGRAPHS 0..21 ===========")
for i in range(0, 22):
    el = kids[i]
    if el.tag == qn('p'):
        out.append(f"[{i}] P style={el.find(qn('pPr')) is not None}")
        for r in el.findall(qn('r')):
            t = ''.join(x.text or '' for x in r.iter(qn('t')))
            rpr = r.find(qn('rPr'))
            fonts = rpr.find(qn('rFonts')) if rpr is not None else None
            sz = rpr.find(qn('sz')) if rpr is not None else None
            b = rpr.find(qn('b')) if rpr is not None else None
            out.append(f"    run {t!r} ea={fonts.get(qn('eastAsia')) if fonts is not None else None} "
                       f"ascii={fonts.get(qn('ascii')) if fonts is not None else None} "
                       f"sz={sz.get(qn('val')) if sz is not None else None} bold={b is not None}")
    else:
        out.append(f"[{i}] {el.tag.split('}')[-1]}")

out.append("=========== COVER TABLES ===========")
for ti, tbl in enumerate(d.tables[:5]):
    out.append(f"-- table {ti} rows={len(tbl.rows)} cols={len(tbl.columns)}")
    for ri, row in enumerate(tbl.rows):
        cells = []
        for c in row.cells:
            cells.append(c.text.replace('\n', '|'))
        out.append(f"   row{ri}: {cells}")

out.append("=========== ABSTRACT RUNS ===========")
for i in (24, 26, 29, 31):
    el = kids[i]
    pPr = el.find(qn('pPr'))
    style = pPr.find(qn('pStyle')) if pPr is not None else None
    out.append(f"[{i}] pStyle={style.get(qn('val')) if style is not None else None}")
    for r in el.findall(qn('r')):
        t = ''.join(x.text or '' for x in r.iter(qn('t')))
        rpr = r.find(qn('rPr'))
        fonts = rpr.find(qn('rFonts')) if rpr is not None else None
        sz = rpr.find(qn('sz')) if rpr is not None else None
        b = rpr.find(qn('b')) if rpr is not None else None
        out.append(f"    run {t[:40]!r} ea={fonts.get(qn('eastAsia')) if fonts is not None else None} "
                   f"sz={sz.get(qn('val')) if sz is not None else None} bold={b is not None}")

out.append("=========== TOC SDT ===========")
sdt = kids[32]
for p in sdt.iter(qn('p')):
    pPr = p.find(qn('pPr'))
    style = pPr.find(qn('pStyle')) if pPr is not None else None
    txt = ''.join(t.text or '' for t in p.iter(qn('t')))
    has_sect = p.find(qn('pPr') + '/' + qn('sectPr')) if pPr is not None else None
    out.append(f"  p style={style.get(qn('val')) if style is not None else None} "
               f"sect={'Y' if pPr is not None and pPr.find(qn('sectPr')) is not None else ''} text={txt[:50]!r}")
    if style is not None and style.get(qn('val')) in ('14', '17', '18'):
        out.append("    XML: " + etree.tostring(p, encoding='unicode')[:1200].replace('\n', ' '))

out.append("=========== TABLE 6 dims + body row ===========")
tbl = d.tables[6]
out.append(f"rows={len(tbl.rows)} cols={len(tbl.columns)}")
out.append(etree.tostring(tbl.rows[1]._tr, encoding='unicode')[:3000].replace('\n', ' '))

out.append("=========== HEADING SAMPLES ===========")
for i in (34, 35, 76, 36):
    el = kids[i]
    out.append(f"[{i}] " + etree.tostring(el, encoding='unicode')[:1600].replace('\n', ' '))

with open(r"D:\code\BodyPlan\doc\thesis\_build_probe.txt", "w", encoding="utf-8") as f:
    f.write("\n".join(out))
print("written")