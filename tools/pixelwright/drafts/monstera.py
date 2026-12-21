"""Monstera in three inks (M1-17), 64x88 per health tier, in the converted terracotta pot.

Leaves are drawn analytically: a broad heart along a midrib, split from the edge towards the tip,
holes along the midrib, then rasterised at pixel centres (hard edges, no anti-aliasing).
Healthy leaves are ink masses folded at the midrib: the lit half carries paper dots, the shade
half is solid, the midrib is a paper line, and a 1-px paper gap separates a leaf from whatever
is behind it. Sick leaves turn accent with ink rot dots and sag; the last tier is bare stems.
Keys: K ink, A accent, P paper, '.' clear.
"""
import math, sys, pathlib
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parents[1] / 'ink'))
from convert import convert, image   # noqa: E402

W, H = 64, 88
POT_TOP = 53


def pot_rows():
    rows = convert('plant_tier_4')
    return ['.' * W] * POT_TOP + rows[POT_TOP:]


def dot(x, y):
    return x % 2 == 0 and y % 2 == 0 and ((x // 2 + y // 2) % 2 == 0)


class Leaf:
    def __init__(self, base, angle, length, width, splits=3, holes=2, sick=0.0, curl=0.0):
        self.bx, self.by = base
        self.a = math.radians(angle)          # 0 = pointing right, -90 = straight up
        self.L, self.Wd = length, width
        self.splits, self.holes, self.sick, self.curl = splits, holes, sick, curl

    def local(self, x, y):
        dx, dy = x + 0.5 - self.bx, y + 0.5 - self.by
        u = dx * math.cos(self.a) + dy * math.sin(self.a)
        v = -dx * math.sin(self.a) + dy * math.cos(self.a)
        # a sick leaf droops: its far half bends down (in local terms, towards +v)
        v -= self.curl * (max(u, 0) / self.L) ** 2 * self.L * 0.5
        return u, v

    def inside(self, x, y):
        u, v = self.local(x, y)
        if not (0 <= u <= self.L):
            return None
        t = u / self.L
        half = self.Wd * math.sin(math.pi * min(1.0, t * 0.92 + 0.08)) ** 0.55
        if t < 0.18:                               # heart-shaped base: lobes either side of the stem
            half *= 0.75 + 0.25 * (t / 0.18)
        if abs(v) > half:
            return None
        # splits: from the edge inwards, slanting toward the tip, stopping short of the midrib
        for i in range(self.splits):
            s = 0.3 + i * (0.5 / max(1, self.splits))
            edge_u = s * self.L
            for side in (-1, 1):
                if v * side > 2:
                    depth = (abs(v) - 2) / max(1.0, half - 2)
                    if abs(u - (edge_u + depth * 4.0)) < 0.6 + depth * 0.6 and depth > 0.3:
                        return None
        for i in range(self.holes):                # oval holes near the midrib
            hu = (0.35 + i * 0.22) * self.L
            for side in (-1, 1):
                if (u - hu) ** 2 / 2.2 + (v - side * 3.2) ** 2 / 1.1 < 1:
                    return None
        return u, v

    def ink(self, x, y, uv):
        u, v = uv
        if abs(v) < 0.6 and u > 2:
            return 'P'                             # midrib
        if self.sick > 0:
            if dot(x, y) and ((x * 7 + y * 13) % 10) < self.sick * 10:
                return 'K'                         # rot specks
            return 'A' if v > 0 or (x + y) % 2 else 'P'
        sparse = x % 4 == 0 and y % 4 == 0 and ((x // 4 + y // 4) % 2 == 0)
        return 'K' if v > 0 else ('P' if sparse else 'K')


def stem(rows, a, b, bend=0.0, col='K'):
    (x0, y0), (x1, y1) = a, b
    n = int(max(abs(x1 - x0), abs(y1 - y0)) * 1.5) + 1
    for i in range(n + 1):
        t = i / n
        x = x0 + (x1 - x0) * t + bend * math.sin(math.pi * t)
        y = y0 + (y1 - y0) * t
        put(rows, round(x), round(y), col)


def put(rows, x, y, c):
    if 0 <= x < W and 0 <= y < H:
        r = rows[y]
        rows[y] = r[:x] + c + r[x + 1:]


def draw(leaves, stems, fallen=(), front=()):
    rows = ['.' * W for _ in range(H)]
    for a, b, bend in stems:
        stem(rows, a, b, bend)
    for lf in leaves:                              # back to front, each with a paper gap round it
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
    for lf in front:                               # leaves hanging over the pot rim
        for y in range(H):
            for x in range(W):
                uv = lf.inside(x, y)
                if uv:
                    put(rows, x, y, lf.ink(x, y, uv))
    for (x, y, c) in fallen:
        put(rows, x, y, c)
    return rows


S = (32, 56)    # where the stems leave the soil
TIERS = {
    4: dict(stems=[(S, (34, 32), 0), (S, (24, 40), -1), (S, (41, 39), 1), (S, (26, 50), 0), (S, (39, 50), 0)],
            leaves=[Leaf((34, 32), -98, 27, 13), Leaf((24, 40), -158, 26, 12), Leaf((41, 39), -24, 26, 12),
                    Leaf((26, 50), 168, 20, 10, splits=2, holes=1), Leaf((39, 50), 12, 20, 10, splits=2, holes=1)]),
    3: dict(stems=[(S, (33, 34), 0), (S, (25, 42), -1), (S, (40, 41), 1), (S, (39, 50), 0)],
            leaves=[Leaf((33, 34), -102, 24, 12), Leaf((25, 42), -162, 24, 11), Leaf((40, 41), -20, 24, 11),
                    Leaf((39, 50), 14, 18, 9, splits=2, holes=1)]),
    2: dict(stems=[(S, (25, 40), -2), (S, (40, 39), 2), (S, (32, 32), 1)],
            leaves=[Leaf((32, 32), -112, 20, 10, sick=0.15, curl=0.2), Leaf((25, 40), -178, 22, 10, sick=0.25, curl=0.35),
                    Leaf((40, 39), -2, 22, 10, sick=0.25, curl=0.35)]),
    1: dict(stems=[(S, (24, 44), -3), (S, (41, 43), 3)],
            leaves=[Leaf((41, 43), 22, 18, 9, splits=2, holes=1, sick=0.5, curl=0.6)],
            front=[Leaf((24, 44), 158, 18, 9, splits=2, holes=1, sick=0.5, curl=-0.6)],
            fallen=[(x, 87, 'A') for x in range(2, 8)] + [(3, 86, 'K'), (5, 86, 'A'), (6, 86, 'A')]),
    0: dict(stems=[(S, (24, 40), -3), (S, (41, 38), 3), (S, (33, 33), 1)],
            leaves=[Leaf((41, 38), 60, 10, 5, splits=1, holes=0, sick=0.9, curl=0.8)],
            fallen=[(x, 87, 'K') for x in range(1, 7)] + [(2, 86, 'A'), (4, 86, 'K'),
                    (57, 87, 'A'), (58, 87, 'A'), (59, 87, 'K'), (58, 86, 'A')]),
}


def tier(n):
    t = TIERS[n]
    return draw(t['leaves'], t['stems'], t.get('fallen', ()), t.get('front', ()))


if __name__ == '__main__':
    from PIL import Image
    sets = [{'P': (214, 228, 255), 'A': (47, 91, 234), 'K': (16, 24, 48)}, None]
    out = Image.new('RGBA', (5 * 70, 2 * 94), (0, 0, 0, 255))
    for r, cs in enumerate(sets):
        bg = cs['P'] if cs else (255, 226, 194)
        out.paste(bg + (255,), (0, r * 94, 350, r * 94 + 88))
        for n in range(5):
            out.alpha_composite(image(tier(n), cs), (n * 70, r * 94))
    out.resize((350 * 4, 188 * 4), Image.NEAREST).save(sys.argv[1] if len(sys.argv) > 1 else 'monstera.png')
