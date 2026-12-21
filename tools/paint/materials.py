"""Material names for the palette indices, used by the painters."""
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
