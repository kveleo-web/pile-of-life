#!/usr/bin/env python3
"""The people (M2-03), in ink. 88x100 busts, face on, looking straight at whoever is looking.
Three states: neutral, warm (the mouth smiles, the eyes don't join in) and tense (white all round
the iris). Names, pronouns and roles are in data/people.json."""
from ink import Ink, M, curve

W, H, X = 88, 100, 44


def proportion(x, y):
    """The parts are drawn on a narrow head and a long neck; this sets the final proportions:
    a head 1.4 times as tall as it is wide, and the shoulders brought up under the jaw."""
    if y <= 74: x = X + (x - X) * 1.13
    if y > 70: y -= 6 * min(1, (y - 70) / 6) * min(1, max(0, 100 - y) / 14)
    return x, y


EYES = {
    "f": ["...KKKKK...", ".KKKKKKKKK.", "KKKWKKKWWKK", "KKWWKWKKWWK", "K.WWKKKKWW.", "..WWKKKKW..", "...WWKKW...", "...KKKKK..."],
    "m": ["..KKKKKKK..", "KKKKKKKKKKK", "K.WWKKKWWWK", "..WWKWKWW..", "..WWKKKWW..", "...KKKKK..."],
    "old": [".KKKKKKKK..", "K..KKKKKKKK", ".KKKKKKKKKK", "..WWKWKWWK.", "..WWKKKWW..", "...KKKKKK..", "K..........", ".KKK..KK..."],
    "ft": ["..KKKKKKK..", "KKKKWWWWKKK", "KKWWWWWWWKK", "K.WWWKKWWW.", "..WWWKKWWW.", "..WWWWWWW..", "...WWWWW...", "...KKKKK..."],
    "mt": [".KKKKKKKKK.", "KKWWWWWWWKK", "K.WWWKKWWWK", "..WWWKKWWW.", "..WWWWWWW..", "...KKKKKK.."],
    "oldt": [".KKKKKKKK..", "K..KKKKKKKK", ".KKWWWWWWKK", "..WWWKKWWW.", "..WWWKKWWW.", "..WWWWWWW..", "K..KKKKKK..", ".KKK..KK..."],
}


