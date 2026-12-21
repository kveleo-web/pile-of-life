"""Slice the studio export of shop_ink_sheet into assets/raw (M1-21), checking every pixel
against shop_items.py first. Exits 1 on any mismatch."""
import pathlib, sys
from PIL import Image
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import shop_items as si

ROOT = pathlib.Path(__file__).resolve().parents[3]
COL = {"K": (28, 24, 32, 255), "P": (246, 214, 200, 255), "A": (201, 88, 74, 255)}


def main():
    sheet = Image.open(pathlib.Path(__file__).parent / "src/shop_ink_sheet.png").convert("RGBA")
    items, _ = si.build()
    bad = 0
    for n, ox, oy, c in items:
        out = Image.new("RGBA", (c.w, c.h), (0, 0, 0, 0))
        for y, r in enumerate(c.rows()):
            for x, ch in enumerate(r):
                X, Y = ox + x, oy + y
                t = ("P" if (X + Y) % 2 else "K") if ch == "c" else \
                    (("K" if X % 2 == 0 and Y % 2 == 0 and (X + Y) % 4 == 0 else "P") if ch == "d" else ch)
                want = COL.get(t, None)
                got = sheet.getpixel((X, Y))
                if (want is None and got[3] != 0) or (want is not None and got != want):
                    bad += 1
                if got[3]:
                    out.putpixel((x, y), got)
        out.save(ROOT / "assets/raw" / (n + ".png"))
    # the it bottle has its own studio sprite (M1-22b)
    it = Image.open(pathlib.Path(__file__).parent / "src/scent_it_bottle.png").convert("RGBA")
    for y, r in enumerate(si.it_bottle().rows()):
        for x, ch in enumerate(r):
            got = it.getpixel((x, y))
            if (ch not in COL and got[3] != 0) or (ch in COL and got != COL[ch]):
                bad += 1
    it.save(ROOT / "assets/raw/scent_it_bottle.png")
    print("mismatched pixels:", bad)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
