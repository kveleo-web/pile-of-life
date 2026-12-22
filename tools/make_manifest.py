#!/usr/bin/env python3
"""Writes assets/manifest.json. The asset list lives here so it stays reviewable;
the manifest is the generated, committed contract read by every other tool and by the game."""
import json, pathlib

ROOT = pathlib.Path(__file__).resolve().parent.parent
STYLE = ("pixel art sprite, flat colors, hard 1px edges, no anti-aliasing, no dithering, "
         "orthographic, muted desaturated palette, solid #FF00FF background")

PALETTE_NAMES = [
    "void", "ink", "shadow", "dusk", "mauve_dark", "mauve", "paper_lilac", "lilac_light", "white",
    "sketch_ink", "sketch_ink_light",
    "screen_deep", "screen_dark", "screen_mid", "screen_light", "screen_glare",
    "amber_light", "alert_red", "peach", "skin_light", "skin_mid", "wood",
    "perfume_pink", "leaf",
    "mood_0_mint", "mood_1_green", "mood_2_yellow", "mood_3_amber",
    "mood_4_orange", "mood_5_red", "mood_6_blood", "mood_7_rot",
]

def a(id, size, batch, category, prompt, fallback, **kw):
    e = {"id": id, "file": f"sprites/{id}.png", "raw": f"raw/{id}.png", "size": list(size),
         "batch": batch, "category": category, "prompt": f"{prompt}. {STYLE}",
         "generator": "procedural", "fallback_color": fallback}
    e.update(kw)
    return e

