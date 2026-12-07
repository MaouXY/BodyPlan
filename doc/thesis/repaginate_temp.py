# -*- coding: utf-8 -*-
"""对指定 docx 做「转换 PDF → 同步目录页码」的定点循环，用于临时副本。

用法: python repaginate_temp.py <docx> <pdf输出>
"""
import re
import subprocess
import sys
from pathlib import Path

from docx import Document
from docx.oxml.ns import qn

sys.path.insert(0, str(Path(__file__).parent))
from pdf_outline import Pdf  # noqa: E402

NODE = r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\node\bin\node.exe"
CLI = r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources\app.asar.unpacked\dsh\node_modules\@deepseek-ai\libreoffice-kit\lib\cli.js"
FRONT = 5


def convert(docx, out):
    out = Path(out)
    if out.exists():
        out.unlink()
    r = subprocess.run([NODE, CLI, "convert", "--input", str(docx), "--output", str(out)],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0:
        print(r.stdout[-400:], r.stderr[-400:])
        raise SystemExit("转换失败")
    return Pdf(str(out))


def sync(doc, pdf):
    pages = {t: pg - FRONT for _l, t, pg in pdf.outline()}
    changed = 0
    sdt = doc.element.body.find(qn("w:sdt"))
    for p in sdt.find(qn("w:sdtContent")).findall(qn("w:p")):
        txt = "".join(t.text or "" for t in p.iter(qn("w:t"))).strip()
        m = re.match(r"^(.+?)(\d+)$", txt)
        if not m:
            continue
        title, old = m.group(1).strip(), int(m.group(2))
        new = next((pages[k] for k in pages if k == title or k.endswith(title)), None)
        if new is None or new == old:
            continue
        runs = [r for r in p.findall(qn("w:r")) if "".join(t.text or "" for t in r.iter(qn("w:t")))]
        if not runs:
            continue
        tnode = runs[-1].find(qn("w:t"))
        if tnode is None or not (tnode.text or "").isdigit():
            continue
        tnode.text = str(new)
        changed += 1
    return changed


def main():
    docx, out = sys.argv[1], sys.argv[2]
    doc = Document(docx)
    for rnd in range(1, 6):
        pdf = convert(docx, out)
        total = len(pdf.page_list())
        n = sync(doc, pdf)
        print(f"第 {rnd} 轮: {total} 页, 目录修正 {n} 处")
        if n == 0:
            break
        doc.save(docx)
    print("完成:", out, "|", total, "页")


if __name__ == "__main__":
    main()