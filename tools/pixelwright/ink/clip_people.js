// ClipTok people in three inks (M1-18b): six busts, 44x52, that mog the viewer. Hunter eyes
// under heavy lids, cut cheekbones, sharp jaws, glossy hair with paper sheen, gold (accent)
// jewellery, a smug half-smile, expensive clothes. Light from the left: the right cheek and
// the neck under the jaw are checkered. Every bust has a 1-px ink outline so it never melts
// into a paper room. Preview sheet: six slots of 44x52, 4 px apart.
const K = "outline", A = "red", P = "warm.3";
const W = 44, H = 52;
let OX = 0, OY = 0, DY = 0;   // DY lowers the head onto the shoulders
const grid = {};
const put = (x, y, c) => { x = Math.round(x); y = Math.round(y + DY); if (x >= 0 && y >= 0 && x < W && y < H) { if (c) grid[x + "," + y] = c; else delete grid[x + "," + y]; } };
const get = (x, y) => grid[x + "," + Math.round(y + DY)];
const solid = c => () => c;
const chk = (a, b) => (x, y) => ((x + y) & 1) ? b : a;
const dots = (fg, bg) => (x, y) => (x % 2 === 0 && y % 2 === 0 && ((x / 2 + y / 2) & 1) === 0) ? fg : bg;
const area = (x0, y0, x1, y1, inside, p) => { for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) if (inside(x + 0.5, y + 0.5)) put(x, y, p(x, y)); };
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
const disc = (cx, cy, r, p) => area(Math.floor(cx - r - 1), Math.floor(cy - r - 1), Math.ceil(cx + r + 1), Math.ceil(cy + r + 1), (x, y) => (x - cx) ** 2 + (y - cy) ** 2 <= r * r, p);
const ell = (cx, cy, rx, ry, p) => area(Math.floor(cx - rx - 1), Math.floor(cy - ry - 1), Math.ceil(cx + rx + 1), Math.ceil(cy + ry + 1), (x, y) => ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 <= 1, p);
const line = (x0, y0, x1, y1, c) => { const n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)) | 0; for (let i = 0; i <= n; i++) put(x0 + (x1 - x0) * i / (n || 1), y0 + (y1 - y0) * i / (n || 1), c); };
const stamp = (x0, y0, rows) => rows.forEach((r, y) => [...r].forEach((ch, x) => { if (ch !== ".") put(x0 + x, y0 + y, { K, A, P }[ch]); }));
const mirror = rows => rows.map(r => [...r].reverse().join(""));

// ---- the face: a shared skull, jaw by type ------------------------------------------------
function face(o) {
  DY = 3;
  const cx = 22, top = 7, chin = o.chin ?? (o.wide ? 31 : 30), half = o.wide ? 10 : 9;
  const jawW = o.wide ? 4 : 2, jy = o.wide ? 23 : 22;            // chin half-width, where the jaw turns
  // neck first, narrow, shaded only just under the jaw
  poly([[cx - 4, chin - 3], [cx + 4, chin - 3], [cx + 4, 38], [cx - 4, 38]], solid(P));
  line(cx - 4, chin - 2, cx - 4, 38, K); line(cx + 4, chin - 2, cx + 4, 38, K);
  for (let x = cx - 3; x <= cx + 3; x++) { put(x, chin + 1, (x & 1) ? K : P); if (x > cx) put(x, chin + 2, (x & 1) ? null : K); }
  poly([[cx - half, top + 5], [cx - half + 2, top], [cx + half - 2, top], [cx + half, top + 5], [cx + half, jy],
        [cx + jawW, chin], [cx - jawW, chin], [cx - half, jy]], solid(P));
  line(cx - half, top + 5, cx - half, jy, K); line(cx + half, top + 5, cx + half, jy, K);
  line(cx + half, jy, cx + jawW, chin, K); line(cx - half, jy, cx - jawW, chin, K); line(cx - jawW, chin, cx + jawW, chin, K);
  // the shadow side: a checkered band down the right of the face, following the jaw
  for (let y = top + 3; y <= chin - 1; y++) {
    const edge = y <= jy ? cx + half - 1 : Math.round(cx + half - 1 - (y - jy) * (half - jawW) / (chin - jy));
    for (let x = edge - 1; x <= edge; x++) if (get(x, y) === P && ((x + y) & 1)) put(x, y, K);
  }
  // cheekbone contour on the shaded side: a checkered hollow under the bone
  [[1, 21], [2, 22], [1, 23], [3, 23], [2, 24], [1, 25], [3, 25]].forEach(([d, y]) => put(cx + half - d, y, K));
  // eyes: heavy straight lids, outer corners up, irises with a shine (hunter eyes)
  const ey = 16;
  const eyeL = o.lashes ? ["K......", ".KKKKK.", "..KP...", "..KK..."] : [".......", "KKKKKK.", "..KP...", "..KK..."];
  stamp(cx - 8, ey, eyeL); stamp(cx + 2, ey, mirror(eyeL).map(r => r.replace("PK", "KP")));
  const brow = o.wide ? ["KKKKKK.", ".KKKKKK"] : [".KKKKK.", "KK....."];
  stamp(cx - 8, ey - 3, brow); stamp(cx + 2, ey - 3, mirror(brow));
  // nose: the shadow side and the base
  line(cx + 1, ey + 3, cx + 1, ey + 6, K); put(cx + 2, ey + 6, K); put(cx - 1, ey + 7, K); put(cx + 2, ey + 7, K);
  // mouth: a half-smile, the right corner up
  const my = ey + 10;
  if (o.lips) stamp(cx - 3, my - 1, [".AA.AA.", "AAAAAAK", ".AAAAA."]);
  else stamp(cx - 3, my, ["......K", "KKKKKK.", ".PPPP.."]);
  if (o.stubble) for (let y = my - 2; y < chin; y++) for (let x = cx - half + 2; x < cx + half - 1; x++)
    if (get(x, y) === P && (x * 2 + y * 3) % 5 === 0 && (y > my + 1 || x < cx - 4 || x > cx + 4)) put(x, y, K);
  return { cx, top, chin, half, ey };
}

