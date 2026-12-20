// Pixelwright run_script: desk plant, tier 1 (rotting). Leaves fold over the rim and hang outside.
k.rect(0, 0, 23, 31, "transparent", { filled: true });
const S = { fill: "mood.3", dark: "warm.0", hi: "mood.4" };
function quad(s, dx, dy, nx, ny, len, w) {
  const m = [s.x + dx * len * 0.42, s.y + dy * len * 0.42];
  return [[s.x, s.y], [m[0] + nx * w, m[1] + ny * w], [s.x + dx * len, s.y + dy * len], [m[0] - nx * w, m[1] - ny * w]];
}
function leaf(bx, by, ang, len, w) {
  const r = ang * Math.PI / 180, dx = Math.cos(r), dy = Math.sin(r), nx = -dy, ny = dx;
  const s = { x: bx, y: by };
  k.polygon(quad({ x: s.x - dx, y: s.y - dy }, dx, dy, nx, ny, len + 2, w + 1), "outline", { filled: true });
  k.polygon(quad(s, dx, dy, nx, ny, len, w), S.fill, { filled: true });
  k.line(s.x, s.y, s.x + dx * len * 0.65, s.y + dy * len * 0.65, S.dark);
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
leaf(11, 20, -100, 7, 1.6);
leaf(13, 20, -55, 6, 1.6);
pot();
leaf(6, 20, 118, 8, 1.6);
leaf(8, 20, 160, 7, 1.6);
leaf(17, 20, 62, 8, 1.6);
leaf(15, 20, 22, 7, 1.6);
k.line(10, 18, 11, 15, "mood.4");
// then: project_audit fix ["PX003"] (one stray warm.0 pixel)
