// tools/pixelwright/ink/icon_ai.js — the Ping AI toggle as a magician's top hat (M1-19b), 14x10, two slots
// on a 32x10 sheet: 0 off (ink sparkles, paper band), 16 on (band and sparkles in the accent).
const C = { P: "warm.3", K: "outline", A: "red" };
const hat = [
  "...........S..",
  "..........SSS.",
  "..KKKKKK...S..",
  "..KPKKKK......",
  "..KPKKKK.S....",
  "..KPKKKK......",
  "..KKKKKK......",
  "..KBBBBK......",
  "KKKKKKKKKK....",
  ".KKKKKKKK.....",
];
k.rect(0, 0, 31, 9, "transparent", { filled: true });
[["K", "P", 0], ["A", "A", 16]].forEach(([s, b, ox]) => hat.forEach((r, y) => [...r].forEach((c, x) => {
  const t = c === "S" ? s : c === "B" ? b : c;
  if (C[t]) k.px(ox + x, y, C[t]);
})));
