#!/usr/bin/env python3
"""Deterministic procedural RAW asset generator (fallback for a missing image/pixel MCP tool).

It plays the role an image model would: it writes off-palette, noisy, oversized images
(8x per target pixel) on a #FF00FF background into assets/raw/. Nothing here is final art:
tools/pixel_pipeline.py does background removal, nearest-neighbour downscale and palette
quantization into assets/sprites/.

Shapes are drawn with geometric primitives in target-pixel coordinates. No hand-authored
pixel arrays. Every random choice is seeded from the asset id, so output is byte-stable.

usage: python3 tools/gen_raw_assets.py [--only id1,id2] [--batch m1-ui]
"""
import argparse, hashlib, json, math, pathlib, random
from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
MANIFEST = json.loads((ASSETS / "manifest.json").read_text())
S = MANIFEST["pipeline"]["raw_scale"]
KEY = tuple(int(MANIFEST["pipeline"]["background_key"][i:i + 2], 16) for i in (0, 2, 4))


def seed_for(name):
    return int(hashlib.sha256(name.encode()).hexdigest()[:12], 16)


class Canvas:
    """Draws in target-pixel units onto an S-times larger RGB image."""

    def __init__(self, w, h, name):
        self.w, self.h = w, h
        self.rng = random.Random(seed_for(name))
        self.img = Image.new("RGB", (w * S, h * S), KEY)
        self.d = ImageDraw.Draw(self.img)

    def _box(self, x, y, w, h):
        return [round(x * S), round(y * S), round((x + w) * S) - 1, round((y + h) * S) - 1]

    def rect(self, x, y, w, h, c):
        if w > 0 and h > 0:
            self.d.rectangle(self._box(x, y, w, h), fill=c)

    def px(self, x, y, c):
        self.rect(x, y, 1, 1, c)

    def ellipse(self, x, y, w, h, c):
        self.d.ellipse(self._box(x, y, w, h), fill=c)

    def poly(self, pts, c):
        self.d.polygon([(px * S, py * S) for px, py in pts], fill=c)

    def line(self, pts, c, width=1.0):
        self.d.line([(px * S, py * S) for px, py in pts], fill=c, width=max(1, round(width * S)))

    def rounded(self, x, y, w, h, c, r=1):
        self.rect(x + r, y, w - 2 * r, h, c)
        self.rect(x, y + r, w, h - 2 * r, c)

    def leaf(self, ox, oy, angle_deg, length, width, c):
        a = math.radians(angle_deg)
        dx, dy = math.cos(a), math.sin(a)
        nx, ny = -dy, dx
        tip = (ox + dx * length, oy + dy * length)
        mid = (ox + dx * length * 0.45, oy + dy * length * 0.45)
        self.poly([(ox, oy), (mid[0] + nx * width, mid[1] + ny * width), tip,
                   (mid[0] - nx * width, mid[1] - ny * width)], c)
        return tip

    def finish(self):
        """Simulate generator noise: per-pixel jitter on everything, including the background."""
        rng = random.Random(self.rng.random())
        px = self.img.load()
        W, H = self.img.size
        for yy in range(H):
            for xx in range(W):
                r, g, b = px[xx, yy]
                j = rng.randint(-7, 7)
                px[xx, yy] = (max(0, min(255, r + j)), max(0, min(255, g + rng.randint(-5, 5))),
                              max(0, min(255, b - j)))
        return self.img


# ---------------------------------------------------------------- colours (deliberately off-palette)
OUTLINE = (15, 12, 18)
PLUM = (46, 40, 54)
PLUM_HI = (66, 58, 78)
PLUM_LO = (30, 26, 36)
GLASS = (24, 32, 46)
PAPER = (238, 232, 236)
MAUVE = (124, 114, 136)
MAUVE_D = (88, 78, 100)
NAVY = (38, 54, 74)
STEEL = (62, 90, 120)
STEEL_HI = (120, 156, 186)
AMBER = (232, 200, 112)
RED = (200, 88, 74)
PEACH = (232, 148, 106)
TEAL = (63, 122, 124)
GREEN = (47, 138, 110)
GREEN_D = (15, 90, 74)
LEAF = (143, 190, 122)
TERRA = (186, 126, 104)
WOOD = (106, 64, 52)
PINK = (217, 143, 176)


