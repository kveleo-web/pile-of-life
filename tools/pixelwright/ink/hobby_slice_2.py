"""Slice the studio export of hobby_sheet into assets/raw (M1-38), checking every pixel against
hobby_items_2.py first. Exits 1 on any mismatch."""
import pathlib, sys
from PIL import Image
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import hobby_items_2 as ci

ROOT = pathlib.Path(__file__).resolve().parents[3]
COL = {"K": (28, 24, 32, 255), "P": (246, 214, 200, 255), "A": (201, 88, 74, 255)}


def main():
    sheet = Image.open(pathlib.Path(__file__).parent / "src/hobby_sheet_2.png").convert("RGBA")
    bad = 0
    for n, ox, c in ci.build():
        out = Image.new("RGBA", (c.w, c.h), (0, 0, 0, 0))
        for y, r in enumerate(c.rows()):
            for x, ch in enumerate(r):
                got = sheet.getpixel((ox + x, y))
                want = COL.get(ch)
                if (want is None and got[3] != 0) or (want is not None and got != want):
                    bad += 1
                if got[3]:
                    out.putpixel((x, y), got)
        out.save(ROOT / "assets/raw" / (n + ".png"))
    print("mismatched pixels:", bad)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
