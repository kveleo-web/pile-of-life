#!/usr/bin/env python3
"""The start screen (M3-01), in ink: a poster. Red, a paper sun, a heap, and her under it.
The eyes are holes: the game puts the irises behind them, so they can follow the cursor."""
import math, random
from canvas import BAYER, M
from ink import Ink, curve
import items
R = random.Random(41)


def dith(x, y, t): return t > (BAYER[y & 3][x & 3] + .5) / 16


def back():
    """Rays out of the sun, black screentone closing in from the edges. Centre = the sun's."""
    c = Ink(1680, 720)                                    # the sun sits right of the middle, so it is wide
    for y in range(720):
        for x in range(1680):
            dx, dy = x - 840, y - 360; d = math.hypot(dx, dy); a = math.atan2(dy, dx)
            ray = int((a + math.pi) / (2 * math.pi) * 36) % 2
            t = min(1, max(0, (d - 130) / 560)) * (1.05 if ray else .3)
            c.px[(x, y)] = M["K" if dith(x, y, t) else "A"]
    for x in range(840 - 132, 840 + 133):
        for y in range(360 - 132, 360 + 133):
            d = math.hypot(x - 840, y - 360)
            if d < 131: c.px[(x, y)] = M["K" if d > 129.5 else ("T" if dith(x, y, (y - 360) / 190) else "P")]
    return c


GLYPH = {  # strokes on a 0..10 x 0..14 grid; the second list is the hole
    "P": ([(0, 0), (8, 0), (10, 2), (10, 7), (8, 9), (4, 9), (4, 14), (0, 14)], [(4, 3), (6.4, 3), (6.4, 6), (4, 6)]),
    "I": ([(0, 0), (4.6, 0), (4.6, 14), (0, 14)], None),
    "L": ([(0, 0), (4, 0), (4, 10.4), (9.4, 10.4), (9.4, 14), (0, 14)], None),
    "E": ([(0, 0), (9.4, 0), (9.4, 3.5), (4, 3.5), (4, 5.3), (8.4, 5.3), (8.4, 8.7), (4, 8.7), (4, 10.5), (9.4, 10.5), (9.4, 14), (0, 14)], None),
    "F": ([(0, 0), (9.4, 0), (9.4, 3.5), (4, 3.5), (4, 5.6), (8.4, 5.6), (8.4, 9), (4, 9), (4, 14), (0, 14)], None),
}


def letter(ch, deg, look, S=5.6):
    """A parcel in the shape of a letter: paper face, deep black sides, tape, one flaw."""
    out, hole = GLYPH[ch]; w = max(p[0] for p in out) * S; h = 14 * S; a = math.radians(deg); D = 9
    W, H = int(w + abs(h * math.sin(a)) + D + 6), int(h + abs(w * math.sin(a)) + D + 5); c = Ink(W, H)
    cx, cy = (W - D) / 2, (H - D) / 2
    def tr(p, o=0): x, y = p[0] * S - w / 2, p[1] * S - h / 2; return (cx + x * math.cos(a) - y * math.sin(a) + o, cy + x * math.sin(a) + y * math.cos(a) + o)
    for k in range(D, -1, -1):
        c.poly([tr(p, k) for p in out], "K")
        q = [tr(p, k) for p in out]; c.path(q + [q[0]], "K", sharp=True)
    m = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in (tr(p) for p in out)], fill=255))
    face = set(m)
    if hole:
        hm = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in (tr(p) for p in hole)], fill=255)); face -= hm; c.fill(hm, "K")
    f = {"box": "P", "red": "P", "blue": "B"}[look]
    for x, y in face: c.put(x, y, M["T" if dith(x, y, (x / W + y / H) - 1.02) else f])
    def on(cells, col): c.fill([q for q in cells if q in face], col)
    def strip(p, q, r, col):
        L = math.hypot(q[0] - p[0], q[1] - p[1]); nx, ny = -(q[1] - p[1]) / L * r, (q[0] - p[0]) / L * r
        z = [tr((p[0] + nx, p[1] + ny)), tr((q[0] + nx, q[1] + ny)), tr((q[0] - nx, q[1] - ny)), tr((p[0] - nx, p[1] - ny))]
        k = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in z], fill=255)); on(k, col); return z
    strip((2, -1), (2, 15), .55, "A")                    # parcel tape down the stem
    if look == "red": strip((-1, 1.8), (11, 1.8), .55, "A")
    z = [tr(p) for p in ((.35, 10.2), (3.7, 10.2), (3.7, 13.2), (.35, 13.2))]; k = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in z], fill=255)); on(k, "P"); c.path(z + [z[0]], "K", sharp=True)
    for j, l in ((11, 2.3), (11.7, 1.6), (12.4, 2.6)): c.path([tr((.9, j)), tr((.9 + l, j))], "K", sharp=True)
    e = [tr(p) for p in out]; c.path(e + [e[0]], "K", sharp=True)
    e = [tr((p[0], p[1]), 1) for p in out[:2]]
    return c


