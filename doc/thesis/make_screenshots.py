# -*- coding: utf-8 -*-
"""Compose phone screenshots into side-by-side figures."""
import os
from PIL import Image

BASE = r"D:\code\BodyPlan\doc"
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "figures")
os.makedirs(OUT, exist_ok=True)

GAP = 46          # px of white space between screens
PAD = 8           # outer padding


def compose(name, paths, target_h=1400):
    ims = [Image.open(os.path.join(BASE, p)) for p in paths]
    h = min(im.height for im in ims)
    scaled = []
    for im in ims:
        if im.height != h:
            w = int(im.width * h / im.height)
            im = im.resize((w, h), Image.LANCZOS)
        scaled.append(im)
    width = sum(im.width for im in scaled) + GAP * (len(scaled) - 1) + PAD * 2
    canvas = Image.new("RGB", (width, h + PAD * 2), "white")
    x = PAD
    for im in scaled:
        canvas.paste(im, (x, PAD))
        x += im.width + GAP
    if canvas.height > target_h:
        ratio = target_h / canvas.height
        canvas = canvas.resize((int(canvas.width * ratio), target_h), Image.LANCZOS)
    canvas.save(os.path.join(OUT, name), "PNG")
    print(f"{name}: {canvas.size[0]}x{canvas.size[1]}")


FIG = [
    ("fig18_login_profile.png", ["screenshots/app-01-登录注册.png", "screenshots/app-02-建档问卷.png"]),
    ("fig19_plan_today.png", ["screenshots/app-03-我的计划.png", "screenshots/app-04-今日打卡.png"]),
    ("fig20_sport_live.png", ["wellness-ui-20261115/sport-ready.png", "wellness-ui-20261115/sport-live.png"]),
    ("fig21_sport_result.png", ["wellness-ui-20261115/sport-finished.png", "wellness-ui-20261115/sport-history.png"]),
    ("fig22_sport_route.png", ["wellness-ui-20261115/map-render.png", "wellness-ui-20261115/indoor-finished.png"]),
    ("fig23_nutrition.png", ["wellness-ui-20261115/nutrition.png", "wellness-ui-20261115/food-picker.png"]),
    ("fig24_message_goal.png", ["wellness-ui-20261115/inbox.png", "wellness-ui-20261115/sport-goal.png"]),
    ("fig28_theme.png", ["app-ui-20261113/today-dark.png", "app-ui-20261113/plan-small-large-font.png"]),
]

LANDSCAPE = [
    ("fig25_coach_workbench.png", "wellness-ui-20261115/coach-student.jpg", 1500),
    ("fig26_admin_coach.png", "wellness-ui-20261115/admin-coaches.jpg", 1500),
    ("fig27_admin_food.png", "wellness-ui-20261115/admin-foods.jpg", 1500),
]

if __name__ == "__main__":
    for name, paths in FIG:
        compose(name, paths)
    for name, path, h in LANDSCAPE:
        im = Image.open(os.path.join(BASE, path))
        if im.height > h:
            im = im.resize((int(im.width * h / im.height), h), Image.LANCZOS)
        im.save(os.path.join(OUT, name), "PNG")
        print(f"{name}: {im.size[0]}x{im.size[1]}")