def bust(o, mood="neutral"):
    c = Ink(W, H); c.warp = proportion
    sk = o.get("skin", "P")
    hw, jaw, chin = o.get("hw", 17), o.get("jaw", 9), o.get("chin", 67)
    ey = 42
    if "back" in o: o["back"](c)
    nw = o.get("neck", 7) + 1.5
    neck = c.poly([(X - nw, 58), (X + nw, 58), (X + nw + 1, 82), (X + nw + 8, 88), (X, 99), (X - nw - 8, 88), (X - nw - 1, 82)], sk)
    c.path([(X - nw, 60), (X - nw - .5, 76), (X - nw - 4, 84), (X - nw - 11, 88)]); c.path([(X + nw, 60), (X + nw + .5, 76), (X + nw + 4, 84), (X + nw + 11, 88)])
    o["wear"](c, sk)
    # the head: skin, then only the contour that a pen would draw
    f = [(X - hw, 30), (X - hw + 5, 17), (X, 12), (X + hw - 5, 17), (X + hw, 30), (X + hw - .5, 45), (X + hw - 4, 56), (X + jaw, chin - 5), (X + 3, chin), (X - 3, chin),
         (X - jaw, chin - 5), (X - hw + 4, 56), (X - hw + .5, 45)]
    # the shadow under the jaw is black, hard-edged
    c.poly([(X - nw + 1, chin - 6), (X + nw + 1, chin - 8), (X + nw + 1, chin + 9), (X + 2, chin + 5), (X - nw + 1, chin + 2)], "K", on=[sk])
    if o.get("ears", True):
        for s in (-1, 1):
            e = [(X + s * (hw - 1), 41), (X + s * (hw + 3.5), 40), (X + s * (hw + 3.5), 47), (X + s * (hw + .5), 53), (X + s * (hw - 1), 51)]
            c.mass(e, sk, line="K"); c.path([(X + s * (hw + 1), 43), (X + s * (hw + 2), 46), (X + s * (hw + 0), 49)])
    head = c.poly(curve(f, True), sk)
    c.path(curve(f, True)[2 * 14:] + curve(f, True)[:14], sharp=True)
    # light from the left and nowhere else: screentone down the right side
    side = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in c.w_(curve([(X + hw + 2, 24), (X + hw - 4, 34), (X + hw - 3, 44), (X + hw - 7, 52), (X + 5, chin - 3), (X + 1, chin + 3), (X + 20, chin + 3)], True))], fill=255)) & head
    c.tone(side, "K", "chk" if o.get("hard") else "grid", on=[sk])
    if o.get("beard"):
        b = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in c.w_([(X - hw, 46), (X - hw + 4, 52), (X - 7, 54), (X - 6, 51.5), (X + 6, 51.5), (X + 7, 54), (X + hw - 4, 52), (X + hw, 46), (X + hw, 70), (X - hw, 70)])], fill=255)) & head
        b -= {(x, y) for x in range(X - (10 if mood == "warm" else 6), X + (10 if mood == "warm" else 6)) for y in range(55, 61)}
        if o["beard"] == "full": c.fill(b, "K"); c.tone(b, o.get("hi", "T"), "diag", on=["K"])
        else: c.tone(b, "K", "dot", on=[sk])
    tense, warm = mood == "tense", mood == "warm"
    # eyes
    kind = o.get("eye", "m") + ("t" if tense else "")
    rows = EYES[kind]
    if warm: rows = rows[:-2] + [rows[-1]]
    gap = o.get("gap", 5)
    for s in (-1, 1):
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                if ch != ".":
                    x = X - gap - 11 + i if s < 0 else X + gap + 10 - i
                    c.put(x, ey - 2 + j, M["K" if ch == "K" else "P"])
        # both glints on the same side
    # brows
    bw, by = o.get("brow", 2.4), ey - o.get("browy", 7)
    for s in (-1, 1):
        inn, mid, out = (X + s * (gap - .5), by + (3 if tense else 1)), (X + s * (gap + 6), by - (0 if tense else 1.5)), (X + s * (gap + 12.5), by + (0 if tense else 1.5))
        c.lock([inn, mid, out], bw, o.get("browc", "K")); c.path([inn, mid, out], o.get("browc", "K"))
    # nose: one side in shadow
    ny = 52
    c.path([(X + 2, 45), (X + 2, 48), (X + 4, ny - 1)], "K", sharp=True)
    c.fill({(X + 3, 48), (X + 4, 50), (X + 4, 51), (X + 5, 52), (X + 3, 49), (X + 5, 51)}, "K")
    c.stamp(X - 4, ny, ["K......K", ".KK..KK."], {"K": "K"})
    # mouth
    my, lip = 58, o.get("lips")
    if warm:
        # one unbroken band of teeth, held a little too long
        c.stamp(X - 9, my - 2, ["KK..............KK", ".KKKKKKKKKKKKKKKK.", "..KPPPPPPPPPPPPK..", "...KKPPPPPPPPKK...", ".....KKKKKKKK....."], {"K": "K", "P": "P"})
        if lip: c.stamp(X - 5, my + 3, ["AAAAAAAAAA", ".AAAAAAAA."], {"A": lip})
    elif tense:
        c.path([(X - 6, my + 1), (X, my), (X + 6, my + 1)], w=1)
        c.stamp(X - 7, my + 1, ["K............K"], {"K": "K"})
        if lip: c.stamp(X - 4, my + 1, ["AAAAAAAA"], {"A": lip})
    else:
        if lip:
            c.stamp(X - 6, my - 2, ["...AAA.AAA..", ".AAAAAAAAAA.", "KKKKKKKKKKKK", "..AAAAAAAA..", "...AAPPAA..."], {"A": lip, "K": "K", "P": "P"})
        else:
            c.path([(X - 7, my), (X - 2, my + .4), (X + 6, my)]); c.stamp(X - 3, my + 3, ["KKKKK"], {"K": "K"})
    if o.get("lines"):                                  # older: folds, nothing kind about them
        for s in (-1, 1):
            c.path([(X + s * 6, 53), (X + s * 9, 57), (X + s * 10, 61)]); c.path([(X + s * 7, 50), (X + s * 11, 50.5), (X + s * 14, 49)])
    if "front" in o: o["front"](c)
    if "extra" in o: o["extra"](c, mood)
    return c


