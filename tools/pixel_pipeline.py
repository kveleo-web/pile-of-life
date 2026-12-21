#!/usr/bin/env python3
"""RAW -> SPRITE post-processing and validation. Deterministic; same input -> same bytes.

process (default):
  1. background cleanup  flood-fill from the border through pixels near the key colour,
                         plus a global key pass for enclosed holes -> alpha 0
  2. alpha + quantize    binary alpha (threshold 128); for palette_mode "strict" every opaque pixel ->
                         nearest palette entry (redmean distance), optionally restricted to a
                         per-asset `subpalette`. palette_mode "free" (UI chrome, noise) keeps its shades.
  3. downscale           nearest neighbour by cell majority: each target pixel takes the most common
                         palette colour of its source cell (cell size = raw_size / target_size, so a
                         512x512 MCP image works as well as the 8x procedural raws)
  4. write               assets/sprites/<id>.png (RGBA, no metadata)

validate (--validate-only, also runs after process):
  size == manifest size, alpha in {0,255}, every opaque colour in palette.hex (strict assets only),
  nine_patch margins fit, file exists. Exit code 1 on any failure.

usage:
  python3 tools/pixel_pipeline.py                # process + validate everything
  python3 tools/pixel_pipeline.py --only plant_tier_0,plant_tier_1
  python3 tools/pixel_pipeline.py --validate-only
  python3 tools/pixel_pipeline.py --contact-sheet docs/contact_sheet.png
"""
import argparse, json, pathlib, sys
from collections import deque
from PIL import Image
from regrade import regrade

ROOT = pathlib.Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
MANIFEST = json.loads((ASSETS / "manifest.json").read_text())
PIPE = MANIFEST["pipeline"]


def hex_rgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


PALETTE = [hex_rgb(l.strip()) for l in (ASSETS / MANIFEST["palette_file"]).read_text().split() if l.strip()]
# design palette: what the raws were drawn against. Quantize to it, then emit PALETTE[same index].
DESIGN = [hex_rgb(l.strip()) for l in (ASSETS / MANIFEST.get("palette_design_file", MANIFEST["palette_file"])).read_text().split() if l.strip()]
assert len(DESIGN) == len(PALETTE), "design and display palettes must have the same indices"
PALETTE_SET = set(PALETTE)
KEY = hex_rgb(PIPE["background_key"])
TOL = PIPE["background_tolerance"]


def dist2(a, b):
    """redmean colour distance (squared), cheap perceptual weighting."""
    rm = (a[0] + b[0]) / 2
    dr, dg, db = a[0] - b[0], a[1] - b[1], a[2] - b[2]
    return (2 + rm / 256) * dr * dr + 4 * dg * dg + (2 + (255 - rm) / 256) * db * db


def pixels(img):
    """Pillow >= 12 renamed getdata(); support both."""
    return img.get_flattened_data() if hasattr(img, "get_flattened_data") else img.getdata()


def near_key(c):
    return sum((c[i] - KEY[i]) ** 2 for i in range(3)) <= TOL * TOL


def cleanup_background(img):
    img = img.convert("RGBA")
    W, H = img.size
    px = img.load()
    seen = bytearray(W * H)
    q = deque()
    for x in range(W):
        q.extend(((x, 0), (x, H - 1)))
    for y in range(H):
        q.extend(((0, y), (W - 1, y)))
    while q:
        x, y = q.popleft()
        i = y * W + x
        if seen[i]:
            continue
        seen[i] = 1
        r, g, b, a = px[x, y]
        if a == 0 or near_key((r, g, b)):
            px[x, y] = (0, 0, 0, 0)
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < W and 0 <= ny < H and not seen[ny * W + nx]:
                    q.append((nx, ny))
    # global pass for enclosed background (holes inside shapes)
    for y in range(H):
        for x in range(W):
            r, g, b, a = px[x, y]
            if a and near_key((r, g, b)):
                px[x, y] = (0, 0, 0, 0)
    return img


