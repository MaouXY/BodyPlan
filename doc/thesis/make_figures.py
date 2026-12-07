# -*- coding: utf-8 -*-
"""Draw thesis figures (black & white line diagrams) with PIL.

Coordinate system: centimetres. Everything is drawn on a supersampled canvas
and downscaled with LANCZOS so lines and text stay crisp at print size.
"""
import math
import os
from PIL import Image, ImageDraw, ImageFont

OUT_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "figures")
os.makedirs(OUT_DIR, exist_ok=True)

SS = 3                 # supersample factor
DPI = 200              # final pixels per inch
PX_PER_CM = DPI / 2.54

SONG = r"C:\Windows\Fonts\simsun.ttc"
HEI = r"C:\Windows\Fonts\simhei.ttf"
FANG = r"C:\Windows\Fonts\simfang.ttf"

_font_cache = {}


def font(path, pt):
    key = (path, pt)
    if key not in _font_cache:
        _font_cache[key] = ImageFont.truetype(path, int(round(pt / 72 * DPI * SS)))
    return _font_cache[key]


class C:
    """Single canvas in cm."""

    def __init__(self, w_cm, h_cm, bg="white"):
        self.w, self.h = w_cm, h_cm
        self.img = Image.new("RGB", (int(w_cm * PX_PER_CM * SS), int(h_cm * PX_PER_CM * SS)), bg)
        self.d = ImageDraw.Draw(self.img)
        self._texts = []
        self._rects = []

    def _p(self, x, y):
        return (x * PX_PER_CM * SS, y * PX_PER_CM * SS)

    def _w(self, pt):
        """Stroke width in points -> supersampled pixels."""
        return max(1, int(round(pt / 72 * DPI * SS)))

    def line(self, x1, y1, x2, y2, width=1.1, fill="black"):
        self.d.line([self._p(x1, y1), self._p(x2, y2)], fill=fill,
                    width=self._w(width))

    def rect(self, x, y, w, h, width=1.1, fill=None):
        self.d.rectangle([self._p(x, y), self._p(x + w, y + h)], outline="black", fill=fill,
                         width=self._w(width))

    def ellipse(self, cx, cy, rx, ry, width=1.1, fill=None):
        self.d.ellipse([self._p(cx - rx, cy - ry), self._p(cx + rx, cy + ry)], outline="black",
                       fill=fill, width=self._w(width))

    def polygon(self, pts, width=1.1):
        self.d.polygon([self._p(x, y) for x, y in pts], outline="black",
                       width=self._w(width))

    def text(self, x, y, s, pt=10.5, path=SONG, anchor="mm", fill="black"):
        f = font(path, pt)
        box = self.d.textbbox(self._p(x, y), s, font=f, anchor=anchor)
        self._texts.append((s, box))
        self.d.text(self._p(x, y), s, font=f, fill=fill, anchor=anchor)

    def text_lines(self, x, y, lines, pt=10.5, path=SONG, leading=1.35):
        line_h = pt / 72 * 2.54 * leading
        total = line_h * (len(lines) - 1)
        for i, s in enumerate(lines):
            self.text(x, y - total / 2 + i * line_h, s, pt=pt, path=path)

    def text_in(self, x, y, w, h, s, pt=10.5, path=SONG, wrap=True, label=""):
        f = font(path, pt)
        max_w = (w - 0.22) * PX_PER_CM * SS
        lines = []
        for para in str(s).split("\n"):
            if not wrap:
                lines.append(para)
                continue
            cur = ""
            for ch in para:
                trial = cur + ch
                if self.d.textlength(trial, font=f) > max_w and cur:
                    lines.append(cur)
                    cur = ch
                else:
                    cur = trial
            if cur:
                lines.append(cur)
        line_h = pt / 72 * 2.54 * 1.35
        if len(lines) * line_h > h - 0.05:
            print(f"  [WARN] overflow {label}: {s!r} needs {len(lines)} lines in {h:.2f}cm")
        self.text_lines(x + w / 2, y + h / 2, lines, pt=pt, path=path)

    def arrow(self, x1, y1, x2, y2, width=1.1, head=0.22, both=False, dashed=False):
        if dashed:
            self.dashed_line(x1, y1, x2, y2, width)
        else:
            self.line(x1, y1, x2, y2, width)
        ang = math.atan2(y2 - y1, x2 - x1)
        targets = [(x2, y2, ang)] + ([(x1, y1, ang + math.pi)] if both else [])
        for (ax, ay, a) in targets:
            p1 = (ax - head * math.cos(a - math.pi / 7), ay - head * math.sin(a - math.pi / 7))
            p2 = (ax - head * math.cos(a + math.pi / 7), ay - head * math.sin(a + math.pi / 7))
            self.d.polygon([self._p(ax, ay), self._p(*p1), self._p(*p2)], fill="black")

    def dashed_line(self, x1, y1, x2, y2, width=1.0, dash=0.16, gap=0.12):
        length = math.hypot(x2 - x1, y2 - y1)
        if length == 0:
            return
        ux, uy = (x2 - x1) / length, (y2 - y1) / length
        t = 0.0
        while t < length:
            e = min(t + dash, length)
            self.line(x1 + ux * t, y1 + uy * t, x1 + ux * e, y1 + uy * e, width)
            t = e + gap

    def actor(self, cx, cy, label, pt=10.5, scale=1.0):
        r = 0.17 * scale
        self.ellipse(cx, cy - 0.55 * scale, r, r)
        self.line(cx, cy - 0.38 * scale, cx, cy + 0.10 * scale)
        self.line(cx - 0.30 * scale, cy - 0.22 * scale, cx + 0.30 * scale, cy - 0.22 * scale)
        self.line(cx, cy + 0.10 * scale, cx - 0.26 * scale, cy + 0.52 * scale)
        self.line(cx, cy + 0.10 * scale, cx + 0.26 * scale, cy + 0.52 * scale)
        self.text(cx, cy + 0.80 * scale, label, pt=pt)

    def term(self, cx, cy, w, h, label, pt=10):
        self.ellipse(cx, cy, w / 2, h / 2)
        self.text(cx, cy, label, pt=pt)

    def diamond(self, cx, cy, w, h, label, pt=9):
        self.polygon([(cx, cy - h / 2), (cx + w / 2, cy), (cx, cy + h / 2), (cx - w / 2, cy)])
        self.text_lines(cx, cy, [label], pt=pt)

    def save(self, name):
        out = os.path.join(OUT_DIR, name)
        self.qa(name)
        self.img.resize((int(self.w * PX_PER_CM), int(self.h * PX_PER_CM)), Image.LANCZOS).save(out, "PNG")
        return out

    def qa(self, name):
        """Report text that leaves the canvas or overlaps other text."""
        W, H = self.img.size
        problems = []
        for s, (x0, y0, x1, y1) in self._texts:
            if x0 < -2 or y0 < -2 or x1 > W + 2 or y1 > H + 2:
                problems.append(f"OUT OF CANVAS {s!r} {(x0, y0, x1, y1)}")
        for i in range(len(self._texts)):
            for j in range(i + 1, len(self._texts)):
                s1, b1 = self._texts[i]
                s2, b2 = self._texts[j]
                ox = min(b1[2], b2[2]) - max(b1[0], b2[0])
                oy = min(b1[3], b2[3]) - max(b1[1], b2[1])
                if ox > 3 and oy > 3:
                    problems.append(f"TEXT OVERLAP {s1!r} / {s2!r}")
        for p in problems:
            print(f"  [QA {name}] {p}")


