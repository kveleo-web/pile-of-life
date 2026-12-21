"""Tritone style test: the poster card's art panel, 150x128. Keys k=ink r=red p=paper.
Body from polygons (no anti-aliasing), an ink outline round the silhouette, features stamped
from hand rows, halftone bands behind. Writes rows for pixels_write and a 4x preview."""
from PIL import Image, ImageDraw
W, H = 150, 128
INK, RED, PAP, BG = (20, 22, 33), (255, 77, 94), (255, 226, 194), (255, 0, 255)
C = {'k': INK, 'r': RED, 'p': PAP}
S = '/tmp/claude-0/s/673812840696/scratchpad/'
fig = Image.new('RGB', (W, H), BG); d = ImageDraw.Draw(fig)
def poly(pts, c): d.polygon(pts, fill=C[c])
def ell(b, c): d.ellipse(b, fill=C[c])
def line(pts, c, w=1): d.line(pts, fill=C[c], width=w)
def stamp(im, rows, x0, y0):
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in C: im.putpixel((x0 + x, y0 + y), C[ch])
def mirror(rows): return [r[::-1] for r in rows]

cx = 74
poly([(14, 128), (20, 106), (36, 96), (60, 91), (88, 91), (112, 96), (128, 106), (134, 128)], 'r')   # knit top
poly([(64, 76), (84, 76), (85, 94), (63, 94)], 'p')                                                      # neck
ell((44, 46, 52, 62), 'p'); ell((96, 46, 104, 62), 'p')                                                  # ears
poly([(49, 30), (99, 30), (100, 54), (96, 70), (87, 80), (74, 85), (61, 80), (52, 70), (48, 54)], 'p')   # face
# hair pulled back: a cap over the skull, side parting on her left, a swoop over the forehead
poly([(46, 44), (46, 28), (54, 16), (68, 11), (84, 11), (96, 16), (103, 28), (103, 44), (99, 40),
      (97, 32), (88, 30), (76, 34), (64, 38), (54, 42), (50, 48)], 'k')
ell((76, 0, 100, 18), 'k')                                                                               # bun
poly([(79, 14), (96, 11), (97, 14), (80, 17)], 'r')                                                       # red hair tie
poly([(46, 38), (51, 40), (54, 54), (53, 70), (50, 77), (48, 62)], 'k')
poly([(103, 38), (98, 40), (96, 54), (97, 68), (100, 75), (102, 60)], 'k')
line([(100, 40), (104, 56), (103, 72)], 'k')       # loose strands
d.line([(63, 94), (61, 98)], fill=INK); d.line([(85, 94), (87, 98)], fill=INK)

# texture, as in the references: tone is a dot field, black masses get paper-line highlights
fp = fig.load()
for y in range(54, 86):                       # the shade side of the cheek, widening to the jaw
    xs = [x for x in range(cx, W) if fp[x, y] == PAP and fp[x, y - 1] != INK]
    n = min(7, 1 + (y - 54) // 4)
    if xs and xs[-1] < 100:
        for x in xs[-n:]:
            if (x + y) % 2 == 0: fp[x, y] = RED
for y in range(31, 50):                       # the hair casts a dot shadow on the forehead
    for x in range(48, 100):
        if fp[x, y] == PAP and (fp[x, y - 1] == INK or fp[x, y - 2] == INK) and (x + y) % 2 == 0:
            fp[x, y] = RED
def jaw(x):                                   # the chin's lower edge, from the face polygon
    return 80 + (x - 61) * 5 / 13 if x <= 74 else 85 - (x - 74) * 5 / 13
for x in range(62, 87):                       # the jaw's cast shadow hugs the chin, ink dots
    j = round(jaw(x))
    for y in range(j + 1, j + 6):
        if fp[x, y] == PAP and ((x + y) % 2 == 0 if y < j + 4 else (x % 2 == 0 and y % 2 == 0)):
            fp[x, y] = INK
    fp[x, j] = INK                            # a 1-px line under the chin
for pts in ([(56, 24), (64, 18), (76, 15)], [(60, 27), (70, 21), (82, 18)], [(86, 15), (95, 19), (100, 27)],
            [(83, 5), (91, 3)], [(48, 36), (52, 28)]):
    d.line(pts, fill=PAP)
for x in range(cx - 11, cx + 13, 2): d.line([(x, 96), (x, 98)], fill=INK)        # collar rib

# silhouette outline in ink, outside the figure
art = Image.new('RGB', (W, H), BG); px = fig.load(); ap = art.load()
for y in range(H):
    for x in range(W):
        if px[x, y] != BG: ap[x, y] = px[x, y]; continue
        if any(0 <= x + dx < W and 0 <= y + dy < H and px[x + dx, y + dy] != BG
               for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
            ap[x, y] = INK

# features: half-lidded eyes with a winged lid, worried brows, red under-eye bags
EYE = ["....kkkkkkkk....",
       "..kkkkkkkkkkkk..",
       "kkk.kkkkkkk.kkk.",
       "....kkkkkkk.....",
       "....kkkpkkk.....",
       ".....kkkkk......",
       "..k.........k...",
       "...rrrrrrrrr...."]
BROW = ["..........kk",
        "......kkkk..",
        ".kkkkk......"]
stamp(art, EYE, 52, 49); stamp(art, mirror(EYE), 81, 49)
stamp(art, BROW, 54, 43); stamp(art, mirror(BROW), 83, 43)
stamp(art, [".k", "kk"], cx - 1, 63)                                                                    # nose
stamp(art, [".rrrrr.", "r.....r"], cx - 3, 72)                                                            # mouth
stamp(art, ["kkkkkkkkkkkkkkkkkkkkkkkkk"], cx - 12, 95)                                                  # collar
for x in range(30, 120, 6): art.putpixel((x, 112), INK); art.putpixel((x + 3, 116), INK)                 # knit

# halftone bands behind: solid red, checker, dense dots, sparse dots, paper
bg = Image.new('RGB', (W, H), PAP); bp = bg.load()
for y in range(H):
    for x in range(W):
        if y < 18: c = RED
        elif y < 30: c = RED if (x + y) % 2 == 0 else PAP
        elif y < 46: c = RED if (x % 2 == 0 and y % 2 == 0) else PAP
        elif y < 66: c = RED if (x % 4 == 0 and y % 4 == 0) or (x % 4 == 2 and y % 4 == 2) else PAP
        elif y < 84: c = RED if (x % 4 == 0 and y % 4 == 0) else PAP
        else: c = PAP
        bp[x, y] = c
for y in range(H):
    for x in range(W):
        if ap[x, y] != BG: bp[x, y] = ap[x, y]
bg.save(S + 'bust.png')
bg.resize((W * 4, H * 4), Image.NEAREST).save(S + 'bust_prev.png')
inv = {v: k for k, v in C.items()}
open(S + 'bust_rows.txt', 'w').write('\n'.join(''.join(inv[bp[x, y]] for x in range(W)) for y in range(H)))
