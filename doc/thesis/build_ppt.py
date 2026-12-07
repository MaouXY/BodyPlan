# -*- coding: utf-8 -*-
"""生成毕业答辩 PPT：基于《个性化健身管理系统的设计与实现》论文初稿与项目实现。

版式：16:9 / 13.333x7.5 英寸；配色：深蓝主色 + 金色点缀；中文统一微软雅黑。
"""
from pathlib import Path

from PIL import Image
from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.util import Emu, Inches, Pt

HERE = Path(__file__).parent
FIG = HERE / "figures"
import os
OUT = Path(os.environ.get("PPTX_OUT") or (HERE / "个性化健身管理系统_毕业答辩.pptx"))

# ---------- 主题 ----------
INK = RGBColor(0x1F, 0x29, 0x33)
BLUE = RGBColor(0x1B, 0x3A, 0x5C)
BLUE_MID = RGBColor(0x2E, 0x5C, 0x8A)
BLUE_BG = RGBColor(0xEC, 0xF2, 0xF8)
GOLD = RGBColor(0xC0, 0x8A, 0x2E)
GRAY = RGBColor(0x6B, 0x72, 0x80)
LINE = RGBColor(0xD4, 0xDA, 0xE2)
WHITE = RGBColor(0xFF, 0xFF, 0xFF)

FONT = "微软雅黑"
PW, PH = 13.333, 7.5
ML = 0.72                      # 左页边距
CW = PW - 2 * ML               # 内容宽度

TOTAL = 16


def blank(prs):
    return prs.slides.add_slide(prs.slide_layouts[6])


def rect(s, x, y, w, h, fill=None, line=None, lw=1.0):
    from pptx.enum.shapes import MSO_SHAPE
    sh = s.shapes.add_shape(MSO_SHAPE.RECTANGLE, Inches(x), Inches(y), Inches(w), Inches(h))
    sh.shadow.inherit = False
    if fill is None:
        sh.fill.background()
    else:
        sh.fill.solid()
        sh.fill.fore_color.rgb = fill
    if line is None:
        sh.line.fill.background()
    else:
        sh.line.color.rgb = line
        sh.line.width = Pt(lw)
    sh.text_frame.word_wrap = True
    return sh


def tb(s, x, y, w, h, anchor=MSO_ANCHOR.TOP):
    box = s.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = anchor
    tf.margin_left = tf.margin_right = 0
    tf.margin_top = tf.margin_bottom = 0
    return tf


def para(tf, text, size=16, bold=False, color=INK, first=False, align=PP_ALIGN.LEFT,
         space_before=0, space_after=6, line=1.25, italic=False):
    p = tf.paragraphs[0] if first else tf.add_paragraph()
    p.alignment = align
    p.space_before = Pt(space_before)
    p.space_after = Pt(space_after)
    p.line_spacing = line
    r = p.add_run()
    r.text = text
    r.font.name = FONT
    r.font.size = Pt(size)
    r.font.bold = bold
    r.font.italic = italic
    r.font.color.rgb = color
    rPr = r._r.get_or_add_rPr()
    ea = rPr.find(qn("a:ea"))
    if ea is None:
        ea = rPr.makeelement(qn("a:ea"), {})
        rPr.append(ea)
    ea.set("typeface", FONT)
    return p


def bullet(tf, lead, rest="", size=16, first=False, color=INK, gap=7):
    """带方形项目符号的段落；lead 加粗。"""
    p = tf.paragraphs[0] if first else tf.add_paragraph()
    p.space_before = Pt(0)
    p.space_after = Pt(gap)
    p.line_spacing = 1.25
    pPr = p._p.get_or_add_pPr()
    pPr.set("marL", str(Emu(int(Inches(0.30)))))
    pPr.set("indent", str(-Emu(int(Inches(0.30)))))
    bu = pPr.makeelement(qn("a:buChar"), {"char": "▪"})
    clr = pPr.makeelement(qn("a:buClr"), {})
    srgb = pPr.makeelement(qn("a:srgbClr"), {"val": "C08A2E"})
    clr.append(srgb)
    pPr.append(clr)
    pPr.append(bu)
    for txt, bold, col in ((lead, True, color), (rest, False, color)):
        if not txt:
            continue
        r = p.add_run()
        r.text = txt
        r.font.name = FONT
        r.font.size = Pt(size)
        r.font.bold = bold
        r.font.color.rgb = col
        rPr = r._r.get_or_add_rPr()
        ea = rPr.makeelement(qn("a:ea"), {"typeface": FONT})
        rPr.append(ea)
    return p


def head(s, kicker, title, sub=""):
    tf = tb(s, ML, 0.46, CW, 0.34)
    para(tf, kicker, size=11, bold=True, color=GOLD, first=True, space_after=0)
    tf2 = tb(s, ML, 0.74, CW, 0.62)
    para(tf2, title, size=27, bold=True, color=BLUE, first=True, space_after=0)
    rect(s, ML, 1.46, 0.62, 0.055, fill=GOLD)
    if sub:
        tf3 = tb(s, ML, 1.60, CW, 0.3)
        para(tf3, sub, size=13, color=GRAY, first=True, space_after=0)


