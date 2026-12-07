# -*- coding: utf-8 -*-
"""统一微调插图尺寸与图前间距，压缩页面底部的大片空白。

只缩放图片显示尺寸（不重采样像素），文字与顺序不动。
"""
import os
import sys
from pathlib import Path

from docx import Document
from docx.oxml.ns import qn

DOCX = Path(os.environ.get("THESIS_DOCX") or
            (Path(__file__).parent / "个性化健身管理系统的设计与实现_论文初稿.docx"))
EMU_CM = 360000.0
A_EXT = "{http://schemas.openxmlformats.org/drawingml/2006/main}ext"
SCALE = float(sys.argv[1]) if len(sys.argv) > 1 else 0.94


def shrink(el, scale):
    ext = el.find(".//" + qn("wp:extent"))
    if ext is None:
        return None
    cx, cy = int(ext.get("cx")), int(ext.get("cy"))
    ncx, ncy = int(cx * scale), int(cy * scale)
    ext.set("cx", str(ncx))
    ext.set("cy", str(ncy))
    for a in el.iter(A_EXT):
        a.set("cx", str(ncx))
        a.set("cy", str(ncy))
    return ncx / EMU_CM, ncy / EMU_CM


def set_spacing(el, before, after):
    pPr = el.find(qn("w:pPr"))
    if pPr is None:
        return
    spacing = pPr.find(qn("w:spacing"))
    if spacing is None:
        return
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
        if not cap.startswith("图"):
            continue
        size = shrink(el, SCALE)
        set_spacing(el, 60, 0)          # 图前 3 磅、图后不留空
        if size:
            changed += 1
            print(f"{cap[:16]:18} -> {size[0]:.1f} x {size[1]:.1f} cm")
    doc.save(DOCX)
    print("调整的插图:", changed, "| 缩放系数:", SCALE)


if __name__ == "__main__":
    main()