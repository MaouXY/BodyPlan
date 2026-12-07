# -*- coding: utf-8 -*-
"""Build the thesis DOCX by cloning template elements so that every style,
border and spacing property is inherited from the reference template."""
import copy
import json
import os
import re
import sys

from docx import Document
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.oxml.ns import qn
from docx.shared import Cm, Pt
from docx.text.paragraph import Paragraph

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

import content1  # noqa: E402
import content2  # noqa: E402
import content3  # noqa: E402
import content4  # noqa: E402

TEMPLATE = r"C:\Users\lys\Desktop\论文参考模版.docx"
FIGDIR = os.path.join(HERE, "figures")
OUT = os.environ.get("THESIS_DOCX") or os.path.join(HERE, "个性化健身管理系统的设计与实现_论文初稿.docx")
PAGES_JSON = os.path.join(HERE, "_pages.json")

FIGS = {
    "func_structure": "fig01_func_structure.png",
    "usecase_app": "fig02_usecase_app.png",
    "usecase_admin": "fig03_usecase_admin.png",
    "usecase_coach": "fig04_usecase_coach.png",
    "business_flow": "fig05_business_flow.png",
    "architecture": "fig06_architecture.png",
    "entity_user": "fig07_entity_user.png",
    "entity_profile": "fig08_entity_profile.png",
    "entity_body": "fig09_entity_body.png",
    "entity_exercise": "fig10_entity_exercise.png",
    "entity_plan": "fig11_entity_plan.png",
    "entity_checkin": "fig12_entity_checkin.png",
    "entity_sport": "fig13_entity_sport.png",
    "entity_diet": "fig14_entity_diet.png",
    "er": "fig15_er.png",
    "er_local": "fig16_er_local.png",
    "algo": "fig17_algorithm.png",
    "login_profile": "fig18_login_profile.png",
    "plan_today": "fig19_plan_today.png",
    "sport_live": "fig20_sport_live.png",
    "sport_result": "fig21_sport_result.png",
    "sport_route": "fig22_sport_route.png",
    "nutrition": "fig23_nutrition.png",
    "message_goal": "fig24_message_goal.png",
    "coach_workbench": "fig25_coach_workbench.png",
    "admin_coach": "fig26_admin_coach.png",
    "admin_food": "fig27_admin_food.png",
    "theme": "fig28_theme.png",
}

TOC_STYLE = {1: "14", 2: "17", 3: "8"}   # toc 1 / toc 2 / toc 3
NO_NUMBER = ("参考文献", "致谢")


NO_PREFIX = re.compile(r"^[\d]+(\.[\d]+)*\s+")

# 正文中的 "[3]"、"[4,13]"、图15、表8 这类标注，构建时替换成 Word 交叉引用域
CITE_RE = re.compile(r"\[(\d{1,2}(?:\s*[,，\-–—]\s*\d{1,2})*)\]")
CITE_NUM = re.compile(r"\d{1,2}")
FIG_RE = re.compile(r"图[\s\u3000]*(\d{1,2})")
TAB_RE = re.compile(r"表[\s\u3000]*(\d{1,2})")
REF_BOOKMARK = "_RefBodyPlan{}"      # 参考文献条目的书签名（Word 交叉引用的目标）
REF_BOOKMARK_FIG = "_RefFig{}"       # 图题注编号的书签名
REF_BOOKMARK_TAB = "_RefTab{}"       # 表题注编号的书签名
REF_BOOKMARK_ID = 9000               # 书签 w:id 起点，避开 TOC 的 _Toc 书签
XML_SPACE = "{http://www.w3.org/XML/1998/namespace}space"


def cm2tw(cm):
    return int(round(cm * 566.929))


def scan_ref_numbers():
    """正文可能先于参考文献出现，所以先扫一遍文献条目，登记书签名。"""
    numbers = {}
    for mod in (content1, content2, content3, content4):
        for blk in mod.BLOCKS:
            if blk[0] != "refs":
                continue
            for i, item in enumerate(blk[1], 1):
                m = re.match(r"^\[(\d+)\]", item)
                num = int(m.group(1)) if m else i
                numbers[num] = REF_BOOKMARK.format(num)
    return numbers