def foot(s, no, text="个性化健身管理系统的设计与实现"):
    rect(s, ML, 6.86, CW, 0.012, fill=LINE)
    tf = tb(s, ML, 6.95, CW * 0.7, 0.26)
    para(tf, text, size=10, color=GRAY, first=True, space_after=0)
    tf2 = tb(s, ML + CW - 1.4, 6.95, 1.4, 0.26)
    para(tf2, f"{no:02d} / {TOTAL}", size=10, color=GRAY, first=True,
         space_after=0, align=PP_ALIGN.RIGHT)


def pic(s, path, x, y, w, h, caption=None):
    """在给定框内等比缩放居中放置图片。"""
    iw, ih = Image.open(FIG / path).size
    scale = min(w / iw, h / ih)
    nw, nh = iw * scale, ih * scale
    px, py = x + (w - nw) / 2, y + (h - nh) / 2
    s.shapes.add_picture(str(FIG / path), Inches(px), Inches(py), Inches(nw), Inches(nh))
    if caption:
        tf = tb(s, x, py + nh + 0.06, w, 0.26)
        para(tf, caption, size=10, color=GRAY, first=True, align=PP_ALIGN.CENTER, space_after=0)


def notes(s, text):
    s.notes_slide.notes_text_frame.text = text


def card(s, x, y, w, h, title, lines, accent=BLUE, size=14, tsize=15):
    rect(s, x, y, w, h, fill=WHITE, line=LINE, lw=0.75)
    rect(s, x, y, 0.055, h, fill=accent)
    tf = tb(s, x + 0.28, y + 0.20, w - 0.5, 0.34)
    para(tf, title, size=tsize, bold=True, color=accent, first=True, space_after=0)
    tf2 = tb(s, x + 0.28, y + 0.62, w - 0.5, h - 0.75)
    for i, ln in enumerate(lines):
        para(tf2, ln, size=size, color=INK, first=(i == 0), space_after=5, line=1.22)


# ================= 幻灯 1 封面 =================
prs = Presentation()
prs.slide_width, prs.slide_height = Inches(PW), Inches(PH)

s = blank(prs)
rect(s, 0, 0, PW, 4.05, fill=BLUE)
rect(s, ML, 1.02, 0.8, 0.06, fill=GOLD)
tf = tb(s, ML, 1.28, 11.4, 0.4)
para(tf, "2027 届本科毕业设计（论文）答辩", size=13, bold=True,
     color=RGBColor(0xE6, 0xD6, 0xB4), first=True, space_after=0)
tf = tb(s, ML, 1.80, 11.6, 1.5)
para(tf, "个性化健身管理系统的设计与实现", size=40, bold=True, color=WHITE,
     first=True, space_after=4, line=1.1)
para(tf, "基于 Spring Boot + Vue 3 + Android 的前后端分离实现", size=17,
     color=RGBColor(0xC8, 0xD6, 0xE6), space_before=6, space_after=0)

rows = [("答辩人", "罗映升", "学　　号", "2023102133"),
        ("学　　院", "大数据与计算机学院", "专　　业", "计算机科学与技术"),
        ("指导教师", "张绿云（讲师）", "答辩时间", "二〇二七年五月")]
y = 4.55
for left, lv, right, rv in rows:
    tf = tb(s, ML, y, 1.4, 0.3)
    para(tf, left, size=12, color=GRAY, first=True, space_after=0)
    tf = tb(s, ML + 1.5, y - 0.03, 4.2, 0.34)
    para(tf, lv, size=14, bold=True, color=BLUE, first=True, space_after=0)
    tf = tb(s, ML + 6.2, y, 1.4, 0.3)
    para(tf, right, size=12, color=GRAY, first=True, space_after=0)
    tf = tb(s, ML + 7.6, y - 0.03, 4.0, 0.34)
    para(tf, rv, size=14, bold=True, color=BLUE, first=True, space_after=0)
    y += 0.62
notes(s, "各位老师好，我是计算机科学与技术专业2023级的罗映升，2027届毕业生，我的毕业设计题目是"
         "《个性化健身管理系统的设计与实现》，指导教师是张绿云老师。下面由我汇报主要工作。")

