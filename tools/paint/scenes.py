#!/usr/bin/env python3
"""The feed's eight rooms (M2-01), 140x76: other people's flats, in better light than hers."""
import random
from canvas import Canvas, M, chk, dots, ramp
W, H = 140, 76


def window(c, x, y, w, h, cols, frame="white", city=None):
    c.rect(x - 2, y - 2, w + 4, h + 4, frame); c.rect(x, y, w, h, ramp(cols, y, y + h))
    if city:
        r = random.Random(x * 3 + w); k = x
        while k < x + w:
            bw = min(r.randrange(5, 11), x + w - k); bh = r.randrange(h // 4, int(h * .62)); c.rect(k, y + h - bh, bw, bh, city[0])
            for wy in range(y + h - bh + 2, y + h, 3): c.rect(k + 1, wy, bw - 2, 1, lambda a, b: city[1] if (a * 7 + b * 5) % 4 == 0 else None)
            k += bw


def lamp_glow(c, cx, cy, r, col, on):
    for y in range(cy - r, cy + r):
        for x in range(cx - r, cx + r):
            d = ((x - cx) ** 2 + (y - cy) ** 2) ** .5
            if d < r and c.get(x, y) in [M[o] for o in on] and (d < r * .55 and (x + y) & 1 or (x % 2 == 0 and y % 2 == 0)): c.put(x, y, M[col])


def leafy(c, x, y, n=7, s=1.0, a="leaf", b="leaf_d"):
    import math
    for i in range(n):
        t = math.pi * (1.08 + .84 * i / (n - 1)); L = (13 + (i * 5) % 6) * s
        ex, ey = x + L * math.cos(t), y + L * math.sin(t); nx, ny = -math.sin(t) * 2.6 * s, math.cos(t) * 2.6 * s
        c.poly([(x, y), ((x + ex) / 2 + nx, (y + ey) / 2 + ny), (ex, ey), ((x + ex) / 2 - nx, (y + ey) / 2 - ny)], a if i % 2 else b)


def pot(c, x, y, w, h, a="white", b="shade"):
    c.poly([(x, y), (x + w, y), (x + w - 2, y + h), (x + 2, y + h)], a); c.rect(x + w - 3, y + 1, 2, h - 1, chk(a, b))


def living(c):
    c.rect(0, 0, W, 54, ramp(["tint", "paper", "white"], 0, 54)); c.rect(0, 54, W, 22, lambda x, y: "brown" if (y - 54) % 6 == 0 else ("ochre" if (x + y) & 1 and y > 66 else "tan"))
    window(c, 8, 5, 50, 36, ["sky", "pale", "white"], "white", ("wall", "white")); c.rect(32, 5, 2, 36, "white")
    c.rect(4, 2, 7, 46, chk("white", "tint")); c.rect(56, 2, 7, 46, chk("white", "tint"))
    c.rect(82, 8, 28, 22, "wood"); c.rect(84, 10, 24, 18, "white"); c.ell(93, 19, 6, 6, "coral"); c.ell(100, 22, 5, 4, "acc"); c.rect(84, 27, 24, 1, "tint")
    c.rect(125, 18, 1, 38, "ink"); c.poly([(119, 20), (132, 20), (129, 11), (122, 11)], "lamp"); lamp_glow(c, 126, 22, 16, "lamp", ["paper", "white", "tint"])
    c.poly([(14, 40), (18, 37), (96, 37), (100, 40), (102, 62), (12, 62)], "leaf", 1); c.rect(14, 50, 86, 12, chk("leaf", "leaf_d")); c.rect(56, 40, 1, 12, "leaf_d"); c.rect(12, 58, 90, 4, "leaf_d")
    c.poly([(20, 40), (32, 38), (34, 50), (22, 51)], "ochre"); c.poly([(80, 38), (92, 41), (89, 52), (78, 50)], "coral"); c.rect(17, 62, 3, 4, "umber"); c.rect(94, 62, 3, 4, "umber")
    c.ell(56, 70, 44, 6, dots("shade", "paper")); c.rect(44, 63, 26, 2, "umber"); c.rect(46, 65, 2, 7, "umber"); c.rect(66, 65, 2, 7, "umber"); c.rect(52, 60, 8, 3, "rose"); c.rect(62, 59, 3, 4, "white")
    pot(c, 108, 54, 12, 13); leafy(c, 114, 55, 7, 1.1)


def office(c):
    c.rect(0, 0, W, 52, "ink"); window(c, 2, 2, 136, 46, ["denim", "blue", "rose", "coral", "lamp"], "ink", ("navy", "lamp")); c.ell(44, 28, 7, 7, "white", on=["coral", "lamp", "rose"])
    for x in (34, 69, 104): c.rect(x, 0, 2, 50, "ink")
    c.rect(0, 50, W, 26, lambda x, y: "umber" if (x + y) & 1 or y > 68 else "wood")
    c.poly([(58, 52), (136, 52), (140, 57), (54, 57)], "tan"); c.rect(54, 57, 86, 3, "brown"); c.rect(58, 60, 3, 16, "dark"); c.rect(132, 60, 3, 16, "dark")
    c.rect(82, 34, 30, 17, "ink"); c.rect(83, 35, 28, 14, "pale"); c.rect(85, 37, 12, 2, "blue"); c.rect(85, 41, 20, 1, "shade"); c.rect(85, 43, 17, 1, "shade"); c.rect(100, 37, 9, 9, "coral"); c.rect(95, 51, 5, 2, "ink")
    c.rect(118, 46, 6, 7, "white"); c.rect(124, 48, 2, 3, "white"); pot(c, 64, 46, 7, 7, "acc", "acc_d"); leafy(c, 67, 47, 5, .6)
    c.poly([(14, 38), (18, 32), (34, 32), (38, 38), (38, 58), (14, 58)], "deep", 1); c.rect(16, 48, 20, 9, chk("deep", "ink")); c.rect(25, 58, 2, 12, "ink"); c.rect(17, 69, 18, 2, "ink")


def gym(c):
    c.rect(0, 0, W, 58, lambda x, y: "wall_d" if x % 12 == 0 else ramp(["wall", "wall", "wall_d"], 0, 60)(x, y)); c.rect(0, 58, W, 18, dots("soft", "deep"))
    c.rect(8, 5, 56, 50, "wood"); c.rect(10, 7, 52, 46, ramp(["pale", "sky", "wall"], 7, 53)); c.poly([(18, 7), (30, 7), (14, 53), (10, 53), (10, 36)], "white"); c.poly([(38, 7), (42, 7), (26, 53), (21, 53)], "white")
    for i, x in enumerate((74, 92, 110)): c.rect(x, 0, 6, 3, "white"); lamp_glow(c, x + 3, 4, 10, "lamp", ["wall", "wall_d"])
    c.rect(92, 28, 44, 2, "ink"); c.rect(92, 42, 44, 2, "ink"); c.rect(92, 54, 44, 2, "ink"); c.rect(92, 28, 2, 32, "ink"); c.rect(134, 28, 2, 32, "ink")
    for r, y in enumerate((23, 37, 49)):
        for k in range(4):
            x = 96 + k * 10; col = ("coral", "acc", "ochre")[r]; c.rect(x, y, 3, 5, col); c.rect(x + 5, y, 3, 5, col); c.rect(x + 3, y + 2, 2, 1, "white"); c.rect(x + 2, y + 1, 1, 4, "ink")
    pot(c, 68, 48, 12, 12, "ochre", "brown"); leafy(c, 74, 49, 9, 1.4); c.poly([(20, 66), (66, 66), (72, 72), (14, 72)], "rose"); c.rect(14, 72, 58, 1, "brick"); c.ell(98, 66, 9, 8, "sky"); c.ell(95, 63, 3, 2, "white"); c.fill(c.mask(lambda d: None) or {(x, y) for x in range(98, 108) for y in range(62, 75) if c.get(x, y) == M["sky"]}, chk("sky", "blue"))


def pantry(c):
    c.rect(0, 0, W, H, lambda x, y: "tint" if (x % 10 == 0 or y % 8 == 0) else "white"); c.rect(0, 50, W, 3, "wood"); c.rect(0, 53, W, 23, lambda x, y: "wall_d" if x % 35 in (0, 1) else ("wall" if (y < 70 or (x + y) & 1) else "wall_d"))
    for x in (12, 47, 82, 117): c.rect(x, 62, 10, 2, "ochre")
    cols = ["ochre", "coral", "leaf", "rose", "lamp", "brown", "tan", "acc"]
    for r, y in enumerate((17, 35)):
        c.rect(4, y, 132, 2, "wood"); c.rect(4, y + 2, 132, 1, "shade")
        for k in range(11):
            x = 8 + k * 12; h = 9; col = cols[(k * 3 + r) % 8]; c.rect(x, y - h, 8, h, "pale"); c.rect(x, y - 6 + (k % 3), 8, 6 - (k % 3), lambda a, b: col if (a + b) & 1 or b % 3 else "white"); c.rect(x, y - h - 2, 8, 2, "wood"); c.rect(x + 2, y - 5, 4, 2, "white")
    for x in (34, 70, 106): c.rect(x, 0, 1, 5, "ink"); c.poly([(x - 6, 9), (x + 7, 9), (x + 3, 4), (x - 2, 4)], "acc"); c.rect(x - 3, 9, 7, 1, "lamp")
    c.rect(12, 43, 20, 7, "tan"); c.rect(12, 43, 20, 1, "skin2"); c.ell(18, 42, 4, 3.6, "coral"); c.ell(25, 41, 4, 4, "ochre"); c.ell(29, 43, 3, 3, "leaf"); c.rect(104, 38, 7, 12, "blue"); c.rect(105, 36, 5, 2, "wood"); c.rect(118, 44, 10, 6, "coral"); c.rect(116, 45, 2, 2, "coral"); c.rect(128, 45, 3, 1, "coral"); c.rect(120, 43, 6, 1, "umber")


def closet(c):
    c.rect(0, 0, W, 62, ramp(["skin1", "paper", "white"], 0, 62)); c.rect(0, 62, W, 14, lambda x, y: "shade" if (x + y) & 1 and y > 68 else "tint")
    for x0, seq in ((4, ["brick", "coral", "skin2", "ochre", "lamp", "leaf", "acc"]), (92, ["acc", "sky", "blue", "denim", "deep", "rose", "skin1"])):
        c.rect(x0 - 2, 2, 48, 60, "white"); c.rect(x0, 4, 44, 56, "tint"); c.rect(x0, 8, 44, 1, "ochre"); c.rect(x0, 38, 44, 2, "white"); c.rect(x0, 50, 44, 2, "white")
        for i, col in enumerate(seq):
            x = x0 + 2 + i * 6; h = 21 + (i * 5) % 7; c.rect(x + 2, 8, 1, 2, "ink"); c.poly([(x, 12), (x + 2, 10), (x + 4, 10), (x + 6, 12), (x + 5, 12 + h), (x, 12 + h)], col); c.rect(x + 4, 12, 1, h, lambda a, b: "umber" if b & 1 else None)
        for k in range(4): x = x0 + 3 + k * 10; c.rect(x, 45, 7, 3, seq[k]); c.rect(x, 48, 7, 2, "umber"); c.rect(x, 43, 3, 2, seq[k]); c.rect(x, 55, 8, 5, seq[-1 - k]); c.rect(x, 55, 8, 1, "white")
    c.rect(58, 6, 24, 54, "ochre"); c.rect(60, 8, 20, 50, ramp(["pale", "white", "skin1"], 8, 58)); c.poly([(64, 8), (70, 8), (62, 34), (60, 34), (60, 22)], "white")
    c.ell(70, 69, 22, 4, dots("rose", "skin1")); c.poly([(60, 60), (80, 60), (82, 67), (58, 67)], "rose", 1); c.rect(59, 65, 22, 2, "brick")


def library(c):
    c.rect(0, 0, W, 58, "umber"); c.rect(0, 58, W, 18, lambda x, y: "wood" if (y - 58) % 5 == 0 else ("brown" if (x + y) & 1 else "tan")); r = random.Random(3)
    cols = ["brick", "acc", "ochre", "leaf_d", "denim", "rose", "tan", "deep", "coral", "wall_d"]
    for y in (13, 27, 41, 55):
        c.rect(0, y, W, 2, "wood"); c.rect(0, y, W, 1, "tan"); x = 1
        while x < W - 2:
            w = r.choice([2, 3, 3, 4]); h = r.choice([8, 9, 10, 11]); col = r.choice(cols); c.rect(x, y - h, w, h, col)
            if w > 2: c.rect(x + 1, y - h + 2, 1, 2, "lamp")
            c.rect(x + w - 1, y - h, 1, h, lambda a, b: "dark" if b & 1 else None); x += w + (4 if r.random() < .06 else 0)
    for x in (46, 93): c.rect(x, 0, 3, 58, "wood"); c.rect(x, 0, 1, 58, "tan")
    c.line(20, 0, 14, 60, "ochre"); c.line(28, 0, 22, 60, "ochre")
    for y in range(6, 58, 7): c.line(20 - y // 10, y, 28 - y // 10, y, "ochre")
    c.rect(122, 18, 1, 48, "ochre"); c.poly([(115, 20), (131, 20), (127, 11), (118, 11)], "lamp")
    for y in range(21, 60):
        for x in range(122 - (y - 14) // 2, 123 + (y - 14) // 2):
            if c.get(x, y) is not None and x % 2 == 0 and y % 2 == 0 and x < W: c.put(x, y, M["lamp"])
    c.poly([(90, 40), (94, 34), (112, 34), (116, 40), (120, 68), (86, 68)], "leaf", 1); c.rect(92, 52, 22, 8, "leaf"); c.rect(88, 60, 30, 8, chk("leaf", "leaf_d")); c.rect(86, 50, 6, 18, "leaf_d"); c.rect(114, 50, 6, 18, "leaf_d"); c.rect(97, 47, 10, 5, "white"); c.rect(102, 47, 1, 5, "shade"); c.rect(88, 68, 3, 4, "dark"); c.rect(115, 68, 3, 4, "dark")
    c.ell(60, 71, 34, 4, dots("lamp", "brick"))


def bath(c):
    c.rect(0, 0, W, 58, lambda x, y: "wall" if x % 14 == 0 or y % 10 == 0 else ("pale" if (x // 14 + y // 10) % 5 else "white")); c.rect(0, 58, W, 18, lambda x, y: "white" if (x // 8 + y // 6) & 1 else "shade")
    window(c, 34, 4, 72, 36, ["sky", "pale", "lamp", "skin1"], "white"); c.rect(34, 26, 72, 14, lambda x, y: "blue" if (x * 3 + y * 7) % 11 < 7 else "sky"); c.ell(78, 26, 7, 7, "coral", on=["pale", "lamp", "skin1"]); c.rect(74, 28, 9, 1, "lamp"); c.rect(76, 31, 6, 1, "lamp"); c.rect(73, 35, 8, 1, "lamp"); c.rect(69, 4, 2, 36, "white")
    c.poly([(12, 44), (90, 44), (86, 62), (80, 67), (22, 67), (16, 62)], "white", 1); c.rect(10, 43, 82, 3, "white"); c.rect(10, 46, 82, 1, "shade"); c.fill({(x, y) for x in range(20, 84) for y in range(57, 67) if c.get(x, y) == M["white"]}, chk("white", "tint")); c.rect(24, 67, 5, 3, "ochre"); c.rect(74, 67, 5, 3, "ochre")
    for x, r in ((30, 4), (38, 5), (47, 4), (55, 5), (63, 3)): c.ell(x, 42, r, 3, "white"); c.put(x - 1, 41, M["sky"])
    c.rect(17, 28, 2, 15, "ochre"); c.rect(17, 28, 8, 2, "ochre"); c.rect(23, 30, 2, 3, "ochre")
    c.rect(108, 46, 24, 2, "wood"); c.rect(110, 48, 2, 22, "wood"); c.rect(128, 48, 2, 22, "wood"); c.rect(108, 60, 24, 2, "wood")
    for k, col in enumerate(("rose", "white", "acc_l")): c.rect(112, 57 - k * 3, 16, 3, col); c.rect(112, 59 - k * 3, 16, 1, "shade")
    c.rect(112, 38, 4, 8, "lamp"); c.rect(113, 36, 2, 2, "coral"); pot(c, 120, 39, 8, 7, "coral", "brick"); leafy(c, 124, 40, 7, .9)


def terrace(c):
    c.rect(0, 0, W, 40, ramp(["blue", "sky", "pale", "lamp", "skin1"], 0, 40)); c.ell(98, 30, 9, 9, "white"); c.ell(98, 30, 7, 7, "lamp")
    c.poly([(0, 40), (0, 30), (18, 24), (36, 32), (54, 29), (70, 40)], "wall_d", 1); c.rect(0, 38, W, 16, lambda x, y: ("sky" if (x + y * 3) % 9 < 3 else "blue") if y > 40 else "sky")
    for i in range(6): c.rect(94 - i % 3, 40 + i * 2, 9 - i, 1, "lamp")
    c.rect(0, 52, W, 24, lambda x, y: "brown" if (y - 52) % 6 == 0 else ("skin2" if (x + y) & 1 and x < 80 else "tan"))
    for x in range(4, W, 14): c.rect(x, 42, 1, 11, "white")
    c.rect(0, 41, W, 2, "white")
    c.poly([(10, 56), (22, 44), (26, 44), (28, 58), (66, 58), (66, 62), (12, 62)], "white"); c.poly([(13, 56), (22, 46), (25, 46), (27, 57)], "coral"); c.rect(28, 57, 38, 2, "coral"); c.rect(14, 62, 2, 8, "wood"); c.rect(60, 62, 2, 8, "wood")
    c.rect(80, 58, 18, 2, "white"); c.rect(88, 60, 2, 12, "white"); c.rect(83, 52, 9, 6, "ink"); c.rect(84, 53, 7, 4, "pale"); c.rect(94, 53, 3, 5, "coral"); c.line(96, 49, 95, 53, "white")
    c.rect(126, 6, 2, 60, "wood"); c.poly([(104, 14), (127, 3), (140, 10), (140, 15)], "acc"); c.poly([(127, 3), (118, 14), (104, 14)], "white"); pot(c, 112, 56, 13, 14, "coral", "brick"); leafy(c, 118, 57, 9, 1.2)


if __name__ == "__main__":
    for i, f in enumerate((living, office, gym, pantry, closet, library, bath, terrace)):
        c = Canvas(W, H); f(c); c.save(f"clip_scene_{i}")
    print("scenes: 8")