def term(c, cx, cy, w, h, label, pt=10):
    c.ellipse(cx, cy, w / 2, h / 2)
    c.text(cx, cy, label, pt=pt)


def diamond(c, cx, cy, w, h, label, pt=9):
    c.polygon([(cx, cy - h / 2), (cx + w / 2, cy), (cx, cy + h / 2), (cx - w / 2, cy)])
    c.text_lines(cx, cy, [label], pt=pt)


# --------------------------------------------------------------------------
# 图1  系统功能模块结构图
# --------------------------------------------------------------------------
def fig_func_structure():
    """功能结构图：顶层 → 三端 → 各端挂树（双列），连线只走列间脊柱，不穿过方框。"""
    c = C(16.0, 7.90)
    GW = 4.90

    # 顶层模块
    c.rect(5.50, 0.28, 5.00, 0.88, width=1.5)
    c.text(8.00, 0.72, "个性化健身管理系统", pt=11, path=HEI)

    heads = [(0.35, "用户端（Android）"), (5.55, "服务端（Spring Boot）"), (10.75, "管理端（Vue）")]
    c.line(8.00, 1.16, 8.00, 1.58)                 # 顶层 → 一级母线
    c.line(2.80, 1.58, 13.20, 1.58)                # 一级母线
    for x, name in heads:
        hx = x + GW / 2
        c.line(hx, 1.58, hx, 1.98)
        c.rect(x, 1.98, GW, 0.82, width=1.3)
        c.text(hx, 2.39, name, pt=10, path=HEI)

    app_items = ["注册登录", "建档问卷", "目标推荐", "训练计划", "今日打卡", "运动记录", "饮食记录", "站内消息"]
    api_items = ["认证授权", "档案服务", "体能评估", "计划推荐", "打卡统计", "运动服务", "营养服务", "教练服务"]
    web_items = ["用户管理", "动作管理", "标签字典", "打卡统计", "教练分配", "食物库维护"]

    TOP, BH, ROW_H = 4.00, 0.74, 0.94

    def branch(x, items):
        cx = x + GW / 2
        rows = (len(items) + 1) // 2
        inner_l, inner_r = cx - 0.22, cx + 0.22
        bw = min(inner_l - (x + 0.10), (x + GW - 0.10) - inner_r)
        last_cy = TOP + (rows - 1) * ROW_H + BH / 2
        c.line(cx, 2.80, cx, last_cy)              # 二级脊柱：插在左右两列之间
        for i, it in enumerate(items):
            r, side = divmod(i, 2)
            by = TOP + r * ROW_H
            cy = by + BH / 2
            if side == 0:
                bx = inner_l - bw
                c.line(cx, cy, inner_l, cy)
            else:
                bx = inner_r
                c.line(cx, cy, inner_r, cy)
            c.rect(bx, by, bw, BH, width=1.0)
            c.text_in(bx, by, bw, BH, it, pt=9.5, label=it)

    branch(0.35, app_items)
    branch(5.55, api_items)
    branch(10.75, web_items)
    c.save("fig01_func_structure.png")