def scan_counts():
    """图、表总数：正文里只有编号不超过总数的标注才会转成交叉引用。"""
    figs = tbls = 0
    for mod in (content1, content2, content3, content4):
        for blk in mod.BLOCKS:
            if blk[0] == "fig":
                figs += 1
            elif blk[0] == "tbl":
                tbls += 1
    return figs, tbls


def strip_no(text):
    """Content files carry manual numbers for readability; the template applies
    automatic multilevel numbering, so the prefix must be removed."""
    return NO_PREFIX.sub("", text, count=1)


def deep(el):
    return copy.deepcopy(el)


def runs_of(p):
    return p.findall(qn("w:r"))


def set_par_text(p, text, bold=None):
    """Replace the paragraph content with `text`, keeping the first run's rPr."""
    runs = runs_of(p)
    if runs:
        first = runs[0]
        for r in runs[1:]:
            p.remove(r)
    else:
        first = p.makeelement(qn("w:r"), {})
        p.append(first)
    # drop any child of the run except rPr
    for child in list(first):
        if child.tag != qn("w:rPr"):
            first.remove(child)
    if bold is not None:
        rpr = first.find(qn("w:rPr"))
        if rpr is None:
            rpr = first.makeelement(qn("w:rPr"), {})
            first.insert(0, rpr)
        b = rpr.find(qn("w:b"))
        if b is None:
            b = rpr.makeelement(qn("w:b"), {})
            rfonts = rpr.find(qn("w:rFonts"))
            if rfonts is not None:
                rfonts.addnext(b)
            else:
                rpr.insert(0, b)
        b.set(qn("w:val"), "1" if bold else "0")
        bcs = rpr.find(qn("w:bCs"))
        if bcs is not None:
            bcs.set(qn("w:val"), "1" if bold else "0")
    t = first.makeelement(qn("w:t"), {})
    t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
    t.text = text
    first.append(t)
    return first


def set_mixed_text(p, text, cjk_src, latin_src, keep=0):
    """Fill a paragraph with alternating CJK / ASCII runs cloned from sources.

    ``keep`` leading runs of the paragraph are preserved (the cover label).
    """
    runs = runs_of(p)
    kept = runs[:keep]
    for r in runs[keep:]:
        p.remove(r)
    buf, mode = "", None

    def flush():
        nonlocal buf
        if not buf:
            return
        src = latin_src if mode == "latin" else cjk_src
        run = deep(src)
        for child in list(run):
            if child.tag != qn("w:rPr"):
                run.remove(child)
        t = run.makeelement(qn("w:t"), {})
        t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
        t.text = buf
        run.append(t)
        p.append(run)
        buf = ""

    for ch in text:
        m = "latin" if ord(ch) < 128 else "cjk"
        if mode is None:
            mode = m
        elif m != mode:
            flush()
            mode = m
        buf += ch
    flush()


