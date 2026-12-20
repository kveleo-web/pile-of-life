// Pixelwright run_script: desk plant, tiers 4, 3 and 2 (24x32). Replace __TIER__ with the tier.
// Tiers 1 and 0 were redrawn with plant_tier_1.js / plant_tier_0.js. After all five: project_audit fix ["PX003"].
const TIER = __TIER__;
const S = {
  4: { a: [-148, -32, -122, -58, -90], len: [9, 9, 11, 11, 13], fill: "ink.1", dark: "ink.0", hi: "leaf", stem: "ink.0" },
  3: { a: [-162, -18, -132, -50, -82], len: [9, 9, 11, 11, 12], fill: "ink.1", dark: "ink.0", hi: "leaf", stem: "ink.0" },
  2: { a: [-172, -6, -140, -40, -74], len: [8, 8, 10, 10, 11], fill: "mood.4", dark: "mood.3", hi: "amber", stem: "mood.3" },
  1: { a: [168, 12, 150, 32, -66], len: [8, 8, 7, 7, 8], fill: "mood.3", dark: "warm.0", hi: "mood.4", stem: "warm.0", hang: true },
  0: { a: [-72, -112, -94], len: [6, 5, 8], stem: "mood.6", bare: true, hang: true },
}[TIER];
const bx = 12, by = 21;
function quad(s, dx, dy, nx, ny, len, w) {
  const m = [s.x + dx * len * 0.42, s.y + dy * len * 0.42];
  return [[s.x, s.y], [m[0] + nx * w, m[1] + ny * w], [s.x + dx * len, s.y + dy * len], [m[0] - nx * w, m[1] - ny * w]];
}
function leaf(ang, len, w) {
  const r = ang * Math.PI / 180, dx = Math.cos(r), dy = Math.sin(r), nx = -dy, ny = dx;
  const s = { x: bx + dx * 2, y: by + dy * 2 };
  if (S.bare) {
    k.line(bx, by, bx + dx * len, by + dy * len, S.stem);
    k.px(bx + dx * len, by + dy * len, "outline");
    return;
  }
  k.polygon(quad({ x: s.x - dx, y: s.y - dy }, dx, dy, nx, ny, len + 2, w + 1), "outline", { filled: true });
  k.polygon(quad(s, dx, dy, nx, ny, len, w), S.fill, { filled: true });
  k.line(s.x, s.y, s.x + dx * len * 0.65, s.y + dy * len * 0.65, S.dark);
  const side = (-nx - ny) > 0 ? 1 : -1;
  k.line(s.x + dx * len * 0.3 + nx * side, s.y + dy * len * 0.3 + ny * side, s.x + dx * len * 0.7 + nx * side, s.y + dy * len * 0.7 + ny * side, S.hi);
}
function pot() {
  k.rect(5, 20, 18, 23, "outline", { filled: true });
  k.polygon([[6, 23], [17, 23], [15, 31], [8, 31]], "outline", { filled: true });
  k.rect(6, 21, 17, 22, "warm.2", { filled: true });
  k.polygon([[7, 23], [16, 23], [14, 30], [9, 30]], "warm.1", { filled: true });
  k.line(7, 23, 16, 23, "warm.0");
  k.shade({ form: "cylinder", colors: ["warm.0", "warm.1", "warm.2"], light: "top-left", area: { from: [7, 24], to: [16, 30] } });
  k.line(8, 31, 15, 31, "outline");
}
if (!S.hang) { S.a.forEach((a, i) => leaf(a, S.len[i], 2.2)); pot(); }
else { pot(); S.a.forEach((a, i) => leaf(a, S.len[i], S.bare ? 0 : 1.8)); }
if (TIER === 0) {
  // one dry leaf on the desk beside the pot
  k.polygon([[18, 31], [20, 29], [23, 30], [21, 31]], "outline", { filled: true });
  k.line(19, 30, 21, 30, "mood.3");
}