# --------------------------------------------------------------------------
# 图2~图4  用例图
# --------------------------------------------------------------------------
def _uc_frame(c, x0, y0, w, h, title):
    c.rect(x0, y0, w, h, width=1.1)
    c.text(x0 + w / 2, y0 + 0.44, title, pt=10.5, path=HEI)


def _uc_column(c, cx, cy_list, rx, ry, labels, pt=9.5):
    """先画关联线，再画椭圆，避免连线压进椭圆内部。"""
    for cy, label in zip(cy_list, labels):
        c.ellipse(cx, cy, rx, ry)
        c.text(cx, cy, label, pt=pt)


def _uc_links(c, ax, ay, targets, rx_side="left", span=1.15):
    """从演员右侧一小段竖线上分别引线到各用例的左(右)顶点，按 y 顺序展开，互不交叉。"""
    n = len(targets)
    for i, ty in enumerate(targets):
        sy = ay + (i / (n - 1) - 0.5) * span if n > 1 else ay
        c.line(ax + 0.24, sy, ty[0], ty[1], width=1.0)


def fig_usecases():
    # ---------- 图2 用户端 ----------
    c = C(13.6, 9.65)
    _uc_frame(c, 3.10, 0.30, 9.55, 9.05, "个性化健身管理系统用户端用例图")
    app_cases = ["注册登录", "填写建档问卷", "查看推荐目标", "生成训练计划", "查看今日任务",
                 "每日打卡", "记录运动", "记录饮食", "查看站内提醒"]
    cx, rx, ry = 7.95, 3.05, 0.46
    ys = [1.55 + i * 0.85 for i in range(len(app_cases))]
    _uc_column(c, cx, ys, rx, ry, app_cases)
    c.actor(1.65, 4.90, "普通用户", pt=10)
    _uc_links(c, 1.65, 4.90, [(cx - rx, y) for y in ys])
    c.save("fig02_usecase_app.png")

    # ---------- 图3 管理端 ----------
    c = C(13.6, 7.45)
    _uc_frame(c, 3.00, 0.30, 9.55, 6.85, "个性化健身管理系统管理端用例图")
    admin_cases = ["用户管理与禁用", "动作库维护", "标签字典维护", "打卡统计查看", "分配教练与学员", "维护食物库"]
    ys = [1.55 + i * 0.85 for i in range(len(admin_cases))]
    _uc_column(c, cx, ys, rx, ry, admin_cases)
    c.actor(1.55, 3.65, "管理员", pt=10)
    _uc_links(c, 1.55, 3.65, [(cx - rx, y) for y in ys])
    c.save("fig03_usecase_admin.png")

    # ---------- 图4 教练端 ----------
    c = C(13.6, 6.55)
    _uc_frame(c, 2.10, 0.30, 9.20, 5.85, "个性化健身管理系统教练端用例图")
    ccx, crx, cry = 6.70, 3.00, 0.46
    ys = [1.55, 2.75, 3.95, 5.15]
    _uc_column(c, ccx, ys, crx, cry, ["查看所辖学员", "查看当日训练与饮食摘要", "发送训练提醒", "接收训练提醒"])
    c.actor(1.05, 3.35, "教练", pt=10)
    _uc_links(c, 1.05, 3.35, [(ccx - crx, y) for y in ys[:3]], span=0.95)
    c.actor(12.80, 5.15, "学员", pt=10)
    c.line(12.54, 5.15, ccx + crx, 5.15, width=1.0)
    c.save("fig04_usecase_coach.png")


