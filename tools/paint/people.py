#!/usr/bin/env python3
"""The people (M2-01): one drawn person per name, the same everywhere they appear. 44x52 busts in
three expressions (neutral, warm, tense) and a 24x24 head for lists. Who they are is in
data/people.json; this is only what they look like. Faces stay clean, clothes and hair carry dither."""
from canvas import Canvas, M, chk, dots, ramp

SKIN = {1: ("skin1", "skin2", "rose"), 2: ("skin2", "tan", "coral"), 3: ("tan", "brown", "coral"), 4: ("brown", "umber", "brick"), 5: ("umber", "dark", "brick")}
HAIR = {"black": ("ink", "void", "deep"), "brown": ("wood", "umber", "tan"), "dark": ("dark", "void", "umber"), "blond": ("ochre", "brown", "lamp"),
        "ginger": ("brick", "umber", "coral"), "auburn": ("brown", "umber", "coral"), "grey": ("shade", "soft", "tint"), "white": ("tint", "shade", "white"), "steel": ("soft", "deep", "shade")}
HAIR["black"] = ("ink", "void", "deep")
CX = 22


def bust(o, mood="neutral"):
    c = Canvas(44, 52)
    sk, sh, bl = SKIN[o["skin"]]
    hb, hd, hl = HAIR[o["hair"]]
    hw, top, chin, jaw = o.get("hw", 9.5), o.get("top", 9), o.get("chin", 33), o.get("jaw", 5)
    cx = CX
    if "back" in o:
        o["back"](c, hb, hd, hl)
    # neck
    nw = o.get("neck", 4)
    c.poly([(cx - nw, 28), (cx + nw, 28), (cx + nw + 1, 43), (cx - nw - 1, 43)], sk)
    c.poly([(cx - nw, chin - 2), (cx + nw + 1, chin - 4), (cx + nw + 1, chin + 5), (cx, chin + 3)], sh)
    o["wear"](c, o)
    # ears, head
    ey = 21
    for s in (-1, 1):
        c.ell(cx + s * (hw + .3), ey + 2, 1.8, 2.8, sk if s < 0 else sh)
    head = c.poly([(cx - hw, top + 7), (cx - hw + 2, top), (cx + hw - 2, top), (cx + hw, top + 7), (cx + hw, ey + 5),
                   (cx + jaw, chin + .6), (cx - jaw, chin + .6), (cx - hw, ey + 5)], sk, 2)
    # light from the left: the right cheek and under the brow
    for (x, y) in head:
        edge = max([i for i, j in head if j == y])
        if x >= edge - (2 if y < ey + 5 else 3):
            c.put(x, y, M[sh])
    if o.get("lines"):                                     # an older face
        for x, y in ((cx - 7, ey + 5), (cx + 6, ey + 5), (cx - 5, ey + 8), (cx + 5, ey + 8), (cx - 6, ey + 7), (cx + 6, ey + 7)):
            c.put(x, y, M[sh])
    # blush, freckles, stubble, beard
    if o.get("blush"):
        c.rect(cx - 8, ey + 5, 3, 2, chk(bl, sk), on=[sk]); c.rect(cx + 5, ey + 5, 2, 2, chk(bl, sh), on=[sk, sh])
    if o.get("freckles"):
        for x, y in ((-6, 4), (-4, 5), (-7, 6), (4, 4), (6, 5), (3, 6), (-1, 3), (1, 4)):
            c.put(cx + x, ey + y, M["coral" if o["skin"] == 1 else sh])
    if o.get("beard"):
        b = [(x, y) for (x, y) in head if y >= ey + 6 and (abs(x - cx + .5) > 4.5 or y >= ey + 10 or y == ey + 7)]
        c.fill(b, chk(hb, hd) if o["beard"] == "full" else dots(hd, None) if o["beard"] == "light" else chk(sh, None))
        c.rect(cx - 3, ey + 9, 6, 1, sh)
    # eyes: a lid, an iris with light on the white, a brow in the hair's dark
    smile, tense = mood == "warm", mood == "tense"
    iris = o.get("iris", "umber")
    for s in (-1, 1):
        x0 = cx - 7 if s < 0 else cx + 2
        if smile:
            c.stamp(x0, ey, [".KKK.", "K...K"] if o.get("lash") or True else [], {"K": "void"})
        else:
            rows = [".KKKK", "KWIK."] if s < 0 else ["KKKK.", ".WIKK"]
            rows = ["KKKKK", ".WIK."] if s < 0 else ["KKKKK", ".KIW."]
            c.stamp(x0, ey, rows, {"K": "void", "W": "white", "I": iris})
            if not o.get("lash"):
                c.put(x0 if s < 0 else x0 + 4, ey, M[sh if s < 0 else sk])
            c.put(x0 + 2, ey + 2, M[sh])
        by = ey - 3 - (1 if smile else 0)
        br = o.get("brow", hd)
        inner = x0 + 4 if s < 0 else x0
        for k in range(5):
            x = x0 + k
            dy = 0
            if tense:
                dy = 1 if abs(x - inner) <= 1 else 0
            elif abs(x - inner) >= 4:
                dy = 1
            c.put(x, by + dy, M[br])
            if o.get("thick") and abs(x - inner) < 3:
                c.put(x, by + dy + 1, M[br])
    if o.get("lash"):
        c.put(cx - 8, ey - (0 if smile else 1), M["void"]); c.put(cx + 7, ey - (0 if smile else 1), M["void"])
    # nose
    ny = ey + 6
    c.put(cx, ny - 3, M[sh]); c.put(cx, ny - 2, M[sh]); c.put(cx + 1, ny - 1, M[sh]); c.put(cx - 1, ny, M[sh]); c.put(cx, ny, M[sh]); c.put(cx + 1, ny, M[sh])
    # mouth
    lip = o.get("lips")
    lc = lip or ("umber" if o["skin"] < 4 else "void")
    my = ey + 9
    if smile:
        c.stamp(cx - 4, my - 1, ["L......L", ".LWWWWL.", "..LLLL.."], {"L": lc if lip else ("brick" if o["skin"] < 4 else "void"), "W": "white"})
    elif tense:
        c.stamp(cx - 3, my, [".LLLL.", "L....."] if not lip else [".LLLL.", ".LLLL."], {"L": lc})
    else:
        c.stamp(cx - 3, my, ["LLLLL.", ".PPP.."] if not lip else [".LL.L.", "LLLLLL", ".LLL.."][0 if False else 1:], {"L": lc, "P": sh})
        if lip:
            c.put(cx - 1, my - 1, M[lc]); c.put(cx + 1, my - 1, M[lc])
        else:
            c.put(cx + 2, my - 1, M[lc])
    if "front" in o:
        o["front"](c, hb, hd, hl)
    if "extra" in o:
        o["extra"](c, o, mood)
    c.outline()
    return c


