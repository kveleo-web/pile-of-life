// Pixelwright run_script: desk plant at 64x88, five mood tiers. Replace __TIER__ with 0..4.
// Light from the upper left. Leaves are back-to-front blades (outline polygon, fill, lit half,
// shaded half) over a terracotta pot shaded as a cylinder.
const TIER = __TIER__;
const S = {
  4: { a: [-165, -15, -147, -33, -128, -52, -110, -70, -90], len: [26, 26, 34, 34, 41, 41, 46, 46, 50], w: 6, fill: "ink.1", dark: "ink.0", hi: "leaf" },
  3: { a: [-170, -10, -150, -30, -128, -52, -108, -72, -92], len: [24, 24, 31, 31, 37, 37, 41, 40, 44], w: 5.6, fill: "ink.1", dark: "ink.0", hi: "leaf" },
  2: { a: [-178, -2, -156, -24, -132, -48, -112, -68, -92], len: [22, 22, 28, 28, 32, 32, 34, 33, 30], w: 5.2, fill: "mood.4", dark: "mood.3", hi: "amber" },
  1: { a: [172, 8, 158, 22, 145, 35, -100, -78], len: [22, 22, 20, 20, 17, 17, 20, 16], w: 4.6, fill: "mood.3", dark: "warm.0", hi: "mood.4", hang: true },
  0: { a: [-72, -112, -94, -132, -58], len: [20, 16, 26, 13, 12], bare: true, stem: "mood.6" },
}[TIER];
// stems root in the soil: upright tiers start below it and the pot is drawn over their base;
// the drooping tier is drawn over the pot, so it roots exactly on the soil line (row 54)
const bx = 32, by = S.hang ? 54 : 57;
k.rect(0, 0, 63, 87, "transparent", { filled: true });
function quad(sx, sy, dx, dy, nx, ny, len, w) {
  const m = [sx + dx * len * 0.4, sy + dy * len * 0.4];
  return [[sx + nx * 1.6, sy + ny * 1.6], [m[0] + nx * w, m[1] + ny * w], [sx + dx * len, sy + dy * len], [m[0] - nx * w, m[1] - ny * w], [sx - nx * 1.6, sy - ny * 1.6]];
}
function leaf(ang, len, w) {
  const r = ang * Math.PI / 180, dx = Math.cos(r), dy = Math.sin(r), nx = -dy, ny = dx;
  if (S.bare) {
    k.line(bx - 1, by, bx - 1 + dx * len, by + dy * len, "outline");
    k.line(bx + 1, by, bx + 1 + dx * len, by + dy * len, "outline");
    k.line(bx, by, bx + dx * len, by + dy * len, S.stem);
    return;
  }
  const sx = bx + dx, sy = by + dy;
  k.polygon(quad(sx, sy, dx, dy, nx, ny, len + 2, w + 1.4), "outline", { filled: true });
  k.polygon(quad(sx, sy, dx, dy, nx, ny, len, w), S.fill, { filled: true });
  const side = (-nx - ny) > 0 ? 1 : -1;
  const o = 2.2;
  k.line(sx + dx * len * 0.18 + nx * side * o, sy + dy * len * 0.18 + ny * side * o, sx + dx * len * 0.62 + nx * side * o, sy + dy * len * 0.62 + ny * side * o, S.hi);
  k.line(sx + dx * len * 0.18 - nx * side * o, sy + dy * len * 0.18 - ny * side * o, sx + dx * len * 0.72 - nx * side * o, sy + dy * len * 0.72 - ny * side * o, S.dark);
  k.line(sx + dx * len * 0.1, sy + dy * len * 0.1, sx + dx * len * 0.8, sy + dy * len * 0.8, S.dark);
}
function pot() {
  k.rect(11, 55, 52, 63, "outline", { filled: true });
  k.polygon([[14, 63], [49, 63], [44, 87], [19, 87]], "outline", { filled: true });
  k.rect(12, 56, 51, 62, "warm.2", { filled: true });
  k.line(12, 56, 51, 56, "warm.3");
  k.line(12, 62, 51, 62, "warm.1");
  k.line(49, 57, 51, 61, "warm.1");
  k.polygon([[15, 64], [48, 64], [43, 86], [20, 86]], "warm.1", { filled: true });
  k.shade({ form: "cylinder", colors: ["warm.0", "warm.1", "warm.2"], light: "top-left", area: { from: [15, 64], to: [48, 86] } });
  k.line(15, 63, 48, 63, "warm.0");
  k.rect(13, 54, 50, 55, "warm.0", { filled: true });   // soil
  k.line(13, 54, 50, 54, "outline");
}
if (!S.hang) { S.a.forEach((a, i) => leaf(a, S.len[i], S.w)); pot(); }
else { pot(); S.a.forEach((a, i) => leaf(a, S.len[i], S.w)); }
if (TIER <= 1) {
  // fallen leaves on the desk beside the pot
  const fallen = TIER === 0 ? [[48, 86], [53, 84], [6, 85]] : [[50, 86]];
  for (const [x, y] of fallen) {
    k.polygon([[x, y + 1], [x + 3, y - 2], [x + 8, y - 1], [x + 5, y + 1]], "outline", { filled: true });
    k.line(x + 2, y, x + 5, y - 1, "mood.3");
  }
}