# --------------------------------------------------------------------------
# 图5  系统业务流程图（双列布局）
# --------------------------------------------------------------------------
def fig_business_flow():
    c = C(15.9, 8.7)
    lx, rx_ = 0.55, 9.30
    bw = 4.60
    FS = 9.2

    def box(x, y, h, s):
        c.rect(x, y, bw, h)
        c.text_in(x, y, bw, h, s, pt=FS, label=s)

    # ---------------- 左列：建档与评估 ----------------
    cxm = lx + bw / 2
    c.term(cxm, 0.42, 1.90, 0.54, "开始", pt=9.2)
    c.arrow(cxm, 0.69, cxm, 1.02)

    left = [(1.02, 0.92, "用户注册并登录"),
            (2.16, 1.05, "填写建档问卷：身体数据、\n目标、偏好、时间"),
            (3.46, 0.92, "确认推荐目标与重点部位"),
            (4.60, 1.05, "完成体能测试，换算体能等级")]
    for i, (y, h, s) in enumerate(left):
        box(lx, y, h, s)
        if i + 1 < len(left):
            c.arrow(cxm, y + h, cxm, left[i + 1][0])

    # ---------------- 左列到右列 ----------------
    c.arrow(lx + bw, 5.12, 7.60, 5.12)
    c.line(7.60, 5.12, 7.60, 1.30)
    c.arrow(7.60, 1.30, rx_, 1.30)
    c.text(6.32, 4.82, "进入计划执行", pt=8.6)

    # ---------------- 右列：计划执行 ----------------
    right = [(0.98, 1.05, "按三步排除法生成\n4 周训练计划"),
             (2.28, 0.92, "查看今日训练任务")]
    for i, (y, h, s) in enumerate(right):
        box(rx_, y, h, s)
    c.arrow(rx_ + bw / 2, 2.03, rx_ + bw / 2, 2.28)
    c.arrow(rx_ + bw / 2, 3.20, rx_ + bw / 2, 3.40)

    dcx = rx_ + bw / 2
    c.diamond(dcx, 4.02, 3.40, 1.24, "完成训练？", pt=9)
    c.text(dcx + 0.30, 4.76, "是", pt=8.6)
    c.arrow(dcx, 4.64, dcx, 4.86)

    box(rx_, 4.86, 0.98, "提交打卡：时长、感受")
    c.arrow(dcx, 5.84, dcx, 6.06)
    box(rx_, 6.06, 1.02, "更新完成度与连续打卡天数")
    c.arrow(dcx, 7.08, dcx, 7.34)
    c.term(dcx, 7.64, 2.60, 0.56, "周期复测调整", pt=9.2)

    # ---------------- 否分支：未完成则回到今日任务 ----------------
    bx = 14.62
    c.arrow(rx_ + bw, 4.02, bx, 4.02)
    c.line(bx, 4.02, bx, 2.74)
    c.arrow(bx, 2.74, rx_ + bw, 2.74)
    c.text(13.52, 3.86, "否", pt=8.6)

    c.save("fig05_business_flow.png")