# ---------------------------------------------------------------- ui
def monitor_bezel(c):
    c.rect(0, 0, 48, 48, OUTLINE)
    c.rect(1, 1, 46, 46, PLUM)
    c.rect(1, 1, 46, 1, PLUM_HI)
    c.rect(1, 1, 1, 46, PLUM_HI)
    c.rect(1, 46, 46, 1, PLUM_LO)
    c.rect(46, 1, 1, 46, PLUM_LO)
    c.rect(7, 7, 34, 28, OUTLINE)
    c.rect(8, 8, 32, 26, GLASS)
    c.px(43, 41, LEAF)


def monitor_stand(c):
    c.rect(38, 0, 20, 25, PLUM)
    c.rect(38, 0, 2, 25, PLUM_HI)
    c.rect(56, 0, 2, 25, PLUM_LO)
    c.poly([(12, 36), (22, 24), (74, 24), (84, 36)], OUTLINE)
    c.poly([(14, 35), (23, 25), (73, 25), (82, 35)], PLUM)
    c.rect(23, 25, 50, 1, PLUM_HI)


def ui_window(c):
    c.rect(0, 0, 16, 16, OUTLINE)
    c.rect(1, 1, 14, 14, (42, 36, 48))
    c.rect(1, 1, 14, 1, (64, 56, 74))
    c.rect(1, 1, 1, 14, (64, 56, 74))
    c.rect(1, 14, 14, 1, (28, 24, 32))
    c.rect(14, 1, 1, 14, (28, 24, 32))


def ui_titlebar(c):
    c.rect(0, 0, 16, 12, STEEL)
    c.rect(0, 0, 16, 1, STEEL_HI)
    c.rect(0, 11, 16, 1, GLASS)


def _button(c, fill, hi, lo):
    c.rect(0, 0, 12, 12, OUTLINE)
    c.rect(1, 1, 10, 10, fill)
    c.rect(1, 1, 10, 1, hi)
    c.rect(1, 1, 1, 10, hi)
    c.rect(1, 10, 10, 1, lo)
    c.rect(10, 1, 1, 10, lo)


def ui_button(c):
    _button(c, (90, 80, 102), (127, 116, 137), (42, 36, 48))


def ui_button_pressed(c):
    _button(c, (62, 54, 72), (30, 26, 36), (90, 80, 102))


def _tab(c, fill, hi):
    c.poly([(0, 14), (0, 3), (3, 0), (13, 0), (16, 3), (16, 14)], OUTLINE)
    c.poly([(1, 14), (1, 3.5), (3.5, 1), (12.5, 1), (15, 3.5), (15, 14)], fill)
    c.rect(4, 1, 8, 1, hi)


def ui_tab(c):
    _tab(c, NAVY, (62, 90, 120))


def ui_tab_active(c):
    _tab(c, STEEL, STEEL_HI)


def app_icon(c):
    c.rounded(0, 0, 64, 64, TEAL, 6)
    c.rect(0, 50, 64, 14, (88, 120, 136))
    c.rect(6, 16, 34, 26, OUTLINE)
    c.rect(7, 17, 32, 24, PLUM)
    c.rect(9, 19, 28, 19, GLASS)
    for i in range(6):
        c.rect(10 + i * 4, 20, 3, 2, STEEL if i else STEEL_HI)
    c.rect(20, 42, 6, 6, PLUM)
    c.rect(14, 47, 18, 3, PLUM)
    _heap(c, 38, 50, 24, 40, ["clutter"])