def downscale_nearest(img, size):
    """Nearest-neighbour downscale on a palette-quantized image: each target pixel takes the
    majority colour of its source cell (ties -> the cell-centre sample). On clean input this is
    identical to centre sampling; on noisy generator output it removes single-pixel speckle."""
    tw, th = size
    W, H = img.size
    out = Image.new("RGBA", (tw, th))
    src, dst = img.load(), out.load()
    for y in range(th):
        y0, y1 = int(y * H / th), max(int(y * H / th) + 1, int((y + 1) * H / th))
        cy = min(H - 1, int((y + 0.5) * H / th))
        for x in range(tw):
            x0, x1 = int(x * W / tw), max(int(x * W / tw) + 1, int((x + 1) * W / tw))
            cx = min(W - 1, int((x + 0.5) * W / tw))
            counts = {}
            for yy in range(y0, y1):
                for xx in range(x0, x1):
                    c = src[xx, yy]
                    counts[c] = counts.get(c, 0) + 1
            centre = src[cx, cy]
            best = max(counts.values())
            dst[x, y] = centre if counts.get(centre) == best else max(counts, key=counts.get)
    return out


def downscale_box(img, size):
    """Free-palette art: average each source cell (removes generator noise, keeps smooth shades),
    alpha by majority so edges stay binary. Colours are rounded to multiples of 4 to stop
    near-identical shades multiplying."""
    w, h = size
    if img.size == (w, h):
        return img
    alpha = img.getchannel("A").resize((w, h), Image.BOX).point(lambda v: 255 if v >= 128 else 0)
    # average colour over opaque pixels only: premultiply, box, unpremultiply
    a = img.getchannel("A")
    rgb = Image.composite(img.convert("RGB"), Image.new("RGB", img.size), a)
    sum_rgb = rgb.resize((w, h), Image.BOX)
    sum_a = a.resize((w, h), Image.BOX)
    out = Image.new("RGBA", (w, h))
    so, sa, sl, al = sum_rgb.load(), sum_a.load(), out.load(), alpha.load()
    for y in range(h):
        for x in range(w):
            k = sa[x, y]
            if al[x, y] == 0 or k == 0:
                sl[x, y] = (0, 0, 0, 0)
                continue
            r, g, b = (min(255, round(c * 255 / k / 4) * 4) for c in so[x, y])
            sl[x, y] = (r, g, b, 255)
    return out


def quantize(img, entry):
    idx = entry.get("subpalette") or list(range(len(DESIGN)))
    pal = [DESIGN[i] for i in idx]
    free = entry.get("palette_mode", "strict") != "strict"   # UI/noise: binary alpha only, own shades kept
    cache = {}
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a < 128:
                px[x, y] = (0, 0, 0, 0)
                continue
            c = (r, g, b)
            if free:
                px[x, y] = c + (255,)
                continue
            if c not in cache:
                cache[c] = PALETTE[idx[min(range(len(pal)), key=lambda j: dist2(c, pal[j]))]]
            px[x, y] = cache[c] + (255,)
    return img


def process(entry):
    raw = Image.open(ASSETS / entry["raw"])
    if entry["generator"] == "palette":
        img = raw.convert("RGBA")  # already exact palette colours, no key background
    else:
        img = cleanup_background(raw)
    if entry["generator"] != "palette":   # the ramp strip is written from palette.hex directly
        img = quantize(img, entry)      # at raw resolution, so the downscale votes on palette colours
    if entry.get("palette_mode", "strict") == "strict":
        img = downscale_nearest(img, entry["size"])
        if entry.get("style") != "painted" and entry["generator"] != "palette":
            img = repaint(img, entry["id"])   # (M2-01) three-ink art -> flat painted tones
    else:
        img = downscale_box(img, entry["size"])
    out = ASSETS / entry["file"]
    out.parent.mkdir(exist_ok=True)
    img.save(out, optimize=True)
    return img


def repaint(img, id):
    at = {c: i for i, c in reversed(list(enumerate(PALETTE)))}
    px = [at[p[:3]] if p[3] else None for p in pixels(img)]
    out = regrade(id, px, img.width, img.height)
    img.putdata([PALETTE[c] + (255,) if c is not None else (0, 0, 0, 0) for c in out])
    return img


