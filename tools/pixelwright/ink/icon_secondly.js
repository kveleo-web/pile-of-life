// tools/pixelwright/ink/icon_secondly.js — Secondly, the resale app (M1-29): a paper price tag,
// point to the left with a punched hole, two ink lines of price text, on a rounded accent tile. 16x16.
const C = { P: "warm.3", K: "outline", A: "red" };
const g = [
  "..AAAAAAAAAAAA..",
  ".AAAAAAAAAAAAAA.",
  "AAAAAAAAAAAAAAAA",
  "AAAAAKKKKKKKKKKA",
  "AAAAKPPPPPPPPPKA",
  "AAAKPPPPPPPPPPKA",
  "AAKPPKKPPKKKKPKA",
  "AKPPKAAKPPPPPPKA",
  "AKPPKAAKPKKKKPKA",
  "AAKPPKKPPPPPPPKA",
  "AAAKPPPPPPPPPPKA",
  "AAAAKPPPPPPPPPKA",
  "AAAAAKKKKKKKKKKA",
  "AAAAAAAAAAAAAAAA",
  ".AAAAAAAAAAAAAA.",
  "..AAAAAAAAAAAA..",
];
g.forEach((r, y) => [...r].forEach((c, x) => { if (C[c]) k.px(x, y, C[c]); }));
