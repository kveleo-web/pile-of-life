#!/usr/bin/env python3
"""Her room (M2-03), in ink. A bare wall, a bare window, a desk where everything lies parallel.
The panes are holes: behind them is the building across the street, at six times of day."""
import random
from ink import Ink, M, curve
from canvas import BAYER
WX, WY, WW, WH = 504, 24, 120, 126


OX, OY, RW, RH = 320, 180, 1280, 720                    # the 640x360 core sits in the middle of a bigger room (M3-01)


def dith(x, y, t):
    """True where a tone of strength t (0..1) puts a dot."""
    return t > (BAYER[y & 3][x & 3] + .5) / 16


class Off(Ink):
    """Draws in core coordinates on the big wall."""
    def put(self, x, y, c): Ink.put(self, x + OX, y + OY, c)
    def get(self, x, y): return Ink.get(self, x + OX, y + OY)
    def mask(self, draw):                                 # shapes are given in core coordinates
        from PIL import Image, ImageDraw
        im = Image.new("L", (self.w * 4, self.h * 4), 0); d = ImageDraw.Draw(im)
        class D:
            def polygon(_, p, fill): d.polygon([((x / 8 + OX) * 4, (y / 8 + OY) * 4) for x, y in p], fill=fill)
            def ellipse(_, p, fill): d.ellipse([(v / 8 + (OY if i % 2 else OX)) * 4 for i, v in enumerate(p)], fill=fill)
        draw(D()); im = im.resize((self.w, self.h), Image.BOX); p = im.load()
        return {(x - OX, y - OY) for y in range(self.h) for x in range(self.w) if p[x, y] >= 128}


def frame(c, x, y, w, h, f="P", o="K"):
    c.rect(x, y, w, h, o); c.rect(x + 1, y + 1, w - 2, h - 2, f)


