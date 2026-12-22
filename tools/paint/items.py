#!/usr/bin/env python3
"""Everything that lies on the heap or sits in a shop (M2-05), in ink. One light, top left: the lit
face is paper, the far side is solid ink, and screentone only where the light turns. Every thing
has one accent and one flaw."""
import math
from canvas import BAYER, M
from ink import Ink, curve


def g(a, b, p0, p1):
    """Ordered dither from a to b between two points."""
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]; n = dx * dx + dy * dy
    return lambda x, y: b if ((x - p0[0]) * dx + (y - p0[1]) * dy) / n > (BAYER[y & 3][x & 3] + .5) / 16 else a


def blit(c, s, x, y, flip=False):
    for (i, j), v in s.px.items():
        c.put(x + (s.w - 1 - i if flip else i), y + j, v)


def rows(c, x, y, art):
    c.stamp(x, y, art, {k: k for k in "KPTAB"})


def frame(c, x, y, w, h, f="P", o="K"):
    c.rect(x, y, w, h, o); c.rect(x + 1, y + 1, w - 2, h - 2, f)


# ---- boxes ------------------------------------------------------------------------------------
def box(c, x, y, w, h, d, t, front, top="P", side="K"):
    """A box seen from the left and a little above: front w x h, d deep, its lid t rows tall."""
    x1, y1 = x + w - 1, y + t + h - 1
    for j in range(t + 1):
        s = round(d * (t - j) / t)
        c.rect(x + s, y + j, w, 1, top); c.put(x + s, y + j, M["K"]); c.put(x1 + s, y + j, M["K"])
    c.rect(x + d, y, w, 1, "K")
    for i in range(1, d + 1):                            # the dark side
        o = round(t * i / d)
        c.rect(x1 + i, y + t - o, 1, h, side); c.put(x1 + i, y1 - o, M["K"])
        c.put(x1 + i, y + t - o, M["K"])
    c.rect(x, y + t, w, h, "K"); c.rect(x + 1, y + t + 1, w - 2, h - 2, front)


def carton(w, h, d, t, kind):
    c = Ink(w + d, h + t); fy = t
    box(c, 0, 0, w, h, d, t, g("P", "T", (w * .25, fy), (w * 1.05, fy + h * .9)))
    m = w // 2 - 2
    for j in range(1, t):                                # tape along the lid, over the edge
        s = round(d * (t - j) / t); c.rect(m + s, j, 4, 1, "A")
    c.rect(m, fy, 4, 1, "K"); c.rect(m, fy + 1, 4, 3 if h < 16 else 5, "A")
    c.put(m, fy + (3 if h < 16 else 5), M["T"]); c.put(m + 2, fy + (3 if h < 16 else 5), M["T"])
    for j in range(3, h - 2, 4):                         # light on the far edge
        c.put(w + d - 2, t - round(t * (d - 1) / d) + j, M["T"])
    if kind == "label":
        frame(c, 3, fy + h - 10, 13, 8); c.rect(5, fy + h - 8, 6, 1, "K"); c.rect(5, fy + h - 6, 4, 1, "K")
        for i in (0, 1, 3): c.rect(11 + i, fy + h - 8, 1, 4, "K")
        rows(c, w - 9, fy + h - 9, ["..K..", ".KKK.", "KKKKK", "..K..", "..K..", ".....", "KKKKK"])
    elif kind == "small":
        frame(c, 3, fy + h - 8, 9, 6); c.rect(5, fy + h - 6, 5, 1, "K"); c.rect(5, fy + h - 4, 3, 1, "A")
    else:                                                # burst corner, a sleeve hanging out
        frame(c, 4, fy + h - 12, 15, 9); c.rect(6, fy + h - 10, 7, 1, "K"); c.rect(6, fy + h - 8, 5, 1, "K")
        for i in (0, 1, 3): c.rect(14 + i, fy + h - 10, 1, 5, "K")
        c.rect(6, fy + h - 6, 6, 1, "A")
        c.path([(w - 3, fy + 2), (w - 7, fy + 5), (w - 6, fy + 9), (w - 10, fy + 12)], "K", sharp=True)
        rows(c, w - 12, fy + h - 8, ["K.K.K", "KKKKK", ".KKK.", "..K..", ".KKK."])
    return c


def slab(c, x, y, w, h, f, o="K"):
    c.rect(x + 1, y, w - 2, h, o); c.rect(x, y + 1, w, h - 2, o); c.rect(x + 1, y + 1, w - 2, h - 2, f)


