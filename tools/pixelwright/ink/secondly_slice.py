"""Check the studio exports of the 16x16 app icons drawn from a row script (icon_secondly M1-29,
icon_rungs M1-32) against their .js pixel for pixel, then write assets/raw. Exits 1 on any mismatch."""
import pathlib, re, sys
from PIL import Image

HERE = pathlib.Path(__file__).parent
ROOT = HERE.resolve().parents[2]
COL = {"K": (28, 24, 32, 255), "P": (246, 214, 200, 255), "A": (201, 88, 74, 255)}


def main():
    bad = 0
    for name in ["icon_secondly", "icon_rungs"]:
        rows = re.findall(r'"([.AKP]{16})"', (HERE / f"{name}.js").read_text())
        im = Image.open(HERE / f"src/{name}.png").convert("RGBA")
        for y, r in enumerate(rows):
            for x, ch in enumerate(r):
                got = im.getpixel((x, y))
                if (ch not in COL and got[3] != 0) or (ch in COL and got != COL[ch]):
                    bad += 1
        im.save(ROOT / f"assets/raw/{name}.png")
    print("mismatched pixels:", bad)
    sys.exit(1 if bad else 0)


if __name__ == "__main__":
    main()