assets = [
    # ---- batch m1-ui -------------------------------------------------------
    a("monitor_bezel", (48, 48), "m1-ui", "ui", "nine-slice monitor bezel, dark plum plastic, thicker bottom chin, small green power LED bottom right", "2a2430", nine_patch=[8, 8, 8, 14]),
    a("monitor_stand", (96, 36), "m1-ui", "ui", "front view monitor stand, narrow neck and trapezoid foot, dark plum plastic", "2a2430"),
    a("ui_window", (16, 16), "m1-ui", "ui", "nine-slice retro-OS window: ink frame, paper face, hard 2-px ink drop shadow down and right", "f6d6c8", nine_patch=[4, 4, 4, 4]),
    a("ui_titlebar", (16, 14), "m1-ui", "ui", "nine-slice title bar: five ink pinstripes on paper, ink rule beneath; the title sits on a paper cut-out", "f6d6c8", nine_patch=[3, 3, 3, 3]),
    a("ui_button", (12, 12), "m1-ui", "ui", "nine-slice button: paper face, ink frame, 2-px ink base", "f6d6c8", nine_patch=[3, 3, 3, 4]),
    a("ui_button_pressed", (12, 12), "m1-ui", "ui", "nine-slice pressed button: face sunk one pixel under a thick ink top, base gone", "f6d6c8", nine_patch=[3, 4, 3, 3]),
    a("ui_tab", (16, 14), "m1-ui", "ui", "nine-slice inactive tab: cut top corners, paper, ink frame closed at the bottom", "f6d6c8", nine_patch=[4, 4, 4, 2]),
    a("ui_tab_active", (16, 14), "m1-ui", "ui", "nine-slice active tab: accent line under the top edge, open at the bottom into the toolbar", "f6d6c8", nine_patch=[4, 4, 4, 2]),
    a("app_icon", (64, 64), "m1-ui", "ui", "app icon, small computer monitor beside a tall heap of household clutter, teal rounded square", "3f7a7c"),
    # ---- batch m1-mood -----------------------------------------------------
    # three plant kinds share the pot and the five health tiers; Room picks one per run (M1-17)
    *[a(f"{kind}_tier_{t}", (64, 88), "m1-mood", "mood_state",
        desc[t] + ", terracotta pot, front view, three inks", "2f8a6e")
      for kind, desc in (
          ("plant", ["spiky desk plant, bare ink stumps, dry blades on the floor",
                     "spiky desk plant, short sagging accent blades", "spiky desk plant, accent blades fanned and limp",
                     "spiky desk plant, ink blades starting to splay", "spiky desk plant, tall upright ink blades"]),
          ("monstera", ["monstera, bare stems, one shrivelled leaf, leaves on the floor",
                        "monstera, two drooping sick leaves, one fallen", "monstera, three sagging accent leaves with rot specks",
                        "monstera, four split leaves", "monstera, five big split leaves in a clump"]),
          ("avocado", ["avocado pit tree, bare trunk from the cracked pit, dry leaves on the floor",
                       "avocado pit tree, two limp accent leaves, one fallen", "avocado pit tree, sick leaves hanging low",
                       "avocado pit tree, crown starting to sag", "avocado pit tree, full crown of long hanging leaves"]))
      for t in range(5)],
    a("mood_noise", (64, 64), "m1-mood", "shader_data", "seamless tileable soft value noise, grayscale, used as rot mask", "5a5066",
      subpalette=list(range(0, 9))),
    {"id": "mood_ramp", "file": "sprites/mood_ramp.png", "raw": "raw/mood_ramp.png", "size": [8, 1], "batch": "m1-mood",
     "category": "shader_data", "prompt": "(not image-generated) 8x1 lookup strip copied from palette entries mood_0..mood_7",
     "generator": "palette", "palette_indices": [17, 17, 17, 17, 17, 17, 9, 0], "fallback_color": "3f7a7c"},
    # ---- batch m1-dock -----------------------------------------------------
    a("icon_postbox", (16, 16), "m1-dock", "dock_icon", "app icon tile, white envelope on steel blue rounded square", "3f5a78"),
    a("icon_ai_off", (14, 10), "m1-ui", "ui", "Ping AI toggle, off: ink magician's top hat with an edge shine, paper band, ink sparkles", "1c1820"),
    a("icon_ai_on", (14, 10), "m1-ui", "ui", "Ping AI toggle, on: the same top hat with the band and sparkles in the accent", "c9584a"),
    a("icon_ping", (16, 16), "m1-dock", "dock_icon", "app icon tile, two overlapping chat bubbles on green rounded square", "2f8a6e"),
    a("icon_files", (16, 16), "m1-dock", "dock_icon", "app icon tile, amber folder on dark rounded square", "e8c872"),
    a("icon_sheets", (16, 16), "m1-dock", "dock_icon", "app icon tile, light spreadsheet grid on dark green rounded square", "0f5a4a"),
    a("icon_home", (16, 16), "m1-dock", "dock_icon", "app icon tile, small house on mauve rounded square", "7f7489"),
    a("icon_meeting", (16, 16), "m1-dock", "dock_icon", "app icon tile, a grid of four camera tiles, one lit", "1c1820"),
    a("icon_start", (16, 16), "m1-dock", "dock_icon", "round system button, ring with center dot", "7f7489"),
    a("icon_alert", (16, 16), "m1-dock", "dock_icon", "notification bell, amber, small clapper", "e8c872"),
    a("icon_speaker_on", (12, 12), "m1-dock", "dock_icon", "speaker icon with two sound waves, light lilac", "d6cbd8"),
    a("icon_speaker_off", (12, 12), "m1-dock", "dock_icon", "muted speaker icon with small x, light lilac", "7f7489"),
    a("fav_cliptok", (8, 8), "m1-dock", "favicon", "tiny favicon, peach play triangle with teal offset shadow on near-black square", "1c1820"),
    a("fav_reeltube", (8, 8), "m1-dock", "favicon", "tiny favicon, red film reel with dark holes", "c9584a"),
    a("fav_scentvault", (8, 8), "m1-dock", "favicon", "tiny favicon, pink perfume bottle with gold cap", "d98fb0"),
    a("fav_cartgrave", (8, 8), "m1-dock", "favicon", "tiny favicon, grey tombstone", "7f7489"),
    # ---- batch m1-pile -----------------------------------------------------
    *[a(f"pile_base_{k}", (160, h), "m1-pile", "pile_stage",
        f"side view heap beside a desk, stage {k} of 4: taped delivery boxes, laundry, CartGrave bags, crumpled paper, unread mail, over a shadowed mass", "2a2430")
      for k, h in enumerate([28, 48, 72, 104])],
    a("pile_tab", (16, 10), "m1-pile", "pile_item", "torn browser tab shape, navy, creased", "26354a"),
    a("pile_mail", (12, 12), "m1-pile", "pile_item", "unopened post tied in a bundle, the top envelope stamped", "d6cbd8"),
    a("pile_notif", (14, 8), "m1-pile", "pile_item", "small notification chip, dark navy pill with light text lines and red dot", "26354a"),
    a("pile_shard", (12, 10), "m1-pile", "pile_item", "cracked green speech bubble", "2f8a6e"),
    a("pile_bag", (16, 16), "m1-pile", "pile_item", "tied black bin bag", "2a2430"),
    a("pile_plush", (16, 16), "m1-pile", "pile_item", "small worn teddy bear plush, tan, one loose ear", "b97e68"),
    a("pile_perfume", (10, 16), "m1-pile", "pile_item", "pink glass perfume bottle with gold cap", "d98fb0"),
    a("pile_gift", (14, 14), "m1-pile", "pile_item", "mauve gift box with peach ribbon", "7f7489"),
    a("pile_book", (16, 10), "m1-pile", "pile_item", "closed hardcover book lying flat, teal cover", "3f7a7c"),
    a("pile_decor", (12, 16), "m1-pile", "pile_item", "white ceramic swan ornament on grey base", "d6cbd8"),
    a("pile_key", (12, 12), "m2-items", "pile_item", "a key sticking out of an open envelope", "f6d6c8"),
    a("pile_key_lg", (24, 24), "m2-items", "pile_item", "a key sticking out of an open envelope", "f6d6c8"),
    a("pile_diary", (12, 13), "m2-items", "pile_item", "a diary with a strap and a lock", "c9584a"),
    a("pile_diary_lg", (24, 26), "m2-items", "pile_item", "a diary with a strap and a lock", "c9584a"),
    # large pile variants (M1-12): the same items drawn at double size in Pixelwright for the heap,
    # at the same pixel density as everything else. The 1x sprites stay for the 12-px maze grid.
    *[a(f"pile_{n}_lg", sz, "m1-pile", "pile_item", desc, fb) for n, sz, desc, fb in [
        ("tab", (32, 20), "torn browser tab, navy, favicon and title line, ragged bottom", "26354a"),
        ("mail", (24, 24), "unopened post tied in a bundle, the top envelope stamped", "d6cbd8"),
        ("notif", (28, 16), "notification chip, dark navy with red dot and text lines", "26354a"),
        ("shard", (24, 20), "cracked green speech bubble", "2f8a6e"),
        ("bag", (32, 32), "tied black bin bag", "2a2430"),
        ("plush", (32, 32), "worn teddy bear plush, tan, seam coming apart", "b97e68"),
        ("perfume", (20, 32), "pink glass perfume bottle with gold cap and label", "d98fb0"),
        ("gift", (28, 28), "mauve gift box with peach ribbon and bow", "7f7489"),
        ("book", (32, 20), "closed hardcover book lying flat, teal cover", "3f7a7c"),
        ("decor", (24, 32), "white ceramic swan ornament", "d6cbd8")]],
    # ---- batch m1-room -----------------------------------------------------
    a("lab_floor", (12, 12), "m1-room", "tile", "top-down tile, dark wooden floor planks", "6b4034"),
    a("lab_wall", (12, 12), "m1-room", "tile", "top-down wall tile, mauve top face, darker front face", "3d3546"),
    a("lab_player", (12, 12), "m1-room", "actor", "top-down woman seen from above, brown hair bun, teal sweater", "3f7a7c"),
    a("lab_bin", (12, 12), "m1-room", "actor", "top-down round grey trash bin with lid handle", "7f7489"),
    a("lab_trash", (12, 12), "m1-room", "actor", "top-down clutter, crumpled receipts and a red takeaway box", "c9584a"),
    # ---- batch m1-heap / m1-feed (Pixelwright, replaced the in-engine rect drawings) -------
    a("prop_carton_a", (40, 24), "m1-heap", "prop", "cardboard carton, 2:1 top face, tape, shipping label", "d08a54"),
    a("prop_carton_b", (30, 19), "m1-heap", "prop", "small cardboard carton, 2:1 top face, tape, label", "d08a54"),
    a("prop_carton_c", (48, 29), "m1-heap", "prop", "big cardboard carton, 2:1 top face, tape, label", "d08a54"),
    a("prop_books_a", (34, 22), "m1-heap", "prop", "stack of four closed books lying flat, page edges", "2f5bea"),
    a("prop_books_b", (30, 27), "m1-heap", "prop", "stack of five closed books lying flat, page edges", "ff4d5e"),
    a("prop_bottle_a", (12, 26), "m1-heap", "prop", "tall pink bottle, grey cap, label", "ff7ab6"),
    a("prop_bottle_b", (14, 22), "m1-heap", "prop", "blue bottle, lilac cap, label", "7fa8ff"),
    a("prop_bag_a", (26, 28), "m1-heap", "prop", "red shopping bag, rope handle, tag, shaded gusset", "ff4d5e"),
    a("prop_bag_b", (24, 26), "m1-heap", "prop", "amber shopping bag, rope handle, tag", "ffc94a"),
    a("clip_person_a", (72, 72), "m1-feed", "ui", "someone who films themselves: long dark hair, hoops, a closed smile", "f6d6c8"),
    a("clip_person_b", (72, 72), "m1-feed", "ui", "someone who films themselves: cropped hair, stubble, honestly", "f6d6c8"),
    a("clip_person_c", (72, 72), "m1-feed", "ui", "someone who films themselves: a plait over one shoulder, sunglasses indoors", "f6d6c8"),
    a("clip_person_d", (72, 72), "m1-feed", "ui", "someone who films themselves: long pale hair, a fringe, a knitted collar", "f6d6c8"),
    a("clip_person_e", (72, 72), "m1-feed", "ui", "someone who films themselves: a short fade, an open shirt, not impressed", "f6d6c8"),
    a("clip_person_f", (72, 72), "m1-feed", "ui", "someone who films themselves: side parting, freckles, a hoodie", "f6d6c8"),
    a("desk_monitor_back", (1280, 720), "m1-room", "scene", "her whole room around the 640x360 core, night-dark, lit by the monitor: door, mirror, window, shelf of binders, a coat that is only a coat, towers of deliveries, a desk with drawers", "3d3546"),
    a("monitor_front", (464, 306), "m1-room", "ui", "front bezel at screen size: paper face with dotted shade bands, ink recess and chamfers, chin seam, vent slots, power key and accent LED", "3d3546"),
    # rooms of lives the player never lived, behind the clip people (M1-18)
    a("clip_scene_0", (140, 76), "m1-feed", "ui", "designer living room: floor-to-ceiling window on the skyline, long low sofa, framed art, floor lamp, three inks", "f6d6c8"),
    a("clip_scene_1", (140, 76), "m1-feed", "ui", "corner office over the skyline at sunrise: glass walls, slim desk, monitor, orchid, three inks", "f6d6c8"),
    a("clip_scene_2", (140, 76), "m1-feed", "ui", "home gym: slatted wall, tall mirror, dumbbells sorted by size, plant, three inks", "f6d6c8"),
    a("clip_scene_3", (140, 76), "m1-feed", "ui", "marble kitchen: island with veins, three pendants, matching labelled jars, fruit bowl, three inks", "f6d6c8"),
    a("clip_scene_4", (140, 76), "m1-feed", "ui", "walk-in wardrobe: rails of evenly spaced clothes, lit shoe shelves, handbags on display, three inks", "f6d6c8"),
    a("clip_scene_5", (140, 76), "m1-feed", "ui", "library with spines sorted by colour, rolling ladder, armchair, reading lamp, three inks", "f6d6c8"),
    a("clip_scene_6", (140, 76), "m1-feed", "ui", "spa bathroom: freestanding tub, wide window on the sea, folded towels, candles, three inks", "f6d6c8"),
    a("clip_scene_7", (140, 76), "m1-feed", "ui", "infinity pool terrace over the sea at sunset: loungers with folded towels, palm, three inks", "f6d6c8"),
    # ---- shop thumbnails (M1-21), three inks --------------------------------
    a("care_water", (24, 24), "m1-care", "ui", "self-care: a glass of water, accent water with a wave line and a shine, three inks", "c9584a"),
    a("care_walk", (24, 24), "m1-care", "ui", "self-care: a sneaker in side view, laces and heel patch in accent, toe cap seam, accent sole stripe", "f6d6c8"),
    a("care_meal", (24, 24), "m1-care", "ui", "self-care: a cheap meal, a bowl with an accent band, a heap of rice and three steam wisps", "f6d6c8"),
    a("care_call", (24, 24), "m1-care", "ui", "self-care: a phone ringing, a contact's head and shoulders on the screen, accent call button, two sound arcs", "f6d6c8"),
    a("fav_threadbare", (8, 8), "m1-crush", "favicon", "tiny favicon for the Threadbare forum: a paper spool wound with accent thread on an ink tile, the loose end trailing off the edge", "1c1820"),
    a("hobby_reading", (24, 24), "m1-hobby", "ui", "hobby: an open book, pages dipping to the spine, lines of text, a pen in accent across the right page", "f6d6c8"),
    a("hobby_style", (24, 24), "m1-hobby", "ui", "hobby: a tall lace-up boot in side view, eyelets, accent pull loop, chunky sole with an accent welt", "f6d6c8"),
    a("hobby_fitness", (24, 24), "m1-hobby", "ui", "hobby: a dumbbell, accent inner plates with a shine, paper outer plates, knurled grip", "c9584a"),
    a("hobby_music", (24, 24), "m1-hobby", "ui", "hobby: a small MIDI keyboard with knobs, one in accent, a tiny screen, keys and a cable", "f6d6c8"),
    a("hobby_organizing", (24, 24), "m1-hobby", "ui", "hobby: a hand-held label maker, key grid, a little screen mid-word, accent label tape out of the top", "f6d6c8"),
    a("hobby_trading", (24, 24), "m1-hobby", "ui", "hobby: a phone with a candle chart, two rising ink days, one long falling accent candle", "f6d6c8"),
    a("prop_tag_on", (7, 10), "m1-stage", "pile", "prop tag: an accent luggage tag on a string, punched paper hole: a heap item bought for the current crush", "c9584a"),
    a("prop_tag_off", (7, 10), "m1-stage", "pile", "prop tag: a paper luggage tag on a string, two ink lines written on it: a heap item for someone who's gone", "f6d6c8"),
    a("prop_tag_shown", (7, 10), "m1-reveal", "pile", "prop tag: a paper luggage tag, its string in accent right into the hole: it had its day, nothing happened", "f6d6c8"),
    a("pile_lid", (12, 6), "m1-reveal", "pile_item", "keepsake: the lid off their coffee, accent marker on the rim", "f6d6c8"),
    a("pile_lid_lg", (24, 11), "m1-reveal", "pile_item", "keepsake: the lid off their coffee, sip hole, a ridge, the barista's accent marker on the rim", "f6d6c8"),
    a("pile_postit", (10, 10), "m1-reveal", "pile_item", "keepsake: a post-it with accent tape and a scribble, corner curling", "f6d6c8"),
    a("pile_postit_lg", (20, 20), "m1-reveal", "pile_item", "keepsake: a post-it with accent tape, 'thx' in ink, underlined, the corner curling up", "f6d6c8"),
    a("meet_mute", (9, 10), "m1-meeting", "ui", "meeting: a microphone struck through in accent, on every muted camera tile", "f6d6c8"),
    a("meet_chart_up", (64, 40), "m1-meeting", "ui", "meeting slide: axes, five rising paper bars, the last in accent, an accent trend arrow up and to the right", "f6d6c8"),
    a("meet_arrows", (64, 40), "m1-meeting", "ui", "meeting slide: the restructure, three org-chart boxes with arrows going round in a circle and an unexplained dotted line", "f6d6c8"),
    a("icon_rungs", (16, 16), "m1-jobs", "dock_icon", "Rungs job app: a paper ladder on a rounded ink tile, its top rung in the accent", "1c1820"),
    a("icon_secondly", (16, 16), "m1-resale", "dock_icon", "Secondly resale app: paper price tag pointing left with a punched hole and two ink price lines, on a rounded accent tile", "c9584a"),
    a("scent_it_bottle", (16, 28), "m1-shop", "ui", "ScentVault's it bottle: soft pebble flask, big round accent cap, oval label with one accent dash, three inks", "f6d6c8"),
    a("cart_boxes", (24, 24), "m1-shop", "ui", "cart thumbnail: three stacked storage boxes with lids and hand holes, three inks", "f6d6c8"),
    a("cart_bedding", (24, 24), "m1-shop", "ui", "cart thumbnail: three folded linen sheets tied with a band, three inks", "f6d6c8"),
    a("cart_lamp", (24, 24), "m1-shop", "ui", "cart thumbnail: jointed desk lamp with a cone shade and a dim glow, three inks", "f6d6c8"),
    a("cart_footrest", (24, 24), "m1-shop", "ui", "cart thumbnail: wedge-shaped ergonomic footrest with grip ridges, three inks", "f6d6c8"),
    a("cart_headphones", (24, 24), "m1-shop", "ui", "cart thumbnail: over-ear headphones with cushioned cups, three inks", "1c1820"),
    a("cart_planner", (24, 24), "m1-shop", "ui", "cart thumbnail: stitched planner with an elastic band and ribbon, three inks", "f6d6c8"),
    a("scent_bottle_0", (16, 28), "m1-shop", "ui", "perfume bottle thumbnail, shape 1 of 5, three inks", "f6d6c8"),
    a("scent_bottle_1", (16, 28), "m1-shop", "ui", "perfume bottle thumbnail, shape 2 of 5, three inks", "f6d6c8"),
    a("scent_bottle_2", (16, 28), "m1-shop", "ui", "perfume bottle thumbnail, shape 3 of 5, three inks", "f6d6c8"),
    a("scent_bottle_3", (16, 28), "m1-shop", "ui", "perfume bottle thumbnail, shape 4 of 5, three inks", "f6d6c8"),
    a("scent_bottle_4", (16, 28), "m1-shop", "ui", "perfume bottle thumbnail, shape 5 of 5, three inks", "f6d6c8"),
]

