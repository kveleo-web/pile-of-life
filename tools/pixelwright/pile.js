// Pixelwright run_script: Pile of Life heap, stages 0..3 (160 wide; heights 28/48/72/104).
// Replace __STAGE__. Each stage draws every object up to its own stage, bottom-aligned.
// Objects are drawn back to front (top of the heap first, then lower rows over it),
// each with its own outline, light from the top left like the plant.
const STAGE = __STAGE__;
const H = [28, 48, 72, 104][STAGE];
const DY = H - 104;                     // shift from the full 104-px heap to this canvas
const Y = (y) => y + DY;

function box(x, yb, w, h, o = {}) {
  const d = o.depth ?? 4, top = yb - h;
  k.rect(x - 1, Y(top - d - 1), x + w, Y(yb), "outline", { filled: true });
  k.rect(x, Y(top - d), x + w - 1, Y(top - 1), o.lid ?? "warm.2", { filled: true });
  k.rect(x, Y(top), x + w - 1, Y(yb - 1), o.face ?? "warm.1", { filled: true });
  k.rect(x + w - 3, Y(top), x + w - 1, Y(yb - 1), o.side ?? "warm.0", { filled: true });
  k.line(x, Y(top), x + w - 1, Y(top), "warm.0");               // lid shadow line
  if (o.tape !== false) {
    const cx = x + Math.floor(w / 2);
    k.line(cx, Y(top - d), cx, Y(top + 3), "plum.6");
    k.line(cx + 1, Y(top - d), cx + 1, Y(top + 3), "plum.5");
  }
  if (o.label) {                                              // shipping label
    const lx = x + 3, ly = top + 3;
    k.rect(lx, Y(ly), lx + 7, Y(ly + 4), "plum.7", { filled: true });
    k.line(lx + 1, Y(ly + 1), lx + 5, Y(ly + 1), "plum.4");
    k.line(lx + 1, Y(ly + 3), lx + 4, Y(ly + 3), "plum.4");
  }
  if (o.dent) k.line(x + 4, Y(yb - 3), x + 8, Y(yb - 6), "warm.0");
}

function cloth(pts, base, dark, hi, folds) {
  const P = pts.map(([x, y]) => [x, Y(y)]);
  k.polygon(P.map(([x, y]) => [x, y]), "outline", { filled: true });
  const inner = P.map(([x, y], i) => {
    const cx = P.reduce((s, p) => s + p[0], 0) / P.length, cy = P.reduce((s, p) => s + p[1], 0) / P.length;
    return [x + Math.sign(cx - x), y + Math.sign(cy - y)];
  });
  k.polygon(inner, base, { filled: true });
  (folds || []).forEach(([a, b, c, d]) => k.line(a, Y(b), c, Y(d), dark));
  (folds || []).forEach(([a, b, c, d]) => k.line(a - 1, Y(b - 1), c - 1, Y(d - 1), hi));
}

function paper(cx, cy, r) {                                   // crumpled paper ball
  k.disc(cx, Y(cy), r + 1, "outline");
  k.disc(cx, Y(cy), r, "plum.6");
  k.px(cx - 1, Y(cy - 1), "plum.7"); k.px(cx, Y(cy - r + 1), "plum.7");
  k.line(cx - 1, Y(cy + 1), cx + 1, Y(cy), "plum.4");
  k.px(cx + r - 1, Y(cy + 1), "plum.5");
}

function mail(x, yb, tilt) {                                  // envelope lying flat-ish
  const w = 10, h = 6;
  k.polygon([[x - 1, Y(yb - h - 1 + tilt)], [x + w, Y(yb - h - 1)], [x + w, Y(yb)], [x - 1, Y(yb + tilt)]], "outline", { filled: true });
  k.polygon([[x, Y(yb - h + tilt)], [x + w - 1, Y(yb - h)], [x + w - 1, Y(yb - 1)], [x, Y(yb - 1 + tilt)]], "plum.7", { filled: true });
  k.line(x, Y(yb - h + tilt), x + 4, Y(yb - 3), "plum.5");
  k.line(x + 4, Y(yb - 3), x + w - 1, Y(yb - h), "plum.5");
}

function bag(x, yb, w, h, col, dark) {                        // CartGrave paper bag
  k.rect(x - 1, Y(yb - h - 1), x + w, Y(yb), "outline", { filled: true });
  k.rect(x, Y(yb - h), x + w - 1, Y(yb - 1), col, { filled: true });
  k.rect(x + w - 3, Y(yb - h), x + w - 1, Y(yb - 1), dark, { filled: true });
  k.line(x, Y(yb - h + 2), x + w - 1, Y(yb - h + 2), dark);
  k.ellipse(x + 3, Y(yb - h - 5), x + w - 4, Y(yb - h + 1), "outline");
  k.px(x + Math.floor(w / 2) - 1, Y(yb - h / 2), "plum.7"); k.px(x + Math.floor(w / 2), Y(yb - h / 2), "plum.7");
}

