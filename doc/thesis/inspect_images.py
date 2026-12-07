# -*- coding: utf-8 -*-
from docx import Document
from lxml import etree

path = r"C:\Users\lys\Desktop\论文参考模版.docx"
d = Document(path)
W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
WP = '{http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing}'
A = '{http://schemas.openxmlformats.org/drawingml/2006/main}'

out = []
i = 0
for p in d.paragraphs:
    txt = p.text
    for ext in p._p.iter(WP+'extent'):
        cx = int(ext.get('cx')); cy = int(ext.get('cy'))
        # find following caption
        out.append((i, cx/360000.0, cy/360000.0, txt[:40]))
    i += 1

print(f"{'para':>5} {'w_cm':>7} {'h_cm':>7}  text")
for r in out:
    print(f"{r[0]:>5} {r[1]:7.2f} {r[2]:7.2f}  {r[3]}")
print("total images:", len(out))