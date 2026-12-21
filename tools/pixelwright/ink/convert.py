"""Three-ink redraw (M1-17): material maps from each sprite's studio colours to paper / accent / ink
and fixed dot patterns. The result is reviewed on a contact sheet, corrected per asset in OVERRIDES
where the default map fails, and written to the studio as a run-length run_script (rle_script).

Codes: P paper, A accent, K ink, KP ink/paper checker, Kd ink dots on paper, Pk paper dots on ink,
AP accent/paper checker, Ad accent dots on paper, AK accent/ink checker.
"""
import pathlib, sys
from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parents[3]
sys.path[:0] = [str(ROOT / "tools"), str(ROOT / "tools/pixelwright/drafts")]
from pixelwright_import import load          # noqa: E402
from pal import STUDIO                       # noqa: E402

TOK = {1: 'outline', 2: 'amber', 3: 'red', 4: 'pink', 5: 'leaf', 14: 'ink.0', 15: 'ink.1'}
TOK.update({i: f'plum.{i - 6}' for i in range(6, 14)})
TOK.update({i: f'screen.{i - 16}' for i in range(16, 21)})
TOK.update({i: f'warm.{i - 21}' for i in range(21, 25)})
TOK.update({i: f'mood.{i - 25}' for i in range(25, 33)})
HEX2TOK = {STUDIO[k]: v for k, v in TOK.items()}
SLOT = {'P': 'f6d6c8', 'A': 'c9584a', 'K': '1c1820'}     # studio v1: warm.3, red, outline

DEFAULT = {
    'outline': 'K', 'plum.0': 'K', 'plum.1': 'K', 'plum.2': 'Pk', 'plum.3': 'KP', 'plum.4': 'Kd',
    'plum.5': 'P', 'plum.6': 'P', 'plum.7': 'P', 'ink.0': 'AK', 'ink.1': 'A',
    'screen.0': 'K', 'screen.1': 'Pk', 'screen.2': 'A', 'screen.3': 'AP', 'screen.4': 'P',
    'warm.0': 'KP', 'warm.1': 'Ad', 'warm.2': 'P', 'warm.3': 'P',
    'amber': 'AP', 'red': 'A', 'pink': 'AP', 'leaf': 'A',
    'mood.0': 'A', 'mood.1': 'A', 'mood.2': 'A', 'mood.3': 'A', 'mood.4': 'A', 'mood.5': 'A',
    'mood.6': 'AK', 'mood.7': 'K',
}
CARTON = {'warm.2': 'P', 'warm.1': 'KP', 'warm.0': 'K', 'plum.7': 'P', 'plum.6': 'A', 'plum.4': 'K'}
POT = {'warm.0': 'KP', 'warm.1': 'Ad', 'warm.2': 'P', 'warm.3': 'P'}
OVERRIDES = {
    # healthy leaves: ink masses with paper dots, veins in paper
    'plant_tier_4': {**POT, 'ink.1': 'Pk', 'ink.0': 'K', 'leaf': 'P'},
    'plant_tier_3': {**POT, 'ink.1': 'Pk', 'ink.0': 'K', 'leaf': 'P'},
    # turning: accent leaves, the lit half checkered, the veins paper
    'plant_tier_2': {**POT, 'mood.4': 'A', 'mood.3': 'AP', 'amber': 'P'},
    'plant_tier_1': {**POT, 'mood.3': 'AP', 'mood.4': 'A'},
    'plant_tier_0': {**POT, 'mood.6': 'K', 'mood.3': 'A'},
    # cartons (M1-20): paper top, checker front, solid ink side, paper label with ink lines, accent tape;
    # the pile bases are mostly cartons and take the same map
    **{n: CARTON for n in ('prop_carton_a', 'prop_carton_b', 'prop_carton_c',
                           'pile_base_0', 'pile_base_1', 'pile_base_2', 'pile_base_3')},
    # book stacks: each spine its own ink, pages paper
    **{n: {'amber': 'P', 'red': 'A', 'screen.2': 'K', 'ink.1': 'KP', 'mood.4': 'Ad', 'screen.1': 'K',
           'ink.0': 'K', 'plum.3': 'KP', 'warm.3': 'P'} for n in ('prop_books_a', 'prop_books_b')},
    'prop_bag_a': {'red': 'A', 'pink': 'AP', 'plum.3': 'KP'},
    'prop_bag_b': {'amber': 'Ad', 'mood.4': 'KP', 'plum.7': 'P'},
    'pile_plush_lg': {'warm.1': 'Ad', 'warm.3': 'P', 'warm.0': 'KP', 'warm.2': 'P'},
    'pile_plush': {'warm.1': 'Ad', 'warm.3': 'P', 'warm.0': 'KP', 'warm.2': 'P'},
    'pile_book_lg': {'mood.0': 'A', 'ink.0': 'K'},
    # crumpled paper: shade in dots, deep creases in checker
    **{n: {'plum.6': 'Kd', 'plum.5': 'KP', 'plum.4': 'K', 'plum.7': 'P'} for n in ('pile_mail', 'pile_mail_lg')},
    # swan: dotted shade, checker wing lines, accent beak
    **{n: {'plum.6': 'Kd', 'plum.5': 'KP', 'warm.2': 'A'} for n in ('pile_decor', 'pile_decor_lg')},
    # bin bag: dotted body, solid creases, checker sheen
    **{n: {'plum.1': 'Pk', 'plum.2': 'KP', 'plum.3': 'P'} for n in ('pile_bag', 'pile_bag_lg')},
    # gift: accent ribbon and bow
    **{n: {'warm.2': 'A', 'warm.1': 'AK'} for n in ('pile_gift', 'pile_gift_lg')},
    # maze: paper floor with dotted joints, ink walls with a dotted lit top
    'lab_floor': {'warm.0': 'P', 'plum.1': 'Kd', 'plum.2': 'Kd'},
    'lab_wall': {'plum.3': 'K', 'plum.1': 'K', 'plum.2': 'K', 'plum.4': 'Pk'},
    'lab_player': {'warm.0': 'K', 'warm.1': 'Ad'},
    'pile_perfume_lg': {'pink': 'AP', 'mood.5': 'A', 'amber': 'Ad'},
}