# ================= 幻灯 2 目录 =================
s = blank(prs)
head(s, "CONTENTS", "汇报提纲")
items = [
    ("01", "研究背景与意义", "从健身应用的功能缺口切入，明确课题要解决的问题"),
    ("02", "需求分析与系统设计", "三类用户角色、系统架构与数据库结构"),
    ("03", "关键功能实现", "个性化推荐算法、计划打卡闭环、运动轨迹"),
    ("04", "系统测试与评价", "测试用例、缺陷修复与系统特点"),
    ("05", "总结与展望", "已完成的工作与后续改进方向"),
]
y = 1.78
for no, title, desc in items:
    tf = tb(s, ML, y - 0.08, 1.0, 0.5)
    para(tf, no, size=24, bold=True, color=RGBColor(0xC9, 0xD3, 0xE0), first=True, space_after=0)
    tf = tb(s, ML + 0.95, y - 0.02, 3.6, 0.35)
    para(tf, title, size=17, bold=True, color=BLUE, first=True, space_after=0)
    tf = tb(s, ML + 4.5, y + 0.02, 6.6, 0.32)
    para(tf, desc, size=12, color=GRAY, first=True, space_after=0)
    rect(s, ML, y + 0.42, CW, 0.008, fill=LINE)
    y += 0.94
foot(s, 2)
notes(s, "汇报分五部分：先讲为什么做，再讲怎么设计、怎么实现，最后是测试结果和工作总结。")

# ================= 幻灯 3 研究背景 =================
s = blank(prs)
head(s, "PART 01 · 研究背景与意义", "普通人开始训练时遇到的三个问题",
     "全民健身战略推进，健身应用成为主要入口，但“有计划地练”仍是难点")
cw3 = (CW - 0.5) / 3
cards = [
    ("不知道从哪练起", ["缺乏专业判断，", "不清楚自己适合", "多大强度的动作，", "练轻了无效、练重了", "容易受伤"]),
    ("计划千人一面", ["课程面向所有人，", "不考虑重点部位、", "可支配时间、场地", "与器械条件"]),
    ("练完没有反馈", ["完成训练得不到", "针对性评价，身体", "数据与计划脱节，", "无法判断该不该", "调整"]),
]
for i, (t, ls) in enumerate(cards):
    card(s, ML + i * (cw3 + 0.25), 1.98, cw3, 2.55, f"问题 {i + 1}　{t}", ls, size=13)
rect(s, ML, 4.78, CW, 1.62, fill=BLUE_BG, line=None)
tf = tb(s, ML + 0.42, 4.98, CW - 0.9, 1.2)
para(tf, "本课题的切入点", size=12, bold=True, color=BLUE_MID, first=True, space_after=6)
para(tf, "用可编码的规则代替人工配计划：把训练计划从动作库中按用户的身体条件实时生成，"
         "让“为什么推荐这些动作”能被说清楚，并把录数据、给计划、打卡、复测连成闭环。",
     size=15, color=INK, space_after=0, line=1.3)
foot(s, 3)
notes(s, "先看三个现实问题：一是用户不知道练什么、练多重；二是市面上的计划千人一面；三是练完没有反馈，"
         "身体数据和计划之间没有联系。这三点决定了我的选题方向——把计划生成规则化、可解释。")

# ================= 幻灯 4 研究现状 =================
s = blank(prs)
head(s, "PART 01 · 研究背景与意义", "研究与产品的现状，以及仍存在的缺口")
colw = (CW - 0.6) / 2
rect(s, ML, 1.62, colw, 3.55, fill=WHITE, line=LINE, lw=0.75)
tf = tb(s, ML + 0.32, 1.80, colw - 0.62, 0.40)
para(tf, "已有做法", size=15, bold=True, color=BLUE, first=True, space_after=4)
tf = tb(s, ML + 0.32, 2.24, colw - 0.62, 2.8)
bullet(tf, "国外：", "Strong、Fitbod 训练库完整，能按历史推荐重量；Nike Training Club 等以视频课程为主", size=13, first=True)
bullet(tf, "国内：", "Keep、薄荷健康、咕咚覆盖课程、饮食与跑步记录", size=13)
bullet(tf, "研究：", "成康等指出功能臃肿、关键计划需付费；梁清清用 KANO 模型发现“个性化计划”需求未被满足", size=13)
bullet(tf, "工程：", "多基于 Spring Boot／Vue／Android，验证了技术路线可行", size=13)

rect(s, ML + colw + 0.6, 1.62, colw, 3.55, fill=BLUE_BG, line=None)
tf = tb(s, ML + colw + 0.92, 1.80, colw - 0.62, 0.40)
para(tf, "仍然缺什么", size=15, bold=True, color=GOLD, first=True, space_after=4)
tf = tb(s, ML + colw + 0.92, 2.24, colw - 0.62, 2.8)
bullet(tf, "计划与身体数据粗关联", "：伤病、场地与器械条件难以体现，计划仍靠后台人工配置", size=13, first=True)
bullet(tf, "缺少闭环", "：身体数据、计划、打卡、运动与饮食记录分散在不同模块", size=13)
bullet(tf, "推荐不可解释", "：协同过滤等方法依赖大规模行为数据，结果说不清依据", size=13)
rect(s, ML, 5.42, CW, 1.1, fill=WHITE, line=LINE, lw=0.75)
rect(s, ML, 5.42, 0.055, 1.1, fill=GOLD)
tf = tb(s, ML + 0.32, 5.58, CW - 0.7, 0.85)
para(tf, "本文做的事：五要素约束 + 三步排除的可解释推荐，配套“录入—推荐—打卡—复测”闭环，"
         "并以用户端、管理端、教练端三端协同承载。", size=14, color=INK, first=True, space_after=0, line=1.28)
