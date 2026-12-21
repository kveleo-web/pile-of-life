// wallpaper: paper with a red dot lattice that thins out downwards, a checker band above the dock
const P = "warm.3", RD = "red", K = "outline";
k.rect(0, 0, 443, 277, P, { filled: true });
for (let y = 0; y < 258; y++) for (let x = 0; x < 444; x++) {
  const s = y < 90 ? 2 : y < 170 ? 4 : 6;
  if (x % s === 0 && y % s === 0 && ((x / s + y / s) % 2 === 0)) k.px(x, y, RD);
}
for (let y = 250; y < 258; y++) for (let x = 0; x < 444; x++) if ((x + y) % 2 === 0) k.px(x, y, RD);
