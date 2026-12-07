# -*- coding: utf-8 -*-
import re, sys
from lxml import etree
from docx import Document

path = r"C:\Users\lys\Desktop\论文参考模版.docx"
d = Document(path)
out = []
def w(s=""):
    out.append(str(s))

sels = ['Normal', 'Heading 1', 'Heading 2', 'Heading 3', 'Caption', 'Normal (Web)']
for name in sels:
    try:
        st = d.styles[name]
    except KeyError:
        continue
    w(f"### STYLE {name}  type={st.type}")
    w(st.element.xml)
    w()

t = d.tables[6]
w("### TABLE 6 (leixing) tblPr")
w(t._tbl.tblPr.xml)
w()
w("### TABLE 6 row0 xml")
w(t.rows[0]._tr.xml[:5000])
w()
w("### TABLE 6 row1 xml")
w(t.rows[1]._tr.xml[:5000])
w()
w("### TABLE 15 tblPr")
t2 = d.tables[15]
w(t2._tbl.tblPr.xml)
w()
w("### TABLE 15 grid")
w(t2._tbl.tblGrid.xml if t2._tbl.tblGrid is not None else 'none')
w()
w("### TABLE 15 row0")
w(t2.rows[0]._tr.xml[:6000])
w()

for child in d.element.body.iterchildren():
    if child.tag.endswith('sdt'):
        w("### SDT (TOC)")
        w(etree.tostring(child, pretty_print=True, encoding='unicode')[:9000])
    if child.tag.endswith('sectPr'):
        w("### sectPr")
        w(etree.tostring(child, pretty_print=True, encoding='unicode'))

w("### parts")
for p in d.part.package.parts:
    w("  part: " + str(p.partname))

open(r"D:\code\BodyPlan\doc\thesis\_template_styles.txt","w",encoding="utf-8").write("\n".join(out))
print("ok", len(out))