foot(s, 4)
notes(s, "现有产品功能很全，但计划是内容团队预先编排的，个性化主要体现在难度分级；文献也指出用户对"
         "“个性化计划”和“简洁记录”的需求没被满足。工程实现上 Spring Boot + Vue + Android 已经成熟，"
         "所以我把力气放在推荐规则和闭环完整性上。")

# ================= 幻灯 5 需求分析 =================
s = blank(prs)
head(s, "PART 02 · 需求分析与系统设计", "三类角色，三套权限边界")
cw3 = (CW - 0.5) / 3
roles = [
    ("用户端（Android）", ["建档问卷与身体数据", "查看四周训练计划", "每日打卡与撤销", "运动、饮食记录", "站内消息"], BLUE_MID),
    ("管理端（Web）", ["用户与账号管理", "动作库与标签字典", "打卡统计与趋势", "教练分配、食物库"], BLUE),
    ("教练端（Web）", ["只看本人名下学员", "学员任务与摘要", "发送站内提醒", "提醒限频防打扰"], GOLD),
]
for i, (t, ls, ac) in enumerate(roles):
    card(s, ML + i * (cw3 + 0.25), 1.66, cw3, 2.28, t, ls, accent=ac, size=12, tsize=14)
pic(s, "fig02_usecase_app.png", ML, 4.12, 3.30, 2.34, "图 2　用户端用例图")
tf = tb(s, ML + 3.62, 4.10, CW - 3.62, 2.5)
bullet(tf, "权限边界是设计重点", "：教练不能查看非本人学员，管理端可禁用账号", size=13, first=True)
bullet(tf, "数据可见性分级", "：路线与饮食明细仅本人可读，教练只看距离、用时等摘要", size=13)
bullet(tf, "三种角色共用一套接口", "，通过角色与归属校验裁剪返回字段", size=13)
bullet(tf, "功能规定", "：用户端 6 个模块、管理端 6 个页面、教练端 2 个，均有用例与流程支撑", size=13)
foot(s, 5)
notes(s, "系统有三类角色：用户端是主体，管理端做内容维护和统计，教练端强调“看得到、提醒得了”。"
         "权限边界是设计重点，教练只能看自己名下的学员，路线这种隐私数据只有本人能读。")

# ================= 幻灯 6 功能结构 =================
s = blank(prs)
head(s, "PART 02 · 需求分析与系统设计", "系统功能结构")
pic(s, "fig01_func_structure.png", ML, 1.62, 8.5, 4.6, "图 1　系统功能模块结构图")
tf = tb(s, ML + 8.8, 1.75, CW - 8.8, 4.4)
bullet(tf, "两条主线", "：训练主线（建档—计划—打卡—统计）与记录主线（运动、饮食）", size=13, first=True)
bullet(tf, "三端分工", "：移动端面向用户，Web 端面向管理员与教练", size=13)
bullet(tf, "基础能力", "：动作库、标签字典、食物库、站内消息", size=13)
bullet(tf, "统计出口", "：概览、趋势、排名三个聚合接口", size=13)
foot(s, 6)
notes(s, "功能结构分两条主线：训练主线和记录主线，下面是共用的基础能力，包括动作库、标签字典、食物库和消息。")

# ================= 幻灯 7 总体架构 =================
s = blank(prs)
head(s, "PART 02 · 需求分析与系统设计", "前后端分离的四层架构")
pic(s, "fig06_architecture.png", ML, 1.62, 8.3, 4.55, "图 6　系统总体架构")
tf = tb(s, ML + 8.6, 1.68, CW - 8.6, 0.40)
para(tf, "技术选型", size=15, bold=True, color=BLUE, first=True, space_after=4)
tech = ["Spring Boot 3.5.8", "MyBatis-Plus + MySQL 8", "JWT + Spring Security",
        "Vue 3 + Element Plus", "Kotlin + Jetpack Compose", "Retrofit / ECharts"]
y = 2.10
for t in tech:
    rect(s, ML + 8.6, y, CW - 8.6, 0.42, fill=BLUE_BG, line=None)
    tf = tb(s, ML + 8.78, y + 0.09, CW - 9.0, 0.28)
    para(tf, t, size=12, color=BLUE, first=True, space_after=0)
    y += 0.54
tf = tb(s, ML + 8.6, 5.45, CW - 8.6, 0.8)
para(tf, "接口统一以 /api/v1 为前缀，返回 code、message、data 三段结构，"
         "异常由框架统一处理。", size=11, color=GRAY, first=True, space_after=0, line=1.25)