# ------------------------------------------------------------------ clothes
def shoulders(c, col, w=40, y=84):
    pts = [(X - w, 100), (X - w + 2, y + 9), (X - w + 14, y + 2), (X - 11, y - 3), (X + 11, y - 3), (X + w - 14, y + 2), (X + w - 2, y + 9), (X + w, 100)]
    p = [pts[0]] + curve(pts[1:-1]) + [pts[-1]]
    cells = c.poly(p, col); c.path(p, "K", sharp=True)
    return cells


def vneck(c, sk, d=97, w=9):
    c.poly([(X - w, 78), (X + w, 78), (X, d)], sk); c.path([(X - w, 80), (X, d)], sharp=True); c.path([(X + w, 80), (X, d)], sharp=True)


def folds(c, col, *ls):
    for l in ls: c.path(l, col)


def w_zip(c, sk):
    shoulders(c, "K"); c.poly([(X - 13, 78), (X + 13, 78), (X + 11, 90), (X + 1, 99), (X - 1, 99), (X - 11, 90)], "K")
    c.poly([(X - 9, 79), (X + 9, 79), (X, 93)], "P"); c.poly([(X - 6, 78), (X + 6, 78), (X, 87)], sk); c.path([(X - 6, 79), (X, 87), (X + 6, 79)], sharp=True)
    c.path([(X - 12, 80), (X - 10, 90), (X, 99)], "P"); c.path([(X + 12, 80), (X + 10, 90), (X, 99)], "P")
    folds(c, "P", [(12, 92), (15, 96), (16, 99)], [(74, 91), (72, 95), (72, 99)], [(24, 90), (27, 95)])


def w_cardigan(c, sk):
    s = shoulders(c, "P"); c.tone(s, "K", "grid", on=["P"]); vneck(c, sk, 99, 10)
    c.lock([(X - 11, 79), (X - 8, 90), (X, 101)], 5, "P"); c.path([(X - 14, 82), (X - 10, 92), (X - 3, 99)]); c.lock([(X + 11, 79), (X + 8, 90), (X, 101)], 5, "P"); c.path([(X + 14, 82), (X + 10, 92), (X + 3, 99)])
    c.path([(X - 4, 84), (X, 88), (X + 4, 84)])


def w_hoodie(c, sk):
    shoulders(c, "K"); c.mass([(X - 20, 84), (X - 13, 74), (X, 82), (X + 13, 74), (X + 20, 84), (X + 8, 95), (X - 8, 95)], "K"); c.path([(X - 20, 84), (X - 9, 95), (X + 9, 95), (X + 20, 84)], "P")
    c.poly([(X - 7, 78), (X + 7, 78), (X, 90)], sk); c.path([(X - 5, 94), (X - 6, 99)], "P", 1); c.path([(X + 6, 94), (X + 6, 99)], "P", 1)
    folds(c, "P", [(13, 91), (17, 96)], [(72, 90), (70, 97)])


def w_blazer(c, sk):
    s = shoulders(c, "P"); c.tone({q for q in s if q[0] > 62}, "K", "grid", on=["P"])
    c.poly([(X - 11, 79), (X + 11, 79), (X, 101)], "K"); c.poly([(X - 7, 78), (X + 7, 78), (X, 88)], sk)
    for q in (-1, 1):
        c.poly([(X + q * 11, 79), (X + q * 19, 85), (X + q * 14, 90), (X + q * 17, 93), (X, 101)], "P"); c.path([(X + q * 11, 79), (X + q * 19, 85), (X + q * 14, 90), (X + q * 17, 93), (X, 101)], sharp=True); c.path([(X + q * 11, 79), (X, 101)], sharp=True)