def books(w, spec):
    """Lying books, top one first: (x, width, height, look)."""
    H = sum(s[2] - 1 for s in spec) + 4; c = Ink(w, H); y = 3
    x, bw = spec[0][:2]
    for j in range(3):
        c.rect(x + 3 - j, j, bw - 3, 1, "P" if j else "K"); c.put(x + 3 - j, j, M["K"]); c.put(x + bw - 1 - j + 1 - 1, j, M["K"])
    for x, bw, h, look in spec:
        if look == "pages":                              # the fore edge: cover boards, paper between
            c.rect(x, y, bw, h, "K"); c.rect(x + 2, y + 1, bw - 3, h - 2, "P")
            for j in range(y + 2, y + h - 1, 2): c.rect(x + 5 + (j * 3) % 4, j, bw - 9, 1, "T")
            c.rect(x + bw - 5, y + 1, 1, h - 1, "A")
        else:
            f, band = {"acc": ("A", "P"), "dark": ("K", "T"), "pale": ("P", "K"), "blue": ("B", "P"), "grey": ("T", "K")}[look]
            slab(c, x, y, bw, h, f)
            c.rect(x + 3, y + 1, 1, h - 2, band); c.rect(x + bw - 4, y + 1, 1, h - 2, band)
            if h > 4:
                c.rect(x + 6, y + h // 2, bw // 3, 1, band)
                c.rect(x + bw - 9, y + h // 2, 2, 1, band)
            if look in ("pale", "grey"):
                c.rect(x + 1, y + h - 2, bw - 2, 1, lambda i, j: "T" if i & 1 else None) if look == "pale" else None
        y += h - 1
    return c


# ---- glass ------------------------------------------------------------------------------------
def bottle(w, h, out, level, cap, label=None, liquid="A", ribs=False):
    """out: the right half of the body as (dx, y); level: where the liquid starts."""
    c = Ink(w, h); m = (w - 1) / 2
    hw = {}
    for (x0, y0), (x1, y1) in zip(out, out[1:]):
        for y in range(y0, y1 + 1): hw[y] = round(x0 + (x1 - x0) * (y - y0) / max(1, y1 - y0))
    ys = sorted(hw)
    for y in ys:
        a, b = math.floor(m - hw[y] + .5), math.ceil(m + hw[y] - .5)
        prev = hw.get(y - 1, 0)
        for x in range(a, b + 1):
            i, e = x - a, b - x
            edge = e == 0 or i == 0 or y in (ys[0], ys[-1]) or abs(x - m) > prev
            if edge: v = "K"
            elif y >= level: v = "P" if i == 2 and y < ys[-1] - 2 else ("K" if e == 1 else (g(liquid, "K", (m, 0), (b + 3, 0))(x, y)))
            else: v = "P" if e > 2 else "T"
            c.put(x, y, M[v])
        if y == level:
            for x in range(a + 1, b): c.put(x, y, M["P" if (x - a) % 3 else "K"])
    if ribs:
        for y in range(level + 2, ys[-1] - 1, 3): c.line(math.floor(m - hw[y]) + 3, y, math.ceil(m + hw[y]) - 3, y, "K")
    cx, cy, cw, ch, cf = cap
    c.rect(cx, cy, cw, ch, "K")
    if cf != "K": c.rect(cx + 1, cy + 1, cw - 2, ch - 2, cf)
    c.rect(cx + 1, cy + 1, 1, max(1, ch - 2), "P")
    if label:
        x, y, lw, lh, lines = label
        frame(c, x, y, lw, lh)
        for k, (lx, ln, col) in enumerate(lines): c.rect(x + lx, y + 2 + 2 * k, ln, 1, col)
    return c


# ---- shopping bags ----------------------------------------------------------------------------
def shopbag(w, h, face, mark, tissue):
    c = Ink(w, h); d = 5; fw = w - d; top = 9
    for k, col in ((3, "T"), (0, "K")):                  # two rope handles, the far one paler
        c.path([(5 + k, top + 1), (6 + k, 3), (fw // 2 + k, 0), (fw - 7 + k, 3), (fw - 6 + k, top + 1)], col)
    if tissue:
        c.mass([(3, top + 1), (5, top - 3), (8, top - 1), (11, top - 5), (14, top - 1), (fw - 3, top - 3), (fw + 1, top + 1)], "P", True, line="K")
    c.poly([(fw - 1, top), (w, top - 2), (w, h - 3), (fw - 1, h)], "K")
    c.path([(w - 3, top + 1), (w - 3, h - 8), (fw + 1, h - 4)], "T", sharp=True)
    c.rect(0, top, fw, h - top, "K")
    c.rect(1, top + 1, fw - 2, h - top - 2, face)
    c.rect(1, top + 1, fw - 2, 1, "P")
    for x in (5, fw - 6): c.put(x, top + 2, M["K"])
    if mark == "grave":                                  # CartGrave's mark
        x = fw // 2 - 4; rows(c, x, top + 5, ["..KKKK..", ".KPPPPK.", "KPPAPPPK", "KPAAAPPK", "KPPAPPPK", "KPPAPPPK", "KPPPPPPK", "KKKKKKKK"])
    else:
        x = fw // 2 - 4; frame(c, x, top + 5, 9, 7); c.rect(x + 2, top + 7, 5, 1, "A"); c.rect(x + 2, top + 9, 3, 1, "K")
    c.path([(3, h - 3), (6, h - 6)], "K", sharp=True)
    return c


# ---- the double-size heap items ---------------------------------------------------------------
def tab():
    c = Ink(32, 20)
    c.poly([(1, 19), (1, 2), (3, 0), (15, 0), (17, 2), (18, 4), (32, 4), (32, 15), (29, 18), (26, 14), (22, 19), (18, 15), (14, 20), (10, 16), (6, 20), (3, 16)], "K")
    c.poly([(2, 17), (2, 3), (4, 1), (14, 1), (16, 3), (17, 5), (31, 5), (31, 14), (29, 16), (26, 12.5), (22, 17), (18, 13), (14, 18), (10, 14), (6, 18), (3, 14)], "P")
    c.rect(4, 2, 3, 3, "A"); c.rect(8, 3, 4, 1, "K"); rows(c, 13, 2, ["K.K", ".K.", "K.K"])
    c.rect(2, 6, 29, 1, "K"); c.rect(4, 8, 11, 4, g("T", "K", (4, 8), (16, 13))); c.rect(17, 8, 11, 1, "K"); c.rect(17, 10, 8, 1, "T"); c.rect(17, 12, 6, 1, "T")
    return c


def mail():
    """Unopened post, tied up: windowed envelopes, the top one stamped."""
    c = Ink(24, 24)
    for k, (x, y, f) in enumerate(((2, 19, "T"), (0, 16, "P"), (3, 13, "A"), (1, 10, "P"))):
        slab(c, x, y, 21, 5, f); c.rect(x + 2, y + 3, 17, 1, "T" if f == "P" else "K")
    c.poly([(5, 0), (24, 3), (21, 14), (1, 11)], "K"); c.poly([(5.8, 1.3), (22.6, 4), (20.2, 12.7), (2.6, 10)], g("P", "T", (10, 2), (24, 17)))
    c.path([(6, 1), (12, 8), (22, 4)], "K", sharp=True)
    c.poly([(5, 7), (11, 8), (10, 11), (4, 10)], "T"); c.rect(16, 8, 3, 3, "A")
    c.path([(12, 12), (12, 23)], "K", sharp=True); c.path([(13, 12), (13, 23)], "A", sharp=True)
    return c


def notif():
    c = Ink(28, 16)
    c.rect(1, 2, 25, 13, "K"); c.rect(0, 3, 27, 11, "K")
    c.rect(1, 13, 25, 1, "T"); rows(c, 3, 4, ["..PP..", ".PPPP.", ".PPPP.", ".PPPP.", "PPPPPP", "......", "..PP.."])
    c.rect(11, 6, 9, 1, "P"); c.rect(11, 8, 12, 1, "T"); c.rect(11, 10, 7, 1, "T")
    rows(c, 19, 0, ["..KKKKK..", ".KAAAAAK.", "KAPAPAAAK", "KAPAPPPAK", "KAAAPAPAK", ".KAAAAAK.", "..KKKKK.."])
    return c


def shard():
    c = Ink(24, 20)
    c.mass([(1, 1), (22, 1), (23, 2), (23, 13), (22, 14), (11, 14), (5, 19), (6, 14), (1, 14), (0, 13), (0, 2)], "A", True, line="K")
    c.rect(2, 2, 20, 1, "P")
    c.rect(2, 11, 20, 2, lambda x, y: "K" if (x + y) & 1 else None)
    for x in (5, 10): c.rect(x, 7, 3, 2, "P")
    c.poly([(15, 0), (13, 5), (16, 8), (14, 15), (16, 15), (18, 9), (16, 5), (18, 0)], "K")
    for y in range(20):
        for x in (15, 16):
            if y in (0, 1, 2, 12, 13, 14): c.put(x, y, None)
    c.rect(19, 7, 2, 2, "P")
    return c


def binbag():
    c = Ink(32, 32)
    c.mass([(14, 9), (7, 13), (2, 19), (1, 26), (5, 31), (15, 32), (27, 31), (31, 26), (29, 18), (24, 12), (18, 9)], "K")
    c.poly([(13, 10), (11, 5), (6, 1), (10, 0), (15, 4), (17, 0), (21, 1), (19, 5), (18, 10)], "K", 1)
    c.rect(13, 8, 6, 2, "A"); c.put(19, 10, M["A"]); c.put(20, 11, M["A"])
    for p, w, col in (([(13, 12), (8, 16), (5, 22)], 3, "T"), ([(9, 17), (6, 21), (5, 25)], 1.6, "P"), ([(16, 12), (16, 17), (13, 22)], 2, "T"),
                      ([(20, 12), (24, 17), (25, 22)], 2, "T"), ([(9, 28), (15, 26), (19, 28)], 1.6, "T"), ([(22, 27), (26, 24), (28, 20)], 1.6, "T")):
        c.lock(p, w, col)
    c.path([(12, 3), (14, 7)], "T"); c.path([(18, 3), (17, 7)], "T")
    c.rect(17, 20, 6, 5, lambda x, y: "T" if (x + y) % 2 == 0 and x + y > 38 else None)
    return c


def plush():
    c = Ink(32, 32); tone = g("P", "T", (10, 4), (27, 27))
    def part(cx, cy, rx, ry):
        c.ell(cx, cy, rx, ry, "K"); c.ell(cx, cy, rx - 1, ry - 1, tone)
    part(8, 5, 4.5, 4.5); part(24, 5, 4.5, 4.5); c.ell(8, 5, 1.8, 1.8, "K"); c.ell(24, 5, 1.8, 1.8, "K")
    part(5, 20, 4, 6); part(27, 21, 4, 6.5)
    part(16, 23, 9.5, 8.8); part(8, 28, 6, 4); part(24, 28, 6, 4)
    part(16, 10, 10.5, 8.6)
    c.ell(16, 13, 4.5, 3.2, "P"); c.rect(14, 11, 4, 2, "K"); c.rect(15, 13, 1, 2, "K"); c.path([(13, 15), (15, 15)], "K", sharp=True); c.path([(16, 15), (18, 14)], "K", sharp=True)
    rows(c, 9, 7, [".KK.", "KPKK", "KKKK", ".KK."]); rows(c, 20, 7, ["K..K", ".KK.", ".KK.", "K..K"])      # one button left
    c.path([(16, 18), (16, 27)], "A", sharp=True)
    for y in range(19, 28, 2): c.rect(15, y, 3, 1, "A")
    for cx in (7, 25): c.rect(cx - 1, 28, 3, 1, "K")
    return c


def perfume():
    c = bottle(20, 32, [(4, 9), (7, 11), (9, 14), (9, 31)], 18, (6, 0, 8, 8, "K"), (5, 19, 10, 9, [(2, 6, "K"), (2, 4, "A"), (2, 5, "T")]))
    c.rect(8, 8, 4, 2, "K"); c.rect(9, 8, 1, 2, "P"); c.rect(7, 3, 6, 1, "T")
    return c


def gift():
    c = Ink(28, 28); d, t = 6, 5
    box(c, 1, 10, 20, 13, d, t, lambda x, y: "T" if x % 4 == 1 and y % 4 == (0 if x % 8 == 1 else 2) else "P")
    c.rect(0, 14, 22, 4, "K"); c.rect(1, 15, 20, 2, "P"); c.poly([(22, 14), (28, 9), (28, 12), (22, 18)], "K")
    c.rect(9, 14, 5, 14, "K"); c.rect(10, 15, 3, 12, "A"); c.rect(10, 15, 1, 12, "P")
    for j in range(1, 5): c.rect(10 + round(d * (t - j) / t), 10 + j, 3, 1, "A")
    for x0, s in ((13, -1), (15, 1)):                    # the bow
        c.mass([(x0, 10), (x0 + 5 * s, 3), (x0 + 11 * s, 2), (x0 + 11 * s, 8), (x0 + 5 * s, 10)], "A", line="K")
        c.path([(x0 + 2 * s, 9), (x0 + 7 * s, 5)], "K")
        c.put(x0 + 8 * s, 4, M["P"])
    c.rect(12, 7, 5, 5, "K"); c.rect(13, 8, 3, 3, "A")
    return c


def book():
    c = Ink(32, 20); d, t, w = 8, 8, 24
    box(c, 0, 0, w, 11, d, t, "P", "A")
    c.rect(1, t + 1, w - 2, 2, "A"); c.rect(0, t + 2, w, 1, "K"); c.rect(1, t + 8, w - 2, 2, "A"); c.rect(0, t + 8, w, 1, "K")
    for j, a, b in ((4, 3, 15), (5, 8, 12), (6, 2, 17), (7, 5, 9)): c.rect(1 + a, t + j - 1, b, 1, "T")
    for j in range(2, 6):
        s = round(d * (t - j) / t); c.rect(6 + s, j, 11 if j in (2, 5) else 1, 1, "P"); c.put(16 + s, j, M["P"])
    c.rect(18, t + 9, 2, 4, "K")
    return c


def swan():
    c = Ink(24, 32)
    c.rect(2, 28, 21, 4, "K"); c.rect(3, 29, 19, 1, "T")
    c.mass([(3, 23), (6, 18), (12, 17), (17, 19), (23, 14), (22, 22), (17, 28), (7, 28)], g("P", "T", (8, 17), (19, 30)), line="K")
    neck = curve([(9, 21), (6, 17), (8, 12), (12, 9), (12, 5), (9, 3), (6, 5)])
    for r, col in ((2.7, "K"), (1.7, "P")):
        for x, y in neck: c.ell(x, y, r, r, col)
    c.ell(9, 22, 4, 3, "P")
    c.poly([(1, 7), (5, 3.5), (6, 6.5)], "A"); c.path([(1, 7), (4, 4)], "K", sharp=True); c.put(7, 4, M["K"])
    c.path([(11, 23), (16, 22), (20, 18)], "K"); c.path([(12, 26), (17, 25), (20, 21)], "K")
    c.path([(13, 9), (11, 11), (12, 12)], "K", sharp=True)   # a glued neck
    return c


def lid():
    c = Ink(24, 11)
    c.rect(4, 0, 16, 5, "K"); c.rect(5, 1, 14, 4, g("P", "T", (9, 0), (23, 4))); c.rect(6, 2, 5, 2, "K"); c.rect(7, 3, 3, 1, "A")
    c.rect(2, 4, 20, 4, "K"); c.rect(3, 5, 18, 2, "P"); c.rect(16, 5, 5, 2, "T")
    c.rect(0, 7, 24, 4, "K"); c.rect(1, 8, 22, 2, "P"); c.rect(4, 8, 7, 1, "A"); c.rect(6, 9, 6, 1, "A"); c.rect(18, 8, 5, 2, "T")
    return c


def postit():
    c = Ink(20, 20)
    c.poly([(1, 3), (19, 3), (19, 14), (14, 20), (1, 20)], "K"); c.poly([(2, 4), (18, 4), (18, 13.5), (13.5, 19), (2, 19)], g("P", "T", (6, 6), (18, 22)))
    c.poly([(13, 19), (13, 14), (18, 14)], "K"); c.poly([(14, 17), (14, 15), (16.5, 15)], "P")
    c.poly([(6, 0), (14, 0), (13, 5), (7, 5)], "A"); c.rect(7, 1, 1, 3, "P")
    rows(c, 4, 8, ["K..K......", "KK.K......", "K..KK.K.K.", "K..K.K.K..", ".K.K.KK.K."]); c.path([(4, 15), (7, 14), (11, 15)], "A")
    return c


def key():
    c = Ink(24, 24)
    c.poly([(1, 8), (22, 8), (22, 23), (1, 23)], "K"); c.poly([(2, 9), (21, 9), (21, 22), (2, 22)], g("P", "T", (8, 10), (24, 26)))
    c.path([(2, 22), (10, 15), (13, 15), (21, 22)], "K", sharp=True)
    c.poly([(1, 9), (11.5, 0), (22, 9)], "K"); c.poly([(3, 8.6), (11.5, 1.5), (20, 8.6)], "T")
    c.ell(12, 6, 4.6, 4.6, "K"); c.ell(12, 6, 3.6, 3.6, "A"); c.ell(12, 5, 1.5, 1.5, "K"); c.put(9, 5, M["P"])
    c.rect(10, 10, 4, 9, "K"); c.rect(11, 10, 2, 8, "A"); c.rect(14, 13, 2, 2, "K"); c.rect(14, 16, 3, 2, "K")
    return c


def diary():
    c = Ink(24, 26)
    c.rect(2, 1, 21, 25, "K"); c.rect(1, 2, 22, 23, "K"); c.rect(19, 3, 3, 21, "P")
    for y in range(4, 24, 2): c.rect(19, y, 3, 1, "T")
    c.rect(5, 2, 13, 22, g("A", "K", (12, 14), (22, 30))); c.rect(3, 2, 1, 22, "T"); c.rect(6, 3, 11, 1, "P")
    frame(c, 7, 5, 9, 6); c.rect(9, 7, 5, 1, "K")
    c.rect(1, 14, 22, 4, "K"); c.rect(2, 15, 20, 1, "T"); frame(c, 13, 12, 7, 8); c.rect(16, 15, 1, 3, "K")
    return c


# ---- 1x versions, set by hand -----------------------------------------------------------------
SMALL = {
    "pile_tab": ["KKKKKKKK........", "KAAPKPPKKKKKKKKK", "KAAPPPPPPPPPPPPK", "KKKKKKKKKKKKKKKK", "KPKKKKPPTTTTTPPK", "KPKKKKPPPPPPPPPK", "KPPPPPPPTTTPPPKK", "KPKPPPKPPPKPPK..", "KK.KPK.KPK.KK...", "....K...K......."],
    "pile_mail": ["..KKKKKKKKK.", ".KKPPPPPKKTK", ".KPKKPKKPTTK", ".KPPPKPPAATK", ".KTTPPPPAATK", ".KKKKKKKKKK.", "KPPPPPPAPPTK", "KKKKKKKKKKKK", ".KAAAAAKAAAK", "KKKKKKKKKKKK", "KPPPPPPAPTTK", "KKKKKKKKKKKK"],
    "pile_notif": [".........KKKK.", ".KKKKKKKKAAAAK", "KPPKKKKKKAPAAK", "KPPKPPPPKAPAAK", "KPPKKKKKKKKKK.", "KKKKTTTTTTKKK.", "KPKKKKKKKKKKK.", ".KKKKKKKKKKK.."],
    "pile_shard": ["KKKKKK.KKKKK", "KPPPPK.KPPPK", "KAAAAAKKAAAK", "KAPAPKKAPAAK", "KAAAAAKKAAAK", "KAKAKK.KKAKK", "KKKKKK.KKKKK", "..KAK.......", "..KK........", "..K........."],
    "pile_bag": ["...KK..KKK......", "....KKKKK.......", ".....KKK........", ".....AAAA.......", "....KKKKKKK.....", "..KKTTKTKKKKK...", ".KKTTKKTKKTKKK..", ".KTPKKTKKKKTKKK.", "KKPKKKTKKKKKTKKK", "KTPKKKKKKKKKTKKK", "KTKKKKKKKTKTKKKK", "KTKKKKKKKKTKTKKK", "KKKKTTKKKTKTKKKK", ".KKTKKTTKKTKKKK.", ".KKKKKKKKKKKKKK.", "...KKKKKKKKKK..."],
    "pile_plush": ["..KKK....KKK....", ".KPPKKKKKKTTK...", ".KPPPPPPPPPTK...", "..KPPPPPPPTK....", "..KPKPPPKPKK....", "..KPKPKPPKTK....", "..KPPKKKKPKK....", "...KPPKPPTK.....", "..KKKPPPKKKK....", ".KPKPPAPPTKTK...", ".KPKPAAATTKTK...", ".KKPPPAPTTTKK...", "..KPPAAATTTK....", ".KKKKPATKKKKK...", ".KPPPKKKPTTTK...", "..KKKK.KKKKK...."],
    "pile_perfume": ["...KKKK...", "...KPKK...", "...KPKK...", "...KKKK...", "....KK....", "..KKKKKK..", ".KPPPPTTK.", ".KPPPPTTK.", ".KPKKPKPK.", ".KPAAAAKK.", ".KPPPPPKK.", ".KPKKPPKK.", ".KPPAPPKK.", ".KPAAAAKK.", ".KPAAAKKK.", ".KKKKKKKK."],
    "pile_gift": ["..KKK..KKK....", ".KAAKKKKAAK...", ".KAAAKKAAAK...", "..KKKAAKKK....", "KKKKKKKKKKKKKK", "KPPPPAAPPPPPKK", "KPPPPAAPPPPPKK", "KKKKKKKKKKKKKK", ".KPPPAAPPTPKK.", ".KPTPAAPPPPKK.", ".KPPPAAPTPPKK.", ".KTPPAAPPPTKK.", ".KPPPAAPPTPKK.", ".KKKKKKKKKKKK."],
    "pile_book": ["....KKKKKKKKKKKK", "...KAAAAAAAAAAKK", "..KAAPPPPPPAAKKK", ".KAAAAAAAAAAKKKK", "KKKKKKKKKKKKKKKK", "KPPPPPPPPPPPKKKK", "KPTTTTPTTPPPKKK.", "KPPPPPPPPPPPKK..", "KAAAAAAAAAAAK...", "KKKKKKKKKKKKK..."],
    "pile_decor": ["...KKK......", "..KPPPK.....", ".AKPKPK.....", "AA.KKPK.....", "....KPK.....", "...KPPK.....", "..KPPK....KK", "..KPK...KKPK", ".KPPKKKKPPTK", ".KPPPPPPPTTK", ".KPPPPKKTTK.", ".KPPPPPTTTK.", "..KPPTTTTK..", "...KKKKKK...", ".KKKKKKKKKK.", ".KTTTTTTTTK."],
    "pile_lid": ["..KKKKKKKK..", "..KPKPPTTK..", ".KKKKKKKKKK.", "KKPPPPPPTTKK", "KPAAAAPPPTTK", "KKKKKKKKKKKK"],
    "pile_postit": ["...AAAA...", "KKKAAAAKKK", "KPPPPPPPPK", "KPKPKPKPPK", "KPKKKPPKPK", "KPPPPPPTPK", "KPAAAPTTTK", "KPPPPTTKKK", "KPPPPTTKK.", "KKKKKKKK.."],
    "pile_key": ["....KKKK....", "...KAAAAK...", "...KAKKAK...", "KKKKAAAAKKKK", "KKPPKAAKPPKK", "KPKPKAAKPKPK", "KPPKKAKKKPTK", "KPPPKAAKPTTK", "KPPPKAKKPTTK", "KPPKPKKPKTTK", "KPKPPPPTTKTK", "KKKKKKKKKKKK"],
    "pile_diary": [".KKKKKKKKKK.", "KTKAAAAAAPTK", "KTKPPPPAAPPK", "KTKPKKPAAPTK", "KTKPPPPAAPPK", "KTKAAAAAAPTK", "KKKKKKKPPPKK", "KTTTTTTPKPTK", "KKKKKKKPPPKK", "KTKAAAAAAPPK", "KTKAAAKAKPTK", "KTKAAKAKAPPK", ".KKKKKKKKKK."],
}


# ---- shop, care and hobby thumbnails, 24x24 ---------------------------------------------------
def cart_boxes():
    c = Ink(24, 24)
    for x, y, w, h in ((0, 14, 9, 7), (11, 14, 9, 7), (5, 3, 10, 7)):
        box(c, x, y, w, h, 3, 3, g("P", "T", (x + 2, y), (x + w + 2, y + h + 3)))
        c.rect(x, y + 5, w, 1, "K"); c.rect(x + w // 2 - 1, y + 7, 3, 1, "A" if y < 9 else "K")
    return c


def cart_bedding():
    c = Ink(24, 24)
    for k, (x, y, w) in enumerate(((2, 4, 19), (0, 10, 22), (1, 16, 21))):
        slab(c, x, y, w, 7, g("P", "T", (x + 5, y), (x + w + 4, y + 9))); c.rect(x + 2, y + 3, w - 5, 1, "K"); c.rect(x + w - 1, y + 2, 1, 3, "K"); c.rect(x + w - 2, y + 3, 1, 1, "P")
    c.rect(12, 3, 5, 20, "K"); c.rect(13, 4, 3, 18, "A"); c.rect(13, 4, 1, 18, "P")
    rows(c, 10, 0, [".KK...KK.", "KAAK.KAAK", "KAAAKAAAK", ".KKKAKKK."])
    return c


def cart_lamp():
    c = Ink(24, 24)
    c.rect(2, 20, 12, 4, "K"); c.rect(3, 21, 9, 1, "T"); c.rect(4, 21, 3, 1, "P")
    c.path([(7, 19), (3, 11), (11, 4)], "K", 2, sharp=True); c.ell(3.5, 11.5, 2, 2, "K"); c.put(3, 11, M["A"])
    for y in range(11, 23):
        for x in range(24):
            if abs(x - 16) < (y - 7) * .62 and (x + y) % 2 == 0 and y % 2 == 0 and x > 9: c.put(x, y, M["A"])
    c.mass([(11, 2), (15, 1), (21, 9), (20, 11), (10, 11), (9, 9)], "K", True); c.poly([(12, 3.5), (14, 3), (16, 9.4), (11, 9.4)], "T"); c.rect(12, 5, 1, 4, "P")
    c.rect(13, 11, 5, 1, "A")
    return c


def cart_footrest():
    c = Ink(24, 24)
    c.poly([(0, 18), (17, 6), (24, 8), (24, 20), (7, 22), (0, 22)], "K")
    c.poly([(1.5, 18), (17, 7), (22.5, 8.5), (7, 20)], g("P", "T", (6, 10), (20, 18)))
    for k in range(3): c.path([(5 + 5 * k, 16 - 3.3 * k), (9 + 5 * k, 17.4 - 3.3 * k)], "K", sharp=True)
    c.path([(8, 21), (23, 11)], "T", sharp=True); c.rect(10, 20, 4, 1, "A")
    c.rect(2, 22, 4, 2, "K"); c.rect(18, 20, 4, 2, "K")
    return c


def cart_headphones():
    c = Ink(24, 24)
    c.path([(3, 14), (4, 6), (12, 1), (20, 6), (21, 14)], "K", 3); c.path([(5, 7), (9, 3), (13, 2)], "T")
    for x, s in ((0, 1), (17, -1)):
        slab(c, x, 11, 7, 12, "K"); ix = x + 1 if s > 0 else x + 1
        c.rect(ix, 13, 2 if s > 0 else 5, 8, "T" if s > 0 else "K"); c.rect(x + (4 if s > 0 else 1), 12, 2, 10, "A"); c.put(x + (4 if s > 0 else 1), 13, M["P"])
    c.rect(1, 13, 1, 4, "P"); c.path([(3, 22), (6, 23)], "K")
    return c


def cart_planner():
    c = Ink(24, 24)
    c.rect(5, 2, 16, 21, "K"); c.rect(18, 3, 2, 19, "P")
    for y in range(4, 22, 2): c.rect(18, y, 2, 1, "T")
    c.rect(5, 1, 13, 21, "K"); c.rect(6, 2, 11, 19, g("P", "T", (8, 6), (20, 24))); c.rect(14, 2, 1, 19, "A")
    for y in range(3, 20, 3): c.rect(2, y, 5, 1, "K"); c.put(3, y, M["T"])
    frame(c, 8, 5, 5, 5); c.put(10, 7, M["A"]); c.rect(8, 13, 4, 1, "K"); c.rect(8, 15, 3, 1, "T"); c.rect(9, 22, 2, 2, "A")
    return c


def care_water():
    c = Ink(24, 24)
    c.poly([(4, 1), (20, 1), (18, 23), (6, 23)], "K"); c.poly([(5, 2), (19, 2), (17, 22), (7, 22)], "P")
    c.poly([(5.6, 9), (18.4, 9), (17, 21), (7, 21)], g("A", "K", (12, 12), (22, 24))); c.ell(12, 9, 6.6, 1.6, "K"); c.ell(12, 9, 5.6, .9, "P")
    c.path([(8, 12), (8, 19)], "P", sharp=True); c.path([(17, 4), (17, 7)], "T", sharp=True); c.put(12, 14, M["P"]); c.put(14, 12, M["P"]); c.put(11, 17, M["P"])
    return c


def care_walk():
    c = Ink(24, 24)
    c.mass([(1, 7), (8, 6), (9, 10), (15, 14), (21, 15), (23, 19), (1, 19)], g("P", "T", (8, 8), (16, 24)), True, line="K")
    c.rect(1, 6, 3, 12, "A"); c.path([(1, 6), (1, 18)], "K", sharp=True); c.rect(3, 5, 5, 3, "K"); c.path([(4, 13), (9, 16), (12, 19)], "K")
    for k in range(3): c.path([(9 + 2 * k, 10 + k), (7 + 2 * k, 13 + k)], "A", sharp=True)
    c.path([(17, 15), (17, 18)], "K", sharp=True)
    c.rect(0, 19, 24, 4, "K"); c.rect(1, 20, 21, 1, "P")
    for x in range(2, 22, 4): c.put(x, 22, None)
    return c


def care_meal():
    c = Ink(24, 24)
    c.mass([(3, 13), (6, 9), (11, 8), (17, 8), (21, 13)], "P", line="K")
    for x, y in ((7, 11), (10, 10), (13, 11), (16, 10), (11, 12), (18, 12)): c.put(x, y, M["T"])
    c.ell(13, 9.6, 2.6, 1.8, "K"); c.ell(13, 9.4, 1.6, 1, "A")
    c.poly([(1, 13), (23, 13), (20, 20), (16, 22), (8, 22), (4, 20)], "K"); c.poly([(2.5, 14), (21.5, 14), (19, 19), (15.5, 21), (8.5, 21), (5, 19)], g("P", "K", (8, 14), (24, 22)))
    c.rect(4, 16, 15, 1, "A"); c.rect(8, 22, 8, 1, "K")
    for x in (7, 12, 17): c.path([(x, 6), (x + 1, 4), (x - 1, 2), (x, 0)], "T")
    return c


def care_call():
    c = Ink(24, 24)
    slab(c, 5, 0, 13, 24, "K"); c.rect(7, 3, 9, 17, g("P", "T", (9, 6), (18, 26))); c.rect(9, 1, 4, 1, "T"); c.rect(6, 2, 1, 14, "T")
    c.ell(11.5, 8, 2.4, 2.6, "K"); c.poly([(7, 14.5), (9, 11.5), (14, 11.5), (16, 14.5)], "K"); c.ell(11.5, 17.5, 2, 2, "A")
    c.path([(20, 5), (21, 8), (20, 11)], "A"); c.path([(22, 3), (23, 8), (22, 13)], "K"); c.path([(3, 5), (2, 8), (3, 11)], "A"); c.path([(1, 3), (0, 8), (1, 13)], "K")
    return c


def hobby_reading():
    c = Ink(24, 24)
    c.poly([(0, 5), (24, 5), (24, 22), (0, 22)], "K"); c.rect(1, 20, 22, 1, "A")
    for s in (0, 1):
        q = [(1, 4), (7, 2.5), (11.6, 5), (11.6, 20), (7, 17.6), (1, 19)]
        q = [(24 - x, y) for x, y in q] if s else q
        c.mass(q, g("P", "T", (12, 6), (28, 18)) if s else g("T", "P", (14, 4), (6, 6)), True, line="K")
    for y in (7, 10, 13): c.path([(3, y), (6, y - 1), (9, y + 1)], "K", sharp=True)
    c.path([(14, 8), (17, 6), (20, 7)], "K", sharp=True)
    c.path([(22, 1), (15, 14)], "K", 3, sharp=True); c.path([(22, 1), (16, 13)], "A", 2, sharp=True)
    return c


def hobby_style():
    c = Ink(24, 24)
    c.mass([(5, 1), (14, 1), (14, 11), (21, 14), (22, 20), (4, 20), (5, 12)], "K", True)
    c.path([(6, 3), (6, 12), (5, 18)], "T", sharp=True); c.path([(7, 3), (7, 9)], "P", sharp=True); c.lock([(14, 13), (18, 14), (20, 17)], 2, "T"); c.put(17, 14, M["P"])
    for k in range(5): c.rect(10, 3 + 2 * k, 4, 1, "A" if k % 2 == 0 else "P")
    c.rect(3, 20, 20, 1, "A"); c.rect(3, 21, 6, 3, "K"); c.rect(9, 21, 14, 2, "K"); c.rect(4, 0, 2, 3, "A")
    return c


def hobby_fitness():
    c = Ink(24, 24)
    c.rect(7, 10, 10, 4, "K"); c.rect(8, 11, 8, 1, lambda x, y: "P" if x & 1 else "T")
    for x, y, w, h, f in ((0, 7, 4, 10, "T"), (3, 3, 5, 18, "A"), (20, 7, 4, 10, "K"), (16, 3, 5, 18, "A")):
        slab(c, x, y, w, h, f); c.rect(x + 1, y + 2, 1, h - 5, "P")
        c.rect(x + w - 2, y + 2, 1, h - 3, "K")
    return c


def hobby_music():
    c = Ink(24, 24)
    box(c, 0, 4, 21, 14, 3, 3, "P"); c.rect(1, 8, 19, 4, "K")
    for x, f in ((2, "A"), (5, "P"), (8, "P")): c.rect(x, 9, 2, 2, f)
    c.rect(12, 9, 7, 2, g("A", "K", (12, 9), (20, 9)))
    for x in range(3, 20, 3): c.rect(x, 12, 1, 8, "K")
    for x in (2, 5, 11, 14, 17): c.rect(x, 12, 2, 4, "K")
    c.rect(4, 17, 2, 3, "T"); c.path([(18, 4), (19, 1), (23, 0)], "K")
    return c


def hobby_organizing():
    c = Ink(24, 24)
    c.path([(12, 7), (12, 3), (16, 1), (23, 2)], "K", 5); c.path([(13, 6), (13, 4), (16, 2), (23, 3)], "P", 3)
    for x in (16, 18, 19, 21): c.rect(x, 3, 1, 2, "A")
    slab(c, 3, 7, 17, 17, g("P", "T", (8, 10), (22, 26))); c.rect(5, 9, 13, 5, "K"); c.rect(7, 11, 5, 1, "A"); c.rect(13, 11, 1, 1, "P")
    for j in range(3):
        for i in range(4): c.rect(5 + 3 * i + (i > 2), 16 + 2 * j + (j > 1) * 0, 2, 1, "A" if (i, j) == (3, 2) else "K")
    return c


def hobby_trading():
    c = Ink(24, 24)
    slab(c, 3, 0, 18, 24, "K"); c.rect(5, 3, 14, 17, "P")
    for y in (7, 11, 15): c.rect(5, y, 14, 1, lambda x, y: "T" if x & 1 else None)
    for x, a, b, y0, y1, f in ((6, 12, 17, 10, 19, "K"), (10, 8, 13, 5, 15, "K"), (14, 5, 17, 3, 19, "A")):
        c.rect(x + 1, y0, 1, y1 - y0, "K"); c.rect(x, a, 3, b - a, f)
    c.path([(17, 12), (18, 18)], "A", sharp=True); c.rect(10, 21, 4, 1, "T"); c.rect(4, 2, 1, 16, "T")
    return c


# ---- the scents, 16x28 ------------------------------------------------------------------------
def scents():
    o = {}
    c = bottle(16, 28, [(3, 9), (7, 11), (7, 27)], 15, (5, 0, 6, 8, "K"), (3, 16, 9, 7, [(2, 5, "K"), (2, 3, "A")])); c.rect(6, 7, 4, 3, "K"); o["scent_bottle_0"] = c
    c = Ink(16, 28)                                      # the atomiser
    c.path([(8, 8), (8, 4), (11, 3)], "K", 2, sharp=True); c.ell(13, 4, 2.8, 2.8, "K"); c.ell(13, 4, 1.8, 1.8, "A"); c.put(12, 3, M["P"])
    c.rect(5, 7, 6, 3, "K"); c.rect(6, 8, 4, 1, "T"); c.ell(7.5, 18, 7.5, 9.5, "K"); c.ell(7.5, 18, 6.5, 8.5, "P")
    c.ell(7.5, 18, 6.5, 8.5, lambda x, y: g("A", "K", (7, 18), (15, 28))(x, y) if y > 15 else None); c.path([(3, 15), (3, 20), (4, 22)], "P", 1)
    c.rect(2, 15, 11, 1, "K"); o["scent_bottle_1"] = c
    c = bottle(16, 28, [(7, 12), (7, 27)], 17, (3, 0, 10, 9, "K"), None); c.rect(5, 9, 6, 3, "K"); c.rect(4, 4, 8, 1, "T"); frame(c, 3, 15, 9, 6); c.rect(5, 17, 5, 1, "A"); c.rect(5, 19, 3, 1, "K"); o["scent_bottle_2"] = c
    c = bottle(16, 28, [(3, 9), (3, 27)], 14, (5, 0, 6, 9, "A"), None, "B"); c.rect(5, 8, 6, 2, "K"); c.rect(7, 18, 2, 6, "P"); c.rect(7, 19, 1, 4, "K"); o["scent_bottle_3"] = c
    c = Ink(16, 28)                                      # cut crystal
    p = [(5, 10), (10, 10), (15, 17), (12, 27), (3, 27), (0, 17)]
    c.poly(p, "P"); c.poly([(10, 10), (15, 17), (12, 27), (9, 27), (10, 17)], "K"); c.poly([(5, 17), (10, 17), (9, 27), (6, 27)], g("A", "K", (7, 20), (11, 32))); c.poly([(0, 17), (5, 17), (6, 27), (3, 27)], "T")
    c.path(p + [p[0]], "K", sharp=True); c.path([(0, 17), (15, 17)], "K", sharp=True); c.path([(5, 10), (5, 17), (6, 27)], "K", sharp=True); c.path([(10, 10), (10, 17)], "K", sharp=True); c.path([(11, 18), (12, 23)], "T", sharp=True)
    c.poly([(5, 0), (10, 0), (12, 4), (8, 9), (7, 9), (3, 4)], "K"); c.path([(5, 2), (5, 4), (7, 7)], "P", sharp=True); c.rect(5, 8, 6, 2, "K"); o["scent_bottle_4"] = c
    c = Ink(16, 28)                                      # the it bottle
    c.ell(8, 5, 5, 5, "K"); c.ell(8, 5, 4, 4, g("A", "K", (7, 4), (14, 11))); c.rect(5, 3, 2, 2, "P"); c.rect(6, 9, 4, 3, "K"); c.rect(7, 10, 2, 1, "T")
    c.mass([(5, 11), (11, 11), (15, 16), (15, 23), (11, 27.5), (5, 27.5), (1, 23), (1, 16)], g("P", "T", (6, 14), (16, 27)), line="K")
    c.path([(3, 16), (3, 21)], "P"); c.path([(13, 16), (13, 23), (10, 26)], "K")
    c.ell(7.5, 19.5, 4, 3.4, "K"); c.ell(7.5, 19.5, 3, 2.4, "P"); c.rect(6, 19, 4, 1, "A"); o["scent_it_bottle"] = c
    return o


# ---- the heap under the stack -----------------------------------------------------------------
def cloth(c, pts, f, folds):
    c.mass(pts, f, line="K")
    for p, w, col in folds: c.lock(p, w, col)


def heap(h, I):
    """The oldest layer: one black mass with things pushed into it."""
    c = Ink(160, h); b = h
    top = {28: 8, 48: 12, 72: 12, 104: 4}[h]
    sh = {28: [(2, 14), (40, 12), (80, 9), (118, 10), (158, 14)], 48: [(2, 34), (18, 18), (60, 10), (104, 10), (140, 20), (158, 34)],
          72: [(1, 52), (18, 28), (58, 8), (100, 6), (136, 26), (159, 52)], 104: [(0, 88), (14, 62), (46, 24), (70, 8), (92, 6), (120, 30), (146, 64), (159, 88)]}[h]
    c.poly([(sh[0][0], b)] + curve(sh) + [(sh[-1][0], b)], "K")
    for (x, y) in list(c.px):                            # what little light gets in
        if (x + 2 * y) % 8 == 0 and y % 3 == 0 and c.get(x, y - 3) is not None: c.put(x, y, M["T"])
    put = lambda n, x, y, f=False: blit(c, I[n], x, b - y - I[n].h, f)
    def coat(x, y, w, f="A"):
        Y = b - y; k = w / 60
        P = lambda q: [(x + u * k, Y - v * k) for u, v in q]
        cloth(c, P([(0, 0), (4, 12), (16, 20), (32, 19), (48, 22), (58, 12), (60, 0)]), f,
              [(P([(8, 3), (16, 12), (20, 18)]), 2.6, "K"), (P([(24, 2), (30, 10), (32, 17)]), 2.2, "K"), (P([(40, 3), (44, 12), (48, 20)]), 2.8, "K"),
               (P([(12, 14), (17, 17), (24, 17)]), 1.6, "P"), (P([(36, 14), (42, 18), (47, 19)]), 1.6, "P"), (P([(51, 4), (54, 9), (53, 14)]), 1.8, "K")])
    if h >= 104:
        put("prop_carton_b", 62, 78); coat(84, 58, 34, "T"); put("pile_bag_lg", 14, 62); put("prop_books_b", 40, 52); put("pile_bag_lg", 118, 52, True); put("prop_bag_b", 100, 60); put("pile_plush_lg", 70, 46)
    if h >= 72:
        put("prop_carton_a", 18, 42 if h == 72 else 42); put("prop_carton_b", 112, 40); coat(56, 32, 56, "T"); put("pile_book_lg", 84, 47 if h > 72 else 46)
    if h >= 48:
        put("prop_carton_b", 14, 24); put("prop_books_a", 112, 23); coat(44, 14, 72, "B" if h > 48 else "T"); put("prop_bottle_b", 100, 16)
    put("prop_carton_a" if h > 28 else "prop_carton_b", 0, 0); coat(36, 0, 64)
    put("prop_bag_a" if h > 28 else "prop_books_a", 88, 0); put("prop_carton_c" if h > 28 else "prop_carton_a", 111, 0); put("pile_mail_lg" if h > 48 else "pile_mail", 80 if h <= 48 else 72, 0)
    return c


def build():
    I = {"prop_carton_a": carton(33, 19, 7, 5, "label"), "prop_carton_b": carton(25, 15, 5, 4, "small"), "prop_carton_c": carton(40, 23, 8, 6, "burst"),
         "prop_books_a": books(34, [(3, 27, 5, "blue"), (6, 28, 5, "pages"), (1, 30, 6, "acc"), (3, 31, 6, "dark")]),
         "prop_books_b": books(30, [(4, 22, 5, "pale"), (1, 26, 6, "acc"), (5, 24, 5, "pages"), (2, 26, 6, "dark"), (0, 29, 6, "blue")]),
         "prop_bottle_a": bottle(12, 26, [(2, 6), (3, 8), (5, 12), (5, 25)], 13, (3, 0, 6, 6, "K"), (3, 16, 6, 6, [(1, 4, "K"), (1, 2, "A")])),
         "prop_bottle_b": bottle(14, 22, [(2, 6), (6, 9), (6, 21)], 11, (4, 0, 6, 6, "A"), (3, 13, 7, 6, [(2, 3, "K"), (2, 3, "K")]), "B"),
         "prop_bag_a": shopbag(26, 28, g("A", "K", (12, 14), (30, 42)), "label", True), "prop_bag_b": shopbag(24, 26, g("P", "T", (7, 11), (20, 28)), "grave", False),
         "pile_tab_lg": tab(), "pile_mail_lg": mail(), "pile_notif_lg": notif(), "pile_shard_lg": shard(), "pile_bag_lg": binbag(), "pile_plush_lg": plush(),
         "pile_perfume_lg": perfume(), "pile_gift_lg": gift(), "pile_book_lg": book(), "pile_decor_lg": swan(), "pile_lid_lg": lid(), "pile_postit_lg": postit(),
         "pile_key_lg": key(), "pile_diary_lg": diary(), **scents()}
    for n, r in SMALL.items():
        assert len({len(q) for q in r}) == 1, (n, [len(q) for q in r])
        I[n] = Ink(len(r[0]), len(r)); rows(I[n], 0, 0, r)
    for f in (cart_boxes, cart_bedding, cart_lamp, cart_footrest, cart_headphones, cart_planner, care_water, care_walk, care_meal, care_call,
              hobby_reading, hobby_style, hobby_fitness, hobby_music, hobby_organizing, hobby_trading):
        I[f.__name__] = f()
    from studio import adopt                             # drawn in Pixelwright since M3-02: the heap is packed from those
    I.update(adopt())
    for k, h in enumerate((28, 48, 72, 104)): I[f"pile_base_{k}"] = heap(h, I)
    return I


if __name__ == "__main__":
    from studio import STUDIO
    I = build()
    for n, c in I.items():
        if n not in STUDIO: c.save(n)
    print("items", len(I))