foot(s, 7)
notes(s, "架构分表现层、接入层、业务层和数据层。所有接口走 /api/v1 前缀，统一返回三段结构，"
         "移动端和 Web 端都不直接访问数据库。")

# ================= 幻灯 8 数据库 =================
s = blank(prs)
head(s, "PART 02 · 需求分析与系统设计", "18 张业务表与实体关系")
pic(s, "fig15_er.png", ML, 1.60, 7.9, 4.6, "图 15　系统整体 E-R 图")
tf = tb(s, ML + 8.2, 1.66, CW - 8.2, 0.40)
para(tf, "设计原则", size=15, bold=True, color=BLUE, first=True, space_after=4)
tf = tb(s, ML + 8.2, 2.12, CW - 8.2, 3.30)
bullet(tf, "一对一且一次填写的数据合并成表", "，不为每个问卷字段单独建表", size=13, first=True)
bullet(tf, "需要留历史的数据单独建表", "，如身体数据、体能测试、打卡与运动记录", size=13)
bullet(tf, "唯一键兜底", "：打卡表以用户、明细、日期建唯一键，同一任务当天只能打卡一次", size=13)
bullet(tf, "快照式保存", "：饮食记录保存当时换算的营养值，避免被后续改库追溯修改", size=13)
rect(s, ML + 8.2, 5.55, CW - 8.2, 0.95, fill=BLUE_BG, line=None)
tf = tb(s, ML + 8.38, 5.70, CW - 8.6, 0.7)
para(tf, "18 张业务表：基础数据 5、训练相关 5、记录 3、扩展模块 6，"
         "字符集 utf8mb4，主键由雪花算法生成。", size=11, color=BLUE, first=True, space_after=0, line=1.25)
foot(s, 8)
notes(s, "数据库一共 18 张业务表。设计上把握三条：能合并的问卷字段合并成一张档案表；需要留痕的单独建表；"
         "用唯一键做最后的并发兜底。")

# ================= 幻灯 9 推荐算法 =================
s = blank(prs)
head(s, "PART 03 · 关键功能实现", "核心：五要素约束下的可解释推荐",
     "不配模板，从动作库按规则实时生成；同一份档案重复生成结果一致")
pic(s, "fig17_algorithm.png", ML, 1.86, 5.0, 4.5, "图 17　训练计划推荐算法流程")
x2 = ML + 5.3
tf = tb(s, x2, 1.86, CW - 5.3, 0.30)
para(tf, "参与匹配的五个要素", size=13, bold=True, color=GOLD, first=True, space_after=4)
chip_rows = [["主目标", "体能等级", "重点部位"], ["伤病禁忌", "场地与器械"]]
cy = 2.20
for row in chip_rows:
    cx = x2
    for c in row:
        w = 0.19 * len(c) + 0.30
        rect(s, cx, cy, w, 0.36, fill=BLUE_BG, line=LINE, lw=0.5)
        tf = tb(s, cx, cy + 0.075, w, 0.24)
        para(tf, c, size=11, color=BLUE, first=True, align=PP_ALIGN.CENTER, space_after=0)
        cx += w + 0.13
    cy += 0.46
tf = tb(s, x2, 3.18, CW - 5.3, 3.2)
bullet(tf, "三步排除：", "伤病禁忌取交集剔除 → 场地与器械限制过滤 → 体能等级卡难度上限", size=13, first=True)
bullet(tf, "四级排序：", "命中重点部位优先 → 目标偏好的运动类型 → 难度由低到高 → 动作编号", size=13)
bullet(tf, "训练日轮转：", "每次从上次偏移继续取动作，避免同一部位连续两天出现", size=13)
bullet(tf, "量化规则：", "每日时长按每动作 8 分钟折算，取 3～5 个；组次与休息按运动类型固定", size=13)
bullet(tf, "可解释：", "命中规则、三类排除的数量与推荐原因写入推荐记录", size=13)
foot(s, 9)
notes(s, "这是系统的核心。匹配只用五个要素，因为要素越多规则越难维护。流程是三步排除加一步排布："
         "先按伤病剔除，再按场地器械过滤，再按体能等级卡难度上限，然后四级排序、按训练日轮转取动作。"
         "整个过程写入推荐记录，所以能回答“为什么推荐这个、为什么排除那个”。")

# ================= 幻灯 10 计划与打卡 =================
s = blank(prs)
head(s, "PART 03 · 关键功能实现", "计划展示与打卡闭环")
pic(s, "fig19_plan_today.png", ML, 1.66, 3.5, 4.6, "图 19　我的计划与今日打卡")
tf = tb(s, ML + 3.9, 1.70, CW - 3.9, 3.60)
bullet(tf, "今日任务三态：", "训练日有未完成 → 给动作与进度；已全部完成 → 给完成提示与连续天数；"
         "非训练日 → 给下次训练日期，仍可自由训练打卡", size=13, first=True)
