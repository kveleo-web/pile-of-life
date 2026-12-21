#!/usr/bin/env python3
"""Regrade (M2-01): from three inks to painted colour, dither kept.

The M1 art was drawn in paper, accent and ink, with mid tones as checkers and dots. This step,
run by pixel_pipeline.py between quantize and save, finds those patterns and keeps every dot of
them, but in two neighbouring tones of the thing's own material (ochre and tan for cardboard,
two greens for a leaf) instead of ink on paper. The materials are in the per-sprite tables below. Pure function: same input, same bytes.
Works on palette names; the caller supplies the index of each pixel.
"""
import fnmatch

N = ["void", "ink", "shadow", "dusk", "mauve_dark", "mauve", "paper_lilac", "lilac_light", "white",
     "sketch_ink", "sketch_ink_light", "screen_deep", "screen_dark", "screen_mid", "screen_light", "screen_glare",
     "amber_light", "alert_red", "peach", "skin_light", "skin_mid", "wood", "perfume_pink", "leaf",
     "mood_0_mint", "mood_1_green", "mood_2_yellow", "mood_3_amber", "mood_4_orange", "mood_5_red", "mood_6_blood", "mood_7_rot"]
I = {n: i for i, n in enumerate(N)}
K, A, P = I["ink"], I["alert_red"], I["skin_light"]

# What the names mean since palette v3 (M2-01)
MEAN = dict(line="void", ink="ink", deep="shadow", shade="dusk", soft="mauve_dark", tint="mauve",
            wall_d="paper_lilac", wall="lilac_light", white="white", acc_d="sketch_ink", acc_l="sketch_ink_light",
            navy="screen_deep", denim="screen_dark", blue="screen_mid", sky="screen_light", pale="screen_glare",
            lamp="amber_light", acc="alert_red", skin1="peach", paper="skin_light", skin2="skin_mid", wood="wood",
            rose="perfume_pink", leaf="leaf", leaf_d="mood_0_mint", tan="mood_1_green", ochre="mood_2_yellow",
            brown="mood_3_amber", coral="mood_4_orange", brick="mood_5_red", umber="mood_6_blood", dark="mood_7_rot")
M = {**I, **{k: I[v] for k, v in MEAN.items()}}

# pattern -> the tone it stood for, before materials
CHK_KP, DOT_K, DOT_P, CHK_AP, CHK_AK, DOT_A = (M[k] for k in ("shade", "tint", "deep", "acc_l", "acc_d", "coral"))
TONE = {("c", K, P): CHK_KP, ("c", P, K): CHK_KP, ("c", A, P): CHK_AP, ("c", P, A): CHK_AP, ("c", A, K): CHK_AK,
        ("c", K, A): CHK_AK, ("d", K, P): DOT_K, ("d", P, K): DOT_P, ("d", A, P): DOT_A, ("d", K, A): CHK_AK,
        ("d", P, A): CHK_AP, ("d", A, K): CHK_AK}


def flatten(px, w, h):
    """px: list of palette indices or None. Returns each pixel's tone: its own colour, or the pattern it is part of."""
    g = lambda x, y: px[y * w + x] if 0 <= x < w and 0 <= y < h else None
    out = list(px)
    votes = {}
    for y in range(h - 1):
        for x in range(w - 1):
            a, b, c, d = g(x, y), g(x + 1, y), g(x, y + 1), g(x + 1, y + 1)
            if a is not None and b is not None and a == d and b == c and a != b and {a, b} <= {K, A, P}:
                for q in ((x, y), (x + 1, y), (x, y + 1), (x + 1, y + 1)):
                    votes.setdefault((q, frozenset((a, b))), []).append((x, y))
    core = {k for k, v in votes.items() if len(v) >= 3}
    blocks = {(b, k[1]) for k in core for b in votes[k]}
    for (bx, by), pair in blocks:
        p, q = sorted(pair)
        for x, y in ((bx, by), (bx + 1, by), (bx, by + 1), (bx + 1, by + 1)):
            out[y * w + x] = TONE[("c", p, q)]
    done = {i for i in range(w * h) if out[i] != px[i]}
    iso = {}
    for y in range(h):
        for x in range(w):
            a = g(x, y)
            if a not in (K, A, P) or y * w + x in done:
                continue
            ns = [g(x + i, y + j) for i in (-1, 0, 1) for j in (-1, 0, 1) if (i or j)]
            ns = [n for n in ns if n is not None]
            if len(ns) >= 5 and len(set(ns)) == 1 and ns[0] != a and ns[0] in (K, A, P):
                iso[(x, y)] = (a, ns[0])
    for (x, y), pr in iso.items():
        mates = sum(iso.get((x + i, y + j)) == pr for i, j in ((2, 2), (2, -2), (-2, 2), (-2, -2), (4, 0), (-4, 0), (0, 4), (0, -4)))
        if mates < 2:
            continue
        t = TONE[("d",) + pr]
        out[y * w + x] = t
        for i in range(-2, 3):
            for j in range(-2, 3):
                if abs(i) + abs(j) <= 2 and g(x + i, y + j) == pr[1] and (y + j) * w + x + i not in done:
                    out[(y + j) * w + x + i] = t
    return out


def mats(**kw):
    """paper/tint/shade/deep/ink/acc/acc_l/acc_d/dot = the material each tone turns into."""
    src = dict(paper=P, tint=DOT_K, shade=CHK_KP, deep=DOT_P, ink=K, acc=A, acc_l=CHK_AP, acc_d=CHK_AK, dot=DOT_A)
    return {src[k]: M[v] for k, v in kw.items()}


