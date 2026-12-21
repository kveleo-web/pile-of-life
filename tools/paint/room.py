#!/usr/bin/env python3
"""Her room (M2-03), in ink. A bare wall, a bare window, a desk where everything lies parallel.
The panes are holes: behind them is the building across the street, at six times of day."""
import random
from ink import Ink, M, curve
WX, WY, WW, WH = 504, 24, 120, 126


def room():
    c = Ink(640, 360)
    c.rect(0, 0, 640, 318, "P")
    # noon through a window we can't see: the light stops along one hard diagonal
    dark = c.mask(lambda d: d.polygon([(q[0] * 8, q[1] * 8) for q in ((470, 196), (640, 154), (640, 318), (470, 318))], fill=255))
    c.tone(dark, "K", "grid")
    # where a picture used to hang
    c.rect(0, 0, 0, 0, "P")
    # the monitor's body: black, with one lit edge; its shadow on the wall is solid
    c.poly([(482, 4), (482, 316), (496, 316), (496, 40)], "K")
    c.rect(18, 3, 465, 8, "K"); c.rect(19, 4, 463, 1, "T"); c.rect(476, 5, 7, 306, "K"); c.tone({(x, y) for x in range(477, 482) for y in range(6, 310)}, "T", "line")
    # window: a frame, a cross, a sill. no curtain
    c.rect(WX - 7, WY - 7, WW + 14, WH + 14, "K"); c.rect(WX - 5, WY - 5, WW + 10, WH + 10, "P"); c.rect(WX - 2, WY - 2, WW + 4, WH + 4, "K")
    for y in range(WY, WY + WH):
        for x in range(WX, WX + WW): c.put(x, y, None)
    c.rect(WX + 57, WY, 6, WH, "K"); c.rect(WX + 59, WY, 2, WH, "P"); c.rect(WX, WY + 43, WW, 6, "K"); c.rect(WX, WY + 45, WW, 2, "P")
    c.rect(WX - 12, WY + WH + 7, WW + 24, 7, "K"); c.rect(WX - 11, WY + WH + 8, WW + 22, 3, "P")
    c.poly([(WX - 4, WY + WH + 14), (WX + WW + 12, WY + WH + 14), (WX + WW + 12, WY + WH + 18), (WX + 10, WY + WH + 18)], "K")
    # the blind's cord, dead straight, and its little weight
    c.rect(498, 0, 1, 118, "K"); c.rect(497, 118, 3, 6, "A")
    # desk: paper-white, a black front, one long shadow
    c.rect(0, 316, 640, 1, "K"); c.rect(0, 317, 640, 21, "P")
    c.poly([(0, 317), (486, 317), (512, 338), (0, 338)], "T")
    c.tone({(x, y) for x in range(512, 640) for y in range(318, 338)}, "T", "grid", on=["P"])
    c.rect(0, 338, 640, 1, "K"); c.rect(0, 339, 640, 8, "P"); c.rect(0, 347, 640, 13, "K")
    for x in (90, 330, 560): c.rect(x, 342, 26, 2, "K")
    # stand
    c.poly([(206, 328), (292, 328), (302, 320), (216, 320)], "K"); c.rect(232, 316, 36, 8, "K"); c.rect(208, 328, 84, 2, "K"); c.path([(218, 321), (299, 321)], "P", sharp=True)
    # keyboard, squared to the desk's edge. every key
    c.rect(74, 323, 124, 13, "K"); c.rect(75, 324, 122, 10, "P")
    for r in range(3):
        for k in range(20): c.rect(76 + k * 6, 325 + r * 3, 5, 2, "K" if not (k == 19 and r == 0) else "A")
    # a mouse, a page, a pencil, a second pencil. parallel
    c.rect(340, 323, 9, 13, "K"); c.rect(341, 324, 7, 11, "P"); c.rect(344, 324, 1, 5, "K")
    c.rect(14, 322, 40, 14, "K"); c.rect(15, 323, 38, 12, "P")
    for y in (325, 327, 329, 331): c.rect(18, y, 32 if y < 331 else 9, 1, "K")
    for y in (325, 331): c.rect(382, y, 44, 3, "K"); c.rect(383, y + 1, 36, 1, "A" if y == 325 else "P"); c.rect(419, y + 1, 4, 1, "P")
    c.rect(442, 322, 14, 14, "K"); c.rect(443, 323, 12, 12, "P"); c.rect(445, 325, 8, 1, "K"); c.rect(445, 327, 5, 1, "K")
    return c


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
    room().save("desk_monitor_back")
    for n in VIEW: view(n).save("sky_" + n)
    print("room and", len(VIEW), "views")
