"""Avocado pit tree in three inks (M1-17), 64x88 per health tier, in the converted terracotta pot.

A cracked pit sits half sunk at the rim; a thin trunk rises from its split, and long oval leaves
hang from it on short stalks, alternating sides, crowding into a crown at the top. Healthy leaves
are ink with a paper midrib and sparse paper dots on the lit half; sick leaves turn accent with
ink rot specks and hang lower; the last tier is a bare trunk with dry leaves on the floor.
Keys: K ink, A accent, P paper, '.' clear. Shares the pot, raster and ink rules with monstera.py.
"""
import math, sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
from monstera import Leaf, W, H, POT_TOP, pot_rows, put, stem   # noqa: E402
from convert import image                                       # noqa: E402


class Oval(Leaf):
    """A long pointed oval (no splits, no holes), widest a third of the way out."""

    def inside(self, x, y):
        u, v = self.local(x, y)
        if not (0 <= u <= self.L):
            return None
        t = u / self.L
        half = self.Wd * (math.sin(math.pi * t) ** 0.7) * (1.15 - 0.3 * t)
        return (u, v) if abs(v) <= half else None


def pit(rows):
    """The seed at the rim: an ink-ringed paper oval with an ink crack where the trunk comes out."""
    cx, cy, rx, ry = 32, 50.5, 4.2, 3.6
    for y in range(44, 56):
        for x in range(25, 40):
            d = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2
            if d <= 1:
                edge = d > 0.55 or y + 0.5 > cy + 1.5
                put(rows, x, y, 'K' if edge else ('A' if x > cx else 'P'))
    for y in range(47, 53):
        put(rows, 32, y, 'K')                      # the crack the trunk grows from


def draw(trunk, leaves, fallen=(), lean=0.0):
    rows = ['.' * W for _ in range(H)]
    top = trunk
    for y in range(top, 49):                       # 2-px trunk, leaning a little towards the top
        x = 32 + round(lean * (49 - y) / max(1, 49 - top))
        put(rows, x, y, 'K')
        put(rows, x - 1, y, 'K' if y > top + 1 else '.')
    for (sx, sy), (lx, ly) in [(lf.stalk, (lf.bx, lf.by)) for lf in leaves]:
        stem(rows, (sx, sy), (lx, ly))
    for lf in leaves:
        cover = {}
        for y in range(H):
            for x in range(W):
                uv = lf.inside(x, y)
                if uv:
                    cover[(x, y)] = lf.ink(x, y, uv)
        for (x, y) in cover:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = (x + dx, y + dy)
                if q not in cover and 0 <= q[0] < W and 0 <= q[1] < H and rows[q[1]][q[0]] != '.':
                    put(rows, q[0], q[1], 'P')
        for (x, y), c in cover.items():
            put(rows, x, y, c)
    pot = pot_rows()
    for y in range(POT_TOP, H):
        for x in range(W):
            if pot[y][x] != '.':
                put(rows, x, y, pot[y][x])
    pit(rows)
    for (x, y, c) in fallen:
        put(rows, x, y, c)
    return rows


def leaf(node, side, angle, length, width, sick=0.0, curl=0.0, stalk=3):
    """A leaf on a short stalk from trunk node (x, y); side -1 left, 1 right; angle from horizontal, + = down."""
    nx, ny = node
    a = angle if side > 0 else 180 - angle
    bx = nx + side * stalk
    by = ny + 1
    lf = Oval((bx, by), a, length, width, splits=0, holes=0, sick=sick, curl=curl * side)
    lf.stalk = (nx, ny)
    return lf


def crown(spec, sick=0.0, droop=0.0, curl=0.15):
    """Leaves from trunk nodes: (y, side, angle, length, width); droop adds to every angle."""
    return [leaf((32, y), side, ang + droop, ln, wd, sick=sick, curl=curl) for y, side, ang, ln, wd in spec]


FULL = [(30, -1, 58, 17, 4.2), (28, 1, 52, 18, 4.4), (25, -1, 36, 21, 5.0), (22, 1, 26, 22, 5.0),
        (19, -1, 8, 22, 5.0), (16, 1, -6, 21, 4.8), (13, -1, -46, 15, 4.2), (12, 1, -62, 12, 3.8)]

TIERS = {
    4: dict(trunk=9, leaves=crown(FULL)),
    3: dict(trunk=12, leaves=crown([(y + 3, sd, a, ln - 1, wd) for y, sd, a, ln, wd in FULL[2:]], droop=10)),
    2: dict(trunk=16, leaves=crown([(y + 6, sd, a, ln - 2, wd - 0.4) for y, sd, a, ln, wd in FULL[2:7]],
                                   sick=0.2, droop=30, curl=0.3)),
    1: dict(trunk=16, leaves=[leaf((32, 22), 1, 72, 17, 4.0, sick=0.5, curl=0.3),
                              leaf((32, 27), -1, 78, 16, 4.0, sick=0.5, curl=0.3)],
            fallen=[(x, 87, 'A') for x in range(3, 11)] + [(5, 86, 'A'), (6, 86, 'K'), (7, 86, 'A')]),
    0: dict(trunk=16, leaves=[],
            fallen=[(x, 87, 'K') for x in range(2, 9)] + [(4, 86, 'A'), (6, 86, 'K'),
                    (54, 87, 'A'), (55, 87, 'K'), (56, 87, 'A'), (57, 87, 'A'), (55, 86, 'A')]),
}


def tier(n):
    t = TIERS[n]
    return draw(t['trunk'], t['leaves'], t.get('fallen', ()), t.get('lean', 0.0))


if __name__ == '__main__':
    from PIL import Image
    sets = [{'P': (214, 228, 255), 'A': (47, 91, 234), 'K': (16, 24, 48)}, None]
    out = Image.new('RGBA', (5 * 70, 2 * 94), (0, 0, 0, 255))
    for r, cs in enumerate(sets):
        bg = cs['P'] if cs else (255, 226, 194)
        out.paste(bg + (255,), (0, r * 94, 350, r * 94 + 88))
        for n in range(5):
            out.alpha_composite(image(tier(n), cs), (n * 70, r * 94))
    out.resize((350 * 4, 188 * 4), Image.NEAREST).save(sys.argv[1] if len(sys.argv) > 1 else 'avocado.png')
