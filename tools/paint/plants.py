#!/usr/bin/env python3
"""The desk plants stand in front of a black wall since M3-01, so their ink leaves get a one-pixel
rim of light. Running it again changes nothing: the rim is not ink, so it grows no rim itself."""
from PIL import Image
from canvas import ROOT, V1
from ink import M
K, T = V1[M["K"]], V1[M["T"]]
for f in sorted((ROOT / "assets/raw").glob("*_tier_[0-4].png")):
    im = Image.open(f).convert("RGBA"); p = im.load(); w, h = im.size
    dark = lambda x, y: 0 <= x < w and 0 <= y < h and p[x, y][3] and sum(p[x, y][:3]) < 200
    add = [(x, y) for y in range(h) for x in range(w) if not p[x, y][3] and any(dark(x + i, y + j) for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for q in add: p[q] = T + (255,)
    im.save(f)
print("plants")