# --------------------------------------------------------------------------
# 图6  系统总体架构图
# --------------------------------------------------------------------------
def fig_architecture():
    c = C(15.9, 10.2)
    layers = [
        ("表现层", ["Android 用户端（Kotlin + Jetpack Compose + Retrofit）",
                    "管理端与教练端（Vue 3 + Element Plus + ECharts）"]),
        ("接入层", ["REST API /api/v1", "Spring Security 过滤链", "JWT 身份校验", "统一响应与异常处理"]),
        ("业务层", ["用户档案", "体能评估", "计划推荐", "打卡记录",
                    "运动记录", "营养记录", "教练服务", "统计服务"]),
        ("数据层", ["MyBatis-Plus 数据访问", "MySQL 8（业务库 body_plan）", "日志与请求追踪"]),
    ]
    heights = [1.75, 1.35, 2.20, 1.35]
    gap = 0.45
    y = 0.35
    boxes = []
    for (name, items), hh in zip(layers, heights):
        c.rect(0.30, y, 1.85, hh, width=1.2)
        c.text(1.225, y + hh / 2, name, pt=10.5, path=HEI)
        inner_x, inner_w = 2.35, 13.25
        cols = {2: 2, 4: 4}.get(len(items), 4)
        rows = (len(items) + cols - 1) // cols
        bw = (inner_w - (cols - 1) * 0.22) / cols
        bh = (hh - (rows - 1) * 0.18) / rows
        for i, it in enumerate(items):
            r, col = divmod(i, cols)
            bx = inner_x + col * (bw + 0.22)
            by = y + r * (bh + 0.18)
            c.rect(bx, by, bw, bh)
            c.text_in(bx, by, bw, bh, it, pt=8.2, label=it)
        boxes.append((y, hh))
        y += hh + gap
    for i in range(len(boxes) - 1):
        top = boxes[i][0] + boxes[i][1]
        c.arrow(8.9, top + 0.06, 8.9, top + gap - 0.06, both=True, width=0.9, head=0.14)
    c.save("fig06_architecture.png")