# M2-03: the room, the window, the feed and the cast are drawn by deterministic scripts
# (tools/paint/*.py) in five inks; shaders/tone_remap.gdshader picks the inks by mood.
CAST = {"hendrik": "Hendrik Vos, team lead, he: silver hair, quarter-zip",
        "mara": "Mara Lind, people & culture, she: auburn curls",
        "jonas": "Jonas Beck, engineer, he: beard, taped headphones",
        "dana": "Dana Okafor, client lead, she: cropped hair, white blazer",
        "teo": "Teo Marchetti, IT, he: black curls, glasses",
        "ruth": "Ruth Adeyemi, finance, she: grey locs up, glasses on a chain",
        "felix": "Felix Brandt, Corvane account manager, he: ginger side part, lanyard",
        "lotte": "Lotte Smit, platform PM, she: blonde ponytail, running jacket",
        "sabine": "Sabine Wolter, reporting, she: black bob, red glasses",
        "annelies": "Annelies Rook, CEO, she: white hair, dark suit"}
SKIES = {"morning": "pale early light", "day": "blue with clouds", "gold": "low sun", "dusk": "purple, first windows lit",
         "night": "dark, lit windows", "rain": "grey, heavy cloud"}
for _k, _d in CAST.items():
    for _x, _m in (("", "neutral"), ("_warm", "smiling"), ("_tense", "brows down, mouth tight")):
        assets.append(a(f"face_{_k}{_x}", (88, 100), "m2-cast", "portrait", f"bust portrait, {_d}; {_m}", "e0a27e"))
