"""Sprites drawn in Pixelwright (tools/pixelwright/studio), handed to the painters that pack heaps."""
import sys
from PIL import Image
from canvas import ROOT, V1
from ink import Ink
sys.path.insert(0, str(ROOT / "tools/pixelwright"))
from studio_slice import THINGS
STUDIO = [q.split()[0] for q in THINGS.split("|")]
AT = {tuple(c[:3]): i for i, c in enumerate(V1)}


def adopt():
    out = {}
    for n in STUDIO:
        im = Image.open(ROOT / f"assets/raw/{n}.png").convert("RGBA"); c = Ink(*im.size); p = im.load()
        for y in range(im.height):
            for x in range(im.width):
                if p[x, y][3]: c.put(x, y, AT[p[x, y][:3]])
        out[n] = c
    return out
