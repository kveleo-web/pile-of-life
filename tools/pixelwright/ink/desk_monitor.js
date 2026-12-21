// tools/pixelwright/ink/desk_monitor.js — the back layer in three inks (M1-17): paper warm.3,
// accent red, ink outline. Same 2:1 geometry as scripts/ui/iso_art.gd (a depth step is +2,-1).
// Tone is a dot pattern, never a fourth colour; light from the upper left.
const P = "warm.3", A = "red", K = "outline";
const R = (x, y, w, h, c) => { if (w > 0 && h > 0) k.rect(x, y, x + w - 1, y + h - 1, c, { filled: true }); };
// pattern fills: base colour, then dots of the second on a fixed screen lattice
const chk = (x, y) => ((x + y) & 1) === 0;
const dot = (x, y) => (x & 1) === 0 && (y & 1) === 0 && (((x >> 1) + (y >> 1)) & 1) === 0;
const sparse = (x, y) => (x & 3) === 0 && (y & 3) === 0 && (((x >> 2) + (y >> 2)) & 1) === 0;
function pat(x, y, w, h, base, top, test) {
  R(x, y, w, h, base);
  for (let j = y; j < y + h; j++) for (let i = x; i < x + w; i++) if (test(i, j)) k.px(i, j, top);
}
// iso box: front face, `d` depth rows of top face, 2-px-per-row side face; fills are [base, top, test]
function box(x, y, w, h, z0, d, front, top, side) {
  const a = x + 2 * z0, b = x + w + 2 * z0, y0 = y - z0, yb = y + h - z0;
  for (let z = 1; z <= d; z++) pat(a + 2 * z, y0 - z, b - a, 1, ...top);
  for (let z = 1; z <= d; z++) pat(b + 2 * z - 2, y0 - z, 2, yb - y0, ...side);
  pat(a, y0, b - a, yb - y0, ...front);
}
function outlined(x, y, w, h, z0, d, front, top, side) {
  const o = [K, K, () => false];
  box(x - 1, y - 1, w + 2, h + 2, z0, d, o, o, o);
  box(x, y, w, h, z0, d, front, top, side);
}
const solid = (c) => [c, c, () => false];
R(0, 0, 640, 360, "transparent");

// wall: a faint ink dot lattice on the paper the backdrop lays down
for (let y = 0; y < 316; y += 4) for (let x = (y & 4) ? 2 : 0; x < 640; x += 8) k.px(x, y, K);

// the monitor's hard cast shadow on the wall, down and to the right
for (let y = 40; y < 316; y++) for (let x = 524; x < 524 + Math.min(46, (y - 40) >> 1); x++) if (chk(x, y)) k.px(x, y, K);

// desk: dotted top that darkens toward the wall, an ink front, a red lip
outlined(0, 338, 700, 12, 0, 22, solid(K), [P, A, dot], solid(K));
for (let z = 15; z <= 22; z++) for (let x = 2 * z; x < 640; x++) if (chk(x, 338 - z)) k.px(x, 338 - z, A);
R(2, 337, 640, 1, A);                                  // the lit front lip
const grain = [[3,10,180],[5,40,120],[7,300,90],[9,210,160],[11,0,60],[12,560,60],[14,90,70],[17,420,140],[19,150,50]];
for (const [z, x, l] of grain) R(x + 2 * z, 338 - z, l, 1, A);
k.ellipse(98, 322, 112, 328, K);                       // a coffee ring, a gap where the mug lifted
k.px(104, 322, P); k.px(105, 322, P);
for (let x = 262; x < 640; x++) k.px(x, 319 + ((x > 300 && x < 420) ? 1 : 0), K);   // the cable

// stand: foot on the desk, the neck on its top face 3 steps in
const cx = 12 + 232;
outlined(cx - 82, 333, 148, 5, 0, 11, solid(K), [P, K, dot], solid(K));   // a wide, heavy foot, centred under the neck
outlined(cx - 18, 312, 30, 22, 3, 4, solid(P), [P, K, chk], solid(K));
R(cx - 12, 316, 2, 14, P);                             // lit edge
R(cx - 12, 316, 30, 2, K);                             // hinge shadow under the chin
for (let y = 318; y < 330; y++) for (let x = cx - 10; x < cx + 18; x++) if (sparse(x, y)) k.px(x, y, K);
R(cx - 13, 330, 32, 1, K);                             // contact line on the foot
R(cx - 2, 322, 6, 3, K);                               // cable hole

// monitor at (12,10): a deep rear housing, then the body; the bezel sprite covers the body's front
const ox = 12, oy = 10, W = 464, H = 306;
outlined(ox + 30, oy + 24, 440, 258, 4, 16, solid(K), [P, K, chk], solid(K));
outlined(ox, oy, W, H, 0, 6, solid(P), [P, K, dot], [K, P, sparse]);
R(ox + 2, oy - 1, W, 1, P);                            // lit lip on the top face's front edge
for (let j = 0; j < 12; j++) R(ox + 30 + 440 + 8 + 20, oy + 50 + j * 12, 2, 6, P);   // vents on the dark side