def tag():
    """'OF', on a luggage tag."""
    c = Ink(46, 40); c.path([(23, 0), (22, 5), (23, 9)], "K", 2)
    c.poly([(14, 6), (32, 6), (43, 15), (43, 38), (3, 38), (3, 15)], "K"); c.poly([(15, 8), (31, 8), (41, 16), (41, 36), (5, 36), (5, 16)], "P"); c.ell(23, 12, 2.5, 2.5, "K")
    o = ["KKKKKKK.", "KKKKKKKK", "KK....KK", "KK....KK", "KK....KK", "KK....KK", "KK....KK", "KK....KK", "KK....KK", "KK....KK", "KKKKKKKK", ".KKKKKK."]; o[0] = ".KKKKKK."
    f = ["KKKKKKKK", "KKKKKKKK", "KK......", "KK......", "KK......", "KKKKKK..", "KKKKKK..", "KK......", "KK......", "KK......", "KK......", "KK......"]
    c.stamp(13, 18, o, {"K": "K"}); c.stamp(24, 18, f, {"K": "A"})
    return c


W, H, X = 176, 150, 88
EY, EX = 84, 24                                           # eye line; half the distance between the pupils


def eye(s): return [(X + s * 8, EY + 3), (X + s * 14, EY - 5), (X + s * 24, EY - 9), (X + s * 35, EY - 5), (X + s * 41, EY + 1), (X + s * 33, EY + 7), (X + s * 22, EY + 9), (X + s * 13, EY + 7)]


