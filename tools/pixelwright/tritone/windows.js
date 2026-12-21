// windows layer: three retro-OS windows and the dock, in paper, red and ink only
const P = "warm.3", RD = "red", K = "outline";
const R = (x0, y0, x1, y1, c) => k.rect(x0, y0, x1, y1, c, { filled: true });
const T = (s, x, y, c, o) => k.text(Object.assign({ text: s, at: [x, y], color: c, font: "5x7" }, o || {}));
function btn(x, y, glyph) {                     // 9x9 title-bar button
  R(x, y, x + 8, y + 8, P); k.rect(x, y, x + 8, y + 8, K);
  if (glyph === "min") R(x + 2, y + 6, x + 6, y + 6, K);
  if (glyph === "max") { k.rect(x + 2, y + 2, x + 6, y + 6, K); R(x + 2, y + 2, x + 6, y + 3, K); }
  if (glyph === "x") { k.line(x + 2, y + 2, x + 6, y + 6, K); k.line(x + 6, y + 2, x + 2, y + 6, K); }
}
function win(x0, y0, x1, y1, title) {
  R(x0 + 3, y0 + 3, x1 + 3, y1 + 3, K);         // hard drop shadow
  R(x0, y0, x1, y1, P); k.rect(x0, y0, x1, y1, K);
  R(x0 + 1, y0 + 1, x1 - 1, y0 + 11, RD);       // title bar, ruled like old window chrome
  for (let y = y0 + 3; y <= y0 + 9; y += 2) k.line(x0 + 3, y, x1 - 34, y, P);
  const tw = title.length * 6 + 6;
  R(x0 + 5, y0 + 2, x0 + 5 + tw, y0 + 10, RD); T(title, x0 + 8, y0 + 3, P);
  k.line(x0, y0 + 12, x1, y0 + 12, K);
  btn(x1 - 31, y0 + 2, "min"); btn(x1 - 21, y0 + 2, "max"); btn(x1 - 11, y0 + 2, "x");
}

// --- ClipTok browser window
win(6, 4, 281, 253, "ClipTok");
R(10, 20, 18, 28, P); k.rect(10, 20, 18, 28, K);
k.text({ text: "<", at: [12, 21], color: K, font: "5x7" }); R(21, 20, 29, 28, P); k.rect(21, 20, 29, 28, K);
k.text({ text: ">", at: [23, 21], color: K, font: "5x7" });
k.rect(33, 19, 276, 29, K); T("cliptok/for-you", 37, 21, K);
for (let x = 252; x <= 272; x += 2) k.px(x, 27, K);
T("following", 74, 33, K); T("for you", 164, 33, RD); k.line(164, 41, 205, 41, RD);
k.line(7, 44, 280, 44, K);
for (let y = 47; y < 252; y += 4) for (let x = 9 + (y % 8 ? 2 : 0); x < 280; x += 4) k.px(x, y, K);

// poster card frame (the art panel is drawn on the art layer)
R(13, 50, 166, 250, P); k.rect(13, 50, 166, 250, K);
k.text({ text: "NO.05", at: [17, 54], color: K, font: "3x5" });
k.text({ text: "812.4K", at: [138, 54], color: RD, font: "3x5" });
k.text({ text: "JUST TIRED", at: [17, 62], color: K, font: "5x7", scale: 2 });
R(14, 79, 165, 80, RD); k.line(14, 82, 165, 82, K);
k.line(14, 85, 165, 85, K); k.line(14, 214, 165, 214, K);
T("5 signs you're not", 17, 218, K); T("lazy, just tired", 17, 228, K);
R(17, 240, 22, 245, RD); k.text({ text: "SAVE  SHARE  12.1K", at: [26, 241], color: K, font: "3x5" });