# ------------------------------------------------------------------ clothes
def shoulders(c, col, y=40, slope=5, w=21):
    return c.poly([(CX - w, 53), (CX - w, y + slope), (CX - w + 8, y), (CX + w - 8, y), (CX + w, y + slope), (CX + w, 53)], col)


def shade_right(c, cells, a, b):
    c.fill({q for q in cells if q[0] >= 32}, chk(a, b))
    c.fill({q for q in cells if q[0] >= 38}, b)


def zipper(c, o):                                            # a quarter-zip over a shirt
    s = shoulders(c, "denim"); shade_right(c, s, "denim", "navy")
    c.poly([(15, 37), (29, 37), (27, 45), (22, 52), (17, 45)], "navy")
    c.poly([(17, 38), (27, 38), (22, 47)], "white"); c.poly([(19, 38), (25, 38), (22, 43)], SKIN[o["skin"]][1])
    c.line(22, 47, 22, 51, "sky")


def cardigan(c, o):
    s = shoulders(c, dots("brown", "ochre")); shade_right(c, s, "ochre", "brown")
    c.poly([(16, 39), (28, 39), (22, 52)], "white"); c.poly([(17, 38), (27, 38), (22, 45)], SKIN[o["skin"]][0])
    c.line(16, 40, 21, 51, "brown"); c.line(28, 40, 23, 51, "brown")