function books(x, yb, n) {                                    // stack of unread books
  const cols = [["screen.2", "screen.1"], ["mood.5", "mood.6"], ["leaf", "ink.1"], ["warm.2", "warm.0"]];
  for (let i = 0; i < n; i++) {
    const w = 16 - (i % 2) * 2, ox = x + (i % 2) * 2, y = yb - i * 4;
    const [c, d] = cols[i % cols.length];
    k.rect(ox - 1, Y(y - 4), ox + w, Y(y), "outline", { filled: true });
    k.rect(ox, Y(y - 3), ox + w - 1, Y(y - 1), c, { filled: true });
    k.line(ox, Y(y - 1), ox + w - 1, Y(y - 1), d);
    k.line(ox + w - 3, Y(y - 3), ox + w - 3, Y(y - 1), "plum.7");   // page edge
  }
}

function pizza(x, yb, w) {
  k.rect(x - 1, Y(yb - 5), x + w, Y(yb), "outline", { filled: true });
  k.rect(x, Y(yb - 4), x + w - 1, Y(yb - 3), "warm.3", { filled: true });
  k.rect(x, Y(yb - 2), x + w - 1, Y(yb - 1), "warm.2", { filled: true });
  k.px(x + 6, Y(yb - 4), "red"); k.px(x + 7, Y(yb - 4), "red");
}

// the mass behind everything: shadowed junk, so no gaps show through between objects
function backfill() {
  const top = [16, 32, 46, 70][STAGE];
  const prof = [[0, 104], [3, 88], [18, 70], [40, 50], [62, 30], [94, 30], [116, 50], [140, 68], [157, 86], [159, 104]];
  const P = prof.map(([x, y]) => [x, Y(104 - (104 - y) * top / 74)]);
  k.polygon(P, "outline", { filled: true });
  const inner = P.map(([x, y]) => [x + (x < 80 ? 1 : -1), y + 1]);
  k.polygon(inner, "plum.2", { filled: true });
  for (let i = 0; i < 26 + STAGE * 14; i++) {               // dim shapes of things further back
    const x = k.int(6, 150), y = k.int(104 - top + 4, 102), w = k.int(4, 10), h = k.int(2, 5);
    if (k.get(x, Y(y)) !== "plum.2" || k.get(x + w, Y(y)) !== "plum.2") continue;
    k.rect(x, Y(y), x + w, Y(y + h), k.pick(["plum.3", "plum.1", "plum.3", "mood.6"]), { filled: true });
  }
}
backfill();

// ---- the heap, listed back to front (highest rows first) ----
const L = [];
// stage 3: the top
L.push([3, () => box(66, 46, 24, 16, { label: true, depth: 3 })]);
L.push([3, () => cloth([[46, 56], [56, 46], [72, 48], [80, 56]], "screen.2", "screen.1", "screen.3", [[56, 52, 66, 50]])]);
L.push([3, () => paper(98, 44, 3)]);
L.push([3, () => bag(96, 60, 14, 14, "pink", "mood.5")]);
L.push([3, () => box(40, 64, 22, 12, { tape: false, dent: true })]);
L.push([3, () => mail(110, 62, 2)]);
// stage 2
L.push([2, () => books(84, 76, 3)]);
L.push([2, () => cloth([[22, 82], [36, 66], [58, 64], [70, 72], [64, 82]], "mood.2", "plum.4", "plum.6", [[34, 74, 46, 70], [50, 78, 60, 72]])]);
L.push([2, () => box(106, 80, 26, 14, { label: true })]);
L.push([2, () => paper(18, 78, 3)]);
L.push([2, () => mail(70, 80, -2)]);
// stage 1
L.push([1, () => box(16, 84, 26, 14, { dent: true })]);
L.push([1, () => cloth([[44, 92], [56, 78], [86, 76], [104, 84], [100, 92]], "screen.2", "screen.1", "screen.3", [[58, 86, 72, 82], [80, 88, 94, 82]])]);
L.push([1, () => pizza(108, 86, 34)]);
L.push([1, () => paper(146, 82, 3)]);
L.push([1, () => paper(100, 78, 2)]);
// stage 0: what was already there on day one
L.push([0, () => box(4, 104, 34, 18, { label: true })]);
L.push([0, () => cloth([[36, 104], [44, 94], [62, 90], [80, 94], [88, 104]], "mood.2", "plum.4", "plum.6", [[48, 100, 58, 96], [66, 101, 76, 96]])]);
L.push([0, () => bag(90, 104, 16, 18, "red", "mood.5")]);
L.push([0, () => box(112, 104, 40, 20, { label: true })]);
L.push([0, () => mail(40, 104, 1)]);
L.push([0, () => paper(152, 100, 3)]);
L.push([0, () => paper(84, 101, 2)]);

L.filter(([s]) => s <= STAGE).forEach(([, f]) => f());