// a red text card
R(172, 50, 276, 142, RD); k.rect(172, 50, 276, 142, K);
k.text({ text: "POV:", at: [177, 55], color: P, font: "5x7", scale: 2 });
T("sunday 23:40", 177, 74, P); T("and you", 177, 84, P); T("remember", 177, 94, P); T("the deck", 177, 104, P);
for (let y = 120; y < 141; y += 2) for (let x = 174 + (y % 4 ? 1 : 0); x < 276; x += 2) k.px(x, y, P);
// a mug card, cut off by the window
R(172, 148, 276, 250, P); k.rect(172, 148, 276, 250, K);
for (let y = 150; y < 200; y += 2) for (let x = 174 + (y % 4 ? 1 : 0); x < 276; x += 2) k.px(x, y, RD);
R(206, 176, 240, 214, P); k.rect(206, 176, 240, 214, K); R(207, 186, 239, 192, RD);
k.rect(241, 183, 249, 203, K); k.rect(242, 184, 248, 202, K);
for (let x = 208; x < 240; x += 2) k.px(x, 213, K);
k.curve([[214, 172], [212, 166], [216, 160], [214, 154]], K); k.curve([[224, 172], [222, 165], [226, 158]], K);
T("day 37 of", 177, 222, K); T("inbox zero", 177, 232, K);

// --- close-up window: her eyes at 2x (the crop is on the panel layer)
win(292, 8, 436, 73, "zoom.gif");

// --- Ping chat
win(236, 90, 436, 240, "Ping");
k.text({ text: "BOSS  23:41", at: [242, 107], color: K, font: "3x5" });
function bubble(x0, y0, x1, y1, s, mine) {
  R(x0, y0, x1, y1, mine ? RD : P); k.rect(x0, y0, x1, y1, K);
  T(s, x0 + 4, y0 + 3, mine ? P : K);
  if (mine) k.line(x1 - 4, y1 + 1, x1 - 1, y1 + 3, K); else k.line(x0 + 4, y1 + 1, x0 + 1, y1 + 3, K);
}
bubble(242, 115, 320, 127, "quick sync?", false);
bubble(242, 133, 338, 145, "just 5 min :)", false);
bubble(242, 151, 344, 163, "need it tonight", false);
bubble(358, 173, 428, 185, "on it", true);
k.text({ text: "BOSS IS TYPING", at: [242, 197], color: K, font: "3x5" });
for (let i = 0; i < 3; i++) R(300 + i * 4, 199, 301 + i * 4, 200, RD);
k.rect(240, 222, 432, 235, K); k.line(244, 225, 244, 232, K);
R(406, 224, 430, 233, RD); k.rect(406, 224, 430, 233, K); k.text({ text: "SEND", at: [411, 226], color: P, font: "3x5" });

// --- dock
R(0, 260, 443, 277, P); k.line(0, 259, 443, 259, K); k.line(0, 261, 443, 261, RD);
k.disc(12, 269, 5, RD); k.ellipse(7, 264, 17, 274, K); k.disc(12, 269, 1, P);
const icons = [[170, "fold"], [188, "grid"], [206, "mail"], [224, "chat"], [242, "home"]];
for (const [x, g] of icons) {
  k.rect(x, 263, x + 13, 275, K);
  if (g === "fold") { k.rect(x + 3, 267, x + 10, 272, K); R(x + 3, 266, x + 6, 267, K); }
  if (g === "grid") for (let i = 0; i < 3; i++) for (let j = 0; j < 3; j++) R(x + 3 + i * 3, 266 + j * 3, x + 4 + i * 3, 267 + j * 3, K);
  if (g === "mail") { k.rect(x + 3, 266, x + 10, 272, K); k.line(x + 3, 266, x + 6, 269, K); k.line(x + 10, 266, x + 7, 269, K); }
  if (g === "chat") { R(x + 3, 266, x + 10, 271, RD); k.rect(x + 3, 266, x + 10, 271, K); k.px(x + 4, 272, K); }
  if (g === "home") { k.line(x + 3, 269, x + 6, 266, K); k.line(x + 7, 266, x + 10, 269, K); k.rect(x + 4, 269, x + 9, 273, K); }
}
T("day 3 - 23:41", 360, 266, K);
