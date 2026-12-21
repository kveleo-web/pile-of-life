#!/usr/bin/env python3
"""Rooms from the feed (M2-03), in ink, 140x76. Everything in them is spaced evenly. Nobody lives there."""
from ink import Ink
W, H = 140, 76


def base(wall="P", floor="T", y=58):
    c = Ink(W, H); c.rect(0, 0, W, H, wall); c.rect(0, y, W, H - y, floor); c.rect(0, y, W, 1, "K"); return c


def pane(c, x, y, w, h, sky="B", city=True):
    c.rect(x, y, w, h, "K"); c.rect(x + 1, y + 1, w - 2, h - 2, sky)
    if city:
        for i, b in enumerate(range(x + 1, x + w - 6, 7)):
            t = [14, 22, 10, 26, 17, 12, 20, 9][i % 8]; c.rect(b, y + h - 1 - t, 6, t, "K")
            for q in range(y + h - t + 1, y + h - 2, 4): c.rect(b + 1 + (q // 4) % 2 * 2, q, 1, 2, "P")


def box(c, x, y, w, h, f="P"): c.rect(x, y, w, h, "K"); c.rect(x + 1, y + 1, w - 2, h - 2, f)


def living():
    c = base(); pane(c, 8, 6, 74, 46); c.rect(44, 6, 2, 46, "K"); box(c, 96, 10, 34, 26, "P"); c.ell(108, 23, 7, 7, "A"); c.ell(118, 24, 5, 5, "K")
    box(c, 4, 44, 90, 20, "K"); c.rect(6, 46, 28, 9, "T"); c.rect(36, 46, 28, 9, "T"); c.rect(66, 46, 26, 9, "T"); c.rect(128, 38, 1, 24, "K"); c.poly([(122, 38), (135, 38), (132, 30), (125, 30)], "A"); return c


def office():
    c = base("K", "K"); pane(c, 2, 4, 136, 50, "A"); c.ell(100, 24, 9, 9, "P"); [c.rect(x, 4, 2, 50, "K") for x in (36, 70, 104)]
    c.rect(0, 58, W, 2, "P"); c.rect(0, 60, W, 16, "K"); box(c, 14, 40, 26, 17, "P"); c.rect(18, 44, 12, 1, "K"); c.rect(18, 47, 18, 1, "K"); return c


def gym():
    c = base("P", "K"); [c.rect(x, 0, 1, 58, "K") for x in range(0, W, 5)]; box(c, 10, 6, 40, 52, "P"); c.path([(16, 40), (44, 12)], "T", 3, sharp=True)
    for j in range(3):
        y = 20 + j * 13; c.rect(78, y + 7, 58, 2, "K")
        for i in range(6): r = 2 + i // 2; c.rect(80 + i * 9, y + 7 - r * 2, 7, r * 2, "K"); c.rect(83 + i * 9, y + 6 - r, 1, 2, "A")
    return c


def pantry():
    c = base("P", "T", 66)
    for j in range(3):
        y = 20 + j * 20; c.rect(0, y, W, 2, "K")
        for i in range(12): x = 3 + i * 11.6; x = int(x); box(c, x, y - 13, 8, 13, ["T", "P", "A"][(i + j) % 3] if (i + j) % 3 != 1 else "P"); c.rect(x, y - 13, 8, 3, "K"); c.rect(x + 2, y - 7, 4, 3, "P")
    return c


def closet():
    c = base("K", "K", 66); c.rect(0, 8, W, 1, "P")
    for i in range(20): c.rect(3 + i * 7, 9, 5, 26 + (i % 4) * 3, ["P", "T", "P", "A", "T"][i // 4]); c.rect(3 + i * 7, 9, 1, 26, "K")
    c.rect(0, 50, W, 1, "P"); c.rect(0, 64, W, 1, "P")
    for i in range(11): x = 4 + i * 12; c.poly([(x, 62), (x + 9, 62), (x + 9, 59), (x + 4, 58), (x + 2, 54), (x, 54)], "P" if i % 3 else "A")
    return c


def library():
    c = base("K", "K", 70)
    for j in range(4):
        y = 17 + j * 17; c.rect(0, y, W, 2, "P")
        for i in range(34): h = 11 + (i * 7 + j * 3) % 4; c.rect(1 + i * 4, y - h, 3, h, ["A", "A", "T", "P", "B"][min(4, i // 7)])
    c.path([(104, 0), (116, 70)], "P", sharp=True); c.path([(110, 0), (122, 70)], "P", sharp=True); [c.path([(104 + k, k * 6), (110 + k, k * 6)], "P", sharp=True) for k in range(12)]; return c


def bath():
    c = base("P", "P", 62)
    for x in range(0, W, 10): c.rect(x, 0, 1, 62, "T")
    for y in range(2, 62, 10): c.rect(0, y, W, 1, "T")
    c.rect(30, 6, 80, 34, "K"); c.rect(31, 7, 78, 32, "P"); c.rect(31, 24, 78, 15, "B"); [c.rect(33 + (y * 7) % 11, y, 60, 1, "K") for y in (27, 31, 35)]
    c.mass([(6, 46), (92, 46), (88, 66), (76, 71), (22, 71), (10, 66)], "P", line="K"); c.rect(4, 44, 90, 4, "K"); c.rect(5, 45, 88, 1, "P"); [box(c, 112, 46 + k * 6, 22, 6, "P" if k % 2 else "A") for k in range(4)]; return c


def terrace():
    c = base("A", "P", 60); c.ell(98, 32, 14, 14, "P"); c.rect(0, 36, W, 24, "B"); [c.rect((y * 13) % 30, y, 104, 1, "K") for y in range(39, 60, 4)]
    c.rect(84, 38, 28, 1, "P"); c.rect(90, 42, 18, 1, "P"); c.rect(0, 60, W, 2, "K"); [c.rect(x, 62, 1, 14, "T") for x in range(4, W, 12)]
    for x in (8, 48): c.poly([(x, 66), (x + 26, 66), (x + 34, 54), (x + 37, 55), (x + 28, 69), (x, 69)], "K")
    c.path([(132, 60), (129, 36), (126, 18)], "K", 1); [c.lock([(126, 18), (126 + dx * .6, 18 + dy * .4 - 4), (126 + dx, 18 + dy)], 4, "K") for dx, dy in ((-20, 6), (-14, -8), (10, -10), (14, 6), (-8, 14))]; return c


SCENES = [living, office, gym, pantry, closet, library, bath, terrace]
if __name__ == "__main__":
    for i, f in enumerate(SCENES): f().save(f"clip_scene_{i}")
    print("scenes", len(SCENES))