def code_at(code, x, y):
    if code in ('P', 'A', 'K'):
        return code
    chk = (x + y) % 2 == 0
    dot = x % 2 == 0 and y % 2 == 0 and ((x // 2 + y // 2) % 2 == 0)
    return {'KP': 'K' if chk else 'P', 'Kd': 'K' if dot else 'P', 'Pk': 'P' if dot else 'K',
            'AP': 'A' if chk else 'P', 'Ad': 'A' if dot else 'P', 'AK': 'A' if chk else 'K'}[code]


def convert(sid):
    # pre-ink dumps whose ids are now exported from the studio live in ink/src, out of the importer's way
    path = ROOT / f"assets/raw/pixelwright/{sid}.txt"
    if not path.exists():
        path = pathlib.Path(__file__).resolve().parent / "src" / f"{sid}.txt"
    src = load(path)
    m = {**DEFAULT, **OVERRIDES.get(sid, {})}
    rows = []
    for y in range(src.height):
        r = ''
        for x in range(src.width):
            px = src.getpixel((x, y))
            r += '.' if px[3] == 0 else code_at(m[HEX2TOK['%02x%02x%02x' % px[:3]]], x, y)
        rows.append(r)
    return rows


def image(rows, colours=None):
    colours = colours or {'P': (255, 226, 194), 'A': (255, 77, 94), 'K': (20, 22, 33)}
    im = Image.new('RGBA', (len(rows[0]), len(rows)), (0, 0, 0, 0))
    for y, r in enumerate(rows):
        for x, c in enumerate(r):
            if c != '.':
                im.putpixel((x, y), colours[c] + (255,))
    return im


def rle_script(rows, x0=0, y0=0, clear=None):
    """A run_script body that paints `rows` at (x0, y0); clear=(w, h) wipes the canvas first."""
    import re
    enc = [''.join(f"{len(m.group(0))}{m.group(0)[0]}" for m in re.finditer(r'(.)\1*', r)) for r in rows]
    head = 'const C={K:"outline",A:"red",P:"warm.3"};'
    if clear:
        head += f'k.rect(0,0,{clear[0] - 1},{clear[1] - 1},"transparent",{{filled:true}});'
    return (head + f'const X={x0},Y={y0};const D=' + str(enc).replace("'", '"') + ';\n'
            'D.forEach((s,y)=>{let x=0;for(const m of s.matchAll(/(\\d+)([KAP.])/g)){const n=+m[1];'
            'if(m[2]!==".")k.rect(X+x,Y+y,X+x+n-1,Y+y,C[m[2]],{filled:true});x+=n;}});')
