# -*- coding: utf-8 -*-
"""整理用户手改后的 docx 格式：只动格式，不动文字内容。

1. 参考文献标题去掉误加的自动编号（模板中它与致谢都不编号）
2. 正文数字与西文统一为 Times New Roman（中文仍为宋体），与模板一致
3. 正文段落复核：首行缩进 2 字符、行距 25 磅固定、两端对齐、段前段后 0
4. 清掉 Word 留下的 _GoBack 书签
5. 按实际分页回写目录页码，直到稳定
"""
import re
import subprocess
import sys
from pathlib import Path

from docx import Document
from docx.oxml.ns import qn

sys.path.insert(0, str(Path(__file__).parent))
from pdf_outline import Pdf  # noqa: E402

DOCX = Path("个性化健身管理系统的设计与实现_论文初稿.docx")
PDF = Path("_fix1/v1.pdf")
NODE = r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources\runtime\primary-runtime\dependencies\node\bin\node.exe"
CLI = r"C:\Users\lys\AppData\Local\Programs\DeepSeek Harness\resources\app.asar.unpacked\dsh\node_modules\@deepseek-ai\libreoffice-kit\lib\cli.js"
FRONT = 5          # 前置部分页数，目录页码 = PDF 物理页 - 5
BODY_START = 26    # 正文从第 26 段开始（之前是封面与摘要）


def strip_heading_number(doc):
    """参考文献在模板里不参与章节编号。"""
    for p in doc.paragraphs:
        if p.style.name.startswith("Heading") and p.text.strip() == "参考文献":
            pPr = p._p.find(qn("w:pPr"))
            num = pPr.find(qn("w:numPr")) if pPr is not None else None
            if num is not None:
                pPr.remove(num)
                return True
    return False


def unify_latin_font(doc):
    """中文宋体 + 西文 Times New Roman，与模板正文一致。"""
    changed = 0
    for p in doc.paragraphs:
        for r in p.runs:
            rPr = r._element.find(qn("w:rPr"))
            if rPr is None:
                continue
            f = rPr.find(qn("w:rFonts"))
            if f is None or f.get(qn("w:eastAsia")) != "宋体":
                continue
            if f.get(qn("w:ascii")) == "Times New Roman" and f.get(qn("w:hAnsi")) == "Times New Roman":
                continue
            f.set(qn("w:ascii"), "Times New Roman")
            f.set(qn("w:hAnsi"), "Times New Roman")
            changed += 1
    return changed


def recheck_body(doc):
    """正文段落格式复核，已有格式视为正确、不改文字。"""
    touched = 0
    for i, p in enumerate(doc.paragraphs):
        if i < BODY_START or p.style.name != "Normal":
            continue
        t = p.text.strip()
        if len(t) < 40 or t.startswith(("摘 要", "关键字", "Abstract", "Key words")):
            continue
        if t.startswith("[") and len(t) > 200:      # 参考文献条目保持原样
            continue
        pPr = p._p.find(qn("w:pPr"))
        if pPr is None:
            continue
        ind = pPr.find(qn("w:ind"))
        sp = pPr.find(qn("w:spacing"))
        if ind is None or sp is None:
            continue
        ok = (ind.get(qn("w:firstLineChars")) == "200" and sp.get(qn("w:line")) == "500"
              and sp.get(qn("w:lineRule")) == "exact" and str(p.alignment) == "JUSTIFY (3)")
        if not ok:
            touched += 1
    return touched


def drop_goback(doc):
    n = 0
    for bm in list(doc.element.body.iter(qn("w:bookmarkStart"))):
        if bm.get(qn("w:name")) == "_GoBack":
            bm.getparent().remove(bm)
            n += 1
    return n


def convert(docx, out):
    out.parent.mkdir(parents=True, exist_ok=True)
    if out.exists():          # 转换器要求输出文件必须是新的
        out.unlink()
    r = subprocess.run([NODE, CLI, "convert", "--input", str(docx), "--output", str(out)],
                       capture_output=True, text=True, encoding="utf-8", errors="replace")
    if r.returncode != 0:
        print(r.stdout[-800:], r.stderr[-800:])
        raise SystemExit("转换失败")
    return Pdf(str(out))


def toc_entries(doc):
    sdt = doc.element.body.find(qn("w:sdt"))
    out = []
    for p in sdt.find(qn("w:sdtContent")).findall(qn("w:p")):
        txt = "".join(t.text or "" for t in p.iter(qn("w:t"))).strip()
        m = re.match(r"^(.+?)(\d+)$", txt)
        if m:
            out.append((p, m.group(1).strip(), int(m.group(2))))
    return out


def sync_toc(doc, pdf):
    pages = {}
    for _lvl, title, pg in pdf.outline():
        pages[title] = pg - FRONT
    changed = 0
    for p, title, old in toc_entries(doc):
        new = next((pages[k] for k in pages if k == title or k.endswith(title)), None)
        if new is None or new == old:
            continue
        # 页码在最后一个非空 run 里
        runs = [r for r in p.findall(qn("w:r")) if "".join(t.text or "" for t in r.iter(qn("w:t")))]
        if not runs:
            continue
        last = runs[-1]
        tnode = last.find(qn("w:t"))
        txt = "".join(t.text or "" for t in last.iter(qn("w:t")))
        if tnode is None or not txt.isdigit():
            continue
        tnode.text = str(new)
        changed += 1
    return changed


def main():
    doc = Document(DOCX)
    print("参考文献去编号:", strip_heading_number(doc))
    print("西文字体统一:", unify_latin_font(doc), "个 run")
    print("正文格式异常段:", recheck_body(doc))
    print("清理 _GoBack:", drop_goback(doc))
    doc.save(DOCX)

    for rnd in range(1, 6):
        pdf = convert(DOCX, PDF)
        total = len(pdf.page_list())
        n = sync_toc(doc, pdf)
        print(f"第 {rnd} 轮: {total} 页, 目录页码修正 {n} 处")
        if n == 0:
            break
        doc.save(DOCX)
    else:
        print("未收敛，请检查")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())