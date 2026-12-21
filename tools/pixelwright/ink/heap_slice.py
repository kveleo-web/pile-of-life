"""Slice the exported heap sheet (tools/pixelwright/ink/src/heap_ink_sheet.png, studio spr_0e852a0c) into
assets/raw/<id>.png by heap_slots.json, after checking every slot pixel for pixel against convert.py."""
import json, pathlib, sys
from PIL import Image
HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from convert import convert   # noqa: E402
ROOT = HERE.parents[2]
M = {(246, 214, 200): 'P', (201, 88, 74): 'A', (28, 24, 32): 'K'}
im = Image.open(HERE / "src/heap_ink_sheet.png").convert("RGBA")
bad = []
for sid, (x, y, w, h) in json.loads((HERE / "heap_slots.json").read_text()).items():
    rows = [''.join('.' if im.getpixel((x + i, y + j))[3] == 0 else M[im.getpixel((x + i, y + j))[:3]]
                    for i in range(w)) for j in range(h)]
    if rows != convert(sid):
        bad.append(sid)
        continue
    im.crop((x, y, x + w, y + h)).save(ROOT / f"assets/raw/{sid}.png")
print("sliced; mismatched (not written):", bad)
sys.exit(1 if bad else 0)
