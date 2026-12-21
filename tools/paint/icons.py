#!/usr/bin/env python3
"""Dock and status icons (M2-03), in ink. 16x16 tiles: a black tile, one paper sign, one accent."""
from ink import Ink
K = {"K": "K", "P": "P", "A": "A", "T": "T", "B": "B"}
TILE = ["..KKKKKKKKKKKK..", ".KKKKKKKKKKKKKK."] + ["KKKKKKKKKKKKKKKK"] * 12 + [".KKKKKKKKKKKKKK.", "..KKKKKKKKKKKK.."]
SIGN = {
    "icon_postbox": (2, 4, ["PPPPPPPPPPPP", "PKPPPPPPPPKP", "PPKPPPPPPKPP", "PPPKPPPPKPPP", "PPPPKAAKPPPP", "PPPPPAAPPPPP", "PPPPPPPPPPPP", "PPPPPPPPPPPP"]),
    "icon_ping": (2, 3, ["PPPPPPPP....", "PPPPPPPP....", "PKPKPKPP....", "PPPPPPPP....", "PPPPAAAAAAAA", ".PP.AAAAAAAA", ".P..AAAAAAAA", "....AAAAAAAA", "..........A.", ".........AA."]),
    "icon_files": (2, 3, ["PPPPP.......", "PPPPPPPPPPPP", "PPPPPPPPPPPP", "KKKKKKKKKKKK", "PPPPPPPPPPPP", "PPPPPPPPPPPP", "PPPPPPPPAAPP", "PPPPPPPPAAPP", "PPPPPPPPPPPP"]),
    "icon_sheets": (2, 3, ["PPPPPPPPPPPP", "PKPPPKPPPKPP"] + ["PPPPPPPPPPPP", "KKKKKKKKKKKK"] * 3 + ["PPPPAAAAPPPP", "PPPPAAAAPPPP"]),
    "icon_home": (2, 2, [".....PP.....", "....PPPP....", "...PPPPPP...", "..PPPPPPPP..", ".PPPPPPPPPP.", "PPPPPPPPPPPP", "..PPPPPPPP..", "..PKKPPAAP..", "..PKKPPAAP..", "..PPPPPAAP..", "..PPPPPAAP.."]),
    "icon_meeting": (2, 3, ["PPPPPPPPPPPP", "PKKKKPKKKKPP", "PKPPKPKPPKPP", "PKPPKPKPPKPP", "PKKKKPKKKKPP", "PPPPPPPPPPPP", "PKKKKPAAAAPP", "PKPPKPAAAAPP", "PKKKKPAAAAPP", "PPPPPPPPPPPP"]),
    "icon_start": (3, 3, ["...PPPP...", ".PP....PP.", ".P......P.", "P...AA...P", "P..AAAA..P", "P..AAAA..P", "P...AA...P", ".P......P.", ".PP....PP.", "...PPPP..."]),
}
BARE = {
    "icon_alert": (16, 16, ["................", ".......KK.......", "......KPPK......", ".....KPPPPK.....", "....KPPPPPPK....", "....KPPPPPPK....", "....KPPPPPPK....", "...KPPPPPPPPK...", "...KPPPPPPPPK...", "..KPPPPPPPPPPK..", ".KKKKKKKKKKKKKK.", "......KAAK......", ".......KK......."]),
    "icon_speaker_on": (12, 12, ["............", "....K.......", "...KK...K...", "..KKK....K..", "KKKKK..K..K.", "KKKKK...K.K.", "KKKKK...K.K.", "KKKKK..K..K.", "..KKK....K..", "...KK...K...", "....K......."]),
    "icon_speaker_off": (12, 12, ["............", "....K.......", "...KK.......", "..KKK.A...A.", "KKKKK..A.A..", "KKKKK...A...", "KKKKK...A...", "KKKKK..A.A..", "..KKK.A...A.", "...KK.......", "....K......."]),
}
if __name__ == "__main__":
    for id, (x, y, rows) in SIGN.items():
        c = Ink(16, 16); c.stamp(0, 0, TILE, K); c.stamp(x, y, rows, K); c.save(id)
    for id, (w, h, rows) in BARE.items():
        c = Ink(w, h); c.stamp(0, 0, rows, K); c.save(id)
    print("icons", len(SIGN) + len(BARE))
