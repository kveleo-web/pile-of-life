// tools/pixelwright/ink/bezel.js — the monitor front in three inks (M1-17), 464x306, monitor-local.
// Same layout as before: screen (10,10,444,278), 2-px recess, chin from y 291, LED at (442,297).
// Beige plastic in paper; the outer 2-4 px are the mood frame's (drawn over by the shader band).
const P = "warm.3", A = "red", K = "outline";
const R = (x, y, w, h, c) => { if (w > 0 && h > 0) k.rect(x, y, x + w - 1, y + h - 1, c, { filled: true }); };
const chk = (x, y) => ((x + y) & 1) === 0;
const dot = (x, y) => (x & 1) === 0 && (y & 1) === 0 && (((x >> 1) + (y >> 1)) & 1) === 0;
const W = 464, H = 306, SX = 10, SY = 10, SW = 444, SH = 278, CHIN = SY + SH + 3;

R(0, 0, W, H, P);
// shade side: a dotted band down the right edge and along the chin's underside
for (let y = 4; y < H; y++) for (let x = W - 8; x < W; x++) if (dot(x, y)) k.px(x, y, K);
for (let y = H - 5; y < H; y++) for (let x = 0; x < W; x++) if (dot(x, y)) k.px(x, y, K);
// the recess: the lower and right chamfers catch the light, the upper and left fall in shadow
R(SX - 3, SY - 3, SW + 6, 1, K);
R(SX - 3, SY - 2, 1, SH + 4, K);
for (let x = SX - 2; x < SX + SW + 3; x++) if (chk(x, SY + SH + 2)) k.px(x, SY + SH + 2, K);
for (let y = SY - 2; y < SY + SH + 3; y++) if (chk(SX + SW + 2, y)) k.px(SX + SW + 2, y, K);
R(SX - 2, SY - 2, SW + 4, SH + 4, K);
// the chin: a seam, a lit lip, a vent of short slots, the power key and the LED in its socket
R(0, CHIN, W, 1, K);
for (let i = 0; i < 18; i++) R(160 + i * 8, CHIN + 5, 4, 1, K), R(160 + i * 8, CHIN + 8, 4, 1, K);
const LX = W - 22, LY = H - 9;
k.rect(LX - 20, LY - 1, LX - 9, LY + 2, K);
R(LX - 19, LY, 10, 1, P); R(LX - 19, LY + 1, 10, 1, K);
R(LX - 1, LY - 1, 4, 4, K);
R(LX, LY, 2, 2, A);
