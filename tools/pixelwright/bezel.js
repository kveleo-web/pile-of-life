// tools/pixelwright/bezel.js — the monitor's front bezel, 464x306, monitor-local pixels.
// Layout is fixed by scripts/ui/monitor.gd: SCREEN = (10,10,444,278), recess 2 px around it,
// chin from y 291. The outer 2-4 px are covered by the mood frame (mood_border.gdshader),
// so detail lives inside that band. Light from the upper left.
const R = (x, y, w, h, c) => { if (w > 0 && h > 0) k.rect(x, y, x + w - 1, y + h - 1, c, { filled: true }); };
const W = 464, H = 306, SX = 10, SY = 10, SW = 444, SH = 278, CHIN = SY + SH + 3;   // 291

R(0, 0, W, H, "plum.2");                       // graphite face
R(0, 0, W, 1, "plum.3");                       // lit top edge
R(0, 1, 1, H - 1, "plum.3");                   // lit left edge
R(W - 1, 1, 1, CHIN - 1, "plum.1");            // shaded right edge

// a 1-px chamfer one step in from the recess: lit where it faces the light
R(SX - 3, SY - 3, SW + 6, 1, "plum.3");        // top chamfer
R(SX - 3, SY - 2, 1, SH + 4, "plum.3");        // left chamfer
R(SX + SW + 2, SY - 2, 1, SH + 4, "plum.1");   // right chamfer
R(SX - 3, SY + SH + 2, SW + 6, 1, "plum.1");   // bottom chamfer

// the recess: the glass sits 2 px deep; its upper/left walls are in shadow, so all of it reads void
R(SX - 2, SY - 2, SW + 4, SH + 4, "plum.0");
R(SX, SY, SW, SH, "plum.0");                   // the screen itself is drawn over this in-engine

// the chin: a separate moulding under a dark seam, with a lit lip just below the seam
R(0, CHIN, W, H - CHIN, "plum.1");
R(0, CHIN, W, 1, "outline");
R(1, CHIN + 1, W - 2, 1, "plum.2");
R(0, CHIN + 1, 1, H - CHIN - 1, "plum.2");

// power key: a short recessed slot with a lit lower lip, then the status LED in a dark socket
const LX = W - 22, LY = H - 9;                  // LED at (442,297) as in the code bezel
R(LX - 16, LY, 8, 2, "plum.0");
R(LX - 16, LY + 2, 8, 1, "plum.2");
R(LX - 1, LY - 1, 4, 4, "plum.0");
R(LX, LY, 2, 2, "mood.0");
