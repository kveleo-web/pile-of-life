"""Painter for the painted style (M2-01). Everything is an index into palette.hex, by material name
(tools/regrade.py MEAN). Shapes are filled at 8x and brought down by majority, so curves land on
clean pixels; details are set pixel by pixel. Files are written in the raws' design colours
(palette_v1.hex, same index), which tools/pixel_pipeline.py turns into palette.hex."""
import pathlib, sys
from PIL import Image, ImageDraw
ROOT = pathlib.Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from regrade import M
V1 = [tuple(int(l[i:i + 2], 16) for i in (0, 2, 4)) for l in (ROOT / "assets/palette_v1.hex").read_text().split()]
S = 8
BAYER = [[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]


def smooth(pts, n=3):
    for _ in range(n):
        out = []
        for i in range(len(pts)):
            a, b = pts[i], pts[(i + 1) % len(pts)]
            out += [(a[0] * .75 + b[0] * .25, a[1] * .75 + b[1] * .25), (a[0] * .25 + b[0] * .75, a[1] * .25 + b[1] * .75)]
        pts = out
    return pts


class Canvas:
    def __init__(self, w, h):
        self.w, self.h, self.px = w, h, {}

    def get(self, x, y):
        return self.px.get((x, y))

    def put(self, x, y, c):
        if 0 <= x < self.w and 0 <= y < self.h:
            if c is None:
                self.px.pop((x, y), None)
            else:
                self.px[(x, y)] = c

    def mask(self, draw):
        im = Image.new("L", (self.w * S, self.h * S), 0)
        draw(ImageDraw.Draw(im))
        im = im.resize((self.w, self.h), Image.BOX)
        p = im.load()
        return {(x, y) for y in range(self.h) for x in range(self.w) if p[x, y] >= 128}

    def fill(self, cells, c, on=None):
        """c: a material, or a function (x, y) -> material. on: only over these materials."""
        for (x, y) in cells:
            if on is None or self.get(x, y) in [M[o] for o in on]:
                v = c(x, y) if callable(c) else c
                if v:
                    self.put(x, y, M[v])
        return cells

    def poly(self, pts, c, curve=0, on=None):
        pts = smooth(pts, curve) if curve else pts
        return self.fill(self.mask(lambda d: d.polygon([(x * S, y * S) for x, y in pts], fill=255)), c, on)

    def ell(self, cx, cy, rx, ry, c, on=None):
        return self.fill(self.mask(lambda d: d.ellipse([(cx - rx) * S, (cy - ry) * S, (cx + rx) * S, (cy + ry) * S], fill=255)), c, on)

    def rect(self, x, y, w, h, c, on=None):
        return self.fill({(i, j) for i in range(x, x + w) for j in range(y, y + h)}, c, on)

    def line(self, x0, y0, x1, y1, c):
        n = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(n + 1):
            self.put(round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n), M[c])

    def stamp(self, x0, y0, rows, key):
        for j, r in enumerate(rows):
            for i, ch in enumerate(r):
                if ch in key:
                    self.put(x0 + i, y0 + j, M[key[ch]])

    def outline(self, c="void", bottom=False):
        add = [(x, y) for y in range(self.h) for x in range(self.w) if (x, y) not in self.px
               and any((x + i, y + j) in self.px for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
        for q in add:
            self.px[q] = M[c]

    def save(self, id):
        im = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        for (x, y), c in self.px.items():
            im.putpixel((x, y), V1[c] + (255,))
        im.save(ROOT / "assets/raw" / f"{id}.png")


def chk(a, b):
    return lambda x, y: a if (x + y) & 1 else b


def dots(fg, bg):
    return lambda x, y: fg if x % 2 == 0 and y % 2 == 0 and ((x // 2 + y // 2) & 1) == 0 else bg


def ramp(cols, y0, y1, horiz=False):
    """A dithered gradient through the materials, top to bottom."""
    def f(x, y):
        v = (x if horiz else y)
        t = min(max((v - y0) / (y1 - y0), 0), .9999) * (len(cols) - 1)
        i = int(t)
        return cols[i + 1] if t - i > (BAYER[y & 3][x & 3] + .5) / 16 else cols[i]
    return f
