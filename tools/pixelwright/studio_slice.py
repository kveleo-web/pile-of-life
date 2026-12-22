#!/usr/bin/env python3
"""Cuts the sheets drawn in Pixelwright (tools/pixelwright/studio/*.png, exported at 1x) into
assets/raw. Nothing is redrawn here: rows, columns and names only."""
import pathlib
from PIL import Image
D = pathlib.Path(__file__).resolve().parent / "studio"; RAW = D.parents[2] / "assets/raw"
def sheet(n): return Image.open(D / (n + ".png")).convert("RGBA")
def cut(im, x, y, w, h, name): im.crop((x, y, x + w, y + h)).save(RAW / (name + ".png"))

CAST = "hendrik mara jonas dana teo ruth felix lotte sabine annelies".split()
DREAMS = "coffee lift drinks tram lunch sea speech tuesday none".split()

THINGS = """prop_carton_a 40 24|prop_carton_b 30 19|prop_carton_c 48 29|prop_books_a 34 22|prop_books_b 30 27|prop_bottle_a 12 26|prop_bottle_b 14 22|prop_bag_a 26 28|prop_bag_b 24 26|pile_tab_lg 32 20|pile_mail_lg 24 24|pile_notif_lg 28 16|pile_shard_lg 24 20|pile_bag_lg 32 32|pile_plush_lg 32 32|pile_perfume_lg 20 32|pile_gift_lg 28 28|pile_book_lg 32 20|pile_decor_lg 24 32|pile_lid_lg 24 11|pile_postit_lg 20 20|pile_key_lg 24 24|pile_diary_lg 24 26|scent_it_bottle 16 28"""

ICONS32 = "files rungs postbox ping home camera agent sheets".split()
CLOSE = ["hobby_reading hobby_style hobby_fitness hobby_music hobby_organizing hobby_trading".split(), "care_water care_walk care_meal care_call".split()]

SKIES = "morning day gold dusk night rain".split()
BOTTLES = [f"scent_bottle_{i}" for i in range(5)] + ["scent_it_bottle"]
# x, y, w, h of everything on the sheet "small-things"
SMALL = {f"icon_{n}": (i * 18, 0, 16, 16) for i, n in enumerate("postbox ping files sheets home meeting start rungs secondly camera agent alert".split())}
SMALL |= {"icon_speaker_on": (216, 0, 12, 12), "icon_speaker_off": (230, 0, 12, 12), "icon_ai_off": (244, 0, 14, 10), "icon_ai_on": (260, 0, 14, 10), "meet_mute": (80, 18, 9, 10), "meet_chart_up": (0, 58, 64, 40), "meet_arrows": (66, 58, 64, 40)}
SMALL |= {f"fav_{n}": (i * 10, 18, 8, 8) for i, n in enumerate("cliptok reeltube scentvault cartgrave threadbare".split())}
SMALL |= {f"prop_tag_{n}": (50 + i * 10, 18, 7, 10) for i, n in enumerate("on off shown".split())}
SMALL |= {n: (i * 26, 30, 24, 24) for i, n in enumerate("cart_boxes cart_bedding cart_lamp cart_footrest cart_headphones cart_planner hobby_reading hobby_style hobby_fitness hobby_music hobby_organizing hobby_trading".split())}

def things():
    """The same shelf packing as the script that drew the sheet: left to right, 2 px apart, 480 wide."""
    x = y = tall = 0
    for q in THINGS.split("|"):
        n, w, h = q.split(); w, h = int(w), int(h)
        if x + w > 480: x, y, tall = 0, y + tall + 2, 0
        yield n, x, y, w, h
        x += w + 2; tall = max(tall, h)

def main():
    c = sheet("cast")
    for i, n in enumerate(CAST):
        for r, m in enumerate(("", "_warm", "_tense")): cut(c, i * 88, r * 100, 88, 100, f"face_{n}{m}")
    for f in range(6): cut(sheet(f"her-face-00{f + 1}"), 0, 0, 176, 150, f"her_{f}")
    t = sheet("things")
    for n, x, y, w, h in things(): cut(t, x, y, w, h, n)
    b = Image.new("RGBA", (1280, 720))
    for f in (0, 1): b.paste(sheet(f"room-00{f + 1}"), (f * 640, 0))
    b.save(RAW / "desk_monitor_back.png")
    cut(sheet("mirror-big"), 0, 0, 240, 250, "mirror_big")
    cut(sheet("phone"), 0, 0, 292, 430, "phone_front")
    for i in range(6): cut(sheet("feed-people"), i * 72, 0, 72, 72, "clip_person_" + "abcdef"[i])
    for i in range(8): cut(sheet("feed-scenes"), i % 4 * 140, i // 4 * 76, 140, 76, f"clip_scene_{i}")
    for i, n in enumerate(("things", "live", "film")): cut(sheet("agent-endings"), 0, i * 102, 264, 100, "end_" + n)
    z = sheet("close-things")
    for i, n in enumerate(ICONS32): cut(z, i * 34, 0, 32, 32, f"icon_{n}_lg")
    for r, row in enumerate(CLOSE):
        for i, n in enumerate(row): cut(z, i * 73, 34 + r * 73, 72, 72, n + "_lg")
    for n, (x, y, w, h) in SMALL.items(): cut(sheet("small-things"), x, y, w, h, n)
    for i, n in enumerate(SKIES): cut(sheet("skies"), i * 120, 0, 120, 126, "sky_" + n)
    for i, n in enumerate(BOTTLES):
        if i < 5: cut(sheet("bottles"), i * 16, 56, 16, 28, n)
        cut(sheet("bottles"), i * 33, 0, 32, 56, n + "_x2")
        cut(sheet("bottles"), 444 if i == 5 else 200 + i * 49, 0, 48, 84, n + "_x3")
    cut(sheet("her"), 0, 0, 176, 150, "title_lids")
    cut(sheet("her"), 352, 0, 15, 15, "title_iris")
    for f in (0, 1):
        cut(sheet(f"mirror-00{f + 1}"), 0, 0, 94, 282, f"mirror_{f}")
        d = sheet(f"dreams-00{f + 1}")
        for r, n in enumerate(DREAMS):
            for k, p in enumerate("bf"): cut(d, k * 284, r * 86, 284, 86, f"dream_{n}_{p}{f}")
    b = Image.new("RGBA", (1680, 720))
    for f in (0, 1): b.paste(sheet(f"title-back-00{f + 1}"), (f * 840, 0))
    b.save(RAW / "title_back.png")

if __name__ == "__main__":
    main(); print("studio sheets cut")
