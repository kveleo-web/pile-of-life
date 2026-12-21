"""Check the studio export of icon_secondly against icon_secondly.js pixel for pixel (M1-29),
then write assets/raw/icon_secondly.png. Exits 1 on any mismatch."""
import pathlib, re, sys
from PIL import Image

HERE = pathlib.Path(__file__).parent
ROOT = HERE.resolve().parents[2]
COL = {"K": (28, 24, 32, 255), "P": (246, 214, 200, 255), "A": (201, 88, 74, 255)}


def main():
    rows = re.findall(r'"([.AKP]{16})"', (HERE / "icon_secondly.js").read_text())
    im = Image.open(HERE / "src/icon_secondly.png").convert("RGBA")
    bad = 0
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            got = im.getpixel((x, y))
            if (ch not in COL and got[3] != 0) or (ch in COL and got != COL[ch]):
                bad += 1
    im.save(ROOT / "assets/raw/icon_secondly.png")
    print("mismatched pixels:", bad)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
