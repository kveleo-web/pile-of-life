"""Ink kit (M2-03): five inks and nothing else. K ink, P paper, T mid tone, A accent, B second
colour. Curves are walked as one-pixel lines with the corners taken out; masses are solid;
anything in between is screentone on the pixel grid. No outlines are added automatically."""
from canvas import Canvas, M
INK = {"K": "ink", "P": "paper", "T": "shade", "A": "acc", "B": "blue"}
for k, v in INK.items():
    M[k] = M[v]


def curve(pts, closed=False, n=14):
    """Catmull-Rom through the points."""
    out, L = [], len(pts)
    rng = range(L if closed else L - 1)
    g = (lambda i: pts[i % L]) if closed else (lambda i: pts[min(max(i, 0), L - 1)])
    for i in rng:
        p0, p1, p2, p3 = g(i - 1), g(i), g(i + 1), g(i + 2)
        for k in range(n):
            t = k / n
            out.append(tuple(.5 * (2 * p1[a] + (p2[a] - p0[a]) * t + (2 * p0[a] - 5 * p1[a] + 4 * p2[a] - p3[a]) * t * t
                                   + (3 * p1[a] - p0[a] - 3 * p2[a] + p3[a]) * t ** 3) for a in (0, 1)))
    if not closed:
        out.append(pts[-1])
    return out


class Ink(Canvas):
    warp = None                                         # a point -> point map applied to every shape

    def w_(self, pts):
        return [self.warp(*p) for p in pts] if self.warp else pts

    def poly(self, pts, c, curve=0, on=None):
        return Canvas.poly(self, self.w_(pts), c, curve, on)

    def ell(self, cx, cy, rx, ry, c, on=None):
        (cx, cy), = self.w_([(cx, cy)])
        return Canvas.ell(self, cx, cy, rx, ry, c, on)

    def path(self, pts, c="K", w=1, sharp=False):
        pts = self.w_(pts if sharp else curve(pts))
        cells = []
        for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
            x0, y0, x1, y1 = (int(v // 1) for v in (x0, y0, x1, y1))
            n = max(abs(x1 - x0), abs(y1 - y0), 1)
            for i in range(n + 1):
                q = (round(x0 + (x1 - x0) * i / n), round(y0 + (y1 - y0) * i / n))
                if not cells or cells[-1] != q:
                    cells.append(q)
        i = 1
        while i < len(cells) - 1:                       # drop the elbow of every L
            a, b, d = cells[i - 1], cells[i], cells[i + 1]
            if abs(a[0] - d[0]) == 1 and abs(a[1] - d[1]) == 1 and (a[0] == b[0] or a[1] == b[1]):
                cells.pop(i)
            else:
                i += 1
        for x, y in cells:
            for k in range(w):
                self.put(x, y + k, M[c])
        return cells

    def mass(self, pts, c="K", sharp=False, on=None, line=None):
        p = pts if sharp else curve(pts, True)
        cells = self.poly(p, c, on=on)
        if line:
            self.path(p + [p[0]], line, sharp=True)
        return cells

    def lock(self, pts, w, c="K"):
        """A tapering stroke: a lock of hair, a crease, a brow."""
        p = curve(pts); n = len(p) - 1
        import math
        L, R = [], []
        for i, (x, y) in enumerate(p):
            a, b = p[max(i - 1, 0)], p[min(i + 1, n)]
            d = math.hypot(b[0] - a[0], b[1] - a[1]) or 1
            r = w / 2 * math.sin(math.pi * min(1, .15 + .85 * i / n)) if n else 0
            nx, ny = -(b[1] - a[1]) / d * r, (b[0] - a[0]) / d * r
            L.append((x + nx, y + ny)); R.append((x - nx, y - ny))
        return self.poly(L + R[::-1], c)

    def tone(self, cells, a, kind="chk", on=None):
        f = {"chk": lambda x, y: (x + y) & 1, "dot": lambda x, y: x % 2 == 0 and y % 2 == 0 and ((x // 2 + y // 2) & 1) == 0,
             "grid": lambda x, y: x % 2 == 0 and y % 2 == 0, "line": lambda x, y: y % 2 == 0, "diag": lambda x, y: (x + y) % 4 == 0}[kind]
        self.fill([q for q in cells if f(*q)], a, on)