class Builder:
    def __init__(self, pages=None):
        self.doc = Document(TEMPLATE)
        self.body = self.doc.element.body
        self.kids = list(self.body.iterchildren())
        self.sect = self.body.find(qn("w:sectPr"))
        self.pages = pages or {}
        self.fig_no = 0
        self.tbl_no = 0
        self.toc = []          # (level, display, match)
        self.counters = [0, 0, 0]
        self.ref_bookmarks = scan_ref_numbers()  # 文献序号 -> 书签名
        self.fig_total, self.tbl_total = scan_counts()
        self._collect_sources()

    # ---------- template sources ----------
    def _p(self, idx):
        return self.kids[idx]

    def _find(self, style_id, text_part):
        for p in self.body.iter(qn("w:p")):
            ppr = p.find(qn("w:pPr"))
            if ppr is None:
                continue
            st = ppr.find(qn("w:pStyle"))
            if st is None or st.get(qn("w:val")) != style_id:
                continue
            txt = "".join(t.text or "" for t in p.iter(qn("w:t")))
            if text_part in txt:
                return p
        raise LookupError(f"style {style_id} text {text_part}")

    def _collect_sources(self):
        k = self.kids
        self.title_p = k[7]
        self.cover_last_p = k[20]          # date paragraph
        self.cover_gap_p = k[18]           # blank line above 教务处制
        self.cover_break_p = k[21]         # empty paragraph carrying the break
        self.cn_title_p = k[22]
        self.cn_abs_p = k[24]
        self.cn_kw_p = k[26]
        self.en_title_p = k[27]
        self.en_abs_p = k[29]
        self.en_kw_p = k[31]
        self.sdt = k[32]
        self.body_title_p = k[33]

        self.h1_src = self._find("2", "绪论")
        self.h2_src = self._find("3", "课题背景")
        self.h3_src = self._find("4", "用户")
        # body paragraph: the one right after 课题背景
        kids = list(self.body.iterchildren())
        self.body_src = kids[kids.index(self.h2_src) + 1]
        # caption
        self.cap_src = self._find("6", "图")
        # toc entries
        sdt = self.sdt
        self.toc1_src = None
        self.toc2_src = None
        for p in sdt.iter(qn("w:p")):
            ppr = p.find(qn("w:pPr"))
            st = ppr.find(qn("w:pStyle")) if ppr is not None else None
            if st is None:
                continue
            if st.get(qn("w:val")) == "14" and self.toc1_src is None:
                self.toc1_src = p
            elif st.get(qn("w:val")) == "17" and self.toc2_src is None:
                self.toc2_src = p
        # table templates
        self.tbl_src = self.doc.tables[6]._tbl
        self.tr_head = self.tbl_src.findall(qn("w:tr"))[0]
        self.tr_body = self.tbl_src.findall(qn("w:tr"))[1]

    # ---------- front matter ----------
    def fix_cover_break(self):
        """The cover ends with an empty paragraph that only carries the section
        properties.  Move them onto the date paragraph and drop the empty one so
        a slightly taller cover cannot produce an extra blank page."""
        ppr = self.cover_break_p.find(qn("w:pPr"))
        sect = ppr.find(qn("w:sectPr")) if ppr is not None else None
        if sect is None:
            return
        ppr.remove(sect)
        last_ppr = self.cover_last_p.find(qn("w:pPr"))
        if last_ppr is None:
            last_ppr = self.cover_last_p.makeelement(qn("w:pPr"), {})
            self.cover_last_p.insert(0, last_ppr)
        last_ppr.append(sect)
        self.body.remove(self.cover_break_p)
        # the longer title occupies two lines on the cover; drop one blank line
        # so the cover keeps fitting on a single page
        if self.cover_gap_p is not None and self.cover_gap_p.getparent() is self.body:
            self.body.remove(self.cover_gap_p)

    def fill_cover_fields(self):
        """Fill 专业名称 / 学号 / 学生姓名 from the proposal (开题报告)."""
        vals = {1: "计算机科学与技术", 2: "2023102133", 3: "罗映升"}
        for idx, text in vals.items():
            cell = self.doc.tables[idx].rows[0].cells[1]
            p = cell.paragraphs[0]._p
            runs = runs_of(p)
            if runs:
                set_par_text(p, text)
                continue
            ppr = p.find(qn("w:pPr"))
            rpr = ppr.find(qn("w:rPr")) if ppr is not None else None
            r = p.makeelement(qn("w:r"), {})
            if rpr is not None:
                r.append(deep(rpr))
            t = r.makeelement(qn("w:t"), {})
            t.text = text
            r.append(t)
            p.append(r)

    def fill_front(self):
        title_p = self.title_p
        runs = runs_of(title_p)
        set_mixed_text(title_p, content1.TITLE_CN, runs[2], runs[3], keep=2)

        # title repeated on the abstract pages
        cn_title = self.cn_title_p
        rs = runs_of(cn_title)
        set_mixed_text(cn_title, content1.TITLE_CN, rs[0], rs[1])
        en_title = self.en_title_p
        rs = runs_of(en_title)
        set_par_text_keep(en_title, rs[0], content1.TITLE_EN)

        # the template repeats the title on the first page of the main body
        body_title = self.body_title_p
        rs = runs_of(body_title)
        set_mixed_text(body_title, content1.TITLE_CN, rs[0], rs[1] if len(rs) > 1 else rs[0])

        # Chinese abstract
        ab = self.cn_abs_p
        rs = runs_of(ab)
        set_par_text_keep(ab, rs[4], content1.ABSTRACT_CN)
        kw = self.cn_kw_p
        rs = runs_of(kw)
        set_par_text_keep(kw, rs[2], content1.KEYWORDS_CN)
        # English abstract
        en = self.en_abs_p
        rs = runs_of(en)
        set_par_text_keep(en, rs[1], content1.ABSTRACT_EN)
        ekw = self.en_kw_p
        rs = runs_of(ekw)
        set_par_text_keep(ekw, rs[2], content1.KEYWORDS_EN)

    # ---------- helpers to append ----------
    def add(self, el):
        self.sect.addprevious(el)
        return el

    def heading(self, level, text):
        src = {1: self.h1_src, 2: self.h2_src, 3: self.h3_src}[level]
        p = deep(src)
        for r in runs_of(p):
            p.remove(r)
        p.append(deep(runs_of(src)[0]))
        set_par_text(p, text, bold=True if level == 3 else None)
        return self.add(p)

    def plain_heading(self, text, centered=False):
        p = deep(self.h1_src)
        for r in runs_of(p):
            p.remove(r)
        p.append(deep(runs_of(self.h1_src)[0]))
        ppr = p.find(qn("w:pPr"))
        for num in ppr.findall(qn("w:numPr")):
            ppr.remove(num)
        if centered:
            jc = ppr.find(qn("w:jc"))
            if jc is None:
                jc = ppr.makeelement(qn("w:jc"), {})
                ppr.append(jc)
            jc.set(qn("w:val"), "center")
        set_par_text(p, text)
        return self.add(p)

    def para(self, text):
        """正文段落：把 "[3]"、图15、表8 中的编号换成 REF 交叉引用域，
        括号与“图/表”字仍是普通文字，域里带缓存结果，不按 F9 也照原样显示。"""
        spans = []          # (start, end, 书签名, 序号)
        for m in CITE_RE.finditer(text):
            inner = m.group(1)
            nums = [(int(x.group()), m.start(1) + x.start(), m.start(1) + x.end())
                    for x in CITE_NUM.finditer(inner)]
            # 一句引多篇时（[4,13] / [4-6]），括号内每个编号各成一个域，
            # 逗号、连字号仍是普通文字；只要有一个编号没有对应文献就整组不动
            if not nums or any(num not in self.ref_bookmarks for num, _, _ in nums):
                continue
            for num, start, end in nums:
                spans.append((start, end, self.ref_bookmarks[num], num))
        for m in FIG_RE.finditer(text):
            num = int(m.group(1))
            if 1 <= num <= self.fig_total:
                spans.append((m.start(1), m.end(1), REF_BOOKMARK_FIG.format(num), num))
        for m in TAB_RE.finditer(text):
            num = int(m.group(1))
            if 1 <= num <= self.tbl_total:
                spans.append((m.start(1), m.end(1), REF_BOOKMARK_TAB.format(num), num))
        spans.sort()

        p = deep(self.body_src)
        if not spans:
            set_par_text(p, text)
            return self.add(p)

        base = set_par_text(p, "")

        def text_run(value):
            run = deep(base)
            for child in list(run):
                if child.tag != qn("w:rPr"):
                    run.remove(child)
            t = run.makeelement(qn("w:t"), {})
            t.set(XML_SPACE, "preserve")
            t.text = value
            run.append(t)
            p.append(run)

        def field_run(kind=None, instr=None):
            run = deep(base)
            for child in list(run):
                if child.tag != qn("w:rPr"):
                    run.remove(child)
            if kind is not None:
                fc = run.makeelement(qn("w:fldChar"), {})
                fc.set(qn("w:fldCharType"), kind)
                run.append(fc)
            else:
                it = run.makeelement(qn("w:instrText"), {})
                it.set(XML_SPACE, "preserve")
                it.text = instr
                run.append(it)
            p.append(run)

        pos = 0
        for start, end, name, num in spans:
            if start < pos:
                continue
            if start > pos:
                text_run(text[pos:start])
            field_run(kind="begin")
            field_run(instr=" REF {} \\h ".format(name))
            field_run(kind="separate")
            text_run(str(num))
            field_run(kind="end")
            pos = end
        if pos < len(text):
            text_run(text[pos:])
        return self.add(p)

    def caption_number(self, cap, label, num, name, bookmark_id, caption):
        """题注（图N/表N）：编号单独成 run 并加书签，供正文交叉引用。"""
        base = set_par_text(cap, "")

        def txt(value):
            run = deep(base)
            for child in list(run):
                if child.tag != qn("w:rPr"):
                    run.remove(child)
            t = run.makeelement(qn("w:t"), {})
            t.set(XML_SPACE, "preserve")
            t.text = value
            run.append(t)
            cap.append(run)

        txt(label)
        start = cap.makeelement(qn("w:bookmarkStart"), {})
        start.set(qn("w:id"), str(bookmark_id))
        start.set(qn("w:name"), name)
        cap.append(start)
        txt(str(num))
        end = cap.makeelement(qn("w:bookmarkEnd"), {})
        end.set(qn("w:id"), str(bookmark_id))
        cap.append(end)
        txt(" " + caption)

    def figure(self, key, width_cm, caption):
        self.fig_no += 1
        path = os.path.join(FIGDIR, FIGS[key])
        p = self.doc.add_paragraph()
        pf = p.paragraph_format
        pf.alignment = WD_ALIGN_PARAGRAPH.CENTER
        pf.first_line_indent = Cm(0)
        pf.left_indent = Cm(0)
        pf.space_before = Pt(6)
        pf.space_after = Pt(3)
        pf.line_spacing = 1.0
        pf.keep_with_next = True
        run = p.add_run()
        run.add_picture(path, width=Cm(width_cm))
        # caption below
        cap = deep(self.cap_src)
        self.caption_number(cap, "图", self.fig_no, REF_BOOKMARK_FIG.format(self.fig_no),
                            REF_BOOKMARK_ID + 100 + self.fig_no, caption)
        self.add(cap)

    def spacer(self):
        p = deep(self.body_src)
        set_par_text(p, "")
        pf = Paragraph(p, self.doc._body).paragraph_format
        pf.space_before = Pt(0)
        pf.space_after = Pt(0)
        pf.line_spacing = Pt(8)
        return self.add(p)

    def table(self, caption, headers, rows, widths):
        self.tbl_no += 1
        cap = deep(self.cap_src)
        self.caption_number(cap, "表", self.tbl_no, REF_BOOKMARK_TAB.format(self.tbl_no),
                            REF_BOOKMARK_ID + 200 + self.tbl_no, caption)
        Paragraph(cap, self.doc._body).paragraph_format.keep_with_next = True
        self.add(cap)

        tbl = deep(self.tbl_src)
        for tr in tbl.findall(qn("w:tr")):
            tbl.remove(tr)
        # grid
        grid = tbl.find(qn("w:tblGrid"))
        for gc in list(grid):
            grid.remove(gc)
        for w in widths:
            gc = grid.makeelement(qn("w:gridCol"), {})
            gc.set(qn("w:w"), str(cm2tw(w)))
            grid.append(gc)
        # fixed layout + explicit width
        tblPr = tbl.find(qn("w:tblPr"))
        layout = tblPr.find(qn("w:tblLayout"))
        if layout is None:
            layout = tblPr.makeelement(qn("w:tblLayout"), {})
            tblPr.append(layout)
        layout.set(qn("w:type"), "fixed")
        tblW = tblPr.find(qn("w:tblW"))
        if tblW is not None:
            tblW.set(qn("w:w"), str(cm2tw(sum(widths))))
            tblW.set(qn("w:type"), "dxa")

        for row_idx, values in enumerate([headers] + list(rows)):
            src = self.tr_head if row_idx == 0 else self.tr_body
            tr = deep(src)
            set_tr_flags(tr, header=(row_idx == 0))
            tcs = tr.findall(qn("w:tc"))
            while len(tcs) < len(values):
                new = deep(tcs[-1])
                tcs[-1].addnext(new)
                tcs = tr.findall(qn("w:tc"))
            while len(tcs) > len(values):
                tr.remove(tcs.pop())
            for tc, val, w in zip(tcs, values, widths):
                tcPr = tc.find(qn("w:tcPr"))
                tcW = tcPr.find(qn("w:tcW"))
                tcW.set(qn("w:w"), str(cm2tw(w)))
                if tcPr.find(qn("w:vAlign")) is None:
                    va = tcPr.makeelement(qn("w:vAlign"), {})
                    va.set(qn("w:val"), "center")
                    tcPr.append(va)
                ps = tc.findall(qn("w:p"))
                for extra in ps[1:]:
                    tc.remove(extra)
                set_par_text(ps[0], str(val))
            tbl.append(tr)
        self.add(tbl)
        self.spacer()

    def refs(self, items):
        """参考文献条目：把条目前的 "[n]" 拆成独立 run 并加书签，
        正文里的 [n] 由此生成 REF 交叉引用（Word 中编号变化会自动跟着变）。"""
        for idx, item in enumerate(items, 1):
            p = self.doc.add_paragraph()
            pf = p.paragraph_format
            pf.alignment = WD_ALIGN_PARAGRAPH.JUSTIFY
            pf.left_indent = Cm(0)
            pf.first_line_indent = Cm(0)
            pf.line_spacing = Pt(20)
            pf.space_before = Pt(0)
            pf.space_after = Pt(0)

            def ref_run(text):
                run = p.add_run(text)
                run.font.size = Pt(10.5)
                run.font.name = "Times New Roman"
                run._element.rPr.rFonts.set(qn("w:eastAsia"), "宋体")
                return run

            m = re.match(r"^\[(\d+)\]", item)
            if m is None:
                ref_run(item)
                continue
            num = int(m.group(1))
            name = REF_BOOKMARK.format(num)
            self.ref_bookmarks[num] = name
            ref_run(item[:m.start()] + "[")
            el = p._p
            start = el.makeelement(qn("w:bookmarkStart"), {})
            start.set(qn("w:id"), str(REF_BOOKMARK_ID + num))
            start.set(qn("w:name"), name)
            el.append(start)
            ref_run(m.group(1))
            end = el.makeelement(qn("w:bookmarkEnd"), {})
            end.set(qn("w:id"), str(REF_BOOKMARK_ID + num))
            el.append(end)
            ref_run("]" + item[m.end():])

    # ---------- TOC ----------
    def build_toc(self):
        sdt = self.sdt
        sdt_content = sdt.find(qn("w:sdtContent"))
        ps = sdt_content.findall(qn("w:p"))
        sect_p = None
        for p in ps:
            ppr = p.find(qn("w:pPr"))
            if ppr is not None and ppr.find(qn("w:sectPr")) is not None:
                sect_p = p
        for p in ps[1:]:
            if p is not sect_p:
                sdt_content.remove(p)
        anchor = sect_p if sect_p is not None else None
        new = []
        for level, display, match in self.toc:
            src = self.toc1_src if level == 1 else self.toc2_src
            p = deep(src)
            ppr = p.find(qn("w:pPr"))
            st = ppr.find(qn("w:pStyle"))
            st.set(qn("w:val"), TOC_STYLE[level])
            for r in runs_of(p):
                p.remove(r)
            rpr_src = runs_of(src)[0].find(qn("w:rPr"))
            page = self.pages.get(match, self.pages.get(display, "1"))

            def mkrun(text=None, tab=False):
                r = p.makeelement(qn("w:r"), {})
                if rpr_src is not None:
                    r.append(deep(rpr_src))
                if tab:
                    r.append(r.makeelement(qn("w:tab"), {}))
                else:
                    t = r.makeelement(qn("w:t"), {})
                    t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
                    t.text = text
                    r.append(t)
                p.append(r)

            mkrun(display)
            mkrun(tab=True)
            mkrun(str(page))
            if anchor is not None:
                anchor.addprevious(p)
            else:
                sdt_content.append(p)
            new.append((p, rpr_src))
        self._wrap_toc_field(new)

    def _wrap_toc_field(self, entries):
        """Turn the generated entries into a real TOC field so that Word can
        refresh it, while the cached result keeps displaying the same text."""
        if not entries:
            return
        first, rpr_src = entries[0]
        last = entries[-1][0]

        def fld_run(kind=None, instr=None):
            r = first.makeelement(qn("w:r"), {})
            if rpr_src is not None:
                r.append(deep(rpr_src))
            if kind is not None:
                fc = r.makeelement(qn("w:fldChar"), {})
                fc.set(qn("w:fldCharType"), kind)
                r.append(fc)
            else:
                it = r.makeelement(qn("w:instrText"), {})
                it.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
                it.text = instr
                r.append(it)
            return r

        first.insert(0, fld_run(kind="separate"))
        first.insert(0, fld_run(instr=' TOC \\o "1-3" \\h \\u '))
        first.insert(0, fld_run(kind="begin"))
        end = first.makeelement(qn("w:r"), {})
        if rpr_src is not None:
            end.append(deep(rpr_src))
        fc = end.makeelement(qn("w:fldChar"), {})
        fc.set(qn("w:fldCharType"), "end")
        end.append(fc)
        last.append(end)

    # ---------- body ----------
    def build_body(self):
        # delete everything from the first chapter paragraph onwards, but keep
        # the final section properties (page size, margins, page numbering).
        start = self.kids.index(self.h1_src)
        for el in self.kids[start:]:
            if el is self.sect:
                continue
            self.body.remove(el)
        assert self.body[-1] is self.sect

        blocks = []
        for mod in (content1, content2, content3, content4):
            blocks.extend(mod.BLOCKS)

        for blk in blocks:
            kind = blk[0]
            if kind == "h1":
                text = strip_no(blk[1])
                self.heading(1, text)
                self.counters = [self.counters[0] + 1, 0, 0]
                if text in NO_NUMBER:
                    self.toc.append((1, text, text))
                else:
                    disp = f"{self.counters[0]} {text}"
                    self.toc.append((1, disp, text))
            elif kind == "h1c":
                text = strip_no(blk[1])
                self.plain_heading(text, centered=True)
                self.toc.append((1, text, text))
            elif kind == "h2":
                text = strip_no(blk[1])
                self.heading(2, text)
                self.counters[1] += 1
                self.counters[2] = 0
                disp = f"{self.counters[0]}.{self.counters[1]} {text}"
                self.toc.append((2, disp, text))
            elif kind == "h3":
                text = strip_no(blk[1])
                self.heading(3, text)
                self.counters[2] += 1
                disp = f"{self.counters[0]}.{self.counters[1]}.{self.counters[2]} {text}"
                self.toc.append((3, disp, text))
            elif kind == "p":
                self.para(blk[1])
            elif kind == "fig":
                self.figure(blk[1], blk[2], blk[3])
            elif kind == "tbl":
                self.table(blk[1], blk[2], blk[3], blk[4])
            elif kind == "refs":
                self.refs(blk[1])
            else:
                raise ValueError(f"unknown block {kind}")

    def drop_foreign_bookmarks(self):
        """模板段落里带了它自己 TOC 留下的 _Toc 书签，逐段克隆后会出现成百上千
        个重名、重 id 的书签。这里只保留本程序添加的 _Ref 书签，其余全部清掉，
        Word 打开时就不会因为书签冲突弹修复提示（TOC 是真正的域，F9 会重建）。"""
        body = self.doc.element.body
        dropped = set()
        for el in list(body.iter(qn("w:bookmarkStart"))):
            name = el.get(qn("w:name")) or ""
            if name.startswith("_Ref"):
                continue
            dropped.add(el.get(qn("w:id")))
            el.getparent().remove(el)
        for el in list(body.iter(qn("w:bookmarkEnd"))):
            if el.get(qn("w:id")) in dropped:
                el.getparent().remove(el)

    def save(self, path=OUT):
        self.drop_foreign_bookmarks()
        self.doc.save(path)
        print("saved", path)
        print("figures:", self.fig_no, "tables:", self.tbl_no, "toc entries:", len(self.toc))
        with open(os.path.join(HERE, "_toc_entries.json"), "w", encoding="utf-8") as f:
            json.dump([e[1] for e in self.toc], f, ensure_ascii=False, indent=1)


