# -*- coding: utf-8 -*-
from lxml import etree
from docx import Document

d = Document(r"C:\Users\lys\Desktop\论文参考模版.docx")
W = '{http://schemas.openxmlformats.org/wordprocessingml/2006/main}'
body = d.element.body
for i, ch in enumerate(body.iterchildren()):
    tag = ch.tag.split('}')[-1]
    sect = ch.find(f'{W}pPr/{W}sectPr')
    if tag == 'p':
        p_el = ch.find(f'{W}pPr/{W}sectPr')
        txt = ''.join(t.text or '' for t in ch.iter(f'{W}t'))
        print(f"[{i}] p sectPr={'YES' if p_el is not None else ''} text={txt[:45]!r}")
    elif tag == 'sdt':
        inner_sect = ch.find(f'.//{W}sectPr')
        print(f"[{i}] SDT sectPr_inside={'YES' if inner_sect is not None else ''}")
    else:
        print(f"[{i}] {tag} sectPr_inside={'YES' if ch.find(f'.//{W}sectPr') is not None else ''}")
    if i > 40:
        break