CARD = dict(paper="ochre", tint="ochre", shade="tan", deep="brown", acc="brick", acc_l="coral", acc_d="umber", dot="coral")
RED = dict(acc="brick", acc_l="coral", acc_d="umber", dot="coral")
BLUE = dict(acc="blue", acc_l="sky", acc_d="denim", dot="sky")
ROSE = dict(acc="rose", acc_l="skin1", acc_d="brick", dot="skin1")
OCHRE = dict(acc="ochre", acc_l="lamp", acc_d="brown", dot="lamp")
LEAF = dict(acc="leaf", acc_l="ochre", acc_d="leaf_d", dot="ochre")

# first match wins
TABLE = [
    ("clip_scene_0", dict(acc="coral", acc_l="skin1", acc_d="brick", dot="lamp", tint="tint", deep="denim")),
    ("clip_scene_1", dict(acc="coral", acc_l="lamp", acc_d="brick", dot="lamp", deep="navy", paper="pale")),
    ("clip_scene_2", dict(acc="wall_d", acc_l="wall", acc_d="leaf_d", dot="wall", deep="deep")),
    ("clip_scene_3", dict(acc="ochre", acc_l="lamp", acc_d="brown", dot="lamp", deep="brown")),
    ("clip_scene_4", dict(acc="rose", acc_l="skin1", acc_d="brick", dot="skin1")),
    ("clip_scene_5", dict(acc="brick", acc_l="coral", acc_d="umber", dot="coral", paper="lamp", deep="umber")),
    ("clip_scene_6", dict(acc="sky", acc_l="pale", acc_d="blue", dot="pale", shade="wall")),
    ("clip_scene_7", dict(acc="blue", acc_l="sky", acc_d="denim", dot="lamp", paper="lamp", deep="navy")),
    ("pile_mail*", {}), ("pile_perfume*", ROSE), ("pile_bag*", dict(paper="soft", shade="deep", deep="deep", tint="soft")),
    ("pile_plush*", dict(paper="ochre", tint="ochre", shade="brown", dot="tan")), ("pile_book*", BLUE),
    ("pile_gift*", dict(**RED, tint="tint")), ("pile_decor*", dict(paper="white", acc="coral", shade="sky")),
    ("pile_postit*", dict(paper="lamp", tint="lamp", shade="ochre", **ROSE)), ("pile_shard*", RED), ("pile_notif*", RED),
    ("prop_carton*", CARD), ("prop_bag*", dict(**ROSE, tint="tint")), ("prop_books*", dict(**BLUE)),
    ("prop_bottle*", dict(**LEAF)), ("prop_tag*", RED), ("care_meal", RED), ("care_*", BLUE),
    ("hobby_fitness", BLUE), ("hobby_reading", RED), ("hobby_style", dict(paper="ochre", tint="ochre", shade="brown")),
    ("hobby_*", OCHRE), ("cart_boxes", CARD), ("cart_bedding", dict(paper="wall", tint="wall", shade="wall_d")),
    ("cart_*", BLUE), ("scent_it_bottle", ROSE), ("scent_bottle_0", OCHRE), ("scent_bottle_1", ROSE),
    ("scent_bottle_2", BLUE), ("scent_bottle_3", RED), ("scent_bottle_4", LEAF),
    ("ui_*", {}), ("meet_*", {}),
]


def weave(px, tones, m):
    """Put the dither back: per pattern, the two materials its light and dark pixels take."""
    g = lambda c: m.get(c, c)
    out = []
    for c, t in zip(px, tones):
        if c is None:
            out.append(None)
        elif c == t:
            out.append(g(c))
        elif t == CHK_KP:                                   # half shade
            out.append(g(CHK_KP) if c == K else g(DOT_K))
        elif t == DOT_K:                                    # a light touch of shade
            out.append(g(CHK_KP) if c == K else g(P))
        elif t == DOT_P:                                    # dark cloth, with lint
            out.append(SOFT.get(g(DOT_P), g(DOT_P)) if c == P else g(DOT_P))
        elif t == CHK_AP:
            out.append(g(A) if c == A else g(CHK_AP))
        elif t == DOT_A:
            out.append(g(DOT_A) if c == A else g(P))
        elif t == CHK_AK:
            out.append(g(CHK_AK) if c == K else (g(A) if c == A else g(CHK_AP)))
        else:
            out.append(g(t))
    return out


# one step lighter, for the dots on dark cloth
SOFT = {M["deep"]: M["soft"], M["navy"]: M["denim"], M["leaf_d"]: M["leaf"], M["brown"]: M["tan"], M["umber"]: M["brown"],
        M["denim"]: M["blue"], M["brick"]: M["coral"]}


def regrade(id, px, w, h):
    tones = flatten(px, w, h)
    if "_tier_" in id:
        pot = mats(paper="coral", tint="coral", dot="coral", shade="brick", deep="brick", acc="brick", acc_l="coral", acc_d="umber")
        plant = mats(ink="leaf_d", deep="leaf_d", paper="leaf", acc="ochre", acc_l="lamp", acc_d="brown", tint="leaf", shade="leaf_d", dot="ochre")
        cut = 53 * w
        return weave(px[:cut], tones[:cut], plant) + weave(px[cut:], tones[cut:], pot)
    if id.startswith("pile_base"):
        return weave(px, tones, mats(paper="ochre", tint="ochre", shade="tan", deep="deep", acc="brick", acc_l="coral", acc_d="umber", dot="coral"))
    for pat, m in TABLE:
        if fnmatch.fnmatch(id, pat):
            return weave(px, tones, mats(**m))
    return px
