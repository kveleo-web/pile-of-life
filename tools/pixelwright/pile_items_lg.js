// Pixelwright run_script: the ten pile items at double size on one 300x32 sheet, bottom-aligned.
// Slots (x, w, h) are listed in SLOTS and mirrored in tools/pixelwright_slice.py.
// Light from the upper left; one outline; 2-3 shades per material from the studio ramps.
const SLOTS = { tab: [0, 32, 20], mail: [34, 24, 24], notif: [60, 28, 16], shard: [90, 24, 20], bag: [116, 32, 32],
  plush: [150, 32, 32], perfume: [184, 20, 32], gift: [206, 28, 28], book: [236, 32, 20], decor: [270, 24, 32] };
const H = 32;
const R = (x0, y0, x1, y1, c) => k.rect(x0, y0, x1, y1, c, { filled: true });
function slot(name) { const [x, w, h] = SLOTS[name]; return { x, y: H - h, w, h }; }

// torn browser tab: navy tab shape, favicon, title line, close x, ragged torn bottom edge
{ const s = slot("tab"), x = s.x, y = s.y;
  k.polygon([[x + 2, y + 19], [x + 4, y + 1], [x + 27, y + 1], [x + 29, y + 19]], "outline", { filled: true });
  k.polygon([[x + 3, y + 18], [x + 5, y + 2], [x + 26, y + 2], [x + 28, y + 18]], "screen.1", { filled: true });
  k.line(x + 5, y + 2, x + 26, y + 2, "screen.2");
  k.line(x + 5, y + 3, x + 4, y + 17, "screen.2");
  k.line(x + 27, y + 4, x + 28, y + 17, "screen.0");
  k.disc(x + 9, y + 7, 2, "red"); k.px(x + 8, y + 6, "pink");
  k.line(x + 13, y + 7, x + 21, y + 7, "screen.3");
  k.line(x + 13, y + 10, x + 18, y + 10, "screen.2");
  k.line(x + 23, y + 5, x + 25, y + 7, "screen.4"); k.line(x + 25, y + 5, x + 23, y + 7, "screen.4");
  for (let i = 0; i < 26; i += 4) { k.px(x + 3 + i, y + 18, "transparent"); k.px(x + 5 + i, y + 19, "outline"); k.px(x + 4 + i, y + 17, "screen.0"); }
}
// crumpled paper ball
{ const s = slot("mail"), cx = s.x + 12, cy = s.y + 13;
  k.disc(cx, cy, 10, "outline"); k.disc(cx, cy, 9, "plum.6");
  k.disc(cx - 2, cy - 2, 6, "plum.7");
  k.shade({ form: "sphere", colors: ["plum.5", "plum.6", "plum.7"], light: "top-left", area: { from: [cx - 9, cy - 9], to: [cx + 9, cy + 9] } });
  for (const [a, b, c, d] of [[-6, -2, 0, 1], [0, 1, 5, -3], [-3, 4, 3, 6], [2, -7, 0, -2], [-7, 3, -4, 6]]) k.line(cx + a, cy + b, cx + c, cy + d, "plum.4");
}
// notification chip
{ const s = slot("notif"), x = s.x, y = s.y;
  R(x + 1, y + 1, x + 26, y + 14, "outline"); R(x + 2, y + 2, x + 25, y + 13, "screen.1");
  k.px(x + 1, y + 1, "transparent"); k.px(x + 26, y + 1, "transparent"); k.px(x + 1, y + 14, "transparent"); k.px(x + 26, y + 14, "transparent");
  k.line(x + 3, y + 2, x + 24, y + 2, "screen.2");
  k.disc(x + 6, y + 7, 2, "red");
  k.line(x + 11, y + 5, x + 22, y + 5, "plum.7"); k.line(x + 11, y + 9, x + 19, y + 9, "screen.3");
}
// cracked green speech bubble
{ const s = slot("shard"), x = s.x, y = s.y;
  R(x + 1, y + 1, x + 22, y + 14, "outline"); R(x + 2, y + 2, x + 21, y + 13, "ink.1");
  k.polygon([[x + 4, y + 14], [x + 9, y + 14], [x + 3, y + 19]], "outline", { filled: true });
  k.polygon([[x + 5, y + 14], [x + 8, y + 14], [x + 4, y + 17]], "ink.1", { filled: true });
  k.line(x + 2, y + 2, x + 21, y + 2, "leaf"); k.line(x + 2, y + 3, x + 2, y + 12, "leaf");
  k.line(x + 21, y + 4, x + 21, y + 13, "ink.0"); k.line(x + 3, y + 13, x + 21, y + 13, "ink.0");
  k.line(x + 13, y + 1, x + 11, y + 5, "outline"); k.line(x + 11, y + 5, x + 15, y + 8, "outline"); k.line(x + 15, y + 8, x + 12, y + 14, "outline");
  k.line(x + 15, y + 8, x + 19, y + 9, "outline");
}
// tied black bin bag
{ const s = slot("bag"), x = s.x, y = s.y;
  k.ellipse(x + 1, y + 8, x + 30, y + 31, "outline", { filled: true });
  k.ellipse(x + 2, y + 9, x + 29, y + 30, "plum.1", { filled: true });
  k.shade({ form: "sphere", colors: ["plum.0", "plum.1", "plum.2"], light: "top-left", area: { from: [x + 2, y + 9], to: [x + 29, y + 30] } });
  k.polygon([[x + 12, y + 10], [x + 15, y + 4], [x + 18, y + 10]], "outline", { filled: true });
  k.polygon([[x + 10, y + 1], [x + 15, y + 5], [x + 13, y + 0]], "outline", { filled: true });
  k.polygon([[x + 20, y + 1], [x + 16, y + 5], [x + 18, y + 0]], "outline", { filled: true });
  k.line(x + 14, y + 6, x + 16, y + 9, "plum.2");
  k.line(x + 7, y + 14, x + 11, y + 12, "plum.3"); k.line(x + 6, y + 18, x + 7, y + 15, "plum.3");
  k.line(x + 15, y + 12, x + 13, y + 22, "plum.0"); k.line(x + 22, y + 13, x + 24, y + 22, "plum.0");
}
// worn teddy plush, one ear loose
{ const s = slot("plush"), x = s.x, y = s.y;
  k.disc(x + 8, y + 6, 4, "outline"); k.disc(x + 8, y + 6, 3, "warm.1"); k.disc(x + 8, y + 6, 1, "warm.0");
  k.disc(x + 25, y + 8, 4, "outline"); k.disc(x + 25, y + 8, 3, "warm.1");
  k.ellipse(x + 5, y + 17, x + 27, y + 31, "outline", { filled: true }); k.ellipse(x + 6, y + 18, x + 26, y + 30, "warm.1", { filled: true });
  k.disc(x + 16, y + 12, 9, "outline"); k.disc(x + 16, y + 12, 8, "warm.1");
  k.shade({ form: "sphere", colors: ["warm.0", "warm.1", "warm.2"], light: "top-left", area: { from: [x + 8, y + 4], to: [x + 24, y + 20] } });
  k.shade({ form: "sphere", colors: ["warm.0", "warm.1", "warm.2"], light: "top-left", area: { from: [x + 6, y + 18], to: [x + 26, y + 30] } });
  k.ellipse(x + 12, y + 13, x + 20, y + 18, "warm.3", { filled: true });
  k.px(x + 13, y + 10, "outline"); k.px(x + 19, y + 10, "outline"); R(x + 15, y + 14, x + 17, y + 15, "outline");
  k.disc(x + 16, y + 24, 3, "warm.3");
  k.line(x + 22, y + 21, x + 24, y + 26, "warm.0");   // seam coming apart
}
// pink perfume bottle, gold cap
{ const s = slot("perfume"), x = s.x, y = s.y;
  R(x + 6, y + 0, x + 13, y + 7, "outline"); R(x + 7, y + 1, x + 12, y + 6, "amber"); k.line(x + 12, y + 2, x + 12, y + 6, "mood.4");
  R(x + 8, y + 7, x + 11, y + 9, "outline");
  R(x + 1, y + 9, x + 18, y + 31, "outline"); R(x + 2, y + 10, x + 17, y + 30, "pink");
  k.shade({ form: "cylinder", colors: ["mood.5", "pink", "plum.7"], light: "top-left", area: { from: [x + 2, y + 10], to: [x + 17, y + 30] } });
  k.line(x + 4, y + 12, x + 4, y + 22, "plum.7");
  R(x + 5, y + 19, x + 14, y + 25, "plum.7"); k.line(x + 7, y + 22, x + 12, y + 22, "plum.4");
}
// gift box with ribbon
{ const s = slot("gift"), x = s.x, y = s.y;
  R(x + 1, y + 8, x + 26, y + 27, "outline"); R(x + 2, y + 9, x + 25, y + 26, "plum.4");
  R(x + 0, y + 6, x + 27, y + 11, "outline"); R(x + 1, y + 7, x + 26, y + 10, "plum.5");
  R(x + 20, y + 12, x + 25, y + 26, "plum.3");
  R(x + 12, y + 7, x + 15, y + 26, "warm.2"); k.line(x + 15, y + 7, x + 15, y + 26, "warm.1");
  k.ellipse(x + 5, y + 0, x + 13, y + 7, "outline", { filled: true }); k.ellipse(x + 6, y + 1, x + 12, y + 6, "warm.2", { filled: true });
  k.ellipse(x + 14, y + 0, x + 22, y + 7, "outline", { filled: true }); k.ellipse(x + 15, y + 1, x + 21, y + 6, "warm.2", { filled: true });
  k.px(x + 9, y + 3, "warm.1"); k.px(x + 18, y + 3, "warm.1");
}
// hardcover book lying flat (seen slightly from above)
{ const s = slot("book"), x = s.x, y = s.y;
  k.polygon([[x + 0, y + 8], [x + 6, y + 1], [x + 31, y + 1], [x + 31, y + 12], [x + 26, y + 19], [x + 0, y + 19]], "outline", { filled: true });
  k.polygon([[x + 2, y + 8], [x + 7, y + 2], [x + 30, y + 2], [x + 25, y + 8]], "mood.0", { filled: true });
  R(x + 1, y + 9, x + 25, y + 13, "plum.7"); k.line(x + 1, y + 11, x + 25, y + 11, "plum.5");
  R(x + 1, y + 14, x + 25, y + 18, "mood.0"); k.line(x + 1, y + 18, x + 25, y + 18, "ink.0");
  k.polygon([[x + 26, y + 9], [x + 30, y + 3], [x + 30, y + 12], [x + 26, y + 18]], "ink.0", { filled: true });
  k.line(x + 10, y + 4, x + 22, y + 4, "amber");
}
// ceramic swan (a gift she never liked and never threw away)
{ const s = slot("decor"), x = s.x, y = s.y;
  k.ellipse(x + 1, y + 17, x + 22, y + 31, "outline", { filled: true }); k.ellipse(x + 2, y + 18, x + 21, y + 30, "plum.7", { filled: true });
  k.polygon([[x + 16, y + 18], [x + 23, y + 14], [x + 21, y + 22]], "outline", { filled: true });
  k.polygon([[x + 17, y + 19], [x + 21, y + 16], [x + 20, y + 21]], "plum.6", { filled: true });
  k.shade({ form: "sphere", colors: ["plum.5", "plum.6", "plum.7"], light: "top-left", area: { from: [x + 2, y + 18], to: [x + 21, y + 30] } });
  k.line(x + 5, y + 20, x + 5, y + 6, "outline"); k.line(x + 6, y + 20, x + 6, y + 5, "outline"); k.line(x + 7, y + 20, x + 7, y + 6, "outline");
  k.line(x + 6, y + 19, x + 6, y + 6, "plum.7");
  k.disc(x + 8, y + 4, 3, "outline"); k.disc(x + 8, y + 4, 2, "plum.7");
  k.polygon([[x + 10, y + 3], [x + 14, y + 4], [x + 10, y + 6]], "outline", { filled: true }); k.line(x + 11, y + 4, x + 12, y + 4, "warm.2");
  k.px(x + 8, y + 3, "outline");
  k.line(x + 9, y + 22, x + 15, y + 25, "plum.5");
}
