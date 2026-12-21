"""Shop thumbnails for CartGrave and ScentVault (M1-21), drawn in the three studio inks.

Builds the pixel rows of six 24x24 cart items and five 16x28 scent bottles, writes them into
tools/pixelwright/ink/shop_items.js (the run_script the studio draws spr "shop_ink_sheet" with)
and the slot table shop_slots.json. Tokens: K ink, P paper, A accent, c ink/paper checker,
d sparse ink dots on paper, '.' transparent.
"""
import json, pathlib, sys

HERE = pathlib.Path(__file__).parent


class C:
    def __init__(s, w, h):
        s.w, s.h = w, h
        s.g = [["."] * w for _ in range(h)]

    def px(s, x, y, t):
        if 0 <= x < s.w and 0 <= y < s.h:
            s.g[y][x] = t

    def rect(s, x, y, w, h, t):
        for j in range(y, y + h):
            for i in range(x, x + w):
                s.px(i, j, t)

    def box(s, x, y, w, h, fill, edge="K"):
        s.rect(x, y, w, h, edge)
        s.rect(x + 1, y + 1, w - 2, h - 2, fill)

    def hline(s, x0, x1, y, t):
        for i in range(x0, x1 + 1):
            s.px(i, y, t)

    def vline(s, x, y0, y1, t):
        for j in range(y0, y1 + 1):
            s.px(x, j, t)

    def line(s, x0, y0, x1, y1, t):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for k in range(n + 1):
            s.px(round(x0 + (x1 - x0) * k / n), round(y0 + (y1 - y0) * k / n), t)

    def rows(s):
        return ["".join(r) for r in s.g]


def storage_boxes():
    c = C(24, 24)
    for bx, by, label in ((1, 13, False), (12, 13, False), (6, 3, True)):
        c.box(bx, by, 11, 4, "c")            # lid seen from above
        c.box(bx, by + 3, 11, 8, "P")        # front
        c.hline(bx + 4, bx + 6, by + 5, "K")  # hand hole
        if label:
            c.rect(bx + 3, by + 7, 5, 2, "A")
    c.hline(1, 22, 23, "K")
    return c


def bedding():
    c = C(24, 24)
    for i, (y, fill) in enumerate(((5, "d"), (10, "P"), (15, "d"))):
        x = 2 + (i % 2)
        c.box(x, y, 20, 6, fill)
        c.px(x, y, "."); c.px(x + 19, y, ".")           # soft folded corners
        c.px(x, y + 5, "."); c.px(x + 19, y + 5, ".")
        c.hline(x + 2, x + 17, y + 2, "P" if fill == "d" else "c")  # the fold line
    c.vline(15, 4, 21, "A"); c.vline(16, 4, 21, "A")    # the tie band
    c.hline(1, 22, 22, "c")
    return c


def desk_lamp():
    c = C(24, 24)
    c.box(3, 19, 12, 4, "c")                  # weighted base
    c.hline(5, 12, 19, "P")
    c.line(8, 18, 5, 9, "K"); c.line(9, 18, 6, 9, "K")      # lower arm
    c.box(4, 7, 4, 4, "A")                    # joint
    c.line(7, 8, 14, 4, "K"); c.line(7, 9, 14, 5, "K")      # upper arm
    for y in range(2, 10):                    # cone shade, opening downwards
        half = 1 + (y - 2) * 5 // 7
        c.hline(17 - half, 17 + half, y, "K")
        if 2 < y < 9 and half > 0:
            c.hline(18 - half, 16 + half, y, "P")
    c.hline(16, 18, 1, "K")
    c.hline(13, 21, 10, "A")                  # the lit rim
    for x, y in ((15, 13), (19, 13), (13, 16), (17, 16), (21, 16)):
        c.px(x, y, "K")                       # a few dots of warm, dim light
    return c


def footrest():
    c = C(24, 24)
    # a wedge seen from the side: low at the left, high at the right
    for x in range(2, 22):
        top = 16 - (x - 2) * 8 // 19
        c.vline(x, top, 20, "c" if x > 3 else "K")
        c.px(x, top, "K")
        if (x % 3) == 0:
            c.px(x, top - 1, "K")             # grip ridges
    c.vline(2, 16, 20, "K"); c.vline(21, 8, 20, "K")
    c.hline(2, 21, 20, "K")
    c.box(3, 20, 4, 3, "P"); c.box(16, 20, 4, 3, "P")   # feet
    c.rect(8, 15, 8, 2, "A")                  # the soft-touch label
    return c


