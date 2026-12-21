// tools/pixelwright/ink/fav_threadbare.js — run_script for spr_343a49fc (M1-36): a spool on an ink tile.
const C = { P: "warm.3", K: "outline", A: "red" };
const R = ["KKKKKKKK",
           "KPPPPPPK",
           "KKAAAAKK",
           "KKAPAAKK",
           "KKAAAAAA",
           "KKAAPAKK",
           "KPPPPPPK",
           "KKKKKKKK"];
R.forEach((r, y) => [...r].forEach((ch, x) => k.px(x, y, C[ch])));