def her():
    c = Ink(W, H)
    # hair: a bun that has been through a week, loose ends
    c.mass([(66, 26), (70, 8), (86, 1), (104, 6), (112, 22), (104, 34), (76, 35)], "K")
    for p in ([(70, 22), (80, 8), (98, 8)], [(72, 28), (88, 14), (106, 18)], [(80, 31), (94, 22), (108, 26)]): c.path(p, "T")
    for p in ([(104, 8), (116, 2), (122, 6)], [(70, 10), (60, 4), (54, 9)], [(110, 24), (122, 22), (127, 30)], [(76, 4), (74, -2)]): c.path(p, "K", 2)
    c.mass([(28, 150), (22, 100), (26, 62), (46, 36), (74, 26), (102, 26), (130, 36), (150, 62), (154, 100), (148, 150)], "K")
    face = c.mass([(42, 78), (48, 56), (66, 45), (88, 42), (110, 45), (128, 56), (134, 78), (132, 108), (120, 132), (100, 150), (76, 150), (56, 132), (44, 108)], "P")
    side = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in curve([(138, 48), (122, 66), (127, 92), (118, 112), (100, 134), (92, 152), (140, 152)], True)], fill=255)) & face
    c.fill(side, lambda x, y: "T" if dith(x, y, .35 + (x - 105) / 50) else None, ["P"])
    c.path(curve([(42, 78), (44, 108), (56, 132), (76, 150)]), "K", sharp=True)
    # parted in the middle, falling in, strands the light finds
    for s in (-1, 1):
        c.lock([(X, 40), (X + s * 24, 46), (X + s * 42, 66), (X + s * 47, 104), (X + s * 44, 140)], 17, "K")
        for k in range(4): c.path([(X + s * (10 + 5 * k), 32 + k * 2), (X + s * (34 + 5 * k), 44 + 4 * k), (X + s * (46 + 4 * k), 78 + 3 * k), (X + s * (48 + 3.6 * k), 112 + 5 * k), (X + s * (46 + 3.6 * k), 150)], "T" if k % 2 else "B")
    c.lock([(X + 3, 42), (X + 16, 54), (X + 20, 74), (X + 15, 88)], 3, "K"); c.lock([(X - 2, 42), (X - 10, 50), (X - 12, 60)], 2.4, "K")
    # brows: worried on one side, done with it on the other
    c.lock([(X - 10, EY - 15), (X - 24, EY - 19), (X - 41, EY - 11)], 4.6, "K"); c.path([(X - 10, EY - 15), (X - 24, EY - 19), (X - 41, EY - 11)], "K", 2)
    c.lock([(X + 9, EY - 21), (X + 22, EY - 23), (X + 40, EY - 13)], 4.6, "K"); c.path([(X + 9, EY - 21), (X + 22, EY - 23), (X + 40, EY - 13)], "K", 2)
    for s in (-1, 1):
        k = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in curve(eye(s), True)], fill=255))
        e = curve(eye(s), True); c.path(e + [e[0]], "K", 2, sharp=True)
        up = [(X + s * 7, EY + 3), (X + s * 14, EY - 6), (X + s * 24, EY - 10), (X + s * 35, EY - 6), (X + s * 44, EY + 1)]
        c.path(up, "K", 3); c.path([(X + s * 38, EY - 4), (X + s * 46, EY - 6)], "K", 2, sharp=True); c.path([(X + s * 33, EY - 8), (X + s * 39, EY - 13)], "K", 2, sharp=True)
        c.path([(X + s * 13, EY - 10), (X + s * 24, EY - 14), (X + s * 36, EY - 10)], "K")
        for x, y in k:                                    # the hole
            if c.get(x, y) in (M["P"], M["T"]): c.put(x, y, None)
        # bags you could pack
        bag = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in curve([(X + s * 11, EY + 10), (X + s * 23, EY + 12), (X + s * 38, EY + 8), (X + s * 33, EY + 17), (X + s * 21, EY + 20), (X + s * 13, EY + 17)], True)], fill=255))
        c.tone(bag, "K", "grid", on=["P", "T"]); c.path([(X + s * 11, EY + 15), (X + s * 21, EY + 20), (X + s * 35, EY + 16)], "K"); c.path([(X + s * 17, EY + 23), (X + s * 27, EY + 24)], "T")
    c.path([(X + 3, EY + 4), (X + 4, EY + 18), (X + 9, EY + 27)], "K"); c.path([(X - 7, EY + 28), (X - 3, EY + 30), (X + 2, EY + 29), (X + 9, EY + 28)], "K"); c.ell(X - 5, EY + 29, 2, 1, "K"); c.ell(X + 5, EY + 29, 2, 1, "K")
    c.stamp(X - 14, EY + 40, ["......AAAAA...AAAAA.......", "...AAAAAAAAA.AAAAAAAAA....", ".AAAAAAAAAAAAAAAAAAAAAAA..", "KKKKKKKKKKKKKKKKKKKKKKKKKK", "...AAAAAAAAAAAAAAAAAAAA...", ".....AAAAPPPPAAAAAAAA....", ".......AAAAAAAAAAAA......."], {"A": "A", "K": "K", "P": "P"})
    c.rect(X - 6, EY + 51, 13, 1, "K")
    p = items.postit()                                   # somebody left her a note
    for (i, j), v in p.px.items(): c.put(66 + i, 44 + j - 4, v)
    return c