def w_shirt(c, sk, col="B", check=True):
    s = shoulders(c, col)
    if check: c.fill([q for q in s if q[0] % 8 == 0 or q[1] % 8 == 4], "K")
    c.poly([(X - 7, 78), (X + 7, 78), (X, 90)], sk)
    for q in (-1, 1): c.mass([(X + q * 8, 77), (X + q * 16, 86), (X + q * 9, 94), (X, 88)], "P" if not check else col, sharp=True, line="K")
    c.path([(X, 89), (X, 99)], sharp=True)


def w_plum(c, sk):
    shoulders(c, "K"); c.mass([(X - 12, 78), (X + 12, 78), (X + 9, 91), (X, 96), (X - 9, 91)], "P", line="K"); c.poly([(X - 7, 77), (X + 7, 77), (X, 89)], sk); c.path([(X - 7, 79), (X, 89), (X + 7, 79)], sharp=True)
    folds(c, "P", [(14, 92), (18, 98)], [(74, 92), (70, 98)], [(26, 90), (30, 97)], [(62, 90), (58, 97)])


def w_sales(c, sk):
    w_shirt(c, sk, "P", False)
    c.path([(X - 14, 86), (X - 6, 99)], "A", 2); c.path([(X + 14, 86), (X + 6, 99)], "A", 2)


def w_run(c, sk):
    s = shoulders(c, "A"); c.mass([(X - 13, 76), (X + 13, 76), (X + 12, 90), (X, 94), (X - 12, 90)], "P", line="K"); c.poly([(X - 7, 76), (X + 7, 76), (X, 86)], sk); c.path([(X - 7, 78), (X, 87), (X + 7, 78)], sharp=True); c.path([(X, 87), (X, 99)], sharp=True)
    c.path([(17, 86), (12, 99)], "P", 2); c.path([(71, 86), (76, 99)], "P", 2); c.tone({q for q in s if q[0] > 66}, "K", "chk", on=["A"])


def roll(col, ln):
    def f(c, sk):
        shoulders(c, col); c.mass([(X - 11, 72), (X + 11, 72), (X + 13, 85), (X, 88), (X - 13, 85)], col, line="K" if col != "K" else None)
        for y in (76, 80, 84): c.path([(X - 10, y - 1), (X, y + 2), (X + 10, y - 1)], ln)
        folds(c, ln, [(14, 92), (18, 98)], [(74, 92), (70, 98)])
    return f


def w_suit(c, sk):
    shoulders(c, "K"); c.poly([(X - 9, 79), (X + 9, 79), (X, 97)], "P"); c.poly([(X - 6, 78), (X + 6, 78), (X, 88)], sk); c.path([(X - 6, 79), (X, 88), (X + 6, 79)], sharp=True)
    for q in (-1, 1): c.path([(X + q * 11, 80), (X + q * 18, 87), (X + q * 13, 90), (X + q * 1, 99)], "P", sharp=True)


# ------------------------------------------------------------------ hair
def strands(c, col, *ls):
    for l in ls: c.path(l, col)


def h_hendrik(c):                                           # silver, short, combed like a decision
    c.mass([(25, 41), (24, 28), (28, 15), (40, 7), (54, 8), (63, 17), (64, 30), (62, 41), (60, 30), (56, 22), (44, 20), (32, 24), (28, 32)], "T", line="K")
    strands(c, "K", [(30, 22), (38, 13), (52, 10)], [(34, 22), (43, 15), (57, 14)], [(40, 20), (48, 17), (60, 21)], [(27, 28), (28, 21), (33, 14)])
    strands(c, "P", [(33, 17), (41, 11), (49, 10)], [(37, 19), (45, 14), (53, 13)])
    c.tone({(x, y) for x in range(20, 27) for y in range(28, 42)} | {(x, y) for x in range(62, 69) for y in range(28, 42)}, "K", "chk", on=["T"])


