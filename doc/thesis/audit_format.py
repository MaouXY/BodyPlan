# -*- coding: utf-8 -*-
"""论文格式体检：版式、字体、标题、题注、图表编号、目录、引用、页眉页脚。"""
import re
import sys
from collections import Counter

from docx import Document
from docx.oxml.ns import qn

DOCX = "个性化健身管理系统的设计与实现_论文初稿.docx"
PDF = "_fix1/v20.pdf"
EMU_CM = 360000.0
issues = []


def add(level, msg):
    issues.append((level, msg))


d = Document(DOCX)
body = d.element.body

print("=" * 70)
print("1. 页面设置")
sec = d.sections[0]
w_cm, h_cm = sec.page_width / EMU_CM, sec.page_height / EMU_CM
print(f"  幅面 {w_cm:.1f} x {h_cm:.1f} cm | 页边距 上{sec.top_margin/EMU_CM:.2f} 下{sec.bottom_margin/EMU_CM:.2f} "
      f"左{sec.left_margin/EMU_CM:.2f} 右{sec.right_margin/EMU_CM:.2f} cm")
print(f"  页眉距顶 {sec.header_distance/EMU_CM:.2f} cm | 页脚距底 {sec.footer_distance/EMU_CM:.2f} cm")
if abs(w_cm - 21.0) > 0.1 or abs(h_cm - 29.7) > 0.1:
    add("错", f"页面不是 A4：{w_cm:.1f}x{h_cm:.1f}")
print(f"  分节数 {len(list(body.iter(qn('w:sectPr'))))}")

print("=" * 70)
print("2. 正文段落格式")
style_ok = 0
bad_font, bad_size, bad_indent, bad_line, bad_jc = [], [], [], [], []
for i, p in enumerate(d.paragraphs):
    if p.style.name != "Normal" or len(p.text.strip()) < 40:
        continue
    txt = p.text.strip()
    if txt.startswith(("[", "摘 要", "关键字", "Abstract", "Key words", "题 目", "第二指导教师",
                       "教务处制", "二〇二七", "2027届")):
        continue
    pPr = p._p.find(qn("w:pPr"))
    ind = pPr.find(qn("w:ind")) if pPr is not None else None
    sp = pPr.find(qn("w:spacing")) if pPr is not None else None
    if ind is None or ind.get(qn("w:firstLineChars")) != "200":
        bad_indent.append(i)
    if sp is None or sp.get(qn("w:line")) != "500" or sp.get(qn("w:lineRule")) != "exact":
        bad_line.append(i)
    if str(p.alignment) != "JUSTIFY (3)":
        bad_jc.append(i)
    for r in p.runs:
        rPr = r._element.find(qn("w:rPr"))
        if rPr is None:
            continue
        f = rPr.find(qn("w:rFonts"))
        sz = rPr.find(qn("w:sz"))
        if f is not None and f.get(qn("w:eastAsia")) not in (None, "宋体", "黑体", "楷体"):
            bad_font.append((i, f.get(qn("w:eastAsia"))))
        if sz is not None and sz.get(qn("w:val")) not in ("24", "28", "21", "20"):
            bad_size.append((i, sz.get(qn("w:val"))))
print(f"  首行缩进不是 2 字符: {len(bad_indent)} 段 {bad_indent[:6]}")
print(f"  行距不是固定 25 磅: {len(bad_line)} 段 {bad_line[:6]}")
print(f"  未两端对齐: {len(bad_jc)} 段 {bad_jc[:6]}")
print(f"  异常中文字体: {len(bad_font)} 处 {bad_font[:4]}")
print(f"  异常字号: {len(bad_size)} 处 {bad_size[:4]}")
for label, arr in (("首行缩进", bad_indent), ("行距", bad_line), ("对齐", bad_jc)):
    if arr:
        add("改", f"{label}异常 {len(arr)} 段")

print("=" * 70)
print("3. 标题与编号")
h = Counter()
manual = []
nopr = []
for p in d.paragraphs:
    name = p.style.name
    if name.startswith("Heading"):
        h[name] += 1
        if p._p.find(qn("w:pPr")).find(qn("w:numPr")) is None:
            nopr.append(p.text.strip()[:20])
        if re.match(r"^\d+(\.\d+)*\s", p.text.strip()):
            manual.append(p.text.strip()[:24])
print(f"  一级 {h['Heading 1']} 二级 {h['Heading 2']} 三级 {h['Heading 3']}")
print(f"  无自动编号的标题: {nopr}")
print(f"  标题里手打编号: {manual}")
if manual:
    add("改", f"标题手打编号 {len(manual)} 处")
if nopr:
    add("注意", f"{len(nopr)} 个标题没有自动编号：{nopr[:3]}")

print("=" * 70)
print("4. 图表与题注")
caps = [(i, p.text.strip(), p.style.name) for i, p in enumerate(d.paragraphs)
        if p.style.name == "Caption"]