def lids():
    c = Ink(W, H)
    for s in (-1, 1):
        k = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in curve(eye(s), True)], fill=255)); c.fill(k, "P"); c.tone(k, "T", "chk")
        c.path([(X + s * 8, EY + 3), (X + s * 22, EY + 8), (X + s * 41, EY + 1)], "K", 2)
        for a in (16, 23, 30): c.path([(X + s * a, EY + 7), (X + s * (a + 1), EY + 11)], "K", sharp=True)
    return c


def iris():
    c = Ink(15, 15); c.ell(7.5, 7.5, 7.4, 7.4, "K"); c.ell(7.5, 7.5, 6.1, 6.1, "B")
    for a in range(0, 360, 30): c.path([(7.5, 7.5), (7.5 + 6 * math.cos(math.radians(a)), 7.5 + 6 * math.sin(math.radians(a)))], "K", sharp=True)
    c.ell(7.5, 7.5, 3.6, 3.6, "K"); c.rect(3, 3, 4, 3, "P"); c.rect(9, 10, 2, 1, "P")
    return c


def heap(front):
    """1280 wide, low on the left, a mountain on the right; the front half goes over her."""
    I = items.build(); H_ = 260; c = Ink(1280, H_)
    kinds = ["prop_carton_a", "prop_carton_c", "prop_carton_b", "prop_books_a", "prop_books_b", "prop_bag_a", "prop_bag_b", "pile_bag_lg", "pile_gift_lg", "pile_book_lg", "pile_plush_lg", "pile_perfume_lg",
             "pile_mail_lg", "pile_decor_lg", "pile_diary_lg", "pile_shard_lg", "pile_key_lg", "scent_it_bottle", "prop_bottle_b", "pile_notif_lg"]
    wgt = [6, 6, 5, 4, 4, 3, 3, 4, 3, 3, 2, 2, 3, 1, 2, 1, 1, 1, 1, 1]
    def top(x):                                           # x from the middle of the picture
        if front: return 52 + 20 * math.sin(x / 47) + (62 if 190 < x else 0) * min(1, (x - 190) / 70 if x > 190 else 0) - (12 if 20 < x < 180 else 0) + (14 if x < -300 else 0)
        return 84 + 120 * math.exp(-((x - 250) / 130) ** 2) + 26 * math.exp(-((x + 430) / 160) ** 2) + 10 * math.sin(x / 31)
    for x in range(1280):
        for y in range(int(H_ - top(x - 640) + 14), H_): c.put(x, y, M["K"])
    rows = []
    x = -30
    for lay in range(9):
        x = -30 - lay * 9
        while x < 1290:
            n = R.choices(kinds, wgt)[0]; s = I[n]; t = top(x + s.w / 2 - 640)
            y = H_ - t + lay * 24 + R.randint(-5, 5)
            if y < H_ - 6: rows.append((y + s.h, x, y, s, R.random() < .4 and n not in ("pile_tab_lg",)))
            x += s.w - R.randint(4, 10)
    for _, x, y, s, f in sorted(rows, key=lambda q: q[0]):
        for (i, j), v in s.px.items(): c.put(int(x) + (s.w - 1 - i if f else i), int(y) + j, v)
    return c


if __name__ == "__main__":
    back().save("title_back"); her().save("title_her"); lids().save("title_lids"); iris().save("title_iris"); tag().save("title_of")
    for k, (ch, d, l) in enumerate((("P", -5, "box"), ("I", 4, "blue"), ("L", -3, "red"), ("E", 6, "box"), ("L", 3, "box"), ("I", -7, "red"), ("F", 4, "blue"), ("E", -4, "box"))): letter(ch, d, l).save(f"title_l{k}")
    heap(False).save("title_heap_back"); heap(True).save("title_heap_front")
    print("title")