def set_tr_flags(tr, header=False):
    """Rows must not split across pages, and the header row repeats."""
    trPr = tr.find(qn("w:trPr"))
    if trPr is None:
        trPr = tr.makeelement(qn("w:trPr"), {})
        tr.insert(0, trPr)
    before = {qn("w:jc")}
    anchor = None
    for child in trPr:
        if child.tag in before:
            anchor = child
            break
    for tag in ("w:cantSplit",) + (("w:tblHeader",) if header else ()):
        el = trPr.makeelement(qn(tag), {})
        if anchor is not None:
            anchor.addprevious(el)
        else:
            trPr.append(el)


def set_par_text_keep(p, run, text):
    kids = p.findall(qn("w:r"))
    idx = kids.index(run)
    for r in kids[idx + 1:]:
        p.remove(r)
    for child in list(run):
        if child.tag != qn("w:rPr"):
            run.remove(child)
    t = run.makeelement(qn("w:t"), {})
    t.set("{http://www.w3.org/XML/1998/namespace}space", "preserve")
    t.text = text
    run.append(t)


def main():
    pages = {}
    if os.path.exists(PAGES_JSON):
        with open(PAGES_JSON, encoding="utf-8") as f:
            pages = json.load(f)
    b = Builder(pages)
    b.fix_cover_break()
    b.fill_cover_fields()
    b.fill_front()
    b.build_body()
    b.build_toc()
    b.save()


if __name__ == "__main__":
    main()