for _k, _d in SKIES.items():
    assets.append(a(f"sky_{_k}", (120, 126), "m2-room", "scene", f"the city through the window, {_d}", "9cc3e6"))
def _raw(id):
    from PIL import Image
    return Image.open(ROOT / "assets/raw" / f"{id}.png").size
for _k, _d in {"mirror_0": "her in the mirror, turned to the screen", "mirror_1": "her in the mirror, looking at you"}.items():
    assets.append(a(_k, _raw(_k), "m3-room", "scene", _d, "1c1820"))
for _k, _d in {"title_back": "office towers with the lights on, a wall clock at 8:59", **{f"her_{n}": f"her face, {t}, eyes left open as holes" for n, t in enumerate(("a good day", "an ordinary day", "a long day", "a bad day", "a worse day", "the last of the mascara"))}, "title_lids": "her closed lids", "title_iris": "one iris",
               "title_of": "'OF' on a luggage tag", "title_heap_back": "the heap behind her", "title_heap_front": "the heap in front of her",
               **{f"title_l{n}": "a parcel in the shape of a letter" for n in range(8)}}.items():
    assets.append(a(_k, _raw(_k), "m3-title", "scene", _d, "c9584a"))
for _s, _d in {"coffee": "the office kitchen", "lift": "the lift, between 3 and 4", "drinks": "a bar with two glasses", "tram": "the last tram", "lunch": "her mum's kitchen",
               "sea": "a hotel by the sea", "speech": "a wedding with the third floor", "tuesday": "a kitchen on a Tuesday", "none": "an island with one chair"}.items():
    for _p, _w in (("b", "behind them"), ("f", "in front of them")):
        for _f in (0, 1):
            assets.append(a(f"dream_{_s}_{_p}{_f}", (284, 86), "m3-dreams", "scene", f"a daydream: {_d}, {_w}, frame {_f + 1} of 2", "3f5a78"))