# --------------------------------------------------------------------------
# 图7~图14 实体属性图
# --------------------------------------------------------------------------
def entity_figure(name, entity, attrs, w=9.4, h=5.0):
    c = C(w, h)
    cx, cy = w / 2, h / 2
    ew, eh = 2.5, 0.95
    c.rect(cx - ew / 2, cy - eh / 2, ew, eh, width=1.3)
    c.text(cx, cy, entity, pt=10.5, path=HEI)
    n = len(attrs)
    half = (n + 1) // 2
    for side, group in ((-1, attrs[:half]), (1, attrs[half:])):
        m = len(group)
        step = min(0.88, (h - 1.2) / max(m - 1, 1))
        for i, a in enumerate(group):
            yy = cy - (m - 1) * step / 2 + i * step
            ex = cx + side * 2.95
            c.ellipse(ex, yy, 1.25, 0.36)
            c.text(ex, yy, a, pt=8.8)
            c.line(cx + side * ew / 2, cy, ex - side * 1.25, yy, width=0.9)
    c.save(name)


def fig_entities():
    entity_figure("fig07_entity_user.png", "用户账号",
                  ["用户编号", "登录账号", "密码散列", "昵称", "手机号", "角色", "状态"])
    entity_figure("fig08_entity_profile.png", "用户档案",
                  ["档案编号", "身体类型", "主目标", "次目标", "重点部位", "每周训练日",
                   "每日时长", "伤病", "训练限制", "建档状态"])
    entity_figure("fig09_entity_body.png", "身体数据",
                  ["记录编号", "身高", "体重", "BMI", "身体评分", "记录时间"])
    entity_figure("fig10_entity_exercise.png", "动作视频",
                  ["动作编号", "动作名称", "目标部位", "运动类型", "难度", "场景",
                   "器械", "禁忌标签", "视频地址"])
    entity_figure("fig11_entity_plan.png", "训练计划",
                  ["计划编号", "计划名称", "计划目标", "难度等级", "每周天数", "每次时长",
                   "起止日期", "状态", "推荐依据"])
    entity_figure("fig12_entity_checkin.png", "打卡记录",
                  ["打卡编号", "训练日期", "是否完成", "训练时长", "训练感受", "备注"])
    entity_figure("fig13_entity_sport.png", "运动记录",
                  ["记录编号", "运动类型", "开始时间", "运动用时", "运动距离", "平均配速", "路线数据"])
    entity_figure("fig14_entity_diet.png", "饮食记录",
                  ["记录编号", "记录日期", "餐次", "食物名称", "克数", "热量", "蛋白质", "脂肪"])


# --------------------------------------------------------------------------
# 图15 整体 E-R 图（星形，无交叉）
# --------------------------------------------------------------------------
def fig_er():
    c = C(15.9, 10.8)
    ccx, ccy = 7.95, 5.40
    ew, eh = 3.1, 1.0

    spokes = [
        (7.95, 1.15, "用户档案", "建档", "1", "1"),
        (12.95, 2.70, "训练计划", "拥有", "1", "n"),
        (12.95, 7.95, "打卡记录", "打卡", "1", "n"),
        (7.95, 9.65, "饮食记录", "记录", "1", "n"),
        (2.95, 7.95, "运动记录", "记录", "1", "n"),
        (2.95, 2.70, "体能测试", "测试", "1", "n"),
        (2.95, 5.40, "身体数据", "记录", "1", "n"),
    ]

    def edge(ex, ey, ux, uy):
        """从实体中心沿 (ux,uy) 方向到矩形边界的距离。"""
        tx = (ew / 2) / abs(ux) if abs(ux) > 1e-6 else 1e9
        ty = (eh / 2) / abs(uy) if abs(uy) > 1e-6 else 1e9
        return min(tx, ty)

    for (ex, ey, name, verb, mult_e, mult_c) in spokes:
        dx, dy = ccx - ex, ccy - ey
        length = math.hypot(dx, dy)
        ux, uy = dx / length, dy / length
        px, py = -uy, ux                      # 法向，标签沿法向偏移，避免压在线上
        d_e = edge(ex, ey, ux, uy)
        d_c = edge(ccx, ccy, ux, uy)
        x1, y1 = ex + ux * d_e, ey + uy * d_e
        x2, y2 = ccx - ux * d_c, ccy - uy * d_c
        c.line(x1, y1, x2, y2, width=1.0)
        c.rect(ex - ew / 2, ey - eh / 2, ew, eh, width=1.3)
        c.text(ex, ey, name, pt=10.5, path=HEI)

        # 关系名放在线段 55% 处，向法向偏移 0.32 cm
        vx, vy = x1 + (x2 - x1) * 0.52 + px * 0.34, y1 + (y2 - y1) * 0.52 + py * 0.34
        c.text(vx, vy, verb, pt=8.8)
        # 两端的基数：距端点 0.55 cm，再向法向偏移 0.26 cm
        c.text(x1 + ux * 0.55 - px * 0.26, y1 + uy * 0.55 - py * 0.26, mult_e, pt=8.5)
        c.text(x2 - ux * 0.62 - px * 0.26, y2 - uy * 0.62 - py * 0.26, mult_c, pt=8.5)

    # 中心实体最后画，边框压住连线端点
    c.rect(ccx - ew / 2, ccy - eh / 2, ew, eh, width=1.4)
    c.text(ccx, ccy, "用户账号", pt=10.5, path=HEI)
    c.save("fig15_er.png")