def hoodie(c, o):
    s = shoulders(c, "leaf"); shade_right(c, s, "leaf", "leaf_d")
    c.poly([(11, 41), (15, 36), (29, 36), (33, 41), (22, 48)], "leaf_d", 1)
    c.poly([(16, 38), (28, 38), (22, 44)], "deep"); c.poly([(18, 37), (26, 37), (22, 42)], SKIN[o["skin"]][1])
    c.line(19, 45, 19, 50, "white"); c.line(25, 45, 25, 49, "white")


def whiteblazer(c, o):
    s = shoulders(c, "white"); shade_right(c, s, "white", "tint")
    c.poly([(16, 38), (28, 38), (22, 52)], "acc_d"); c.poly([(17, 37), (27, 37), (22, 42)], SKIN[o["skin"]][0])
    c.line(15, 39, 21, 51, "shade"); c.line(29, 39, 23, 51, "shade"); c.line(12, 42, 17, 47, "shade"); c.line(32, 42, 27, 47, "shade")
    c.line(14, 47, 14, 51, "ochre")


def checked(c, o):
    def plaid(x, y):
        a, b = x % 6 < 2, y % 6 < 2
        return "navy" if a and b else ("blue" if (a or b) else "sky") if not (a != b and (x + y) & 1) else "sky"
    shoulders(c, plaid)
    c.poly([(15, 39), (29, 39), (22, 46)], SKIN[o["skin"]][0]); c.poly([(14, 38), (18, 38), (22, 45), (17, 48)], "sky"); c.poly([(30, 38), (26, 38), (22, 45), (27, 48)], "blue")
    c.line(16, 44, 19, 51, "acc"); c.line(28, 44, 25, 51, "acc_d")


def plumknit(c, o):
    s = shoulders(c, dots("rose", "umber")); shade_right(c, s, "umber", "dark")
    c.poly([(15, 39), (29, 39), (22, 49)], "tint"); c.poly([(17, 38), (27, 38), (22, 44)], SKIN[o["skin"]][0])


def saleshirt(c, o):
    s = shoulders(c, "sky"); shade_right(c, s, "sky", "blue")
    c.poly([(16, 38), (28, 38), (22, 46)], SKIN[o["skin"]][0]); c.poly([(14, 38), (18, 37), (22, 45), (17, 49)], "white"); c.poly([(30, 38), (26, 37), (22, 45), (27, 49)], "pale")
    c.line(17, 45, 20, 51, "coral"); c.line(27, 45, 24, 51, "coral"); c.rect(19, 49, 6, 3, "white")


def running(c, o):
    s = shoulders(c, "coral"); shade_right(c, s, "coral", "brick")
    c.poly([(16, 36), (28, 36), (29, 42), (22, 46), (15, 42)], "white"); c.poly([(18, 37), (26, 37), (22, 43)], SKIN[o["skin"]][0])
    c.line(22, 46, 22, 51, "brick"); c.line(9, 41, 6, 51, "white"); c.line(35, 41, 38, 51, "white")


def roll(col, dk):
    def f(c, o):
        s = shoulders(c, col); shade_right(c, s, col, dk)
        c.poly([(16, 34), (28, 34), (29, 41), (15, 41)], col); c.fill({(x, y) for x in range(16, 29) for y in (36, 38, 40)}, dk)
    return f


def suit(c, o):
    s = shoulders(c, "ink"); shade_right(c, s, "ink", "void")
    c.poly([(16, 39), (28, 39), (22, 52)], "white"); c.poly([(17, 38), (27, 38), (22, 44)], SKIN[o["skin"]][0])
    c.line(15, 39, 21, 51, "soft"); c.line(29, 39, 23, 51, "soft")
    for i, x in enumerate(range(16, 29, 2)):
        c.put(x, 40 + [0, 1, 2, 3, 2, 1, 0][i], M["white"])