def headphones():
    c = C(24, 24)
    for x in range(4, 20):                    # headband arc
        dx = (x - 11.5) / 8
        y = round(11 - 9 * (1 - dx * dx) ** 0.5)
        c.px(x, y, "K"); c.px(x, y + 1, "K")
    c.rect(3, 9, 2, 5, "K"); c.rect(19, 9, 2, 5, "K")
    for x0 in (1, 16):
        c.box(x0, 12, 7, 10, "K")
        c.rect(x0 + 1, 13, 1, 8, "A")         # cushion
        c.rect(x0 + 3, 14, 2, 4, "P")         # shine
        c.px(x0, 12, "."); c.px(x0 + 6, 12, "."); c.px(x0, 21, "."); c.px(x0 + 6, 21, ".")
    return c


def planner():
    c = C(24, 24)
    c.box(5, 2, 15, 20, "P")
    c.rect(5, 2, 3, 20, "K")                  # spine
    for y in range(4, 21, 3):
        c.px(6, y, "P")                       # stitching
    c.rect(9, 5, 9, 5, "c")                   # cover panel
    c.box(10, 6, 7, 3, "P")
    c.vline(16, 2, 21, "A")                   # elastic band
    c.hline(20, 20, 3, "K"); c.vline(20, 3, 22, "K"); c.hline(6, 20, 22, "K")  # page block
    c.vline(12, 22, 23, "A")                  # ribbon marker
    return c