# --------------------------------------------------------------------------
# 图16 训练计划局部 E-R 图
# --------------------------------------------------------------------------
def fig_er_local():
    c = C(11.6, 6.65)
    ew, eh = 3.2, 0.95

    def ent(cx, cy, label):
        c.rect(cx - ew / 2, cy - eh / 2, ew, eh, width=1.3)
        c.text(cx, cy, label, pt=10.5, path=HEI)

    top = (6.15, 0.80)
    left = (2.65, 3.45)
    right = (8.95, 3.45)
    under = (8.95, 5.85)
    bus = 2.05

    # 连线先画，实体框后画
    c.line(top[0], top[1] + eh / 2, top[0], bus)
    c.line(left[0], bus, right[0], bus)
    c.line(left[0], bus, left[0], left[1] - eh / 2)
    c.line(right[0], bus, right[0], right[1] - eh / 2)
    c.line(right[0], right[1] + eh / 2, right[0], under[1] - eh / 2)

    ent(*top, "训练计划")
    ent(*left, "推荐记录")
    ent(*right, "计划明细")
    ent(*under, "动作视频")

    # 关系名与基数：都放在线条右侧，不与线相交
    c.text(top[0] + 0.28, (top[1] + eh / 2 + bus) / 2, "生成", pt=9, anchor="lm")
    c.text(left[0] + 0.26, bus + 0.30, "1", pt=8.5, anchor="lm")
    c.text(left[0] + 0.26, left[1] - eh / 2 - 0.26, "1", pt=8.5, anchor="lm")
    c.text(right[0] + 0.26, bus + 0.30, "n", pt=8.5, anchor="lm")
    c.text(right[0] + 0.26, right[1] - eh / 2 - 0.26, "n", pt=8.5, anchor="lm")
    c.text(right[0] + 0.26, right[1] + eh / 2 + 0.26, "1", pt=8.5, anchor="lm")
    c.text(right[0] + 0.26, under[1] - eh / 2 - 0.26, "n", pt=8.5, anchor="lm")
    c.text(right[0] + 0.92, (right[1] + eh / 2 + under[1] - eh / 2) / 2, "引用", pt=9, anchor="lm")
    c.save("fig16_er_local.png")