assets.append(a("phone_front", (292, 430), "m3-phone", "scene", "the company phone the monitor folds into on a narrow window: case, speaker, asset sticker, a chipped corner", "1c1820"))
assets.append(a("mirror_big", (240, 250), "m3-room", "scene", "the mirror close up, her room behind the glass", "1c1820"))
assets.append(a("icon_camera", (16, 16), "m3-room", "icon", "a camera with its light on", "1c1820"))
assets.append(a("icon_agent", (16, 16), "m3-room", "icon", "a face with nobody in it", "1c1820"))
for _n, _d in {"files": "a folder with a red label", "rungs": "a ladder, one rung in accent", "postbox": "a sealed letter", "ping": "two speech bubbles", "home": "a small house, one light on", "camera": "a camera", "agent": "a robot with a full set of teeth", "sheets": "a sheet of figures"}.items():
    assets.append(a(f"icon_{_n}_lg", (32, 32), "m3-close", "icon", f"phone app icon: {_d}", "1c1820"))
for _n, _d in {"hobby_reading": "an open book, a ribbon", "hobby_style": "a laced boot, red sole", "hobby_fitness": "a hex dumbbell on a towel", "hobby_music": "a small keyboard, one lit key", "hobby_organizing": "a labelled drawer of labelled dividers", "hobby_trading": "a phone, one long falling candle",
        "care_water": "a glass of water, a slice, a straw", "care_walk": "a running shoe", "care_meal": "a bowl of noodles, an egg", "care_call": "a phone ringing, someone she knows"}.items():
    assets.append(a(_n + "_lg", (72, 72), "m3-close", "ui", f"close up: {_d}", "f6d6c8"))