bullet(tf, "打卡校验链：", "任务归属 → 日期不得晚于服务器当天 → 判重 → 唯一键兜底并发重复提交", size=13)
bullet(tf, "撤销不删记录：", "置逻辑删除标记并回滚明细状态，重新打卡时恢复该行，避免“撤销后不能再打卡”", size=13)
bullet(tf, "连续打卡天数：", "从当天向前逐日检查有效记录，跨月跨年按日期递增处理", size=13)
bullet(tf, "计划周期四周：", "按每周训练日循环生成明细，避免第二周起今日任务为空", size=13)
rect(s, ML + 3.9, 5.42, CW - 3.9, 0.92, fill=BLUE_BG, line=None)
tf = tb(s, ML + 4.12, 5.56, CW - 4.3, 0.66)
para(tf, "测试中发现的缺陷：明细只生成第一周 → 已改为按周循环，四周共 52 条明细、12 个训练日。",
     size=11, color=BLUE, first=True, space_after=0, line=1.25)
foot(s, 10)
notes(s, "打卡这块有两个坑：一是未来日期打卡，二是并发重复提交。前者用服务器时间校验，后者靠数据库唯一键兜底。"
         "撤销做的是逻辑删除，这样撤销后还能重新打卡。这个缺陷是在测试阶段发现并修掉的。")

# ================= 幻灯 11 运动记录 =================
s = blank(prs)
head(s, "PART 03 · 关键功能实现", "运动记录与轨迹处理")
pic(s, "fig20_sport_live.png", ML, 1.66, 3.3, 4.4, "图 20　实时路线与数据")
pic(s, "fig22_sport_route.png", ML + 3.55, 1.66, 3.3, 4.4, "图 22　路线回放与室内运动")
tf = tb(s, ML + 7.2, 1.70, CW - 7.2, 4.5)
bullet(tf, "户外与室内分开", "：户外定位取轨迹累计距离，室内只计时、不显示里程，避免虚构公里数", size=13, first=True)
bullet(tf, "过滤无效点", "：按精度阈值剔除、丢弃异常跳点、30 秒以上断点另起一段，防止距离被放大", size=13)
bullet(tf, "后台不中断", "：前台服务通知提供暂停、继续、结束；进程被回收后可恢复为暂停草稿", size=13)
bullet(tf, "同步幂等", "：客户端标识 + 内容摘要建唯一键，网络重试不会重复累计距离", size=13)
bullet(tf, "隐私边界", "：路线仅记录本人可读，教练与管理员只看距离、用时等摘要", size=13)
foot(s, 11)
notes(s, "运动记录的关键在轨迹。我把户外和室内分开，室内不计里程就不会出现虚构的公里数。"
         "轨迹上做了三件事：滤掉精度差的点、丢异常跳点、断点另起一段。同步用客户端标识加内容摘要做幂等。")

# ================= 幻灯 12 管理与教练端 =================
s = blank(prs)
head(s, "PART 03 · 关键功能实现", "管理端与教练端")
pic(s, "fig26_admin_coach.png", ML, 1.72, 4.90, 3.10, "图 26　管理端教练分配界面")
tf = tb(s, ML + 4.9 + 0.55, 1.72, CW - 5.45, 4.3)
bullet(tf, "管理端六个页面", "：用户管理、动作库、标签字典、打卡统计、教练分配、食物库", size=13, first=True)
bullet(tf, "动作库是推荐效果的调节入口", "：部位、类型、难度、场景、器械与禁忌标签直接决定能否被推荐", size=13)
bullet(tf, "教练端只看本人学员", "：任务数与完成度、运动与饮食摘要，可对有未完成任务的学员发提醒", size=13)
bullet(tf, "提醒限频", "：同一学员两次提醒至少间隔一分钟，每天最多五次", size=13)
bullet(tf, "同一套接口，不同可见范围", "：权限集中在服务层的归属校验中，便于审查", size=13)
rect(s, ML, 5.28, 4.90, 1.34, fill=BLUE_BG, line=None)
tf = tb(s, ML + 0.24, 5.40, 4.45, 1.12)
para(tf, "教练端学员工作台（图 25）", size=11, bold=True, color=BLUE_MID, first=True, space_after=4)
para(tf, "左侧为所辖学员列表与当天任务完成情况，右侧可对该学员的运动与饮食摘要进行查看并发送限频提醒。",
     size=10, color=INK, space_after=0, line=1.22)
foot(s, 12)
notes(s, "管理端主要是内容维护，动作库的标签质量直接决定推荐效果，所以表单做了严格校验。"
         "教练端强调轻量：只看自己名下学员，能发一条限频的提醒就够了。")

# ================= 幻灯 13 测试 =================
s = blank(prs)
head(s, "PART 04 · 系统测试与评价", "测试覆盖与结果")
kpis = [("48", "功能测试用例", "八个方面全部通过"), ("40", "后端集成测试", "含 9 项安全上下文事务回滚"),
        ("20", "移动端单元测试", "距离计算、暂停分段等"), ("2", "主流程缺陷", "已定位并修复后复验")]