def validate(entry):
    errs = []
    f = ASSETS / entry["file"]
    if not f.exists():
        return [f"{entry['id']}: missing {entry['file']}"]
    img = Image.open(f)
    if img.mode != "RGBA":
        errs.append(f"{entry['id']}: mode {img.mode} (want RGBA)")
        img = img.convert("RGBA")
    if list(img.size) != entry["size"]:
        errs.append(f"{entry['id']}: size {img.size} != {entry['size']}")
    off, semi, opaque = set(), 0, 0
    for r, g, b, a in pixels(img):
        if a not in (0, 255):
            semi += 1
        if a == 255:
            opaque += 1
            if (r, g, b) not in PALETTE_SET and entry.get("palette_mode", "strict") == "strict":
                off.add((r, g, b))
    if semi:
        errs.append(f"{entry['id']}: {semi} semi-transparent pixels")
    if off:
        errs.append(f"{entry['id']}: {len(off)} off-palette colours e.g. {sorted(off)[:3]}")
    if opaque == 0:
        errs.append(f"{entry['id']}: fully transparent")
    np_ = entry.get("nine_patch")
    if np_ and (np_[0] + np_[2] >= entry["size"][0] or np_[1] + np_[3] >= entry["size"][1]):
        errs.append(f"{entry['id']}: nine_patch margins {np_} do not fit {entry['size']}")
    return errs


def contact_sheet(path, scale=4):
    entries = MANIFEST["assets"]
    cell_w = max(e["size"][0] for e in entries if e["size"][0] <= 64) * scale + 8
    cols = 8
    rows_imgs = []
    for e in entries:
        f = ASSETS / e["file"]
        if f.exists():
            rows_imgs.append(Image.open(f).convert("RGBA"))
    x = y = 0
    row_h = 0
    placements = []
    width = cols * cell_w
    for im in rows_imgs:
        w, h = im.width * scale, im.height * scale
        if w > width:
            scale_i = max(1, width // im.width)
            w, h = im.width * scale_i, im.height * scale_i
        if x + w > width:
            x, y, row_h = 0, y + row_h + 8, 0
        placements.append((im, x, y, w, h))
        x += max(w + 8, cell_w if w <= cell_w else w + 8)
        row_h = max(row_h, h)
    sheet = Image.new("RGBA", (width, y + row_h + 8), PALETTE[6] + (255,))
    for im, x, y, w, h in placements:
        sheet.alpha_composite(im.resize((w, h), Image.NEAREST), (x + 4, y + 4))
    sheet.save(path)
    print(f"contact sheet -> {path}")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--only", default="")
    ap.add_argument("--validate-only", action="store_true")
    ap.add_argument("--contact-sheet", default="")
    args = ap.parse_args()
    only = set(filter(None, args.only.split(",")))
    entries = [e for e in MANIFEST["assets"] if not only or e["id"] in only]
    failures = []
    if not args.validate_only:
        for e in entries:
            if not (ASSETS / e["raw"]).exists():
                print(f"MISSING RAW {e['id']} -> game will use procedural fallback rect #{e['fallback_color']}")
                continue
            img = process(e)
            colours = len({p[:3] for p in pixels(img) if p[3] == 255})
            print(f"sprite {e['id']:<20} {img.width}x{img.height}  {colours} colours")
    for e in entries:
        failures += validate(e)
    if args.contact_sheet:
        contact_sheet(ROOT / args.contact_sheet)
    if failures:
        print("VALIDATION FAILED")
        for f in failures:
            print("  " + f)
        sys.exit(1)
    strict = sum(1 for e in entries if e.get("palette_mode", "strict") == "strict")
    print(f"validation ok: {len(entries)} sprites, binary alpha; {strict} strict on the {len(PALETTE)}-colour palette, "
          f"{len(entries) - strict} quarantined in assets/quarantine/ (off-style, not loaded)")


if __name__ == "__main__":
    main()