# ------------------------------------------------------------------ hair
def h_hendrik(c, b, d, l):                                   # short, going silver, swept up
    c.poly([(12, 19), (11.5, 11), (15, 6), (22, 4.5), (30, 5.5), (33, 11), (32, 19), (31, 14), (28, 11), (20, 11.5), (14, 13)], b, 1)
    c.rect(11, 14, 2, 6, "shade"); c.rect(31, 14, 2, 6, "soft")
    for x0, y0, x1, y1 in ((15, 9, 20, 6), (19, 9, 24, 6), (24, 9, 28, 7)): c.line(x0, y0, x1, y1, l)
    c.line(28, 10, 31, 12, d)


def b_curls(c, b, d, l):
    import math
    for i in range(18):
        a = math.pi * (0.92 + 1.16 * i / 17); r = 13
        c.ell(22 + r * math.cos(a), 20 + r * 1.0 * math.sin(a), 4, 4, b if i % 2 else d)
    for x, y in ((9, 27), (8, 31), (11, 34), (35, 27), (36, 31), (33, 34)): c.ell(x, y, 4, 4, b if (x + y) % 2 else d)


def h_mara(c, b, d, l):
    for x, y, r in ((13, 12, 3.6), (17, 9, 3.8), (22, 8, 3.6), (27, 9, 3.8), (31, 12, 3.4)): c.ell(x, y, r, r, b)
    for x, y in ((12, 11), (16, 7), (21, 6), (27, 7), (8, 20), (7, 29)): c.line(x, y, x + 2, y - 1, l)
    for x, y in ((15, 13), (20, 11), (25, 11), (30, 14), (34, 24), (36, 31)): c.line(x, y, x + 2, y, d)


def h_jonas(c, b, d, l):                                     # slept on it
    c.poly([(12, 19), (10, 13), (12, 8), (15, 7), (16, 3), (20, 6), (24, 3), (26, 6), (31, 5), (31, 9), (35, 12), (32, 19), (30, 13), (27, 15), (24, 12), (20, 15), (17, 12), (14, 16)], b)
    for x0, y0, x1, y1 in ((14, 11, 17, 6), (20, 11, 22, 7), (26, 10, 29, 7)): c.line(x0, y0, x1, y1, l)
    for x0, y0, x1, y1 in ((17, 12, 19, 8), (24, 12, 25, 8), (30, 13, 32, 10)): c.line(x0, y0, x1, y1, d)


def h_dana(c, b, d, l):                                      # cropped close
    c.poly([(12, 18), (12, 11), (16, 6.5), (28, 6.5), (32, 11), (32, 18), (30, 13), (26, 11), (18, 11), (14, 13)], dots(l, b), 1)
    c.line(17, 8, 20, 7, "shade"); c.line(16, 9, 18, 8, "shade")


def h_teo(c, b, d, l):
    for x, y, r in ((12, 15, 3), (12, 10, 3.6), (16, 7, 3.8), (21, 5.5, 4), (26, 6, 4), (31, 9, 3.8), (33, 14, 3), (18, 11, 3), (24, 11, 3), (29, 12, 2.6)): c.ell(x, y, r, r, b)
    for x, y in ((11, 9), (15, 5), (20, 3), (25, 4), (30, 7), (17, 10), (23, 9)): c.line(x, y, x + 1, y - 1, l)


def b_ruth(c, b, d, l):
    c.ell(22, 5, 8, 5, b)
    for x in range(15, 30, 3): c.line(x, 2, x + 1, 8, d)


