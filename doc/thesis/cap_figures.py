# -*- coding: utf-8 -*-
"""按高度上限统一约束插图尺寸，让插图尽量落在正文剩余空间里。

不重采样像素，只改显示尺寸；文字不动。图前间距统一为 3 磅、图后 0。
"""
import os
import sys
from pathlib import Path

from docx import Document
from docx.oxml.ns import qn
from docx.shared import Cm

DOCX = Path(os.environ.get("THESIS_DOCX") or
            (Path(__file__).parent / "个性化健身管理系统的设计与实现_论文初稿.docx"))
EMU_CM = 360000.0
A_EXT = "{http://schemas.openxmlformats.org/drawingml/2006/main}ext"
MAX_H = float(sys.argv[1]) if len(sys.argv) > 1 else 9.3
KEEP = ("图18",)          # 整页算法流程图保持原尺寸


def resize(el, max_h_cm):
    ext = el.find(".//" + qn("wp:extent"))
    if ext is None:
        return None, False
    cx, cy = int(ext.get("cx")), int(ext.get("cy"))
    h_cm, w_cm = cy / EMU_CM, cx / EMU_CM
    if h_cm <= max_h_cm + 0.01:
        return (w_cm, h_cm), False
    scale = max_h_cm / h_cm
    ncx, ncy = int(cx * scale), int(cy * scale)
    ext.set("cx", str(ncx))
    ext.set("cy", str(ncy))
    for a in el.iter(A_EXT):
        a.set("cx", str(ncx))
        a.set("cy", str(ncy))
    return (ncx / EMU_CM, ncy / EMU_CM), True


def set_spacing(el, before, after):
    pPr = el.find(qn("w:pPr"))
    spacing = pPr.find(qn("w:spacing")) if pPr is not None else None
    if spacing is not None:
        spacing.set(qn("w:before"), str(before))
        spacing.set(qn("w:after"), str(after))


def main():
    doc = Document(DOCX)
    kids = list(doc.element.body.iterchildren())
    changed = 0
    for i, el in enumerate(kids):
        if el.tag != qn("w:p") or el.find(".//" + qn("w:drawing")) is None:
            continue
        nxt = kids[i + 1] if i + 1 < len(kids) else None
        cap = "".join(x.text or "" for x in nxt.iter(qn("w:t"))).strip() if nxt is not None else ""
        if not cap.startswith("图") or any(k in cap for k in KEEP):
            continue
        (w, h), did = resize(el, MAX_H)
        set_spacing(el, 60, 0)
        if did:
            changed += 1
            print(f"{cap[:18]:20} -> {w:.1f} x {h:.1f} cm")
    doc.save(DOCX)
    print("按高度上限调整:", changed, "张 | 上限", MAX_H, "cm")


if __name__ == "__main__":
    main()