cw4 = (CW - 0.75) / 4
for i, (num, t, d) in enumerate(kpis):
    x = ML + i * (cw4 + 0.25)
    rect(s, x, 1.66, cw4, 1.72, fill=WHITE, line=LINE, lw=0.75)
    tf = tb(s, x + 0.24, 1.80, cw4 - 0.4, 0.62)
    para(tf, num, size=34, bold=True, color=BLUE, first=True, space_after=0)
    tf = tb(s, x + 0.24, 2.44, cw4 - 0.4, 0.3)
    para(tf, t, size=13, bold=True, color=INK, first=True, space_after=2)
    tf = tb(s, x + 0.24, 2.76, cw4 - 0.4, 0.5)
    para(tf, d, size=11, color=GRAY, first=True, space_after=0, line=1.2)

tf = tb(s, ML, 3.64, CW * 0.52, 0.40)
para(tf, "发现并修复的两个缺陷", size=14, bold=True, color=GOLD, first=True, space_after=4)
tf = tb(s, ML, 4.06, CW * 0.52, 2.5)
bullet(tf, "计划明细只排一周", "：计划按四周计算，明细却只生成第一周，第二周起今日任务为空；改为按周循环后四周共 52 条明细", size=12, first=True)
bullet(tf, "允许对未来日期打卡", "：可改客户端时间提交未来日期，导致连续打卡统计为 0；改为以服务器当天校验", size=12)

tf = tb(s, ML + CW * 0.55, 3.64, CW * 0.45, 0.40)
para(tf, "测试结论", size=14, bold=True, color=GOLD, first=True, space_after=4)
tf = tb(s, ML + CW * 0.55, 4.06, CW * 0.45, 2.5)
bullet(tf, "主链路跑通", "：建档、推荐、打卡、统计在移动端与管理端之间稳定", size=12, first=True)
bullet(tf, "异常被拦截", "：重复打卡、越权访问、未来日期打卡、重复同步均被正确拦截", size=12)
bullet(tf, "推荐一致", "：结果与用户的伤病、场地和器械限制保持一致", size=12)
foot(s, 13)
notes(s, "测试一共 48 个功能用例、40 项后端集成测试、20 项移动端单测，全部通过。"
         "过程中发现两个影响主流程的缺陷：计划明细只排一周、允许未来日期打卡，都已修复并复验。")

# ================= 幻灯 14 特色与不足 =================
s = blank(prs)
head(s, "PART 04 · 系统测试与评价", "系统的特点与不足")
colw = (CW - 0.5) / 2
rect(s, ML, 1.62, colw, 4.5, fill=WHITE, line=LINE, lw=0.75)
rect(s, ML, 1.62, colw, 0.5, fill=BLUE)
tf = tb(s, ML + 0.3, 1.72, colw - 0.6, 0.32)
para(tf, "三个特点", size=14, bold=True, color=WHITE, first=True, space_after=0)
tf = tb(s, ML + 0.32, 2.32, colw - 0.64, 3.6)
bullet(tf, "规则化可解释推荐", "：计划不是配好的模板，每次生成都留下命中的规则与排除数量", size=13, first=True)
bullet(tf, "贴合身体条件的约束", "：伤病、场地、器械与体能等级共同决定动作范围", size=13)
bullet(tf, "闭环而非功能堆叠", "：录入—推荐—打卡—复测串起来，复测后自动调整难度", size=13)

rect(s, ML + colw + 0.5, 1.62, colw, 4.5, fill=WHITE, line=LINE, lw=0.75)
rect(s, ML + colw + 0.5, 1.62, colw, 0.5, fill=GOLD)
tf = tb(s, ML + colw + 0.8, 1.72, colw - 0.6, 0.32)
para(tf, "不足与改进方向", size=14, bold=True, color=WHITE, first=True, space_after=0)
tf = tb(s, ML + colw + 0.82, 2.32, colw - 0.64, 3.6)
bullet(tf, "依赖动作库标签质量", "：禁忌标签标注不全时排除逻辑会失效，需补标签校验与运营审核", size=13, first=True)
bullet(tf, "轨迹精度受设备影响", "：弱信号环境下的误差还需真机长时间实测", size=13)
bullet(tf, "消息不是推送", "：站内消息在应用关闭时不会通知，后续可接厂商推送", size=13)
bullet(tf, "计划周期固定四周", "：后续可支持按周动态调整与伤病恢复期自动降级", size=13)
foot(s, 14)
notes(s, "特点有三：推荐是规则化的、可解释的；约束条件贴合身体实际；整体是闭环而不是功能堆叠。"
         "不足也很清楚：效果依赖标签质量，轨迹精度受设备影响，消息还不是真推送。")

