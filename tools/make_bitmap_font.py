#!/usr/bin/env python3
"""Rasterize Departure Mono (OFL) once, at its native pixel size, into BMFont files Godot imports.

Why: a calm face for long texts (M3-03; Pixelify Sans before that: its open r, crossed f and S-like
5 were tiring). Departure Mono is drawn on a pixel grid at 11 px. Here every glyph gets its ink
width + TRACKING as advance, so it sets like a proportional face and every pixel lands on the grid.

Deterministic: same font file + same settings -> byte-identical .png/.fnt.
Output: assets/fonts/pile_<style>.png + .fnt   (derived font, renamed per OFL; see OFL-DepartureMono.txt)
"""
import sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "assets/fonts/DepartureMono-Regular.otf"
SIZE = 11            # the size it is drawn for: one design pixel = one screen pixel
TRACKING = 1
SPACE = 3
LINE_HEIGHT = 14
CHARS = [chr(c) for c in range(32, 127)] + list("’‘“”…–—é·×€£›‹")
# glyphs set by hand: {char: rows}; none needed since M3-03
OVERRIDES = {}
# a smear closes these up in bold, so they are set by hand; the last row stands on the baseline
BOLD = {
    "m": ["######.", "##.#.##", "##.#.##", "##.#.##", "##.#.##", "##.#.##"],
    "w": ["##.#.##", "##.#.##", "##.#.##", "##.#.##", "#######", ".##.##."],
    "M": ["##...##", "###.###", "#######", "##.#.##", "##.#.##", "##...##", "##...##", "##...##"],
    "W": ["##...##", "##...##", "##.#.##", "##.#.##", "##.#.##", "#######", "###.###", "##...##"],
}
OVERRIDE_TOP = 4
# bold is a 1-px smear (classic pixel bold)
STYLES = {"regular": False, "bold": True}


def build(style: str, smear: bool, out_dir: Path) -> None:
    font = ImageFont.truetype(str(SRC), SIZE)
    ascent, _ = font.getmetrics()
    glyphs = []
    for ch in CHARS:
        if ch == " ":
            glyphs.append((ch, None, 0, SPACE))
            continue
        img = Image.new("L", (SIZE * 3, LINE_HEIGHT + 6), 0)
        d = ImageDraw.Draw(img)
        d.fontmode = "1"
        if ch in OVERRIDES:
            for y, row in enumerate(OVERRIDES[ch]):
                for x, c in enumerate(row):
                    if c == "#":
                        for sx in ((0, 1) if smear else (0,)):
                            img.putpixel((SIZE + x + sx, OVERRIDE_TOP + y), 255)
        elif smear and ch in BOLD:
            d.text((SIZE, 0), ch, font=font, fill=255)
            top = img.getbbox()[3] - len(BOLD[ch])
            img.paste(0, (0, 0) + img.size)
            for y, row in enumerate(BOLD[ch]):
                for x, c in enumerate(row):
                    if c == "#":
                        img.putpixel((SIZE + x, top + y), 255)
        else:
            d.text((SIZE, 0), ch, font=font, fill=255)
            if smear:
                d.text((SIZE + 1, 0), ch, font=font, fill=255)
        bb = img.getbbox()
        if bb is None:
            continue
        x0, _, x1, _ = bb
        glyph = img.crop((x0, 0, x1, LINE_HEIGHT + 6)).point(lambda v: 255 if v >= 128 else 0)
        glyphs.append((ch, glyph, x0 - SIZE, (x1 - x0) + TRACKING))
    # pack in one row-major atlas
    cols, cell_h = 16, LINE_HEIGHT + 6
    cell_w = max(g[1].width for g in glyphs if g[1] is not None) + 1
    rows = (len(glyphs) + cols - 1) // cols
    atlas = Image.new("RGBA", (cols * cell_w, rows * cell_h), (0, 0, 0, 0))
    lines = []
    for i, (ch, g, _off, adv) in enumerate(glyphs):
        x, y = (i % cols) * cell_w, (i // cols) * cell_h
        w = 0
        if g is not None:
            w = g.width
            atlas.paste(Image.new("RGBA", g.size, (255, 255, 255, 255)), (x, y), g)
        lines.append(f"char id={ord(ch)} x={x} y={y} width={w} height={cell_h} xoffset=0 yoffset=0 "
                     f"xadvance={adv} page=0 chnl=15")
    name = f"pile_{style}"
    atlas.save(out_dir / f"{name}.png", optimize=False)
    fnt = [f'info face="Pile {style}" size={SIZE} bold={int(smear)} italic=0 charset="" unicode=1 '
           f'stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0',
           f"common lineHeight={LINE_HEIGHT} base={ascent} scaleW={atlas.width} scaleH={atlas.height} pages=1 packed=0",
           f'page id=0 file="{name}.png"', f"chars count={len(lines)}", *lines]
    (out_dir / f"{name}.fnt").write_text("\n".join(fnt) + "\n")
    print(f"{name}: {len(lines)} glyphs, atlas {atlas.width}x{atlas.height}, base {ascent}")


if __name__ == "__main__":
    out = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "assets/fonts"
    for s, b in STYLES.items():
        build(s, b, out)