def b_mara(c):
    import math
    for i in range(17):
        a = math.pi * (0.80 + 1.40 * i / 16); c.ell(44 + 25 * math.cos(a), 38 + 27 * math.sin(a), 8, 8, "K")
    c.poly([(20, 40), (68, 40), (72, 74), (16, 74)], "K")
    for x, y in ((16, 60), (19, 72), (71, 60), (68, 72), (14, 50), (73, 49)): c.ell(x, y, 7, 7, "K")
    curls(c, [(15, 30), (12, 44), (13, 58), (18, 70), (22, 20), (70, 28), (74, 42), (73, 57), (68, 70), (24, 78), (64, 78)])


def curls(c, ps, col="A"):
    for x, y in ps:
        c.path([(x - 4, y + 1), (x - 2, y - 3), (x + 2, y - 3), (x + 4, y), (x + 2, y + 3), (x - 1, y + 2)], col)


def h_mara(c):
    for x, y, r in ((29, 22, 7), (36, 15, 7.5), (45, 13, 7.5), (54, 16, 7.5), (60, 24, 6.5), (26, 31, 4), (62, 32, 4)): c.ell(x, y, r, r, "K")
    curls(c, [(29, 21), (37, 13), (47, 11), (56, 16), (61, 26)])


def h_jonas(c):
    c.mass([(26, 40), (22, 30), (26, 18), (22, 13), (32, 11), (33, 4), (42, 9), (51, 3), (53, 9), (63, 8), (61, 15), (68, 21), (64, 29), (62, 41), (59, 31), (55, 34), (53, 25), (46, 33), (42, 25), (35, 33), (33, 26), (28, 32)], "K", sharp=True)
    strands(c, "T", [(29, 24), (31, 17), (36, 12)], [(37, 25), (40, 17), (45, 11)], [(48, 25), (52, 17), (57, 13)], [(58, 26), (61, 21)], [(33, 22), (36, 16)])


def h_dana(c):                                              # cropped to the skull
    c.mass([(26, 40), (25, 27), (30, 15), (44, 9), (58, 15), (63, 27), (62, 40), (60, 29), (55, 22), (44, 20), (33, 22), (28, 29)], "K"); c.path([(30, 21), (36, 15), (44, 13)], "T"); c.path([(33, 20), (38, 17)], "T")


def h_teo(c):
    for x, y, r in ((26, 33, 5), (25, 24, 6.5), (29, 15, 7), (37, 9, 7.5), (47, 8, 8), (57, 13, 7.5), (63, 22, 6.5), (62, 32, 5), (35, 21, 5), (44, 20, 5.5), (53, 21, 5)): c.ell(x, y, r, r, "K")
    curls(c, [(27, 22), (33, 12), (43, 7), (54, 11), (62, 21), (39, 19), (50, 19)], "P")


def b_ruth(c):
    c.mass([(28, 16), (26, 5), (36, 0), (52, 0), (62, 5), (60, 16), (44, 22)], "T", line="K")
    for x in range(30, 60, 5): c.path([(x, 1), (x + (44 - x) * .15, 9), (x + (44 - x) * .3, 17)])


def h_ruth(c):
    c.mass([(26, 40), (25, 28), (29, 17), (44, 12), (59, 17), (63, 28), (62, 40), (59, 28), (44, 21), (29, 28)], "T", line="K")
    for i, x in enumerate(range(27, 64, 4)): c.path([(x, 29 - 6 * (1 - abs(x - 45) / 18)), (44 + (x - 44) * .75, 17)])
    c.path([(29, 17), (44, 12.5), (59, 17)], "A", 3)


def h_felix(c):                                             # the parting is load-bearing
    c.mass([(26, 40), (24, 27), (27, 15), (33, 10), (48, 6), (62, 14), (65, 28), (62, 40), (60, 28), (55, 23), (36, 24), (31, 21), (28, 30)], "A", line="K")
    strands(c, "K", [(34, 11), (33, 17), (32, 21)], [(37, 21), (47, 13), (60, 17)], [(40, 23), (50, 17), (62, 24)], [(36, 15), (44, 9), (54, 10)]); c.path([(38, 17), (46, 11), (55, 12)], "P")


