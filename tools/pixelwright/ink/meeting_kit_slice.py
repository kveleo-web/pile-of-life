"""Slice the studio export of meeting_kit into assets/raw (M1-43), checking every pixel against
meeting_kit.py first. Exits 1 on any mismatch."""
import pathlib, sys
from PIL import Image
sys.path.insert(0, str(pathlib.Path(__file__).parent))
import meeting_kit as pt

ROOT = pathlib.Path(__file__).resolve().parents[3]
COL = {"K": (28, 24, 32, 255), "P": (246, 214, 200, 255), "A": (201, 88, 74, 255)}


def main():
    sheet = Image.open(pathlib.Path(__file__).parent / "src/meeting_kit.png").convert("RGBA")
    bad = 0
    for n, ox, rows in pt.SLOTS:
        out = Image.new("RGBA", (len(rows[0]), len(rows)), (0, 0, 0, 0))
        for y, r in enumerate(rows):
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