def bottle(kind):
    c = C(16, 28)
    if kind == 0:                             # tall block, ball cap
        c.box(5, 1, 6, 6, "K"); c.rect(6, 2, 2, 2, "P")
        c.box(6, 6, 4, 3, "P")
        c.box(2, 8, 12, 19, "P"); c.rect(3, 14, 10, 12, "c"); c.box(4, 11, 8, 5, "A")
    elif kind == 1:                           # round flask with a bulb atomiser
        c.box(7, 4, 3, 4, "P"); c.line(9, 5, 12, 3, "K"); c.box(11, 1, 4, 4, "A")
        for y in range(8, 27):
            dy = (y - 17.5) / 9.5
            half = round(6.5 * (1 - dy * dy) ** 0.5)
            c.hline(8 - half, 7 + half, y, "K")
            if half > 1:
                c.hline(9 - half, 6 + half, y, "d" if y > 16 else "P")
        c.rect(5, 11, 1, 3, "P")
    elif kind == 2:                           # short wide block, heavy cap
        c.box(3, 3, 10, 8, "K"); c.hline(4, 11, 4, "P")
        c.box(6, 10, 4, 3, "P")
        c.box(1, 12, 14, 15, "P"); c.rect(2, 19, 12, 7, "c"); c.box(3, 14, 10, 4, "A")
    elif kind == 3:                           # slim cylinder
        c.box(6, 1, 4, 7, "A")
        c.box(5, 7, 6, 20, "P"); c.rect(6, 15, 4, 11, "d"); c.vline(6, 8, 14, "c")
        c.hline(5, 10, 13, "K")
    else:                                     # faceted stone
        c.box(5, 2, 6, 5, "K"); c.rect(6, 3, 1, 3, "P")
        c.box(6, 6, 4, 3, "P")
        for y in range(8, 27):
            t = y - 8
            half = min(t // 2 + 3, 7, (26 - y) + 3)
            c.hline(8 - half, 7 + half, y, "K")
            if half > 1:
                c.hline(9 - half, 6 + half, y, "c" if (y < 15) else "P")
        c.line(8, 9, 8, 25, "K"); c.line(3, 16, 12, 16, "K")
        c.rect(9, 18, 3, 4, "A")
    return c


def it_bottle():
    """ScentVault's it bottle (M1-22b): the one design every feed shows; the dupes look nothing like it."""
    c = C(16, 28)
    # a soft pebble: big round accent cap, short ink collar, wide rounded body, an oval label
    for y in range(1, 9):
        dy = (y - 4.5) / 4.0
        half = round(4.2 * max(0.0, 1 - dy * dy) ** 0.5)
        if half: c.hline(8 - half, 7 + half, y, "K")
        if half > 1 and y > 1: c.hline(9 - half, 6 + half, y, "A")
    c.px(6, 3, "P"); c.px(5, 4, "P"); c.px(5, 5, "P")            # cap shine
    c.box(6, 8, 4, 3, "K")
    for y in range(11, 27):
        t = min(y - 11, 26 - y)
        half = 7 if t >= 2 else (6 if t == 1 else 5)
        c.hline(8 - half, 7 + half, y, "K")
        if t >= 1: c.hline(9 - half, 6 + half, y, "P")
    for y in range(13, 25):                                     # the glass shadow on the right
        for x in range(11, 13):
            if (x + y) % 2 == 0: c.px(x, y, "K")
    c.px(3, 13, "K"); c.px(3, 14, "K")
    c.hline(5, 9, 17, "K"); c.hline(5, 9, 21, "K"); c.vline(4, 18, 20, "K"); c.vline(10, 18, 20, "K")
    c.hline(5, 9, 18, "P")
    c.hline(6, 8, 19, "A")                                      # the logo: a single accent dash
    return c


CART = [("cart_boxes", storage_boxes), ("cart_bedding", bedding), ("cart_lamp", desk_lamp),
        ("cart_footrest", footrest), ("cart_headphones", headphones), ("cart_planner", planner)]
BOTTLES = [("scent_bottle_%d" % i, (lambda i=i: bottle(i))) for i in range(5)]
SHEET = (240, 30)


def build():
    items, slots = [], {}
    for i, (n, f) in enumerate(CART):
        items.append((n, i * 25, 0, f()))
    for i, (n, f) in enumerate(BOTTLES):
        items.append((n, 152 + i * 17, 0, f()))
    for n, x, y, c in items:
        slots[n] = [x, y, c.w, c.h]
    return items, slots


def main():
    items, slots = build()
    js = ["// tools/pixelwright/ink/shop_items.js - generated by shop_items.py (M1-21); do not edit by hand.",
          "// Shop thumbnails on one %dx%d sheet: tokens K ink, P paper, A accent, c checker, d dots." % SHEET,
          'const C = { P: "warm.3", K: "outline", A: "red" };',
          "const S = " + json.dumps({n: [x, y, c.rows()] for n, x, y, c in items}, separators=(",", ":")) + ";",
          'k.rect(0, 0, %d, %d, "transparent", { filled: true });' % (SHEET[0] - 1, SHEET[1] - 1),
          "for (const n in S) { const [ox, oy, rows] = S[n]; rows.forEach((r, y) => [...r].forEach((ch, x) => {",
          "  const X = ox + x, Y = oy + y;",
          "  const t = ch === 'c' ? ((X + Y) % 2 ? 'P' : 'K') : ch === 'd' ? ((X % 2 === 0 && Y % 2 === 0 && (X + Y) % 4 === 0) ? 'K' : 'P') : ch;",
          "  if (C[t]) k.px(X, Y, C[t]);",
          "})); }"]
    (HERE / "shop_items.js").write_text("\n".join(js) + "\n")
    it = it_bottle()
    (HERE / "shop_it.js").write_text("\n".join([
        "// tools/pixelwright/ink/shop_it.js - generated by shop_items.py (M1-22b); the it bottle, 16x28.",
        js[2], "const R = " + json.dumps(it.rows()) + ";",
        'k.rect(0, 0, 15, 27, "transparent", { filled: true });',
        "R.forEach((r, y) => [...r].forEach((ch, x) => { if (C[ch]) k.px(x, y, C[ch]); }));"]) + "\n")
    (HERE / "shop_slots.json").write_text(json.dumps(slots, indent=1) + "\n")
    if "--preview" in sys.argv:
        from PIL import Image
        col = {"K": (28, 24, 32, 255), "P": (246, 214, 200, 255), "A": (201, 88, 74, 255)}
        im = Image.new("RGBA", SHEET, (120, 140, 120, 255))
        for n, ox, oy, c in items:
            for y, r in enumerate(c.rows()):
                for x, ch in enumerate(r):
                    X, Y = ox + x, oy + y
                    t = ("P" if (X + Y) % 2 else "K") if ch == "c" else (("K" if X % 2 == 0 and Y % 2 == 0 and (X + Y) % 4 == 0 else "P") if ch == "d" else ch)
                    if t in col:
                        im.putpixel((X, Y), col[t])
        im.resize((SHEET[0] * 6, SHEET[1] * 6), Image.NEAREST).save(sys.argv[-1])
    print(len(js[3]), "chars of data")


if __name__ == "__main__":
    main()