// ---- clothes ----------------------------------------------------------------------------
const shoulders = (fill, y = 40) => poly([[0, H], [1, y + 5], [8, y], [36, y], [43, y + 5], [44, H]], fill);
const turtleneck = () => { shoulders(solid(K)); poly([[16, 33], [28, 33], [29, 41], [15, 41]], solid(K)); for (let y = 34; y < 41; y += 2) line(17, y, 27, y, P); };
const blazer = (inner, lapel = P) => {
  shoulders(solid(K)); poly([[15, 40], [29, 40], [22, 51]], inner);
  line(15, 40, 22, 51, lapel); line(29, 40, 22, 51, lapel); line(13, 41, 19, 51, lapel); line(31, 41, 25, 51, lapel);
};
const chain = (y = 41, w = 6) => { for (let x = -w; x <= w; x++) put(22 + x, y + Math.round((x * x) / (w * 2)), ((x & 1) ? A : P)); put(22, y + 4, A); };

// ---- hair ----------------------------------------------------------------------------------
const sheen = (pts) => pts.forEach(([x0, y0, x1, y1]) => line(x0, y0, x1, y1, P));

const PEOPLE = [
  () => {                                                     // a, the heiress
    DY = 3; poly([[10, 12], [14, 5], [22, 3], [30, 5], [34, 12], [36, 44], [30, 46], [30, 20], [22, 9], [14, 20], [14, 46], [8, 44]], solid(K));
    DY = 0; turtleneck(); chain(42);
    const f = face({ lips: true, lashes: true });
    poly([[14, 8], [22, 5], [22, 9], [15, 15]], solid(K)); poly([[22, 5], [30, 8], [29, 15], [22, 9]], solid(K));   // centre part
    sheen([[11, 14, 10, 30], [12, 14, 11, 30], [13, 10, 16, 7], [32, 16, 33, 30], [33, 16, 34, 30]]);
    disc(13, 28, 1.5, solid(A)); put(13, 28, null);                                            // hoop
  },
  () => {                                                     // b, the founder, phone up
    blazer(solid(P)); chain(41, 4);
    const f = face({ wide: true, stubble: true, chin: 33 });
    poly([[12, 14], [13, 6], [20, 3], [28, 4], [33, 8], [32, 15], [30, 10], [22, 8], [15, 10]], solid(K));   // swept back
    sheen([[16, 6, 26, 5], [15, 9, 22, 7], [29, 7, 31, 10]]);
    // phone held up on the right, hand in front
    poly([[36, 18], [43, 18], [43, 34], [36, 34]], solid(K)); line(37, 19, 42, 19, P);
    poly([[34, 30], [40, 28], [42, 36], [39, 44], [33, 44]], solid(P)); line(34, 30, 33, 44, K); line(40, 28, 42, 36, K);
  },
  () => {                                                     // c, the it-girl: slick bun, shades up
    blazer(solid(K), A);
    poly([[3, 46], [8, 40], [14, 40], [12, 48]], solid(K)); poly([[41, 46], [36, 40], [30, 40], [32, 48]], solid(K));   // sharp shoulders
    const f = face({ lips: true, lashes: true });
    poly([[14, 13], [15, 7], [22, 5], [29, 7], [30, 13], [26, 9], [18, 9]], solid(K));          // slicked back
    ell(22, 3, 5, 3, solid(K)); sheen([[20, 2, 24, 2], [17, 7, 21, 6]]);                        // bun
    stamp(14, 8, ["KKKKKK..KKKKKK", "KAAAAK..KAAAAK", ".KKKK....KKKK."]); line(19, 8, 24, 8, K);  // sunglasses pushed up
    line(13, 26, 13, 30, A); put(12, 30, A); put(14, 30, A);                                   // drop earring
  },
  () => {                                                     // d, the wellness girl: blowout, matcha
    shoulders(dots(K, P)); line(1, 45, 8, 40, K); line(43, 45, 36, 40, K); line(8, 40, 36, 40, K);
    DY = 3; poly([[8, 16], [10, 6], [17, 2], [27, 2], [34, 6], [36, 16], [37, 34], [31, 36], [30, 20], [22, 9], [14, 20], [13, 36], [7, 34]], solid(K));
    const f = face({ lips: true, lashes: true });
    poly([[14, 13], [19, 6], [30, 9], [30, 15], [24, 9], [17, 12]], solid(K));                // side sweep
    sheen([[10, 12, 9, 26], [11, 12, 10, 26], [12, 6, 16, 4], [34, 12, 35, 26], [26, 4, 31, 6], [27, 5, 31, 7]]);
    DY = 0;   // matcha in both hands
    poly([[17, 38], [27, 38], [26, 50], [18, 50]], solid(P)); line(17, 38, 18, 50, K); line(27, 38, 26, 50, K); line(17, 38, 27, 38, K);
    line(18, 42, 26, 42, A); line(18, 43, 26, 43, A);
    poly([[12, 44], [18, 42], [18, 50], [12, 50]], solid(P)); poly([[32, 44], [26, 42], [26, 50], [32, 50]], solid(P));
    line(12, 44, 18, 42, K); line(32, 44, 26, 42, K);
  },
  () => {                                                     // e, the model: curtains, coat over turtleneck
    shoulders(chk(K, P)); poly([[15, 33], [29, 33], [30, 41], [14, 41]], solid(P)); line(14, 41, 30, 41, K);
    line(1, 45, 8, 40, K); line(43, 45, 36, 40, K); line(14, 41, 20, 51, K); line(30, 41, 24, 51, K);
    const f = face({ wide: true, chin: 34 });
    poly([[13, 15], [12, 7], [18, 3], [26, 3], [32, 7], [31, 15], [28, 9], [23, 8], [22, 12], [21, 8], [16, 9]], solid(K));   // curtains
    sheen([[14, 7, 18, 5], [26, 5, 29, 7]]);
  },
  () => {                                                     // f, old money: side part, sweater on the shoulders
    shoulders(solid(P)); line(1, 45, 8, 40, K); line(43, 45, 36, 40, K);
    poly([[17, 40], [27, 40], [25, 46], [19, 46]], solid(P)); line(17, 40, 22, 46, K); line(27, 40, 22, 46, K);   // polo collar
    poly([[2, 42], [10, 38], [34, 38], [42, 42], [36, 45], [22, 43], [8, 45]], solid(A));       // the sweater
    poly([[18, 43], [26, 43], [28, 51], [24, 51], [22, 46], [20, 51], [16, 51]], solid(A));     // its knot and sleeves
    line(22, 46, 22, 51, K);
    const f = face({ wide: true });
    poly([[13, 15], [13, 7], [19, 3], [28, 3], [32, 8], [31, 14], [24, 8], [17, 9]], solid(K)); // side part
    line(17, 5, 17, 9, P); sheen([[19, 4, 27, 4], [24, 6, 29, 8]]);
  },
];

// ---- outline: any empty pixel next to the figure turns ink, so the bust reads on any room ----
function outline() {
  const add = [];
  for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) if (!get(x, y) && [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([dx, dy]) => get(x + dx, y + dy) && get(x + dx, y + dy) !== K)) add.push([x, y]);
  add.forEach(([x, y]) => put(x, y, K));
}

const LIST = typeof ONLY === "number" ? [ONLY] : PEOPLE.map((_, i) => i);
for (const n of LIST) {
  for (const key in grid) delete grid[key];
  DY = 0; PEOPLE[n](); DY = 0; outline();
  if (typeof ONLY === "number") { OX = 0; } else { OX = n * (W + 4); }
  for (const key in grid) { const [x, y] = key.split(",").map(Number); k.px(OX + x, OY + y, grid[key]); }
}