figs = [c for c in caps if c[1].startswith("图")]
tbls = [c for c in caps if c[1].startswith("表")]
fig_no = [int(re.match(r"图(\d+)", t).group(1)) for _, t, _ in figs]
tbl_no = [int(re.match(r"表(\d+)", t).group(1)) for _, t, _ in tbls]
print(f"  图题注 {len(figs)} 条，编号连续: {fig_no == list(range(1, len(figs) + 1))}")
print(f"  表题注 {len(tbls)} 条，编号连续: {tbl_no == list(range(1, len(tbls) + 1))}")
imgs = sum(1 for p in d.paragraphs if p._p.find(".//" + qn("w:drawing")) is not None)
print(f"  图片段落 {imgs}（含封面校徽 1 张）| 正文表格 {len(d.tables) - 5} 张")
# 图题注是否紧跟在图后
seq = [(i, "IMG" if d.paragraphs[i]._p.find(".//" + qn("w:drawing")) is not None else
        ("CAP" if d.paragraphs[i].style.name == "Caption" else "TXT"))
       for i in range(len(d.paragraphs))]
orphan = []
for i, kind in seq:
    if kind == "IMG" and i + 1 < len(seq) and seq[i + 1][1] != "CAP":
        orphan.append(i)
print(f"  图后缺题注: {orphan}")
if orphan:
    add("错", f"图后缺题注 {len(orphan)} 处")
# 表题注在表前
before = 0
for tb in d.tables[5:]:
    prev = tb._tbl.getprevious()
    txt = "".join(t.text or "" for t in prev.iter(qn("w:t"))).strip() if prev is not None else ""
    if txt.startswith("表"):
        before += 1
print(f"  表前有题注: {before}/{len(d.tables)-5}")

print("=" * 70)
print("5. 目录与页码")
instr = [t.text or "" for t in body.iter(qn("w:instrText"))]
print(f"  TOC 域: {sum(1 for i in instr if 'TOC' in i)} | 目录条目超链接: {sum(1 for i in instr if 'HYPERLINK' in i)}")
sdt = body.find(qn("w:sdt"))
entries = []
for para in sdt.find(qn("w:sdtContent")).findall(qn("w:p")):
    txt = "".join(t.text or "" for t in para.iter(qn("w:t"))).strip()
    m = re.match(r"^(.+?)(\d+)$", txt)
    if m:
        entries.append((m.group(1).strip(), int(m.group(2))))
print(f"  目录条目 {len(entries)} 条")
try:
    sys.path.insert(0, ".")
    from pdf_outline import Pdf
    pdf = Pdf(PDF)
    pages = {t: pg - 5 for _l, t, pg in pdf.outline()}
    mism = [(t, n, pages.get(t)) for t, n in entries
            if pages.get(t) is not None and pages[t] != n]
    print(f"  PDF 页数 {len(pdf.page_list())} | 目录页码与正文不一致 {len(mism)} 处 {mism[:3]}")
    if mism:
        add("改", f"目录页码不一致 {len(mism)} 处")
except Exception as exc:                      # noqa: BLE001
    print("  目录校验跳过:", exc)

print("=" * 70)
print("6. 交叉引用与上标")
print(f"  REF 域 {sum(1 for i in instr if i.startswith(' REF '))} | 书签 {len(list(body.iter(qn('w:bookmarkStart'))))}")
sup = sum(1 for r in body.iter(qn("w:r"))
          if r.find(qn("w:rPr")) is not None and r.find(qn("w:rPr")).find(qn("w:vertAlign")) is not None)
print(f"  上标 run {sup}")

print("=" * 70)
print("7. 页眉页脚")
for i, s in enumerate(d.sections, 1):
    sp = s._sectPr
    hd = [(x.get(qn("w:type"))) for x in sp.findall(qn("w:headerReference"))]
    ft = [(x.get(qn("w:type"))) for x in sp.findall(qn("w:footerReference"))]
    print(f"  节{i}: 页眉 {hd} 页脚 {ft} | titlePg={sp.find(qn('w:titlePg')) is not None}")

print("=" * 70)
print("8. 细节")
empty = [i for i, p in enumerate(d.paragraphs)
         if not p.text.strip() and p._p.find(".//" + qn("w:drawing")) is None]
print(f"  空段落 {len(empty)} 个，位置 {empty[:10]}")
brs = sum(1 for p in d.paragraphs if p._p.find(".//" + qn("w:br")) is not None)
print(f"  手动换行符段落 {brs}")
dbl = [(i, p.text[:24]) for i, p in enumerate(d.paragraphs)
       if re.search(r"[\u3000]{2,}", p.text.strip())]
print(f"  段中连续全角空格 {len(dbl)} 处 {dbl[:3]}")
lead = [i for i, p in enumerate(d.paragraphs) if p.text.startswith((" ", "\u3000"))]
print(f"  段首空格 {len(lead)} 处 {lead[:5]}")
trail = [i for i, p in enumerate(d.paragraphs) if p.text != p.text.rstrip() and p.text.strip()]
print(f"  段尾空格 {len(trail)} 处 {trail[:6]}")

print("=" * 70)
print("问题汇总:")
for level, msg in issues:
    print(f"  [{level}] {msg}")
if not issues:
    print("  未发现结构性问题")