# ================= 幻灯 15 总结 =================
s = blank(prs)
head(s, "PART 05 · 总结与展望", "完成的工作与后续方向")
LW = CW * 0.605
tf = tb(s, ML, 1.66, LW, 3.95)
bullet(tf, "完成一套可运行的三端系统", "：Android 用户端、Vue 管理端与教练端、Spring Boot 后端，"
         "接口统一以 /api/v1 为前缀，覆盖建档、推荐、打卡、运动、饮食、消息六类功能", size=12, first=True)
bullet(tf, "设计并实现可解释的推荐规则", "：五要素匹配、三步排除、四级排序与训练日轮转，"
         "每次生成都写入命中规则、排除数量与原因文本", size=12)
bullet(tf, "打通训练闭环", "：周期复测后重算身体评分、调整后续难度，旧计划置为已替换，历史计划可追溯", size=12)
bullet(tf, "完成工程实践", "：JWT 鉴权与账号状态复查、参数校验、唯一键幂等、统一异常处理，并按角色裁剪可见数据", size=12)
bullet(tf, "通过测试验证", "：48 个功能用例、40 项后端集成测试、20 项移动端单测全部通过，"
         "定位并修复 2 个影响主流程的缺陷", size=12)
bullet(tf, "文档齐备", "：论文 7 章、28 张图、26 张表，另附数据库脚本、接口说明与部署步骤", size=12)

rect(s, ML, 5.62, LW, 0.98, fill=BLUE_BG, line=None)
tf = tb(s, ML + 0.24, 5.76, LW - 0.5, 0.76)
para(tf, "结论", size=11, bold=True, color=BLUE_MID, first=True, space_after=3)
para(tf, "系统达到设计目标：建档、推荐、打卡、统计的主链路稳定跑通，推荐结果与伤病、场地和器械限制一致，"
         "重复打卡、越权访问、未来日期打卡等异常场景均被正确拦截。", size=10.5, color=INK, space_after=0, line=1.2)

PX = ML + LW + 0.42
PW2 = CW - LW - 0.42
rect(s, PX, 1.66, PW2, 4.94, fill=BLUE_BG, line=None)
tf = tb(s, PX + 0.26, 1.82, PW2 - 0.5, 0.3)
para(tf, "后续工作", size=14, bold=True, color=BLUE, first=True, space_after=6)
tf = tb(s, PX + 0.26, 2.20, PW2 - 0.5, 0.3)
para(tf, "近期可直接补", size=11, bold=True, color=GOLD, first=True, space_after=4)
tf = tb(s, PX + 0.26, 2.52, PW2 - 0.5, 1.45)
for t in ["动作库标签校验与审核流程", "接入厂商推送，提升提醒到达率", "补性能压测与代码覆盖率统计"]:
    para(tf, "· " + t, size=11, first=(t == "动作库标签校验与审核流程"), space_after=5, line=1.2)
tf = tb(s, PX + 0.26, 4.02, PW2 - 0.5, 0.3)
para(tf, "中期需持续投入", size=11, bold=True, color=GOLD, first=True, space_after=4)
tf = tb(s, PX + 0.26, 4.34, PW2 - 0.5, 1.6)
for t in ["按周动态调整计划，伤病恢复期自动降级", "轨迹精度真机长测与纠偏", "推荐效果的用户小样本验证"]:
    para(tf, "· " + t, size=11, first=(t == "按周动态调整计划，伤病恢复期自动降级"), space_after=5, line=1.2)
foot(s, 15)
notes(s, "总结一下：系统跑通了，推荐规则做成了可解释的，闭环完整，工程上把前后端分离那一套实践了一遍，"
         "测试也覆盖了主要的异常场景。后续最想补的两件事是动作库标签的质量和真推送；"
         "再往远一点，是按周动态调整计划和真实用户的小样本验证。")

# ================= 幻灯 16 致谢 =================
s = blank(prs)
rect(s, 0, 0, PW, PH, fill=BLUE)
rect(s, ML, 2.05, 0.8, 0.06, fill=GOLD)
tf = tb(s, ML, 2.34, 11.6, 1.0)
para(tf, "感谢各位老师", size=40, bold=True, color=WHITE, first=True, space_after=6)
tf = tb(s, ML, 3.42, 11.0, 1.4)
para(tf, "感谢张绿云老师在选题、设计与论文撰写过程中的指导，感谢各位老师参加本次答辩。",
     size=16, color=RGBColor(0xC8, 0xD6, 0xE6), first=True, space_after=4, line=1.4)
para(tf, "请各位老师批评指正。", size=16, color=RGBColor(0xC8, 0xD6, 0xE6), space_after=0)
tf = tb(s, ML, 5.35, 8.0, 0.4)
para(tf, "罗映升　·　计算机科学与技术　·　2023102133", size=13,
     color=RGBColor(0xE6, 0xD6, 0xB4), first=True, space_after=0)
notes(s, "我的汇报到此结束，感谢张绿云老师的指导，也请各位老师批评指正，谢谢！")

prs.save(OUT)
print("saved:", OUT, "slides:", len(prs.slides.__iter__.__self__._sldIdLst))