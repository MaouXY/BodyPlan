# -*- coding: utf-8 -*-
"""Scratch experiment: does dropping one blank line on the cover remove the
extra blank page between the cover and the Chinese abstract?"""
import json
import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import build_thesis as bt  # noqa: E402
from pdf_outline import Pdf  # noqa: E402

NODE = (r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources\runtime"
        r"\primary-runtime\dependencies\node\bin\node.exe")
CLI = (r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources"
       r"\app.asar.unpacked\dsh\node_modules\@deepseek-ai\libreoffice-kit\lib\cli.js")


def build(drop_index, out):
    pages = {}
    pj = os.path.join(HERE, "_pages.json")
    if os.path.exists(pj):
        with open(pj, encoding="utf-8") as f:
            pages = json.load(f)
    b = bt.Builder(pages)
    b.fix_cover_break()
    if drop_index is not None:
        el = b.kids[drop_index]
        b.body.remove(el)
    b.fill_front()
    b.build_body()
    b.build_toc()
    b.doc.save(out)


def check(out):
    pdf = out.replace(".docx", ".pdf")
    if os.path.exists(pdf):
        os.remove(pdf)
    r = subprocess.run([NODE, CLI, "convert", "--input", out, "--output", pdf],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0:
        return f"convert failed: {r.stderr[:200]}"
    p = Pdf(pdf)
    o = p.outline()
    return f"pages={len(p.page_list())} chapter1={o[0][2]}"


if __name__ == "__main__":
    for idx in (18, 16, None):
        out = os.path.join(HERE, "preview", f"test_drop{idx}.docx")
        build(idx, out)
        print(f"drop kids[{idx}]:", check(out))