# --------------------------------------------------------------------------
# 图17 训练计划推荐算法流程图
# --------------------------------------------------------------------------
def fig_algorithm():
    """主干在左、说明框在右；说明框只与所属步骤等高对齐，标线一律水平，互不交叉。"""
    c = C(15.9, 13.05)
    bw, bh = 4.35, 0.95
    x = 2.45
    cx = x + bw / 2
    NOTE_X = 8.30
    FS, NS = 9.0, 8.0
    NL = 0.39                                  # 说明框行高（cm）

    def step(y, s):
        c.rect(x, y, bw, bh)
        c.text_in(x, y, bw, bh, s, pt=FS, label=s)
        return y + bh

    def note(cy, lines):
        wdst = max(c.d.textlength(t, font=font(SONG, NS)) for t in lines) / (PX_PER_CM * SS) + 0.55
        h = 0.18 + NL * len(lines)
        c.rect(NOTE_X, cy - h / 2, wdst, h)
        c.text_lines(NOTE_X + wdst / 2, cy, lines, pt=NS)
        c.dashed_line(x + bw, cy, NOTE_X, cy, width=0.8)
        return wdst

    term(c, cx, 0.50, 1.70, 0.58, "开始")
    c.arrow(cx, 0.79, cx, 1.05)

    # ---- 第一段：读取与三步排除 ----
    plan = [
        (1.05, "读取用户档案与体能等级", [["L1/L2/L3 对应", "难度上限 1/2/3"]]),
        (2.15, "按主目标确定运动类型优先级", None),
        (3.25, "第一步：按伤病禁忌排除动作", [["contra_flags 与", "injuries 取交集"]]),
        (4.35, "第二步：按场地、器械、跳跃限制排除",
         [["无器械仅留 NONE/MAT，宿舍仅 HOME/DORM", "不能跳则排除 HIIT 与含“跳”字动作"]]),
        (5.45, "第三步：按体能等级上限排除高难度动作", [["difficulty ≤", "体能等级数值"]]),
    ]
    for i, (y, s, nt) in enumerate(plan):
        step(y, s)
        if nt:
            note(y + bh / 2, nt[0])
        if i + 1 < len(plan):
            c.arrow(cx, y + bh, cx, plan[i + 1][0])

    # ---- 判空分支 ----
    c.arrow(cx, 6.40, cx, 6.62)
    dcy = 7.24
    c.diamond(cx, dcy, 3.60, 1.24, "候选动作为空？", pt=9)

    # 是 → 提示调整条件
    c.arrow(cx + 1.80, dcy, 7.40, dcy)
    c.text(cx + 1.86, dcy - 0.26, "是", pt=8.5)
    c.rect(7.40, dcy - 0.47, 2.85, 0.94)
    c.text_in(7.40, dcy - 0.47, 2.85, 0.94, "提示调整限制条件", pt=9, label="err")

    # 否 → 继续排布
    c.text(cx + 0.24, 8.10, "否", pt=8.5, anchor="lm")
    c.arrow(cx, dcy + 0.62, cx, 8.34)

    # ---- 第二段：排序、轮转、组次 ----
    plan2 = [
        (8.34, "按重点部位、类型优先级与难度排序", None),
        (9.44, "按每周训练日轮转分配，每天含拉伸收操",
         [["动作数 = max(3, min(5,", "时长 ÷ 8 分钟))"]]),
        (10.54, "计算组数、次数、时长与组间休息", None),
    ]
    for i, (y, s, nt) in enumerate(plan2):
        step(y, s)
        if nt:
            note(y + bh / 2, nt[0])
        if i + 1 < len(plan2):
            c.arrow(cx, y + bh, cx, plan2[i + 1][0])

    c.arrow(cx, 11.49, cx, 11.74)
    c.term(cx, 12.06, 4.30, 0.60, "返回计划与推荐依据", pt=9.5)
    c.save("fig17_algorithm.png")


if __name__ == "__main__":
    fig_func_structure()
    fig_usecases()
    fig_business_flow()
    fig_architecture()
    fig_entities()
    fig_er()
    fig_er_local()
    fig_algorithm()
    print("figures done")