def _heap(c, x0, base_y, width, height, tag):
    rng = c.rng
    cols = [(42, 36, 48), (61, 53, 70), (88, 78, 100), (38, 54, 74), (106, 64, 52), (122, 58, 76), (62, 90, 120)]
    specks = [PAPER, AMBER, PINK, PEACH, LEAF]
    profile = lambda x: height * max(0.0, 1 - ((x - width / 2) / (width / 2)) ** 2) ** 0.6
    pts = [(x0 + x, base_y - profile(x)) for x in range(0, width + 1)]
    c.poly([(x0, base_y)] + pts + [(x0 + width, base_y)], (36, 30, 42))
    for _ in range(int(width * height / 22)):
        x = rng.uniform(0, width)
        top = profile(x)
        if top < 2:
            continue
        y = rng.uniform(0, top)
        w = rng.uniform(4, 11)
        h = rng.uniform(2, 5)
        if y + h > top:
            continue
        c.ellipse(x0 + x - w / 2, base_y - y - h, w, h, rng.choice(cols))
    for _ in range(int(width * height / 140) + 1):
        x = rng.uniform(2, width - 2)
        top = profile(x)
        if top < 3:
            continue
        y = rng.uniform(1, top - 1)
        c.rect(x0 + x, base_y - y, rng.choice([1, 2]), 1, rng.choice(specks))


# ---------------------------------------------------------------- mood states
PLANT = {
    4: dict(angles=[-90, -62, -118, -40, -140], cols=[(60, 150, 110), LEAF], length=9),
    3: dict(angles=[-80, -45, -125, -20, -160], cols=[(58, 140, 104), (132, 176, 112)], length=9),
    2: dict(angles=[-60, -15, -150, 10, 175], cols=[(178, 160, 82), (140, 150, 92)], length=8),
    1: dict(angles=[-25, 25, 160, 55, 130], cols=[(150, 100, 70), (112, 70, 56)], length=8),
    0: dict(angles=[-70, -30, -130], cols=[(64, 32, 38)], length=7),
}


def plant(c, tier):
    spec = PLANT[tier]
    base = (12, 21)
    for i, ang in enumerate(spec["angles"]):
        length = spec["length"] - (i % 2)
        if tier == 0:
            c.line([base, (base[0] + math.cos(math.radians(ang)) * length,
                           base[1] + math.sin(math.radians(ang)) * length)], (64, 32, 38), 1)
            continue
        stem_end = (base[0] + math.cos(math.radians(ang)) * 3, base[1] + math.sin(math.radians(ang)) * 3)
        c.line([base, stem_end], GREEN_D if tier >= 3 else (90, 70, 50), 1)
        c.leaf(stem_end[0], stem_end[1], ang, length, 2.2, spec["cols"][i % len(spec["cols"])])
    if tier == 0:
        c.leaf(17, 31, -8, 5, 1.2, (96, 52, 46))
    c.poly([(6, 22), (18, 22), (16, 32), (8, 32)], TERRA)
    c.rect(5, 21, 14, 3, (160, 100, 86))
    c.rect(5, 21, 14, 1, (200, 140, 118))
    c.rect(9, 24, 1, 7, (150, 96, 82))


def mood_noise(c):
    rng = c.rng
    base = Image.new("L", (8, 8))
    base.putdata([rng.randint(0, 255) for _ in range(64)])
    fine = Image.new("L", (16, 16))
    fine.putdata([rng.randint(0, 255) for _ in range(256)])

    def tiled(img, n):
        t = Image.new("L", (img.width * 3, img.height * 3))
        for i in range(3):
            for j in range(3):
                t.paste(img, (i * img.width, j * img.height))
        big = t.resize((64 * 3 * S, 64 * 3 * S), Image.BILINEAR)
        return big.crop((64 * S, 64 * S, 128 * S, 128 * S))

    a, b = tiled(base, 8), tiled(fine, 16)
    mix = Image.blend(a, b, 0.3)
    c.img.paste(Image.merge("RGB", (mix, mix, mix)))


# ---------------------------------------------------------------- dock / favicons
def _tile(c, col):
    c.rounded(0, 0, 16, 16, col, 2)
    c.rect(2, 0, 12, 1, tuple(min(255, v + 30) for v in col))


def icon_postbox(c):
    _tile(c, STEEL)
    c.rect(3, 5, 10, 7, PAPER)
    c.line([(3.5, 5.5), (8, 9), (12.5, 5.5)], (60, 80, 110), 1)


def icon_ping(c):
    _tile(c, GREEN)
    c.rounded(2, 3, 8, 6, PAPER)
    c.px(3, 9, PAPER)
    c.rounded(7, 7, 7, 5, (196, 222, 212))
    c.px(12, 12, (196, 222, 212))
    c.rect(4, 5, 4, 1, GREEN)
    c.rect(4, 7, 2, 1, GREEN)