def b_lotte(c):
    c.mass([(58, 14), (72, 16), (79, 32), (77, 54), (68, 76), (64, 72), (69, 56), (66, 36)], "P", line="K")
    strands(c, "K", [(64, 20), (73, 34), (72, 54)], [(68, 20), (76, 36), (73, 60)], [(66, 30), (70, 44), (69, 62)])


def h_lotte(c):
    c.mass([(26, 41), (24, 27), (29, 14), (44, 8), (59, 14), (64, 28), (62, 41), (60, 30), (53, 22), (42, 19), (33, 25), (28, 32)], "P", line="K")
    strands(c, "K", [(28, 27), (34, 17), (48, 13)], [(33, 24), (42, 16), (58, 17)], [(43, 19), (52, 17), (62, 24)], [(52, 22), (58, 22), (63, 31)]); c.path([(60, 12), (63, 17), (63, 22)], "A", 2); c.path([(61, 12), (64, 17), (64, 22)], "A", 2)


def b_sabine(c):
    c.mass([(20, 66), (18, 40), (21, 18), (34, 5), (54, 5), (67, 18), (70, 40), (68, 66), (58, 68), (30, 68)], "K", sharp=True); strands(c, "P", [(22, 26), (21, 44), (23, 62)], [(66, 26), (67, 44), (65, 62)])


def h_sabine(c):                                            # the fringe is level. it has been checked
    c.poly([(23, 60), (22, 26), (30, 9), (44, 5), (58, 9), (66, 26), (65, 60), (61, 60), (60, 33), (28, 33), (27, 60)], "K")
    strands(c, "P", [(29, 20), (36, 12), (48, 10)], [(31, 24), (38, 16), (51, 14)])
    for x in range(30, 60, 5): c.path([(x, 27), (x, 32)], "T", sharp=True)


def b_rook(c):
    c.mass([(20, 52), (19, 28), (28, 9), (44, 3), (60, 9), (69, 28), (68, 52), (60, 58), (28, 58)], "P", line="K"); strands(c, "K", [(22, 30), (21, 42), (25, 54)], [(66, 28), (66, 42), (63, 54)])


def h_rook(c):
    c.mass([(24, 50), (21, 30), (27, 13), (42, 4), (58, 8), (67, 24), (65, 50), (61, 34), (55, 24), (47, 15), (38, 23), (29, 28), (27, 38)], "P", line="K")
    strands(c, "K", [(25, 30), (31, 17), (45, 9)], [(29, 26), (37, 17), (47, 13)], [(49, 13), (59, 20), (64, 34)], [(50, 8), (60, 15), (65, 28)], [(24, 36), (25, 43)])


# ------------------------------------------------------------------ what they carry
def specs(col, thick=False, y=39, rx=8.5, ry=6):
    def f(c, mood):
        for s in (-1, 1):
            cx = X + s * 9.5
            p = [(cx - rx, y), (cx - rx + 1, y + ry * 1.6), (cx, y + ry * 2), (cx + rx - 1, y + ry * 1.6), (cx + rx, y), (cx, y - 1)]
            q = curve(p, True); c.path(q + [q[0]], col, sharp=True)
            if thick: c.path([(a, b + 1) for a, b in curve([p[0], p[5], p[4]])], col, sharp=True)
            c.path([(cx + s * rx, y + 2), (X + s * 19, y + 1)], col, sharp=True)
            if mood == "tense": c.path([(cx - 5, y + 9), (cx + 4, y + 1)], "P", 2, sharp=True)
        c.path([(X - 1.5, y + 3), (X, y + 2), (X + 1.5, y + 3)], col)
    return f


def x_ruth(c, m):
    specs("K", y=45, rx=7, ry=3)(c, "")
    for s in (-1, 1):
        for i in range(12): c.put(int(X + s * (20 + i % 2)), 48 + i * 3, M["K"])


def x_jonas(c, m):
    for s in (-1, 1): c.mass([(X + s * 14, 74), (X + s * 24, 72), (X + s * 25, 88), (X + s * 15, 90)], "K", line="P"); c.path([(X + s * 17, 78), (X + s * 23, 77)], "A", 3)