for _n, _d in {"things": "a path one foot wide between towers of boxes, her from behind at the laptop", "live": "a bus stop at night across from a building with one lit window", "film": "a ring light, four laptops in four meetings, four lanyards"}.items():
    assets.append(a(f"end_{_n}", (264, 100), "m1-agent", "scene", _d, "3a3142"))
for _n in [f"scent_bottle_{i}" for i in range(5)] + ["scent_it_bottle"]:
    for _z in (2, 3):
        assets.append(a(f"{_n}_x{_z}", (16 * _z, 28 * _z), "m3-small", "ui", f"{_n}, drawn at {_z} times the size", "f6d6c8"))
PAINTED = {"mirror_0": "room", "mirror_1": "room", **{f"clip_scene_{n}": "scenes" for n in range(8)}, **{f"clip_person_{c}": "people" for c in "abcdef"},
           **{f"icon_{n}": "icons" for n in ("postbox", "ping", "files", "sheets", "home", "meeting", "start", "alert", "speaker_on", "speaker_off")},
           "desk_monitor_back": "room", **{f"sky_{k}": "room" for k in SKIES}}
for e in assets:
    if e["id"].startswith(("pile_", "prop_", "cart_", "care_", "hobby_", "scent_")) and not e["id"].startswith("prop_tag"):
        PAINTED[e["id"]] = "items"   # M2-05
    if e["batch"] == "m3-title":
        PAINTED[e["id"]] = "title"
    if e["batch"] == "m2-cast":
        PAINTED[e["id"]] = "people"
    if e["id"] in PAINTED:
        e["style"] = "painted"
        e["source"] = f"tools/paint/{PAINTED[e['id']]}.py"
        e["prompt"] = e["prompt"].replace(STYLE, "five inks: ink line and solid blacks, bare paper, one mid tone, two flat colours, screentone; light from the left").replace(", three inks", "").replace("three-ink ", "")