def icon_files(c):
    _tile(c, (61, 53, 70))
    c.rect(3, 4, 4, 2, (200, 170, 90))
    c.rect(3, 5, 10, 7, AMBER)
    c.rect(3, 5, 10, 1, (246, 220, 150))


def icon_sheets(c):
    _tile(c, GREEN_D)
    c.rect(3, 3, 10, 10, (196, 222, 212))
    for i in (5, 8, 11):
        c.rect(3, i, 10, 1, GREEN_D)
    c.rect(7, 3, 1, 10, GREEN_D)


def icon_home(c):
    _tile(c, MAUVE)
    c.poly([(2.5, 8), (8, 2.5), (13.5, 8)], PAPER)
    c.rect(4, 8, 8, 5, PAPER)
    c.rect(7, 10, 2, 3, MAUVE_D)


def icon_start(c):
    c.ellipse(1, 1, 14, 14, MAUVE)
    c.ellipse(3, 3, 10, 10, (42, 36, 48))
    c.ellipse(6, 6, 4, 4, (214, 203, 216))


def icon_alert(c):
    c.ellipse(4, 2, 8, 8, AMBER)
    c.poly([(4, 6), (12, 6), (14, 12), (2, 12)], AMBER)
    c.rect(2, 11, 12, 1, (200, 170, 90))
    c.rect(7, 12, 2, 2, (200, 170, 90))
    c.rect(7, 1, 2, 1, AMBER)
    c.rect(5, 4, 1, 4, (246, 228, 170))


def _speaker(c):
    c.rect(1, 4, 3, 4, (214, 203, 216))
    c.poly([(3, 4), (6, 1.5), (6, 10.5), (3, 8)], (214, 203, 216))


def icon_speaker_on(c):
    _speaker(c)
    c.rect(8, 5, 1, 2, (214, 203, 216))
    c.rect(10, 3, 1, 6, (214, 203, 216))


def icon_speaker_off(c):
    _speaker(c)
    c.line([(7.5, 4), (11, 8)], (200, 88, 74), 1)
    c.line([(7.5, 8), (11, 4)], (200, 88, 74), 1)


def fav_cliptok(c):
    c.rounded(0, 0, 8, 8, (26, 22, 30), 1)
    c.poly([(3, 2), (6.5, 4), (3, 6)], TEAL)
    c.poly([(2.4, 1.5), (5.9, 3.5), (2.4, 5.5)], PEACH)


def fav_reeltube(c):
    c.ellipse(0, 0, 8, 8, RED)
    for x, y in ((3, 1), (1, 4), (5, 4)):
        c.rect(x, y, 2, 2, (70, 22, 30))
    c.px(3.5, 3.5, (238, 210, 200))


def fav_scentvault(c):
    c.rect(3, 0, 2, 2, AMBER)
    c.rect(2, 2, 4, 1, (200, 120, 160))
    c.rect(1, 3, 6, 5, PINK)
    c.rect(2, 4, 1, 2, (246, 220, 230))


def fav_cartgrave(c):
    c.ellipse(1, 0, 6, 5, MAUVE)
    c.rect(1, 2.5, 6, 4.5, MAUVE)
    c.rect(0, 7, 8, 1, (60, 52, 70))
    c.rect(3, 2, 2, 1, (40, 34, 46))
    c.rect(2, 3, 4, 1, (40, 34, 46))


# ---------------------------------------------------------------- pile
def pile_base(c, k):
    _heap(c, 0, c.h, 160, c.h, ["base", k])


def pile_tab(c):
    c.poly([(0, 10), (2, 1), (14, 1), (16, 10)], NAVY)
    c.rect(3, 1, 10, 1, STEEL)
    c.poly([(11, 10), (16, 5), (16, 10)], KEY)
    c.line([(5, 3), (9, 8)], (24, 34, 50), 1)
    c.rect(4, 4, 3, 1, (120, 156, 186))