def x_mara(c, m):
    for s in (-1, 1): c.ell(X + s * 20, 58, 3, 4, "P"); c.path([(X + s * 20, 54), (X + s * 23, 58), (X + s * 20, 62), (X + s * 17, 58), (X + s * 20, 54)], "K")
    for x, y in ((-12, 51), (-9, 53), (-13, 54), (8, 53), (11, 51), (12, 54), (-6, 50), (6, 50)): c.put(X + x, y, M["K"])


def x_dana(c, m):
    for s in (-1, 1): c.ell(X + s * 20.5, 55, 2, 2, "P"); c.path([(X + s * 9, 80), (X + s * 9, 80)], "P")


def x_rook(c, m):
    for i in range(9): x = X - 12 + i * 3; c.ell(x + .5, 84 + 5 * (1 - abs(i - 4) / 4) + .5, 1.6, 1.6, "P")
    for s in (-1, 1): c.ell(X + s * 20, 55, 2, 2, "P")


def x_felix(c, m):
    for x, y in ((-12, 51), (-9, 52), (-11, 54), (9, 52), (12, 51), (7, 54)): c.put(X + x, y, M["A"])


CAST = {
    "hendrik": dict(wear=w_zip, front=h_hendrik, beard="light", hw=18, jaw=12, chin=69, neck=9, lines=True, brow=3, browy=6),
    "mara": dict(wear=w_cardigan, back=b_mara, front=h_mara, extra=x_mara, eye="f", lips="A", jaw=8, neck=6, brow=1.6, ears=False),
    "jonas": dict(wear=w_hoodie, front=h_jonas, extra=x_jonas, beard="full", hw=17.5, jaw=11, neck=9, brow=3.4, browy=6),
    "dana": dict(skin="T", wear=w_blazer, front=h_dana, extra=x_dana, eye="f", lips="A", jaw=9, neck=6, brow=2.2),
    "teo": dict(wear=w_shirt, front=h_teo, extra=specs("K", True), jaw=9, neck=7, brow=2.6, browy=8, hw=16.5, hard=True),
    "ruth": dict(skin="T", wear=w_plum, back=b_ruth, front=h_ruth, extra=x_ruth, eye="old", lips="A", jaw=10, lines=True, brow=1.8, browy=9),
    "felix": dict(wear=w_sales, front=h_felix, extra=x_felix, hw=17.5, jaw=11, chin=69, neck=9, brow=2.2, browy=8),
    "lotte": dict(wear=w_run, back=b_lotte, front=h_lotte, eye="f", lips="A", jaw=8, neck=6, brow=1.6),
    "sabine": dict(wear=roll("P", "K"), back=b_sabine, front=h_sabine, extra=specs("A", True), eye="f", lips="A", jaw=7, neck=6, brow=1, ears=False),
    "annelies": dict(wear=w_suit, back=b_rook, front=h_rook, extra=x_rook, eye="old", lips="A", jaw=7.5, neck=6, lines=True, brow=1.4, browy=9),
}

# ------------------------------------------------------------------ the feed's people: rested, lit, watching
def b_long(c):
    c.mass([(20, 80), (17, 56), (19, 26), (30, 7), (44, 3), (58, 7), (69, 26), (71, 56), (68, 80), (44, 84)], "K"); strands(c, "P", [(23, 30), (21, 50), (24, 74)], [(65, 30), (67, 50), (64, 74)], [(27, 60), (27, 76)])


def h_centre(c):
    c.poly([(23, 60), (22, 28), (30, 10), (44, 5), (44, 14), (34, 24), (28, 40), (27, 60)], "K"); c.poly([(65, 60), (66, 28), (58, 10), (44, 5), (44, 14), (54, 24), (60, 40), (61, 60)], "K")
    strands(c, "P", [(28, 28), (34, 16), (42, 9)], [(60, 28), (54, 16), (46, 9)])