def room():
    """Night-dark at any hour (M3-01): the only lamp in here is the monitor."""
    import math, items
    c = Off(RW, RH); L, R, T0, B0 = -OX, RW - OX, -OY, RH - OY
    for y in range(T0, 317):                              # black wall, the screen's glow on it
        for x in range(L, R):
            d = math.hypot(max(12 - x, 0, x - 482), max(8 - y, 0, y - 316))
            t = max(0, 1 - d / 150) ** 1.5
            c.put(x, y, M["B" if dith(x, y, t * .95) else "K"])
    # daylight from the window lands far left, bent by the corner of the room
    for q in ([(-300, -70), (-236, -96), (-236, -10), (-300, 22)], [(-228, -99), (-164, -125), (-164, -42), (-228, -13)],
              [(-300, 32), (-236, 0), (-236, 84), (-300, 118)], [(-228, -4), (-164, -33), (-164, 48), (-228, 80)]):
        k = c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in q], fill=255)); c.fill(k, "B"); c.tone(k, "K", "dot")
    # ceiling line and the long crack
    c.rect(L, -112, R - L, 1, "B"); c.path([(120, -111), (128, -92), (122, -80), (137, -62), (133, -51), (146, -38)], "B", sharp=True); c.path([(122, -80), (112, -70)], "B", sharp=True)
    # shelf over the monitor: a year in binders
    c.rect(150, -14, 250, 4, "P"); c.rect(150, -10, 250, 2, "T")
    for x in (170, 370): c.poly([(x, -9), (x + 4, -9), (x + 4, 2), (x, -2)], "T")
    x = 158
    for k, (w, h, f) in enumerate(((11, 38, "A"), (11, 38, "P"), (11, 38, "B"), (11, 38, "P"), (14, 41, "A"), (14, 41, "A"), (9, 30, "T"), (9, 30, "P"))):
        c.rect(x, -14 - h, w, h, "K"); c.rect(x + 1, -13 - h, w - 2, h - 2, f); c.rect(x + 3, -8 - h, w - 6, 9, "P" if f != "P" else "K"); c.rect(x + w // 2 - 1, -20, 3, 3, "K"); x += w + (1 if k != 5 else 5)
    c.poly([(x + 1, -15), (x + 14, -44), (x + 23, -40), (x + 10, -14)], "K"); c.poly([(x + 3, -16), (x + 14.5, -42), (x + 21, -39), (x + 9, -15)], "B")
    s = items.swan(); [Off.put(c, 312 + i, -14 - s.h + k, v) for (i, k), v in s.px.items()]
    s = items.binbag(); [Off.put(c, 350 + i, -14 - s.h + k, v) for (i, k), v in s.px.items()]
    c.path([(350, -14), (352, -24), (360, -32)], "B")
    # the monitor's body: one lit edge, a black side
    c.poly([(482, 4), (482, 316), (496, 316), (496, 40)], "K")
    c.path([(496, 40), (496, 316)], "B", sharp=True); c.path([(483, 6), (496, 40)], "B", sharp=True)
    c.rect(18, 3, 465, 8, "K"); c.rect(19, 4, 463, 1, "T"); c.rect(476, 5, 7, 306, "K"); c.tone({(x, y) for x in range(477, 482) for y in range(6, 310)}, "T", "line")
    # window: a paper frame, a cross, a sill. no curtain
    c.rect(WX - 7, WY - 7, WW + 14, WH + 14, "K"); c.rect(WX - 5, WY - 5, WW + 10, WH + 10, "P"); c.rect(WX - 2, WY - 2, WW + 4, WH + 4, "K")
    for y in range(WY, WY + WH):
        for x in range(WX, WX + WW): c.put(x, y, None)
    c.rect(WX + 57, WY, 6, WH, "K"); c.rect(WX + 59, WY, 2, WH, "P"); c.rect(WX, WY + 43, WW, 6, "K"); c.rect(WX, WY + 45, WW, 2, "P")
    c.rect(WX - 12, WY + WH + 7, WW + 24, 7, "K"); c.rect(WX - 11, WY + WH + 8, WW + 22, 3, "P"); c.rect(WX - 11, WY + WH + 12, WW + 22, 1, "T")
    c.rect(498, T0, 1, 118 - T0, "T"); c.rect(497, 118, 3, 6, "A")
    # left: the mirror. what's in it is a sprite of its own (mirror_0, mirror_1)
    c.rect(-152, 18, 104, 292, "K"); c.rect(-150, 20, 100, 288, "P"); c.rect(-147, 23, 94, 282, "K")
    c.rect(-150, 20, 100, 1, "T"); c.rect(-52, 20, 2, 288, "T")
    # above it, employee of the month, not hanging straight
    c.poly([(-128, -52), (-70, -60), (-66, -16), (-124, -8)], "P"); c.poly([(-125, -49), (-73, -56.5), (-69, -19), (-121, -11.5)], "K"); c.poly([(-123, -47), (-75, -54), (-71.5, -21), (-119, -14)], "P")
    c.path([(-99, -70), (-126, -52)], "T", sharp=True); c.path([(-99, -70), (-72, -60)], "T", sharp=True); c.ell(-97, -38, 7, 7, "A"); c.ell(-97, -38, 3, 3, "P")
    c.poly([(-101, -32), (-93, -33), (-91, -24), (-96, -27), (-99, -23)], "A"); c.path([(-117, -24), (-106, -25.5)], "K", sharp=True); c.path([(-88, -28), (-78, -29.5)], "K", sharp=True)
    # far left: a door, not quite closed, and the light under it
    c.rect(-318, 40, 104, 277, "P"); c.rect(-314, 44, 96, 273, "K"); c.rect(-310, 48, 84, 269, "B"); c.tone({(x, y) for x in range(-310, -226) for y in range(48, 317)}, "K", "chk")
    for y in (60, 186):
        c.rect(-298, y, 60, 112 if y < 100 else 118, "K"); c.rect(-297, y + 1, 58, 1, "B")
    c.rect(-226, 48, 5, 269, "P"); c.rect(-236, 178, 7, 7, "P"); c.rect(-234, 180, 3, 3, "K")
    # right: a coat on a hook. it's a coat
    c.rect(668, 40, 120, 5, "P"); c.rect(668, 45, 120, 1, "T")
    for x in (690, 727, 764): c.rect(x, 45, 3, 7, "P"); c.rect(x - 2, 51, 7, 2, "P")
    c.mass([(727, 50), (737, 56), (752, 66), (758, 90), (764, 170), (760, 250), (740, 256), (714, 256), (694, 250), (692, 170), (697, 90), (703, 66), (718, 56)], "K", line="T")
    for p in ([(728, 78), (727, 160), (729, 252)], [(712, 80), (708, 160), (712, 246)], [(744, 84), (750, 160), (746, 240)], [(702, 96), (704, 150), (700, 210)]): c.path(p, "T")
    c.poly([(716, 60), (728, 80), (740, 60), (736, 54), (720, 54)], "B"); c.path([(716, 60), (728, 80), (740, 60)], "P", sharp=True)
    c.mass([(712, 48), (716, 36), (728, 31), (740, 36), (744, 48)], "K", line="T"); c.mass([(702, 49), (728, 45), (755, 49), (728, 54)], "K", line="T"); c.rect(716, 43, 25, 2, "A")
    for y in (100, 124, 148): c.rect(731, y, 3, 3, "P")
    # the desk: light spilling off the screen, dark where it doesn't reach
    for y in range(317, 338):
        for x in range(L, R):
            d = math.hypot(max(20 - x, 0, x - 470), (y - 317) * 2.2); t = max(0, 1 - d / 190)
            c.put(x, y, M["P" if dith(x, y, t * 1.25 - .55) else ("T" if dith(x, y, t * 2) else "K")])
    c.rect(L, 316, R - L, 1, "K"); c.rect(L, 338, R - L, 1, "P"); c.rect(L, 339, R - L, B0 - 339, "K")
    for k, x in enumerate(range(-300, 960, 210)):         # drawers; one has given up
        o = 6 if k == 3 else 0
        c.rect(x, 346, 190, 34 + o, "B"); c.rect(x + 1, 347, 188, 32 + o, "K"); c.rect(x + 78, 360 + o, 34, 3, "P"); c.rect(x + 78, 363 + o, 34, 1, "T")
        if o: c.rect(x + 2, 347, 186, 5, "T"); [c.poly([(x + 20 + i * 34, 352), (x + 24 + i * 34, 340), (x + 46 + i * 34, 343), (x + 44 + i * 34, 352)], "P") for i in range(5)]
    c.rect(L, 392, R - L, 1, "B")
    for y in (430, 472, 520): c.tone({(x, y) for x in range(L, R)}, "B", "line")
    # and the rest of the deliveries
    I = items.build()
    import random
    r = random.Random(5)
    for x0, n, base in ((806, 9, 0), (850, 12, 0), (900, 7, 0), (650, 2, 0)):
        y = 334
        for k in range(n):
            s = I[r.choice(["prop_carton_c", "prop_carton_a", "prop_carton_c", "prop_carton_b", "prop_books_b"])]; f = r.random() < .5 and s.w < 40; xx = x0 + r.randint(-4, 6)
            y -= s.h - (4 if k else 0)
            for (i, j), v in s.px.items(): c.put(xx + (s.w - 1 - i if f else i), y + j, v)
    # stand
    c.poly([(206, 328), (292, 328), (302, 320), (216, 320)], "K"); c.rect(232, 316, 36, 8, "K"); c.rect(208, 328, 84, 2, "K"); c.path([(218, 321), (299, 321)], "P", sharp=True)
    # keyboard, squared to the desk's edge. every key
    c.rect(74, 323, 124, 13, "K"); c.rect(75, 324, 122, 10, "P")
    for r_ in range(3):
        for k in range(20): c.rect(76 + k * 6, 325 + r_ * 3, 5, 2, "K" if not (k == 19 and r_ == 0) else "A")
    # a mouse, a page, a pencil, a second pencil. parallel
    c.rect(340, 323, 9, 13, "K"); c.rect(341, 324, 7, 11, "P"); c.rect(344, 324, 1, 5, "K")
    c.rect(14, 322, 40, 14, "K"); c.rect(15, 323, 38, 12, "P")
    for y in (325, 327, 329, 331): c.rect(18, y, 32 if y < 331 else 9, 1, "K")
    for y in (325, 331): c.rect(382, y, 44, 3, "K"); c.rect(383, y + 1, 36, 1, "A" if y == 325 else "P"); c.rect(419, y + 1, 4, 1, "P")
    c.rect(442, 322, 14, 14, "K"); c.rect(443, 323, 12, 12, "P"); c.rect(445, 325, 8, 1, "K"); c.rect(445, 327, 5, 1, "K")
    # left of the core: mugs. she'll bring them back
    for x, y in ((-40, 319), (-66, 322), (-90, 318), (-122, 321)):
        frame(c, x, y, 12, 13); c.rect(x + 1, y + 1, 10, 2, "A" if x == -66 else "K"); c.rect(x + 12, y + 3, 4, 7, "K"); c.rect(x + 12, y + 5, 2, 3, "T"); c.rect(x + 9, y + 4, 2, 8, "T")
    return c


def mirror(look):
    """Her, from the side of the desk, in the mirror. 0: at the screen. 1: at you."""
    c = Ink(94, 282)
    for y in range(282):
        for x in range(94): c.put(x, y, M["B" if dith(x, y, max(0, .75 - math_h(x, y) / 170)) else "K"])
    c.path([(6, 60), (40, 4)], "T", sharp=True); c.path([(12, 64), (50, 2)], "T", sharp=True)
    # chair, back, arms
    c.mass([(18, 190), (20, 150), (30, 128), (58, 124), (74, 140), (80, 190), (84, 282), (12, 282)], "K", line="T")
    c.mass([(20, 178), (26, 150), (40, 138), (56, 138), (68, 150), (76, 184), (74, 240), (22, 240)], "A", line="K")
    for p in ([(36, 146), (32, 180), (34, 236)], [(60, 148), (64, 184), (60, 236)], [(48, 160), (46, 200), (49, 236)]): c.lock(p, 3, "K")
    c.poly([(40, 118), (56, 118), (57, 140), (39, 140)], "P")
    if look == 0:                                         # turned to the light: hair, an ear, a cheek
        c.mass([(28, 100), (28, 82), (40, 70), (56, 71), (66, 82), (66, 96), (60, 112), (48, 122), (34, 118)], "K", line="T")
        c.mass([(58, 86), (66, 88), (71, 100), (67, 103), (67, 110), (60, 117), (52, 114), (54, 98)], "P", line="K"); c.rect(62, 95, 4, 2, "K"); c.path([(62, 111), (66, 111)], "K", sharp=True); c.mass([(50, 98), (54, 96), (55, 104), (51, 106)], "P", line="K")
    else:
        c.mass([(26, 104), (27, 82), (40, 70), (57, 70), (69, 82), (70, 106), (66, 126), (58, 118), (38, 118), (30, 126)], "K", line="T")
        c.mass([(33, 92), (37, 82), (48, 78), (59, 82), (63, 92), (61, 106), (53, 117), (43, 117), (35, 106)], "P", line="K")
        for x in (36, 52): c.stamp(x, 91, ["..KKKKK..", ".KPPPPPK.", "KPPKKPPPK", ".PPKKPPP.", "..KKKKK.."], {"K": "K", "P": "P"}); c.path([(x + 1, 98), (x + 7, 98)], "T", sharp=True)
        c.path([(43, 110), (53, 110)], "K", sharp=True); c.path([(49, 98), (50, 104)], "K", sharp=True)
        c.lock([(47, 79), (38, 84), (33, 98)], 4, "K"); c.lock([(48, 79), (58, 84), (64, 98)], 4, "K")
    c.rect(0, 196, 94, 86, "K"); c.rect(0, 196, 94, 3, "P"); c.rect(0, 199, 94, 1, "T"); c.rect(10, 212, 74, 40, "B"); c.rect(11, 213, 72, 38, "K"); c.rect(40, 226, 16, 2, "P")   # the desk, from the other side
    c.poly([(26, 186), (44, 189), (44, 196), (24, 196)], "P"); c.poly([(70, 186), (52, 189), (52, 196), (72, 196)], "P")
    c.ell(47, 64, 11, 9, "K"); c.path([(39, 60), (46, 57), (54, 61)], "T"); c.path([(40, 67), (47, 64), (55, 68)], "T"); c.path([(60, 58), (66, 52)], "T")
    return c


def math_h(x, y):
    import math
    return math.hypot(94 - x, y - 130)


# sky, how it's toned, clouds, wall lit side, wall shade side, windows, lit windows
VIEW = {
    "morning": dict(sky="P", tone=("B", "grid", 0, 70), cloud=None, wall="P", side="K", red="T", win="K", lit=0),
    "day": dict(sky="B", tone=None, cloud="P", wall="P", side="K", red="A", win="B", lit=0),
    "gold": dict(sky="P", tone=("A", "chk", 0, 52), cloud="A", wall="T", side="K", red="A", win="K", lit=.15),
    "dusk": dict(sky="B", tone=("K", "chk", 0, 60), cloud="K", wall="K", side="K", red="A", win="B", lit=.45),
    "night": dict(sky="K", tone=("B", "dot", 40, 126), cloud=None, wall="K", side="K", red="K", win="B", lit=.2),
    "rain": dict(sky="T", tone=("K", "grid", 0, 80), cloud="K", wall="T", side="K", red="T", win="K", lit=.1),
}


def view(name):
    v = VIEW[name]; c = Ink(WW, WH); r = random.Random(11)
    c.rect(0, 0, WW, WH, v["sky"])
    if v["tone"]:
        a, k, y0, y1 = v["tone"]
        c.tone({(x, y) for x in range(WW) for y in range(y0, y1)}, a, k)
        if k == "chk": c.tone({(x, y) for x in range(WW) for y in range(y1, y1 + 16)}, a, "grid"); c.tone({(x, y) for x in range(WW) for y in range(y1 + 16, y1 + 34)}, a, "dot")
    if name == "gold": c.ell(47, 62, 9, 9, "A")
    if name == "morning": c.ell(47, 40, 7, 7, "P"); [c.path([(47 + 7 * __import__('math').cos(a / 10), 40 + 7 * __import__('math').sin(a / 10)) for a in range(64)], "K", sharp=True)]
    if name == "night": c.ell(44, 20, 6, 6, "P"); [c.put(r.randrange(WW), r.randrange(50), M["P"]) for _ in range(14)]
    if v["cloud"]:
        for pts in ([(28, 34), (34, 26), (42, 27), (47, 19), (58, 18), (64, 26), (74, 25), (82, 33), (76, 37), (50, 36), (36, 38)], [(60, 60), (68, 53), (78, 55), (88, 50), (96, 58), (84, 62), (70, 63)]):
            c.mass(pts, v["cloud"]) if name in ("day", "gold") else c.tone(c.mask(lambda d: d.polygon([(x * 8, y * 8) for x, y in curve(pts, True)], fill=255)), v["cloud"], "chk")
    ln = "P" if v["wall"] == "K" else "K"
    def wins(x0, y0, nx, ny, w, h, gx, gy):
        for j in range(ny):
            for i in range(nx):
                lit = r.random() < v["lit"]
                x, y = x0 + i * gx, y0 + j * gy
                c.rect(x, y, w, h, "P" if lit and v["wall"] != "P" else v["win"])
                if v["wall"] != "K": c.rect(x, y, w, 1, "K"); c.rect(x, y, 1, h, "K")
    # far: a water tower and a flat block, one tone
    c.rect(44, 66, 34, 60, v["wall"]); c.path([(44, 126), (44, 66), (78, 66), (78, 126)], ln, sharp=True); wins(48, 71, 4, 8, 4, 3, 7, 6)
    c.rect(56, 54, 10, 8, v["side"] if v["wall"] != "K" else "K"); c.path([(56, 62), (56, 66)], ln, sharp=True); c.path([(65, 62), (65, 66)], ln, sharp=True); c.path([(55, 54), (60, 50), (66, 54), (55, 54)], ln, sharp=True)
    # left: the red building, stacked balconies, its side in black
    c.rect(0, 28, 34, 98, v["red"]); c.rect(34, 28, 8, 98, v["side"]); c.rect(0, 26, 43, 3, "K"); c.rect(0, 27, 42, 1, ln if v["wall"] != "K" else "B")
    for j in range(7):
        y = 34 + j * 14
        c.rect(0, y, 30, 6, "K"); wins(2, y + 1, 3, 1, 7, 4, 9, 0); c.rect(0, y + 8, 34, 1, "K")
        for x in range(1, 32, 3): c.rect(x, y + 9, 1, 3, "K")
    # right: a white slab with a grid of windows, all of them alike
    c.rect(84, 38, 36, 88, v["wall"]); c.poly([(84, 38), (90, 38), (90, 126), (84, 126)], v["side"]); c.path([(84, 126), (84, 38), (120, 38)], ln, sharp=True); wins(94, 44, 4, 11, 4, 4, 7, 7)
    # street level: a pole, a transformer, wires that sag
    c.rect(72, 10, 2, 116, "K"); c.rect(66, 16, 14, 1, "K"); c.rect(64, 22, 18, 1, "K"); c.rect(75, 26, 5, 9, "K"); c.rect(76, 28, 3, 1, "P")
    wire = "K" if v["sky"] != "K" else "B"
    for (x0, y0, x1, y1, s) in ((0, 6, 66, 16, 5), (0, 13, 64, 22, 6), (0, 20, 73, 24, 7), (80, 16, 120, 6, 4), (82, 22, 120, 14, 5)):
        c.path([(x0, y0), ((x0 + x1) / 2, (y0 + y1) / 2 + s), (x1, y1)], wire)
    if name == "day": c.lock([(30, 10), (34, 12), (39, 9)], 2, "K")       # one crow, going
    if name == "night": c.rect(94, 72, 4, 4, "A")                      # someone else is still in
    return c


if __name__ == "__main__":
    room().save("desk_monitor_back"); mirror(0).save("mirror_0"); mirror(1).save("mirror_1")
    for n in VIEW: view(n).save("sky_" + n)
    print("room and", len(VIEW), "views")