def pile_mail(c):
    rng = c.rng
    pts = []
    for i in range(11):
        a = i / 11 * math.tau
        r = rng.uniform(4.2, 6)
        pts.append((6 + math.cos(a) * r, 6 + math.sin(a) * r))
    c.poly(pts, PAPER)
    c.poly([(p[0] + 0.8, p[1] + 0.8) for p in pts[5:9]] + [(6, 6)], (204, 194, 210))
    for _ in range(4):
        x, y = rng.uniform(2.5, 8.5), rng.uniform(2.5, 8.5)
        c.line([(x, y), (x + rng.uniform(-3, 3), y + rng.uniform(-3, 3))], (150, 138, 160), 1)


def pile_notif(c):
    c.rounded(0, 0, 14, 8, NAVY, 2)
    c.rect(2, 2, 7, 1, (196, 219, 232))
    c.rect(2, 5, 5, 1, (122, 156, 186))
    c.rect(11, 2, 2, 2, RED)


def pile_shard(c):
    c.rounded(0, 0, 12, 8, GREEN, 1)
    c.poly([(2, 7), (5, 7), (2, 10)], GREEN)
    c.line([(6, 0), (5, 3), (7, 4), (6, 8)], KEY, 1)


def pile_bag(c):
    c.ellipse(1, 4, 14, 12, (42, 36, 48))
    c.poly([(6, 5), (8, 1), (10, 5)], (42, 36, 48))
    c.rect(6, 2, 4, 1, (90, 80, 102))
    c.ellipse(4, 7, 3, 4, (90, 80, 102))


def pile_plush(c):
    tan, light, dark = TERRA, (246, 214, 200), (40, 28, 30)
    c.ellipse(2, 0, 4, 4, tan)
    c.ellipse(10, 1.5, 4, 4, tan)
    c.ellipse(3, 1, 10, 9, tan)
    c.ellipse(3, 8, 10, 8, tan)
    c.ellipse(6, 5, 4, 3, light)
    c.ellipse(5, 10, 6, 5, (206, 150, 126))
    c.px(5, 4, dark)
    c.px(10, 4, dark)
    c.px(7.5, 5, dark)


def pile_perfume(c):
    c.rect(2, 0, 6, 3, AMBER)
    c.rect(2, 0, 6, 1, (246, 228, 170))
    c.rect(3, 3, 4, 3, (200, 120, 160))
    c.rect(1, 6, 8, 10, PINK)
    c.rect(2, 7, 1, 6, (246, 220, 230))
    c.rect(1, 15, 8, 1, (170, 100, 140))


def pile_gift(c):
    c.rect(1, 5, 12, 9, MAUVE)
    c.rect(0, 3, 14, 3, (150, 138, 160))
    c.rect(6, 3, 2, 11, PEACH)
    c.ellipse(3, 0, 4, 4, PEACH)
    c.ellipse(7, 0, 4, 4, PEACH)
    c.px(6.5, 1.5, (180, 100, 80))


def pile_book(c):
    c.rect(0, 1, 16, 9, TEAL)
    c.rect(13, 2, 3, 7, PAPER)
    c.rect(13, 4, 3, 1, (190, 180, 190))
    c.rect(13, 6, 3, 1, (190, 180, 190))
    c.rect(0, 1, 2, 9, (40, 90, 92))
    c.rect(4, 4, 6, 1, AMBER)


def pile_decor(c):
    c.rect(2, 14, 8, 2, MAUVE)
    c.ellipse(1, 8, 10, 6, PAPER)
    c.rect(7, 3, 2, 7, PAPER)
    c.ellipse(6, 1, 4, 3, PAPER)
    c.px(10, 2, PEACH)
    c.px(7, 2, (30, 26, 36))
    c.line([(3, 11), (8, 11)], (190, 180, 196), 1)


# ---------------------------------------------------------------- room
def lab_floor(c):
    c.rect(0, 0, 12, 12, WOOD)
    for row, off in ((0, 3), (4, 8), (8, 1)):
        c.rect(0, row + 3, 12, 1, (82, 48, 40))
        c.rect(off, row, 1, 3, (82, 48, 40))
    c.rect(5, 5, 2, 1, (124, 76, 60))


def lab_wall(c):
    c.rect(0, 0, 12, 12, (42, 36, 48))
    c.rect(0, 0, 12, 9, (88, 78, 100))
    c.rect(0, 0, 12, 1, (127, 116, 137))
    c.rect(0, 8, 12, 1, (61, 53, 70))


