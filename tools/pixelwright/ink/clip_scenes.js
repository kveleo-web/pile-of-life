// ClipTok backdrops in three inks (M1-18): rooms of lives the player never lived, all wealth
// and order (matching furniture, sorted shelves, big windows), 140x76 each.
// The clip's talking head stands in front, bottom-centre, so each scene keeps its story at the
// edges and on the horizon behind the head. Run with SCENES = [n] and OX = OY = 0 to write one
// scene into its own sprite, or with SCENES = all and a grid offset for the preview sheet.
const K = "outline", A = "red", P = "warm.3";
const W = 140, H = 76;
let OX = 0, OY = 0;
const put = (x, y, c) => { if (c && x >= 0 && y >= 0 && x < W && y < H) k.px(OX + x, OY + y, c); };
// patterns: functions of absolute (x, y) so fills tile seamlessly
const solid = c => () => c;
const chk = (a, b) => (x, y) => ((x + y) & 1) ? b : a;
const dots = (fg, bg, s = 2) => (x, y) => (x % s === 0 && y % s === 0 && ((x / s + y / s) & 1) === 0) ? fg : bg;
const sparse = (fg, bg) => (x, y) => (x % 4 === 0 && y % 4 === 0 && ((x / 4 + y / 4) & 1) === 0) ? fg : bg;
const hl = (fg, bg, s = 2) => (x, y) => (y % s === 0) ? fg : bg;
const vl = (fg, bg, s = 2) => (x, y) => (x % s === 0) ? fg : bg;
const box = (x0, y0, w, h, p) => { for (let y = y0; y < y0 + h; y++) for (let x = x0; x < x0 + w; x++) put(x, y, p(x, y)); };
const area = (x0, y0, x1, y1, inside, p) => {
  for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) if (inside(x + 0.5, y + 0.5)) put(x, y, p(x, y));
};
const disc = (cx, cy, r, p) => area(cx - r - 1, cy - r - 1, cx + r + 1, cy + r + 1, (x, y) => (x - cx) ** 2 + (y - cy) ** 2 <= r * r, p);
const poly = (pts, p) => {
  const xs = pts.map(q => q[0]), ys = pts.map(q => q[1]);
  area(Math.floor(Math.min(...xs)), Math.floor(Math.min(...ys)), Math.ceil(Math.max(...xs)), Math.ceil(Math.max(...ys)), (x, y) => {
    let inn = false;
    for (let i = 0, j = pts.length - 1; i < pts.length; j = i++) {
      const [xi, yi] = pts[i], [xj, yj] = pts[j];
      if ((yi > y) !== (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) inn = !inn;
    }
    return inn;
  }, p);
};
const line = (x0, y0, x1, y1, c) => {
  const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)) | 0;
  for (let i = 0; i <= n; i++) put(Math.round(x0 + (x1 - x0) * i / (n || 1)), Math.round(y0 + (y1 - y0) * i / (n || 1)), c);
};
const oval = (bx, by, deg, len, wid, p) => {   // a pointed leaf from (bx, by) along deg
  const a = deg * Math.PI / 180, c = Math.cos(a), sn = Math.sin(a);
  area(bx - len - 2, by - len - 2, bx + len + 2, by + len + 2, (x, y) => {
    const u = (x - bx) * c + (y - by) * sn, v = -(x - bx) * sn + (y - by) * c;
    return u >= 0 && u <= len && Math.abs(v) <= wid * Math.sin(Math.PI * u / len) ** 0.8;
  }, p);
};
const sag = (x0, x1, y, drop, c, every = 0, bulb = A) => {   // string-light wire with bulbs
  for (let x = x0; x <= x1; x++) {
    const t = (x - x0) / (x1 - x0), yy = Math.round(y + drop * 4 * t * (1 - t));
    put(x, yy, c);
    if (every && (x - x0) % every === every >> 1) { put(x, yy + 1, bulb); put(x, yy + 2, bulb); put(x - 1, yy + 2, bulb); }
  }
};
const skyline = (x0, x1, base, seed) => {                                   // towers with lit window grids
  let x = x0, i = seed;
  while (x < x1) {
    const w = 8 + (i * 7) % 9, h = 14 + (i * 13) % 22;
    box(x, base - h, w, h, solid(K));
    for (let yy = base - h + 2; yy < base - 1; yy += 3) for (let xx = x + 2; xx < x + w - 1; xx += 3) if ((xx + yy + i) % 4) put(xx, yy, P);
    x += w + 1 + (i % 3); i++;
  }
};
const planks = (y0) => {                                                     // oak floor, staggered seams
  box(0, y0, W, H - y0, solid(P)); box(0, y0, W, 1, solid(K));
  for (let y = y0 + 3, r = 0; y < H; y += 3 + r, r++) { box(0, y, W, 1, solid(A)); for (let x = (r * 17) % 29; x < W; x += 29) put(x, y - 1, A); }
};
const plant = (cx, by, h) => {                                               // a tall leafy plant in a plinth pot
  box(cx - 5, by - 9, 11, 9, solid(K)); box(cx - 4, by - 8, 9, 1, solid(P));
  [[-120, 0.8], [-100, 1], [-80, 0.95], [-60, 0.85], [-140, 0.6], [-40, 0.6]].forEach(([d, f]) => {
    const a = d * Math.PI / 180, sx = cx + Math.cos(a) * h * 0.5 * f, sy = by - 9 + Math.sin(a) * h * 0.5 * f;
    line(cx, by - 9, sx, sy, K); oval(sx, sy, d, h * 0.45 * f, 3, (x, y) => (x % 4 === 0 && y % 4 === 0) ? P : K);
  });
};
const SCENES_ALL = [
  () => {                                                                    // 0 designer living room
    box(0, 0, W, H, solid(P));
    box(4, 3, 62, 50, solid(K)); box(6, 5, 58, 46, dots(A, P)); box(6, 5, 58, 12, solid(P));
    skyline(6, 64, 51, 3); box(25, 5, 2, 46, solid(K)); box(45, 5, 2, 46, solid(K));
    box(92, 6, 42, 30, solid(K)); box(94, 8, 38, 26, solid(P)); disc(106, 22, 8, solid(A)); oval(112, 30, -40, 18, 4, solid(K));
    planks(60);
    box(0, 44, W, 8, solid(K)); box(0, 51, W, 7, chk(K, P)); box(0, 51, W, 1, solid(P)); box(0, 58, W, 2, solid(K));
    box(0, 42, 6, 18, solid(K)); box(134, 42, 6, 18, solid(K));
    [[8, 40], [20, 41], [116, 41], [126, 40]].forEach(([x, y], n) => box(x, y, 9, 7, n % 2 ? solid(A) : dots(K, A)));
    box(80, 14, 1, 28, solid(K)); poly([[75, 15], [86, 15], [84, 8], [77, 8]], solid(K)); box(78, 15, 5, 1, solid(A)); box(77, 41, 7, 1, solid(K));
  },
  () => {                                                                    // 1 corner office over the skyline
    box(0, 0, W, 60, solid(P)); box(0, 0, W, 18, hl(A, P, 3)); disc(30, 26, 7, solid(A));
    skyline(0, W, 58, 1);
    for (let x = 0; x < W; x += 35) box(x, 0, 2, 60, solid(K));
    box(0, 0, W, 2, solid(K));
    box(0, 60, W, 16, hl(K, P, 2)); box(0, 60, W, 1, solid(K));
    box(86, 52, 54, 3, solid(K)); box(90, 55, 2, 21, solid(K)); box(134, 55, 2, 21, solid(K));
    box(104, 34, 26, 16, solid(K)); box(106, 36, 22, 12, dots(A, P)); box(115, 50, 4, 2, solid(K));
    box(92, 48, 8, 4, solid(P)); box(92, 48, 8, 1, solid(K));
    for (let t = 0; t <= 1; t += 0.05) put(Math.round(96 - 8 * t), Math.round(47 - 18 * Math.sin(t * 2.2)), K);
    [[90, 31], [88, 34], [92, 36], [89, 38]].forEach(([x, y]) => disc(x, y, 1, solid(A)));
    box(4, 46, 18, 14, solid(K)); box(6, 48, 14, 4, solid(A));
  },
  () => {                                                                    // 2 home gym, everything in its place
    box(0, 0, W, 62, (x, y) => (x % 4 === 0) ? K : A);
    box(8, 4, 52, 54, solid(K)); box(10, 6, 48, 50, solid(P));
    for (let i = 0; i < 3; i++) line(14 + i * 14, 52, 30 + i * 14, 10, A);
    for (let x = 0; x < W; x += 20) { put(x + 10, 1, P); put(x + 10, 2, P); }
    box(0, 62, W, 14, sparse(P, K)); box(0, 62, W, 1, solid(P));
    box(96, 34, 40, 2, solid(P)); box(96, 48, 40, 2, solid(P)); box(98, 36, 2, 26, solid(P)); box(132, 36, 2, 26, solid(P));
    for (let i = 0; i < 4; i++) { const h = 3 + i, x = 100 + i * 8; box(x, 34 - h, 2, h, solid(K)); box(x + 5, 34 - h, 2, h, solid(K)); box(x + 2, 33 - Math.ceil(h / 2), 3, 1, solid(K)); }
    for (let i = 0; i < 4; i++) { const h = 4 + i, x = 100 + i * 8; box(x, 48 - h, 2, h, solid(K)); box(x + 5, 48 - h, 2, h, solid(K)); box(x + 2, 47 - Math.ceil(h / 2), 3, 1, solid(K)); }
    for (let i = 0; i < 4; i++) { disc(4 + i * 6, 70, 2 + (i >> 1), solid(K)); put(4 + i * 6, 66 - (i >> 1), K); }
    plant(70, 62, 26);
  },
  () => {                                                                    // 3 marble kitchen
    box(0, 0, W, 52, solid(P));
    for (let s = 0; s < 2; s++) { box(10, 10 + s * 14, 120, 2, solid(K)); for (let i = 0; i < 9; i++) { const x = 13 + i * 13, y = 1 + s * 14; box(x, y, 9, 9, solid(K)); box(x + 1, y + 2, 7, 7, s ? dots(A, P) : solid(P)); box(x + 2, y + 5, 5, 2, solid(A)); } }
    box(0, 0, 8, 52, solid(K)); box(132, 0, 8, 52, solid(K)); box(6, 20, 1, 8, solid(P)); box(133, 20, 1, 8, solid(P));
    [36, 70, 104].forEach(x => { line(x, 0, x, 30, K); poly([[x - 6, 36], [x + 6, 36], [x + 3, 30], [x - 3, 30]], solid(K)); box(x - 3, 36, 7, 1, solid(A)); });
    box(0, 52, W, 24, solid(P)); box(0, 52, W, 2, solid(K)); box(0, 60, W, 1, solid(K));
    [[0, 64, 40, 76], [30, 56, 90, 70], [80, 66, 140, 58]].forEach(([x0, y0, x1, y1]) => { for (let t = 0; t <= 1; t += 0.01) { const x = x0 + (x1 - x0) * t; put(Math.round(x), Math.round(y0 + (y1 - y0) * t + Math.sin(t * 9) * 2), t % 0.2 < 0.12 ? A : K); } });
    box(112, 47, 20, 5, solid(K)); [[115, 45], [120, 44], [125, 45], [118, 42], [123, 42]].forEach(([x, y]) => disc(x, y, 2, solid(A)));
  },
  () => {                                                                    // 4 walk-in wardrobe
    box(0, 0, W, H, solid(K));
    box(4, 4, 132, 64, solid(P));
    [[6, 40], [94, 134]].forEach(([x0, x1]) => {
      box(x0, 9, x1 - x0, 1, solid(K));
      for (let x = x0 + 1, i = 0; x < x1 - 3; x += 5, i++) { put(x + 1, 10, K); box(x, 12, 4, 22 + (i % 3) * 3, i % 3 === 0 ? solid(A) : i % 3 === 1 ? solid(K) : dots(K, P)); }
      box(x0, 50, x1 - x0, 1, solid(K)); box(x0, 60, x1 - x0, 1, solid(K));
      for (let x = x0 + 2; x < x1 - 4; x += 6) { box(x, 47, 4, 3, solid(K)); box(x, 57, 4, 3, solid(A)); }
    });
    box(46, 8, 44, 2, solid(K)); for (let i = 0; i < 4; i++) { box(48 + i * 11, 2, 8, 6, i % 2 ? solid(A) : solid(K)); box(50 + i * 11, 0, 4, 2, solid(K)); }
    disc(70, 16, 3, solid(A)); line(70, 10, 70, 13, K);
    box(4, 68, 132, 8, hl(K, P, 2));
  },
  () => {                                                                    // 5 library, spines sorted by colour
    box(0, 0, W, H, solid(K));
    const tones = [solid(P), dots(A, P), chk(A, P), solid(A), chk(A, K), dots(A, K)];
    for (let r = 0; r < 4; r++) {
      const y = 3 + r * 14;
      for (let x = 3, i = 0; x < W - 3; i++) { const w = 2 + (i * 5) % 3, h = 9 + (i * 3) % 3; box(x, y + 11 - h, w, h, tones[Math.floor((x / W) * tones.length)]); x += w + 1; }
      box(0, y + 11, W, 3, solid(P)); box(0, y + 13, W, 1, solid(K));
    }
    for (let t = 0; t <= 1; t += 0.02) { put(Math.round(14 + 14 * t), Math.round(4 + 72 * t), A); put(Math.round(22 + 14 * t), Math.round(4 + 72 * t), A); }
    for (let y = 10; y < 76; y += 8) line(14 + 14 * (y - 4) / 72, y, 22 + 14 * (y - 4) / 72, y, A);
    box(0, 62, W, 14, solid(P)); box(0, 62, W, 1, solid(K)); for (let x = 0; x < W; x += 3) put(x, 66 + (x % 2), A);
    poly([[106, 76], [104, 54], [110, 50], [132, 50], [136, 54], [134, 76]], solid(A)); box(110, 60, 22, 4, dots(K, A));
    line(124, 50, 124, 20, P); poly([[118, 22], [130, 22], [127, 16], [121, 16]], solid(P)); disc(124, 23, 1, solid(A));
  },
  () => {                                                                    // 6 spa bathroom with a view
    box(0, 0, W, H, (x, y) => (x % 18 === 0 || y % 18 === 0) ? A : P);
    box(30, 2, 80, 40, solid(K)); box(32, 4, 76, 36, solid(P)); box(32, 4, 76, 18, hl(A, P, 3)); box(32, 30, 76, 10, hl(K, P, 2));
    box(69, 4, 2, 36, solid(K)); disc(86, 30, 5, (x, y) => y < 30 ? A : null);
    box(0, 60, W, 16, chk(K, P)); box(0, 60, W, 1, solid(K));
    poly([[2, 46], [50, 46], [46, 62], [6, 62]], solid(P)); box(2, 46, 48, 2, solid(K)); line(2, 46, 6, 62, K); line(50, 46, 46, 62, K); line(6, 62, 46, 62, K);
    line(10, 46, 10, 34, K); line(10, 34, 16, 34, K); put(16, 35, K);
    for (let i = 0; i < 4; i++) box(112, 58 - i * 4, 22, 3, i % 2 ? solid(A) : dots(K, P));
    box(112, 58 - 16, 22, 1, solid(K));
    [[120, 36], [126, 37], [131, 36]].forEach(([x, y]) => { box(x, y, 3, 5, solid(P)); box(x, y, 3, 1, solid(K)); put(x + 1, y - 1, A); put(x + 1, y - 2, A); });
  },
  () => {                                                                    // 7 infinity pool terrace over the sea
    box(0, 0, W, 34, solid(P)); box(0, 0, W, 12, sparse(A, P));
    disc(100, 34, 10, (x, y) => (y % 3 === 0) ? P : A);
    box(0, 34, W, 10, solid(K)); for (let x = 88; x < 112; x += 2) put(x, 35 + (x % 4 === 0), A);
    box(0, 44, W, 14, solid(A)); box(0, 44, W, 1, solid(P)); for (let y = 47; y < 58; y += 4) for (let x = (y * 5) % 9; x < W; x += 9) box(x, y, 4, 1, solid(P));
    box(0, 58, W, 18, solid(P)); box(0, 58, W, 2, solid(K)); for (let y = 63; y < H; y += 5) box(0, y, W, 1, solid(A));
    [[2, 0], [116, 1]].forEach(([x, f]) => { box(x, 62, 22, 4, solid(P)); box(x, 62, 22, 1, solid(K)); poly(f ? [[x + 16, 62], [x + 22, 54], [x + 23, 55], [x + 18, 62]] : [[x, 62], [x - 2, 54], [x + 1, 54], [x + 5, 62]], solid(P)); box(x + 2, 66, 1, 4, solid(K)); box(x + 19, 66, 1, 4, solid(K)); box(x + (f ? 4 : 10), 60, 8, 2, solid(A)); });
    for (let i = 0; i < 30; i++) { const x = 132 - Math.round(i * 0.3), y = 58 - i; put(x, y, K); put(x + 1, y, K); }
    [[-20, 6], [-14, -4], [2, -9], [12, 4], [-6, 10]].forEach(([dx, dy]) => { for (let t = 0; t <= 1; t += 0.04) put(Math.round(124 + dx * t), Math.round(28 + dy * t + 7 * t * t), K); });
  },
];

const SCENES = typeof ONLY === "number" ? [ONLY] : SCENES_ALL.map((_, i) => i);
for (const n of SCENES) {
  if (typeof ONLY === "number") { OX = 0; OY = 0; } else { OX = (n % 4) * (W + 4); OY = Math.floor(n / 4) * (H + 4); }
  SCENES_ALL[n]();
}
