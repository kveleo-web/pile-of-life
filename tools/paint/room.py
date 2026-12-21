#!/usr/bin/env python3
"""Her room behind the monitor (M2-01): wall, window with curtain, desk, monitor body. The window
panes are holes; the sky behind them is one of six 120x126 views picked by the clock and her mood."""
import random
from canvas import Canvas, M, chk, dots, ramp

WX, WY, WW, WH = 504, 24, 120, 126      # the glass


def room():
    c = Canvas(640, 360)
    # wall: sage, lit from the window side; a faint paper stripe
    def wall(x, y):
        base = ramp(["wall", "wall", "wall_d", "wall_d"], 40, 330)(x, y)
        if x % 16 == 0 and y % 4 < 2:
            return "wall_d" if base == "wall" else "wall"
        return base
    c.rect(0, 0, 640, 318, wall)
    # light the window throws round itself
    for y in range(6, 200):
        for x in range(484, 640):
            d = max(WX - 6 - x, x - WX - WW - 6, WY - 6 - y, (y - WY - WH - 10) * 0.6, 0)
            if 0 <= d < 14 and ((x + y) & 1) and d < 9 and c.get(x, y) == M["wall_d"]:
                c.put(x, y, M["wall"])
    # the monitor's body: top and right face, and its shadow on the wall
    for y in range(18, 318):
        w = min(26, max(0, (y - 14) // 3))
        for x in range(483, 483 + w):
            if x - 483 < w - 8 or (x + y) & 1:
                c.put(x, y, M["leaf_d"] if (x + y) & 1 and x - 483 < w - 4 else M["wall_d"])
    for z in range(1, 7):
        c.rect(12 + z, 10 - z, 464, 1, "white" if z == 1 else "tint")
        c.rect(475 + z, 10 - z, 1, 306, chk("shade", "tint") if z < 3 else "shade")
    c.rect(18, 3, 464, 1, "ink"); c.rect(482, 4, 1, 306, "ink")
    # window: frame, bars, sill
    c.rect(WX - 7, WY - 7, WW + 14, WH + 14, "ink"); c.rect(WX - 6, WY - 6, WW + 12, WH + 12, "white")
    c.rect(WX - 6, WY + WH + 3, WW + 12, 3, "shade"); c.rect(WX + WW + 3, WY - 6, 3, WH + 12, "tint")
    c.rect(WX - 1, WY - 1, WW + 2, WH + 2, "soft")
    for y in range(WY, WY + WH):
        for x in range(WX, WX + WW):
            c.put(x, y, None)
    c.rect(WX + 58, WY, 5, WH, "white"); c.rect(WX + 62, WY, 1, WH, "shade"); c.rect(WX + 57, WY, 1, WH, "soft"); c.rect(WX, WY + 44, WW, 4, "white"); c.rect(WX, WY + 47, WW, 1, "shade"); c.rect(WX, WY + 48, WW, 1, "soft")
    c.rect(WX + 54, WY + 80, 3, 8, "ochre"); c.rect(WX + 54, WY + 87, 3, 1, "brown")
    c.rect(WX - 12, WY + WH + 7, WW + 24, 7, "ink"); c.rect(WX - 11, WY + WH + 8, WW + 22, 4, "white"); c.rect(WX - 11, WY + WH + 11, WW + 22, 2, "shade")
    # curtain rod and curtains: mustard linen, dithered folds
    c.rect(488, 9, 152, 3, "umber"); c.rect(488, 9, 152, 1, "brown"); c.ell(488, 10.5, 3, 3, "umber")
    def folds(x0, phase):
        def f(x, y):
            v = (x + phase + (y // 40)) % 9
            if v < 2: return "lamp" if v == 0 or (x + y) & 1 else "ochre"
            if v < 5: return "ochre"
            if v < 7: return "brown" if (x + y) & 1 else "ochre"
            return "brown"
        return f
    right = c.poly([(613, 12), (640, 12), (640, 212), (621, 212), (616, 150), (618, 90)], folds(613, 0))
    left = c.poly([(490, 12), (509, 12), (506, 70), (499, 150), (501, 206), (488, 206)], folds(490, 3))
    for cells in (right, left):
        for (x, y) in cells:
            if any((x + i, y + j) not in cells for i, j in ((1, 0), (-1, 0), (0, 1))) and x < 639:
                c.put(x, y, M["umber"])
    for x in (494, 500, 506, 618, 626, 634): c.rect(x, 8, 2, 5, "ochre")
    # desk
    def top(x, y):
        g = (x * 3 + y * 47 + (x // 23) * (y % 5)) % 97
        if g < 3 and y % 3 == 0: return "wood"
        lit = 430 + (y - 316) * 3 < x < 625 + (y - 316) * 2
        if lit: return "tan" if (x + y) & 1 else "skin2"
        return "tan" if (y % 7) else ("brown" if x % 53 < 41 else "tan")
    c.rect(0, 316, 640, 22, top); c.rect(0, 315, 640, 1, "umber"); c.rect(0, 337, 640, 1, "skin2")
    c.rect(0, 338, 640, 12, lambda x, y: "brown" if y < 346 else ("umber" if (x + y) & 1 else "brown")); c.rect(0, 349, 640, 1, "void")
    c.rect(0, 350, 640, 10, lambda x, y: "dark" if (x + y) & 1 or y > 353 else "umber")
    for x in (90, 330, 560): c.rect(x, 342, 26, 2, "umber"); c.rect(x, 341, 26, 1, "ochre")
    # shadow under the monitor
    c.rect(30, 316, 452, 6, lambda x, y: "umber" if (x + y) & 1 or y < 318 else None)
    # stand
    c.poly([(206, 325), (292, 325), (302, 320), (216, 320)], "tint"); c.poly([(206, 325), (292, 325), (292, 329), (206, 329)], "shade"); c.rect(236, 316, 28, 8, "shade"); c.rect(236, 316, 28, 2, "soft"); c.rect(206, 329, 86, 1, "ink"); c.rect(238, 318, 3, 6, "tint")
    # keyboard
    c.poly([(74, 335), (196, 335), (204, 324), (86, 324)], "ink"); c.poly([(76, 333), (195, 333), (202, 325), (87, 325)], "paper")
    for r in range(3):
        y = 326 + r * 3; x0 = 88 - r * 3
        for k in range(17):
            c.rect(x0 + k * 6 + 1, y, 5, 2, "shade" if (k + r) % 7 else ("acc" if k == 16 and r == 1 else "shade"))
            c.rect(x0 + k * 6 + 1, y, 5, 1, "white")
    # mouse
    c.ell(336, 329, 8, 4, "ink"); c.ell(336, 328, 7, 3.2, "paper"); c.rect(336, 325, 1, 3, "shade"); c.line(343, 326, 356, 321, "ink")
    # notebook with a pen, a ring where the mug lives, two sticky notes
    c.poly([(8, 335), (48, 335), (56, 322), (18, 322)], "ink"); c.poly([(10, 333), (47, 333), (54, 323), (19, 323)], "rose"); c.poly([(13, 332), (44, 332), (50, 324), (21, 324)], "white")
    for k in range(3): c.line(20 - k * 2, 326 + k * 2, 44 - k * 2, 326 + k * 2, "shade")
    c.line(40, 334, 56, 325, "void"); c.line(41, 334, 57, 325, "acc")
    c.poly([(382, 334), (396, 334), (400, 326), (387, 326)], "lamp"); c.poly([(400, 332), (414, 332), (418, 324), (405, 324)], "sky"); c.line(387, 329, 396, 329, "brown"); c.line(385, 331, 392, 331, "brown"); c.line(406, 327, 413, 327, "denim")
    for a in range(0, 24):
        import math
        t = a / 24 * 6.283
        c.put(round(440 + 8 * math.cos(t)), round(328 + 3.4 * math.sin(t)), M["brown"])
    return c


SKY = {
    "morning": (["skin1", "lamp", "pale", "sky"][::-1], "wall_d", "soft", "deep", None),
    "day": (["blue", "sky", "sky", "pale", "white"], "wall", "blue", "denim", None),
    "gold": (["blue", "sky", "lamp", "ochre", "coral"], "coral", "rose", "deep", "lamp"),
    "dusk": (["navy", "denim", "deep", "rose", "coral"], "soft", "deep", "navy", "lamp"),
    "night": (["void", "navy", "navy", "denim"], "denim", "navy", "ink", "lamp"),
    "rain": (["soft", "soft", "wall_d", "shade"], "soft", "deep", "ink", None),
}


def sky(name):
    cols, far, mid, near, lit = SKY[name]
    c = Canvas(WW, WH)
    r = random.Random(7)
    c.rect(0, 0, WW, WH, ramp(cols, 0, 104))
    if name == "morning": c.ell(30, 62, 9, 9, "white"); c.ell(30, 62, 7, 7, "lamp")
    if name == "day": c.ell(94, 18, 8, 8, "white"); c.ell(94, 18, 6, 6, "lamp")
    if name == "gold": c.ell(92, 72, 12, 12, "lamp"); c.rect(78, 70, 28, 1, "coral"); c.rect(78, 74, 28, 2, "coral")
    if name == "night":
        c.ell(26, 20, 7, 7, "lamp"); c.ell(29, 18, 6, 6, "navy")
        for _ in range(26): c.put(r.randrange(WW), r.randrange(60), M["pale" if r.random() < .4 else "blue"])
    if name in ("day", "morning", "gold"):          # clouds, flat below and dithered on top
        for cx, cy, w in ((24, 26, 16), (74, 40, 20), (104, 34, 12)):
            col = "white" if name != "gold" else "skin1"
            for k, (dx, rr) in enumerate(((-w * .5, 4), (-w * .1, 7), (w * .4, 5))): c.ell(cx + dx, cy, rr, rr * .8, col)
            c.rect(int(cx - w * .9), cy, int(w * 1.8), 3, lambda x, y: col if y < cy + 2 or (x + y) & 1 else None)
            for y in range(cy + 3, cy + 9): c.rect(int(cx - w), y, 2 * w, 1, lambda x, yy: None)
    def block(x, w, h, col, win, gap, seed):
        y0 = 126 - h
        c.rect(x, y0, w, h, col)
        rr = random.Random(seed)
        for wy in range(y0 + 3, 126, gap + 1):
            for wx in range(x + 2, x + w - 2, gap):
                if win == "lit":
                    if lit and rr.random() < (.28 if name == "night" else .5): c.rect(wx, wy, 1 if gap < 4 else 2, 2, lit)
                elif rr.random() < .8: c.rect(wx, wy, 1 if gap < 4 else 2, 2, win)
    x = -3
    while x < WW:                                    # far, then middle, then the office across the street
        w = r.randrange(9, 17); block(x, w, r.randrange(34, 62), far, "lit" if lit else far, 3, x + 50); x += w
    x = -5
    while x < WW:
        w = r.randrange(14, 22); h = r.randrange(22, 44); block(x, w, h, mid, "lit" if lit else far, 4, x + 90)
        if w % 3 == 0: c.rect(x + w // 2, 126 - h - 7, 1, 7, mid); c.rect(x + w // 2 - 2, 126 - h - 5, 5, 1, mid)
        x += w + r.randrange(0, 3)
    block(70, 34, 70, near, "lit" if lit else mid, 5, 5); c.rect(70, 56, 34, 2, mid)
    c.rect(75, 48, 9, 8, near); c.rect(97, 44, 1, 12, near)
    c.rect(0, 118, WW, 8, near); c.rect(0, 118, WW, 1, lambda x, y: mid if x & 1 else None)
    if name == "night": c.rect(80, 80, 4, 4, "lamp"); c.put(82, 82, M["ink"]); c.put(82, 83, M["ink"])   # someone else is still in
    return c


if __name__ == "__main__":
    room().save("desk_monitor_back")
    for n in SKY: sky(n).save("sky_" + n)
    print("room and", len(SKY), "skies")