# Assets drawn with the Pixelwright pixel-art MCP (project prj_568b5225dba5f03a). Their raw PNGs
# come from tools/pixelwright_import.py, not from the procedural generator.
PIXELWRIGHT_PROJECT = "prj_568b5225dba5f03a"
PIXELWRIGHT = {
    "plant_tier_4": ("spr_569c4c34", "tools/pixelwright/ink/spiky_4.js (run_script, from ink/convert.py; raw from export_build png)"),
    "plant_tier_3": ("spr_47a31281", "tools/pixelwright/ink/spiky_3.js (run_script, from ink/convert.py; raw from export_build png)"),
    "plant_tier_2": ("spr_c1dd7138", "tools/pixelwright/ink/spiky_2.js (run_script, from ink/convert.py; raw from export_build png)"),
    "plant_tier_1": ("spr_5ab3a1d7", "tools/pixelwright/ink/spiky_1.js (run_script, from ink/convert.py; raw from export_build png)"),
    "plant_tier_0": ("spr_b290aecf", "tools/pixelwright/ink/spiky_0.js (run_script, from ink/convert.py; raw from export_build png)"),
    "monstera_tier_4": ("spr_2cd4cf70", "tools/pixelwright/ink/monstera_4.js (run_script, from drafts/monstera.py; raw from export_build png)"),
    "monstera_tier_3": ("spr_818ad8b1", "tools/pixelwright/ink/monstera_3.js (run_script, from drafts/monstera.py; raw from export_build png)"),
    "monstera_tier_2": ("spr_a6d37dfe", "tools/pixelwright/ink/monstera_2.js (run_script, from drafts/monstera.py; raw from export_build png)"),
    "monstera_tier_1": ("spr_18dcc127", "tools/pixelwright/ink/monstera_1.js (run_script, from drafts/monstera.py; raw from export_build png)"),
    "monstera_tier_0": ("spr_b886d841", "tools/pixelwright/ink/monstera_0.js (run_script, from drafts/monstera.py; raw from export_build png)"),
    "avocado_tier_4": ("spr_257b4a2a", "tools/pixelwright/ink/avocado_4.js (run_script, from drafts/avocado.py; raw from export_build png)"),
    "avocado_tier_3": ("spr_16d67a55", "tools/pixelwright/ink/avocado_3.js (run_script, from drafts/avocado.py; raw from export_build png)"),
    "avocado_tier_2": ("spr_62d5b32d", "tools/pixelwright/ink/avocado_2.js (run_script, from drafts/avocado.py; raw from export_build png)"),
    "avocado_tier_1": ("spr_ad89c9e5", "tools/pixelwright/ink/avocado_1.js (run_script, from drafts/avocado.py; raw from export_build png)"),
    "avocado_tier_0": ("spr_1f6717cd", "tools/pixelwright/ink/avocado_0.js (run_script, from drafts/avocado.py; raw from export_build png)"),
    **{f"clip_person_{c}": ("spr_e3717f0e", "tools/pixelwright/ink/clip_people.js (run_script; one sheet from export_build png, sliced by slot)")
       for c in "abcdef"},
    **{f"clip_scene_{n}": ("spr_609ad933", "tools/pixelwright/ink/clip_scenes.js (run_script; one sheet from export_build png, sliced by slot)")
       for n in range(8)},
    "monitor_front": ("spr_7deedacd", "tools/pixelwright/ink/bezel.js (run_script; raw from export_build png)"),
    **{u: ("spr_318e5bea", "tools/pixelwright/ink/ui_chrome.js (run_script; one sheet from export_build png, sliced by 16-px slot)")
       for u in ["ui_window", "ui_titlebar", "ui_button", "ui_button_pressed", "ui_tab", "ui_tab_active"]},
    **{u: ("spr_c6086099", "tools/pixelwright/ink/icon_ai.js (run_script; one sheet from export_build png, sliced by 16-px slot)")
       for u in ["icon_ai_off", "icon_ai_on"]},
    "desk_monitor_back": ("spr_f462a50a", "tools/pixelwright/ink/desk_monitor.js (run_script; raw from export_build png)"),
    **{n: ("spr_9e5505ac", "pixels_write, tools/pixelwright/sheets.md (maze_sprites, one sheet sliced by slot)")
       for n in ["fav_cliptok", "fav_reeltube", "fav_scentvault",
                 "fav_cartgrave", "lab_player", "lab_bin", "lab_trash"]},
    **{n: ("spr_db9326b3", "pixels_write, tools/pixelwright/sheets.md (dock_icons, one sheet sliced by slot)")
       for n in ["icon_postbox", "icon_ping", "icon_files", "icon_sheets", "icon_home", "icon_start",
                 "icon_alert", "icon_speaker_on", "icon_speaker_off"]},
    "lab_floor": ("spr_256dc900", "pixels_write + draw_ops replace (see EXPERIMENT_LOG M1-07)"),
    "lab_wall": ("spr_4951497b", "pixels_write (see EXPERIMENT_LOG M1-07)"),
    # heap in three inks (M1-20): one studio sheet, converted from the earlier studio art by ink/convert.py
    **{n: ("spr_aa9c751c", "tools/pixelwright/ink/care_items.py -> care_items.js (run_script); export_build png sliced by ink/care_slice.py")
       for n in ["care_water", "care_walk", "care_meal", "care_call"]},
    "fav_threadbare": ("spr_343a49fc", "tools/pixelwright/ink/fav_threadbare.js (run_script); export_build png checked pixel by pixel against it"),
    **{n: ("spr_9c9eec6c", "tools/pixelwright/ink/hobby_items.py -> hobby_items.js (run_script); export_build png sliced by ink/hobby_slice.py")
       for n in ["hobby_reading", "hobby_style", "hobby_fitness", "hobby_music"]},
    **{n: ("spr_e902f495", "tools/pixelwright/ink/hobby_items_2.py -> hobby_items_2.js (run_script); export_build png sliced by ink/hobby_slice_2.py (M1-38)")
       for n in ["hobby_organizing", "hobby_trading"]},
    **{n: ("spr_baa1223e", "tools/pixelwright/ink/prop_tags.py -> prop_tags.js (run_script); export_build png sliced by ink/prop_tags_slice.py (M1-41)")
       for n in ["prop_tag_on", "prop_tag_off"]},
    **{n: ("spr_718c36bf", "tools/pixelwright/ink/keepsakes.py -> keepsakes.js (run_script); export_build png sliced by ink/keepsakes_slice.py (M1-42)")
       for n in ["prop_tag_shown", "pile_lid", "pile_lid_lg", "pile_postit", "pile_postit_lg"]},
    **{n: ("spr_e3d0da09", "tools/pixelwright/ink/meeting_kit.py -> meeting_kit.js (run_script); export_build png sliced by ink/meeting_kit_slice.py (M1-43)")
       for n in ["meet_mute", "meet_chart_up", "meet_arrows"]},
    "icon_rungs": ("spr_6a106bc8", "tools/pixelwright/ink/icon_rungs.js (run_script); export_build png checked by ink/secondly_slice.py"),
    "icon_secondly": ("spr_f9232d5f", "tools/pixelwright/ink/icon_secondly.js (run_script); export_build png checked by ink/secondly_slice.py"),
    "scent_it_bottle": ("spr_ab3da07a", "tools/pixelwright/ink/shop_items.py -> shop_it.js (run_script); export_build png checked by ink/shop_slice.py"),
    **{n: ("spr_13e5e8ca", "tools/pixelwright/ink/shop_items.py -> shop_items.js (run_script); export_build png sliced by ink/shop_slice.py")
       for n in json.loads((pathlib.Path(__file__).parent / "pixelwright/ink/shop_slots.json").read_text())},
    **{n: ("spr_0e852a0c", "tools/pixelwright/ink/heap_pack.py -> run_script chunks; export_build png sliced by ink/heap_slice.py")
       for n in json.loads((pathlib.Path(__file__).parent / "pixelwright/ink/heap_slots.json").read_text())},
}
# Pixel lock (M1-10): every live sprite is palette-strict (32 colours, binary alpha, nearest).
# The UI-chrome batch and the mood noise were box-filtered "free" art with hundreds of off-palette
# shades; they broke visual unity, so they are quarantined: still generated and logged, written
# to assets/quarantine/ (ignored by Godot, never loaded). The engine draws that chrome as flat
# palette boxes instead.
def _studio(id):
    """M3-02: which studio sheet (tools/pixelwright/studio) a sprite was cut from."""
    from importlib import util as _u
    sp = _u.spec_from_file_location("studio_slice", pathlib.Path(__file__).parent / "pixelwright/studio_slice.py"); m = _u.module_from_spec(sp); sp.loader.exec_module(m)
    out = {"phone_front": "phone", "mirror_big": "mirror-big", "desk_monitor_back": "room", "title_back": "title-back", "title_iris": "her", "title_lids": "her", **{q.split()[0]: "things" for q in m.THINGS.split("|")}}
    if id in m.SMALL: return "small-things"
    if id.startswith("sky_"): return "skies"
    if id.endswith(("_x2", "_x3")) or id.startswith("scent_bottle_"): return "bottles"
    if id.startswith("end_"): return "agent-endings"
    if id.startswith("clip_person_"): return "feed-people"
    if id.startswith("clip_scene_"): return "feed-scenes"
    if id.endswith("_lg") and id.startswith(("icon_", "hobby_", "care_")): return "close-things"
    if id.startswith("face_"): return "cast"
    if id.startswith("her_"): return "her-face"
    if id.startswith("dream_"): return "dreams"
    if id.startswith("mirror_"): return "mirror"
    return out.get(id)