def lab_player(c):
    c.ellipse(1, 5, 10, 7, TEAL)
    c.ellipse(1, 7, 2, 3, (246, 214, 200))
    c.ellipse(9, 7, 2, 3, (246, 214, 200))
    c.ellipse(3, 2, 6, 7, WOOD)
    c.ellipse(4.5, 0, 3, 3, (82, 48, 40))


def lab_bin(c):
    c.ellipse(1, 1, 10, 10, (150, 138, 160))
    c.ellipse(2.5, 2.5, 7, 7, (88, 78, 100))
    c.rect(4, 5, 4, 2, (180, 170, 190))


def lab_trash(c):
    c.rect(1, 5, 6, 5, RED)
    c.rect(1, 5, 6, 1, (230, 130, 110))
    c.ellipse(6, 2, 5, 5, PAPER)
    c.rect(3, 1, 4, 2, (214, 203, 216))
    c.line([(7, 3.5), (9, 5)], (182, 170, 188), 1)


DRAW = {
    "monitor_bezel": monitor_bezel, "monitor_stand": monitor_stand, "ui_window": ui_window,
    "ui_titlebar": ui_titlebar, "ui_button": ui_button, "ui_button_pressed": ui_button_pressed,
    "ui_tab": ui_tab, "ui_tab_active": ui_tab_active, "app_icon": app_icon,
    **{f"plant_tier_{t}": (lambda c, t=t: plant(c, t)) for t in range(5)},
    "mood_noise": mood_noise,
    "icon_postbox": icon_postbox, "icon_ping": icon_ping, "icon_files": icon_files,
    "icon_sheets": icon_sheets, "icon_home": icon_home, "icon_start": icon_start,
    "icon_alert": icon_alert, "icon_speaker_on": icon_speaker_on, "icon_speaker_off": icon_speaker_off,
    "fav_cliptok": fav_cliptok, "fav_reeltube": fav_reeltube, "fav_scentvault": fav_scentvault,
    "fav_cartgrave": fav_cartgrave,
    **{f"pile_base_{k}": (lambda c, k=k: pile_base(c, k)) for k in range(4)},
    "pile_tab": pile_tab, "pile_mail": pile_mail, "pile_notif": pile_notif, "pile_shard": pile_shard,
    "pile_bag": pile_bag, "pile_plush": pile_plush, "pile_perfume": pile_perfume, "pile_gift": pile_gift,
    "pile_book": pile_book, "pile_decor": pile_decor,
    "lab_floor": lab_floor, "lab_wall": lab_wall, "lab_player": lab_player, "lab_bin": lab_bin,
    "lab_trash": lab_trash,
}


def palette_strip(entry):
    pal = [l.strip() for l in (ASSETS / MANIFEST["palette_file"]).read_text().split() if l.strip()]
    img = Image.new("RGB", tuple(entry["size"]))
    img.putdata([tuple(int(pal[i][j:j + 2], 16) for j in (0, 2, 4)) for i in entry["palette_indices"]])
    return img


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--batch", default="")
    args = ap.parse_args()
    only = set(filter(None, args.only.split(",")))
    (ASSETS / "raw").mkdir(exist_ok=True)
    n = 0
    for e in MANIFEST["assets"]:
        if only and e["id"] not in only:
            continue
        if args.batch and e["batch"] != args.batch:
            continue
        out = ASSETS / e["raw"]
        if e["generator"].startswith("mcp:"):
            print(f"skip {e['id']:<20} ({e['generator']}: raw comes from tools/pixelwright_import.py)")
            continue
        if e["generator"] == "palette":
            img = palette_strip(e)
        else:
            fn = DRAW.get(e["id"])
            if fn is None:
                print(f"SKIP {e['id']}: no procedural recipe (needs MCP raw)")
                continue
            c = Canvas(*e["size"], e["id"])
            fn(c)
            img = c.finish()
        img.save(out, optimize=False)
        n += 1
        print(f"raw  {e['id']:<20} {img.size[0]}x{img.size[1]}")
    print(f"{n} raw assets written")


if __name__ == "__main__":
    main()