def h_ruth(c, b, d, l):                                      # locs, tied up
    c.poly([(12, 19), (11.5, 12), (15, 7), (29, 7), (32.5, 12), (32, 19), (30, 13), (22, 10.5), (14, 13)], b, 1)
    for i, x in enumerate(range(13, 32, 2)): c.line(x, 13 if i in (0, 9) else 11, 22 + (x - 22) // 2, 6, d if i % 2 else l)
    c.line(16, 7, 28, 7, "acc")


def h_felix(c, b, d, l):                                     # a side part you could file under
    c.poly([(12, 20), (11.5, 11), (14, 6), (24, 4.5), (31, 7), (33, 12), (32, 20), (31, 14), (29, 12), (17, 12), (14, 14)], b, 1)
    c.line(16, 11, 17, 6, d); c.line(18, 9, 27, 7, l); c.line(19, 11, 29, 10, d); c.line(18, 7, 24, 6, l)


def b_lotte(c, b, d, l):                                     # a ponytail over the shoulder
    c.poly([(29, 9), (36, 10), (39, 18), (37, 30), (33, 37), (34, 26), (32, 16)], b, 2); c.line(36, 14, 36, 29, l); c.line(38, 18, 36, 30, d)


def h_lotte(c, b, d, l):
    c.poly([(12, 19), (11.5, 11), (15, 6.5), (24, 5), (31, 8), (33, 14), (32, 19), (30, 13), (22, 10), (14, 13)], b, 1)
    c.line(14, 11, 21, 7, l); c.line(17, 11, 26, 7, l); c.line(26, 11, 31, 11, d); c.line(22, 10, 29, 9, d)


def b_sabine(c, b, d, l):                                    # a bob cut with a ruler
    c.poly([(9, 12), (13, 5), (22, 3), (31, 5), (35, 12), (36, 31), (30, 32), (14, 32), (8, 31)], b, 1); c.line(10, 14, 9, 29, l); c.line(11, 12, 11, 24, l)


def h_sabine(c, b, d, l):
    c.poly([(11, 18), (11, 11), (15, 5), (29, 5), (33, 11), (33, 18)], b); c.rect(11, 16, 3, 13, b); c.rect(31, 16, 3, 13, b)
    c.line(14, 10, 20, 8, l); c.line(13, 12, 23, 9, l)
    for x in range(14, 31, 3): c.line(x, 13, x, 17, d)


def b_rook(c, b, d, l):
    c.poly([(10, 14), (13, 5), (23, 2), (32, 5), (35, 14), (34, 26), (30, 28), (14, 28), (9, 25)], b, 2)


def h_rook(c, b, d, l):
    c.poly([(11, 22), (10, 12), (15, 4), (26, 2.5), (33, 8), (34, 22), (31, 14), (24, 9), (15, 13), (13, 18)], b, 1)
    c.line(14, 9, 24, 5, l); c.line(13, 12, 20, 8, l); c.line(25, 8, 31, 12, d); c.line(24, 5, 31, 8, d)


# ------------------------------------------------------------------ things they wear
def glasses(col, y=20, fill=None):
    def f(c, o, mood):
        for x0 in (13, 23):
            for x in range(x0, x0 + 8): c.put(x, y, M[col]); c.put(x, y + 5, M[col])
            for j in range(1, 5): c.put(x0 - 0, y + j, M[col]); c.put(x0 + 7, y + j, M[col])
        c.put(21, y + 1, M[col]); c.put(22, y + 1, M[col]); c.put(12, y + 1, M[col]); c.put(31, y + 1, M[col])
        for x0 in (14, 24): c.put(x0, y + 4, M["pale"]); c.put(x0 + 1, y + 3 if mood == "warm" else y + 4, M["pale"])
    return f


def x_mara(c, o, m):
    for x in (11, 32): c.ell(x + .5, 29, 1.8, 2.2, "acc"); c.put(x, 29, M["white"])


def x_jonas(c, o, m):                                        # taped-up headphones round the neck
    c.line(12, 38, 17, 42, "ink"); c.line(32, 38, 27, 42, "ink"); c.rect(9, 36, 5, 7, "ink"); c.rect(30, 36, 5, 7, "ink"); c.rect(10, 38, 3, 2, "lamp"); c.rect(31, 37, 1, 4, "soft")


def x_dana(c, o, m):
    c.put(12, 26, M["lamp"]); c.put(31, 26, M["lamp"]); c.put(12, 27, M["ochre"]); c.put(31, 27, M["ochre"])


def x_ruth(c, o, m):                                         # reading glasses low on the nose, on a chain
    y = 24
    for x0 in (14, 23):
        c.line(x0, y, x0 + 6, y, "ochre"); c.put(x0, y + 1, M["ochre"]); c.put(x0 + 6, y + 1, M["ochre"]); c.line(x0 + 1, y + 2, x0 + 5, y + 2, "ochre")
    c.put(21, y, M["ochre"]); c.put(22, y, M["ochre"])
    for i in range(7): c.put(11 - (i % 2), 26 + i * 2, M["lamp"]); c.put(32 + (i % 2), 26 + i * 2, M["lamp"])


def x_lotte(c, o, m):
    c.rect(28, 8, 3, 3, "acc"); c.put(12, 27, M["white"]); c.put(12, 28, M["white"])   # hair tie, an earbud always in


def x_rook(c, o, m):
    c.put(12, 27, M["white"]); c.put(31, 27, M["white"])


def x_teo(c, o, m):
    glasses("void")(c, o, m)


def x_hendrik(c, o, m):                                      # a watch, a mug: the mug is up when he's pleased
    if m == "warm":
        c.rect(33, 38, 8, 9, "white"); c.rect(33, 38, 8, 1, "umber"); c.rect(35, 41, 4, 1, "acc"); c.rect(35, 43, 3, 1, "acc"); c.rect(41, 40, 2, 5, "white"); c.put(41, 42, None); c.put(41, 43, None)
        c.poly([(31, 43), (35, 42), (36, 49), (32, 52)], "skin1")


CAST = {
    "hendrik": dict(skin=1, hair="steel", wear=zipper, front=h_hendrik, extra=x_hendrik, beard="light", thick=True, jaw=6.5, hw=10, neck=5, lines=True, iris="blue"),
    "mara": dict(skin=1, hair="auburn", wear=cardigan, back=b_curls, front=h_mara, extra=x_mara, freckles=True, blush=True, lash=True, lips="coral", jaw=4, iris="leaf_d"),
    "jonas": dict(skin=1, hair="brown", wear=hoodie, front=h_jonas, extra=x_jonas, beard="full", thick=True, jaw=5.5, neck=5),
    "dana": dict(skin=5, hair="black", wear=whiteblazer, front=h_dana, extra=x_dana, lash=True, lips="brick", jaw=5, iris="wood", brow="void"),
    "teo": dict(skin=2, hair="black", wear=checked, front=h_teo, extra=x_teo, jaw=5, chin=32),
    "ruth": dict(skin=4, hair="grey", wear=plumknit, back=b_ruth, front=h_ruth, extra=x_ruth, lash=True, lips="brick", lines=True, jaw=5.5, hw=10, brow="soft"),
    "felix": dict(skin=1, hair="ginger", wear=saleshirt, front=h_felix, blush=True, jaw=6, neck=5, chin=34, freckles=True, iris="leaf_d"),
    "lotte": dict(skin=1, hair="blond", wear=running, back=b_lotte, front=h_lotte, extra=x_lotte, blush=True, lash=True, lips="rose", jaw=4.5, iris="blue"),
    "sabine": dict(skin=1, hair="black", wear=roll("shade", "soft"), back=b_sabine, front=h_sabine, extra=glasses("brick"), lash=True, lips="brick", jaw=4),
    "annelies": dict(skin=1, hair="white", wear=suit, back=b_rook, front=h_rook, extra=x_rook, lash=True, lips="brick", lines=True, jaw=4.5, iris="blue", brow="soft"),
}


# ------------------------------------------------------------------ the feed's people: better light than anyone has
def long_hair(c, b, d, l):
    c.poly([(10, 14), (14, 5), (22, 3), (30, 5), (34, 14), (37, 42), (30, 47), (14, 47), (7, 42)], b, 1); c.line(11, 16, 10, 38, l); c.line(13, 20, 12, 40, l); c.line(33, 18, 35, 40, d)


def centre(c, b, d, l):
    c.poly([(11, 21), (11, 11), (16, 5), (22, 5), (22, 9), (15, 15)], b); c.poly([(33, 21), (33, 11), (28, 5), (22, 5), (22, 9), (29, 15)], b); c.line(13, 13, 18, 7, l); c.line(26, 7, 30, 12, l); c.line(22, 5, 22, 9, d)


def bun(c, b, d, l):
    c.ell(22, 3.5, 5.5, 3.6, b); c.line(19, 2, 23, 1, l)


def slick(c, b, d, l):
    c.poly([(12, 19), (11.5, 11), (16, 6), (28, 6), (32.5, 11), (32, 19), (30, 13), (22, 10), (14, 13)], b, 1); c.line(16, 9, 21, 7, l); c.line(24, 7, 28, 9, d)


def fringe_long(c, b, d, l):
    c.poly([(11, 20), (11, 11), (15, 5), (29, 5), (33, 11), (33, 20), (30, 15), (24, 12), (17, 15)], b); c.line(14, 10, 20, 7, l); c.line(16, 12, 24, 8, l)


def fade(c, b, d, l):
    c.poly([(12, 13), (13, 7), (18, 4), (28, 4), (32, 8), (32, 13), (28, 10.5), (16, 10.5)], b, 1); c.rect(12, 12, 1, 6, chk(d, None)); c.rect(31, 12, 1, 6, chk(d, None)); c.line(17, 7, 23, 5, l)


def curtain(c, b, d, l):
    c.poly([(12, 21), (10.5, 12), (14, 5), (22, 4), (30, 5), (33.5, 12), (32, 21), (29, 14), (22, 8), (15, 14)], b, 1); c.line(13, 12, 18, 7, l); c.line(26, 7, 31, 12, l)


def x_a(c, o, m):
    for x in (11, 32): c.ell(x + .5, 30, 2, 2.6, "lamp"); c.put(x, 30, None if False else M["ochre"])
    for i, x in enumerate(range(17, 28, 2)): c.put(x, 42 + (0, 1, 2, 2, 1, 0)[i], M["lamp"])


def x_b(c, o, m):
    c.rect(35, 18, 8, 17, "void"); c.rect(36, 19, 6, 1, "soft"); c.poly([(33, 30), (40, 29), (42, 37), (40, 52), (33, 52)], SKIN[o["skin"]][0]); c.line(41, 36, 40, 51, SKIN[o["skin"]][1])


def x_c(c, o, m):
    c.stamp(14, 8, ["KKKKKKKKKKKKKKKK", "KBBBBBK..KBBBBBK", ".KKKKK....KKKKK."], {"K": "void", "B": "blue"}); c.line(12, 27, 12, 31, "lamp"); c.line(32, 27, 32, 31, "lamp")


def x_d(c, o, m):
    c.poly([(17, 39), (27, 39), (26, 51), (18, 51)], "white"); c.rect(18, 40, 8, 2, "leaf"); c.poly([(12, 45), (18, 43), (18, 51), (12, 52)], SKIN[o["skin"]][0]); c.poly([(32, 45), (26, 43), (26, 51), (32, 52)], SKIN[o["skin"]][1])


FEED = {
    "a": dict(skin=2, hair="dark", wear=roll("ink", "void"), back=long_hair, front=centre, extra=x_a, lash=True, lips="brick", jaw=3.6),
    "b": dict(skin=1, hair="brown", wear=zipper, front=slick, extra=x_b, beard="light", thick=True, jaw=6.5, hw=10, neck=5),
    "c": dict(skin=4, hair="black", wear=whiteblazer, back=bun, front=slick, extra=x_c, lash=True, lips="rose", jaw=3.6),
    "d": dict(skin=1, hair="blond", wear=roll("tint", "shade"), back=long_hair, front=fringe_long, extra=x_d, lash=True, blush=True, lips="rose", jaw=3.8),
    "e": dict(skin=5, hair="black", wear=roll("ochre", "brown"), front=fade, thick=True, jaw=6, hw=10, neck=5, brow="void"),
    "f": dict(skin=1, hair="blond", wear=saleshirt, front=curtain, jaw=5.5, neck=5, iris="blue"),
}


def head(big):
    c = Canvas(24, 24)
    for y in range(24):
        for x in range(24):
            v = big.get(x + 10, y + 10)
            c.put(x, y, v if v is not None else M["acc_l"])
    return c


if __name__ == "__main__":
    for n, o in CAST.items():
        for m in ("neutral", "warm", "tense"):
            b = bust(o, m)
            b.save(f"face_{n}" + ("" if m == "neutral" else "_" + m))
            if m == "neutral":
                head(b).save(f"head_{n}")
    for n, o in FEED.items():
        bust(o, "warm" if n in "ad" else "neutral").save(f"clip_person_{n}")
    print("people:", len(CAST) * 4 + len(FEED), "sprites")
