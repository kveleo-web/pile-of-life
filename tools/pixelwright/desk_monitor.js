// tools/pixelwright/desk_monitor.js — same geometry as scripts/ui/iso_art.gd: depth step (+2, -1).
const R = (x, y, w, h, c) => { if (w > 0 && h > 0) k.rect(x, y, x + w - 1, y + h - 1, c, { filled: true }); };
function box(x, y, w, h, z0, d, front, top, side) {
  const a = x + 2 * z0, b = x + w + 2 * z0, y0 = y - z0, yb = y + h - z0;
  for (let z = 1; z <= d; z++) R(a + 2 * z, y0 - z, b - a, 1, top);
  for (let z = 1; z <= d; z++) R(b + 2 * z - 2, y0 - z, 2, yb - y0, side);
  R(a, y0, b - a, yb - y0, front);
}
function outlined(x, y, w, h, z0, d, front, top, side, o) {
  box(x - 1, y - 1, w + 2, h + 2, z0, d, o, o, o);
  box(x, y, w, h, z0, d, front, top, side);
}
const lip = (x, y, w, z0, c) => R(x + 2 * z0 + 2, y - z0 - 1, w, 1, c);
R(0, 0, 640, 360, "transparent");

// desk: front face 0,338 700x12, 22 depth steps (top rows 316..337)
outlined(0, 338, 700, 12, 0, 22, "mood.7", "warm.0", "mood.7", "plum.0");
lip(0, 338, 700, 0, "warm.1");
const grain = [[3,10,180],[5,40,120],[7,300,90],[9,210,160],[11,0,60],[12,560,60],[14,90,70],[15,360,110],[17,420,140],[19,150,50],[20,520,90],[6,470,40]];
for (const [z, x, l] of grain) R(x + 2 * z, 338 - z, l, 1, "mood.7");
for (const [z, x, l] of [[4,130,30],[10,380,24],[16,40,18],[8,600,20]]) R(x + 2 * z, 338 - z, l, 1, "warm.1");
for (const [z, x] of [[13,170],[6,560]]) { R(x + 2 * z, 338 - z, 4, 1, "mood.7"); R(x + 2 * z + 1, 337 - z, 2, 1, "mood.7"); }
k.ellipse(98, 322, 112, 328, "mood.7");          // a coffee ring, a gap where the mug lifted
k.px(104, 322, "warm.0"); k.px(105, 322, "warm.0");
R(0, 339, 640, 1, "plum.0");                      // shadow under the lip

// the cable: out of the back of the neck, along the back of the desk, off behind the heap
for (let x = 262; x < 640; x++) k.px(x, 319 + ((x > 300 && x < 420) ? 1 : 0), "plum.0");

// stand: the foot lies on the desk, the neck stands on its top face 3 steps in
const cx = 12 + 232;
outlined(cx - 56, 333, 104, 4, 0, 9, "plum.2", "plum.3", "plum.1", "plum.0");
lip(cx - 56, 333, 104, 0, "plum.4");
outlined(cx - 18, 312, 30, 22, 3, 4, "plum.2", "plum.3", "plum.1", "plum.0");
R(cx - 12, 316, 2, 14, "plum.3");                 // lit edge
R(cx - 12, 316, 30, 2, "outline");                // hinge shadow under the chin
R(cx - 13, 330, 32, 1, "plum.0");                 // contact line on the foot
R(cx - 2, 322, 6, 3, "plum.1"); R(cx - 1, 323, 4, 1, "plum.0");   // cable hole

// monitor at (12,10): rear housing, body, seam, lit lip; the bezel is drawn over the body front
const ox = 12, oy = 10, W = 464, H = 306;
outlined(ox + 30, oy + 24, 440, 258, 4, 16, "outline", "plum.1", "outline", "plum.0");
outlined(ox, oy, W, H, 0, 6, "plum.2", "plum.3", "plum.1", "plum.0");
R(ox + W + 12, oy, 1, H - 6, "outline");
lip(ox, oy, W, 0, "plum.4");
// vent slots down the housing's shaded side face
for (let j = 0; j < 12; j++) R(ox + 30 + 440 + 8 + 20, oy + 50 + j * 12, 2, 6, "plum.0");
