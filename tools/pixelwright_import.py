#!/usr/bin/env python3
"""Turn Pixelwright MCP pixel dumps into raw PNGs for the pipeline.

Pixelwright (image/pixel MCP) draws in its studio; `pixels_read layerId=all` returns the composed
sprite as text rows plus a legend. Those dumps are saved verbatim under
assets/raw/pixelwright/<id>.txt (provenance: project id, asset id), and this script writes
assets/raw/<id>.png at 1x with a transparent background. tools/pixel_pipeline.py then validates
and quantizes them like any other raw image (here a no-op: the studio palette is palette.hex).

Dump format: '#' comment lines, rows ('.' = transparent, '|' ignored), one 'legend:' line
of key=rrggbb pairs.

usage: python3 tools/pixelwright_import.py            # every dump
       python3 tools/pixelwright_import.py plant_tier_4
"""
import pathlib, sys
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
DUMPS = ROOT / "assets" / "raw" / "pixelwright"


def load(path):
    rows, legend = [], {}
    for line in path.read_text().splitlines():
        line = line.strip()
        if not line or line.startswith("#"):
            continue
        if line.startswith("legend:"):
            for pair in line[len("legend:"):].split():
                key, hexv = pair.split("=")
                legend[key] = tuple(int(hexv[i:i + 2], 16) for i in (0, 2, 4))
            continue
        rows.append(line.replace("|", ""))
    w = len(rows[0])
    if any(len(r) != w for r in rows):
        raise ValueError(f"{path.name}: ragged rows")
    img = Image.new("RGBA", (w, len(rows)), (0, 0, 0, 0))
    px = img.load()
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch != ".":
                px[x, y] = legend[ch] + (255,)
    return img


def main():
    only = set(sys.argv[1:])
    for dump in sorted(DUMPS.glob("*.txt")):
        if only and dump.stem not in only:
            continue
        img = load(dump)
        out = ROOT / "assets" / "raw" / f"{dump.stem}.png"
        img.save(out)
        print(f"raw  {dump.stem:<20} {img.width}x{img.height}  <- pixelwright")


if __name__ == "__main__":
    main()