def h_slick(c):
    c.mass([(26, 40), (24, 26), (30, 12), (44, 7), (58, 12), (64, 26), (62, 40), (59, 26), (44, 17), (29, 26)], "K"); strands(c, "T", [(31, 20), (37, 13), (45, 10)], [(43, 15), (52, 14), (59, 21)], [(37, 18), (43, 13), (51, 11)])


def b_bun(c): c.ell(44, 5, 11, 7, "K"); c.path([(37, 4), (43, 1), (49, 3)], "T")


def b_blond(c):
    c.mass([(20, 80), (17, 56), (19, 26), (30, 7), (44, 3), (58, 7), (69, 26), (71, 56), (68, 80), (44, 84)], "P", line="K"); strands(c, "K", [(23, 34), (21, 52), (25, 76)], [(65, 34), (67, 52), (63, 76)], [(26, 58), (28, 78)], [(62, 58), (60, 78)])


def h_blond(c):
    c.mass([(25, 52), (22, 30), (29, 12), (44, 6), (59, 12), (66, 30), (63, 52), (60, 34), (50, 18), (38, 22), (29, 36)], "P", line="K"); strands(c, "K", [(27, 32), (34, 18), (47, 10)], [(51, 14), (59, 24), (63, 40)])


def h_fade(c):
    c.mass([(28, 24), (28, 12), (38, 5), (52, 5), (60, 12), (60, 24), (54, 19), (34, 19)], "K"); c.tone({(x, y) for x in list(range(24, 27)) + list(range(62, 65)) for y in range(20, 40)}, "K"); c.path([(33, 13), (39, 9), (47, 8)], "P")


def h_curtain(c):
    c.mass([(26, 42), (22, 26), (30, 10), (44, 9), (58, 10), (66, 26), (62, 42), (57, 26), (44, 15), (31, 26)], "T", line="K"); strands(c, "K", [(28, 26), (34, 16), (43, 12)], [(60, 26), (54, 16), (45, 12)])


def x_shades(c, m):
    for s in (-1, 1): c.mass([(X + s * 2, 37), (X + s * 20, 36), (X + s * 19, 45), (X + s * 11, 49), (X + s * 3, 45)], "K"); c.path([(X + s * 9.5 - 4, 44), (X + s * 9.5 + 2, 39)], "P", 1, sharp=True)
    c.path([(X - 2, 39), (X + 2, 39)], "K", 2)


def x_hoop(c, m):
    for s in (-1, 1): c.path([(X + s * 20, 52), (X + s * 24, 57), (X + s * 20, 62), (X + s * 16, 57), (X + s * 20, 52)], "A")


FEED = {
    "a": dict(wear=roll("K", "P"), back=b_long, front=h_centre, extra=x_hoop, eye="f", lips="A", jaw=7, neck=6, brow=2, ears=False),
    "b": dict(wear=w_zip, front=h_slick, beard="light", hw=17.5, jaw=12, chin=69, neck=9, brow=3, browy=6),
    "c": dict(skin="T", wear=w_blazer, back=b_bun, front=h_slick, extra=x_shades, eye="f", lips="A", jaw=7, neck=6, brow=1.6),
    "d": dict(wear=roll("P", "K"), back=b_blond, front=h_blond, eye="f", lips="A", jaw=7.5, neck=6, brow=1.4, ears=False),
    "e": dict(skin="T", wear=roll("P", "K"), front=h_fade, hw=17.5, jaw=11, chin=69, neck=9, brow=3, browy=6),
    "f": dict(wear=w_shirt, front=h_curtain, jaw=9, neck=7, brow=2),
}


def crop(b, x0, y0, w, h):
    c = Ink(w, h)
    for (x, y), v in b.px.items(): c.put(x - x0, y - y0, v)
    return c


if __name__ == "__main__":
    for n, o in CAST.items():
        for m in ("neutral", "warm", "tense"):
            bust(o, m).save(f"face_{n}" + ("" if m == "neutral" else "_" + m))
    for n, o in FEED.items():
        crop(bust(o, "warm" if n in "adf" else "neutral"), 8, 3, 72, 72).save(f"clip_person_{n}")
    print("people:", len(CAST) * 3 + len(FEED))