STUDIO = {"skies": "spr_ce24fff3", "bottles": "spr_56594eb4", "small-things": "spr_59dee5bd", "agent-endings": "spr_d6c707e4", "feed-people": "spr_cf4e0aeb", "feed-scenes": "spr_f44e34e9", "close-things": "spr_839af5a1", "phone": "spr_96dd6065", "mirror-big": "spr_6ee9b51d", "her": "spr_a11864ff", "her-face": "spr_04ad0bf0", "mirror": "spr_533fc50f", "dreams": "spr_87e0a7b4", "cast": "spr_37b46506", "title-back": "spr_e4175523",
          "room": "spr_121b9919", "things": "spr_dca382ac"}
for e in assets:
    _n = _studio(e["id"])
    if _n:
        PAINTED.pop(e["id"], None)
        e["style"] = "painted"
        e["source"] = f"tools/pixelwright/studio/{_n}.js"
        PIXELWRIGHT[e["id"]] = (STUDIO[_n], f"tools/pixelwright/studio/{_n}.js (run_script); export_build png cut by pixelwright/studio_slice.py (M3-02)")
QUARANTINE = {"monitor_bezel", "monitor_stand", "app_icon", "mood_noise"}
for e in assets:
    if e["id"] in QUARANTINE:
        e["status"] = "quarantined"
        e["file"] = f"quarantine/{e['id']}.png"
        e["palette_mode"] = "free"
    else:
        e["palette_mode"] = "strict"
for e in assets:
    if e["id"] in PIXELWRIGHT and e["id"] not in PAINTED:
        asset_id, script = PIXELWRIGHT[e["id"]]
        e["generator"] = "mcp:pixelwright"
        e["mcp"] = {"server": "Pixelwright", "project": PIXELWRIGHT_PROJECT, "asset": asset_id,
                    "script": script, "dump": f"raw/pixelwright/{e['id']}.txt"}
        if "export_build" in script:   # big sheets come over as the studio's PNG export, not a text dump
            e["mcp"].pop("dump")
            e["mcp"]["export"] = "export_build preset png, 1x"

manifest = {
    "schema": 1,
    "project": "PILE OF LIFE",
    "palette_file": "palette.hex",
    # Palette v3 (M2-01): names and indices stay, each index is an ink or a screentone: scripts/ui/tone.gd ROLES (M2-03).
    # Palette v2 (M1-09) keeps every index and name but changes the displayed colour.
    # Raws (procedural and Pixelwright) were designed against v1: the pipeline quantizes to v1,
    # then writes the v2 colour at the same index. Nothing is redrawn; structure is identical.
    "palette_design_file": "palette_v1.hex",
    "palette_names": PALETTE_NAMES,
    "mood_ramp_indices": [17, 17, 17, 17, 17, 17, 9, 0],
    "pipeline": {
        "raw_scale": 8,
        "background_key": "ff00ff",
        "background_tolerance": 90,
        "order": ["background_cleanup", "alpha_threshold", "quantize", "downscale"],
        "alpha": "binary (threshold 128)",
        "quantize": "nearest palette color, redmean distance, at raw resolution",
        "downscale": "nearest neighbour, cell-majority vote (centre sample wins ties)",
    },
    "style_prompt": STYLE,
    "assets": assets,
}
out = ROOT / "assets" / "manifest.json"
out.write_text(json.dumps(manifest, indent=2) + "\n")
print(f"wrote {out} with {len(assets)} assets")
