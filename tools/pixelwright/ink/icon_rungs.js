// tools/pixelwright/ink/icon_rungs.js — Rungs, the job app (M1-32): a paper ladder on a rounded ink tile,
// its top rung in the accent. 16x16.
const C = { P: "warm.3", K: "outline", A: "red" };
const g = [
  "..KKKKKKKKKKKK..",
  ".KKKKKKKKKKKKKK.",
  "KKKKPKKKKKKPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPAAAAAAPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPPPPPPPPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPPPPPPPPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPKKKKKKPKKKK",
  "KKKKPPPPPPPPKKKK",
  ".KKKKKKKKKKKKKK.",
  "..KKKKKKKKKKKK..",
];
g.forEach((r, y) => [...r].forEach((c, x) => { if (C[c]) k.px(x, y, C[c]); }));
