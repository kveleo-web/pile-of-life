# EXPERIMENT_LOG

What the agent did, in order, including the failures and fallbacks.
Each entry lists the tools used, the exact commands, and the outcome.
Asset prompts live in `assets/manifest.json` (`prompt` per asset, plus `style_prompt`). They are not repeated here.

Environment for milestone 1: an ephemeral Linux cloud container running Claude Code, with Python 3 + Pillow 12 and Git.
The network was restricted to an allowlist (GitHub, package registries, Google Fonts). Godot was downloaded during the session.

---

## M1-00 · Toolchain discovery

| check | result |
|---|---|
| Image / pixel-art generation MCP tool | **not available in this session.** No image-generation tool was exposed to the agent. |
| Godot MCP | **not available.** The Godot 4.8-stable Linux binary was used headless instead. |
| Filesystem / shell | available (built-in tools) |
| Git / GitHub | available (`git` over the session's GitHub proxy; `gh api` was blocked for third-party repos) |

**Fallback decision.** The `raw` stage of the asset pipeline is filled by `tools/gen_raw_assets.py`.
It is a seeded procedural generator: geometric primitives drawn in target-pixel units at 8× size, with per-pixel noise, on a `#FF00FF` background.
It stands in for an image model's output. It is not a substitute for the post-processing, which runs unchanged on any raw PNG.
Every manifest entry keeps a `prompt`, so a later run with an image MCP only has to overwrite `assets/raw/<id>.png` and rerun `tools/pixel_pipeline.py`.
No hand-authored pixel arrays and no base64 images exist anywhere in the repo.

Godot:
```
curl -L .../godotengine/godot/releases/download/4.8-stable/Godot_v4.8-stable_linux.x86_64.zip
curl -L .../4.8-stable/Godot_v4.8-stable_export_templates.tpz   # 1.35 GB; only templates/web_* extracted
```
`gh api repos/godotengine/godot/releases` was refused (403, session GitHub scope). The newest release, 4.8-stable, was found by probing download URLs with `curl -I` (4.8.1 and 4.9 returned 404).

## M1-01 · Fonts (third-party, not generated)

The project needs pixel fonts, and the zero-manual-art rule does not let the agent draw one.
Two SIL OFL 1.1 fonts were taken from `github.com/google/fonts`:

| file | use | sha256 |
|---|---|---|
| `assets/fonts/Micro5-Regular.ttf` | body text, 10 px | `08a08c0d10129d2ecd869ff2f8914fcbf32487d3cbee3568b2a2957866dfdac8` |
| `assets/fonts/Silkscreen-Regular.ttf` | caps labels, 8 px | `c845473330b94c2079ce9af01c51ac8ba2d99c24f4d14c039843bbb8e642ebd8` |

Candidates rendered side by side first: Silkscreen 8, Pixelify Sans 11/13, VT323 16, Jersey 10 16, Micro 5 10/15.
`Tiny5-Regular.ttf` 404'd on the google/fonts main branch.
Micro 5 won on density (≈4 px advance) for chat and mail text at 640×360.
The glyph coverage of `· — € ’ … é ü` was checked with fontTools.
Emoji in the dialogue data were replaced with ASCII (`:)`, `k`), because neither font has emoji glyphs.

## M1-02 · Palette + manifest

`assets/palette.hex`: 32 colours, Lospec-style (one hex per line).
- 0–8: mauve neutrals, `0d0a0e` → `f2ecef`
- 9–10: the green ink of the concept sketches
- 11–15: screen blues
- 16–23: accents (amber, alert red, peach, skin, wood, perfume pink, leaf)
- **24–31: Mood ramp**, `3f7a7c` teal → `5a7d8c` slate → `7d7088` bruise lilac → `9a7a52` dull amber → `b8913a` sickly amber → `7a3a4c` bruise → `4e1820` blood → `1e0a0c` rot-black

`assets/manifest.json` is written by `tools/make_manifest.py`: 48 assets in 5 batches (`m1-ui`, `m1-mood`, `m1-dock`, `m1-pile`, `m1-room`).
It is read by the generator, the pipeline, the import validator and the game (`Assets.tex(id)`).

## M1-03 · Asset batch 1, first pass

```
python3 tools/gen_raw_assets.py            # 48 raw PNGs, 8x scale, ~4 s
python3 tools/pixel_pipeline.py --contact-sheet docs/contact_sheet.png
```
The first pass sampled the centre pixel of each 8×8 cell, then quantized.
Validation passed (48/48 on palette, binary alpha).
**Visual problem:** the simulated generator noise (±7 RGB) crossed quantization boundaries between close palette colours (`2a2430`/`3d3546`).
The result was stray single pixels on the monitor bezel and stand. The noise is the point of the simulation, so the pipeline had to handle it.

**Fix:** quantize at raw resolution first, then downscale by *cell majority* (the most common palette colour in each source cell; the centre sample wins ties).
On clean input this is identical to nearest-neighbour; on noisy input it removes the speckle.
Also reduced blob density in the heap stages (`/9` → `/22`, larger blobs), and gave the crumpled-mail sprite a shadow facet so it stops reading as a clock.

Second pass: 48/48 valid, speckle gone. See `docs/contact_sheet.png`.

## M1-04 · Core loop + smoke test

All game code is GDScript under `scripts/`. The UI is built in code from manifest sprites; there are no hand-made `.tscn` layouts beyond the two root scenes.
`tests/smoke_test.tscn` drives the real main scene headless (`godot --headless --path . res://tests/smoke_test.tscn`).

Failures on the way, all in the test harness, none in the game:
1. `add_child()` from the test's `_ready` while root was still busy. Fixed with an `await process_frame` first. A watchdog timer was added so a script error inside a coroutine fails the run instead of hanging it.
2. A "guard" assertion `transition(DAY_SUMMARY) or true` actually performed that legal transition, so every later minigame was refused. The line was removed.
3. Frame-counted waits. Headless frames run uncapped, so 600 frames lasted well under a second of maze walking. Switched to wall-clock waits.
4. The walk to the first sentimental item crossed the bin tile, which opened the bin prompt. The test then took that prompt for the item's. The walk helper now resolves whatever stops her on the way, the same way a player would.

Result: 51/51 checks pass.

## M1-05 · Pixelwright MCP connected: plant tiers redrawn

The user connected **Pixelwright**, a pixel-art studio MCP, mid-session. This closes the gap logged in M1-00 for part of the asset set.

- Project `prj_568b5225dba5f03a` ("PILE OF LIFE"), template `empty`. The palette was loaded via `palette_update` with the same 32 hex values as `assets/palette.hex`, grouped as ramps `plum`, `ink`, `screen`, `warm`, `mood` plus tokens `outline`, `amber`, `red`, `pink`, `leaf`. Output therefore needs no lossy remapping.
- Five 24×32 sprites, `plant_tier_4`…`plant_tier_0`, were drawn with `run_script` (scripts saved in `tools/pixelwright/`): leaf quads with their own dark rim drawn back to front, a `shade` cylinder on the pot, light from the top left.
- Iterations: v1 leaves merged into one blob, fixed with a per-leaf outline. The first tier 1 covered the pot rim, so it was redrawn with leaves rooted at the rim edges hanging outside. The first tier 0 stems clumped, so they were redrawn as three separate curves.
- `project_audit fix ["PX003"]` repaired 2 stray pixels. Two PX004 jaggy-step notes on leaf edges were left on purpose.
- Export: `pixels_read layerId=all` → text dumps in `assets/raw/pixelwright/*.txt` (verbatim, with asset ids) → `tools/pixelwright_import.py` → `assets/raw/<id>.png` → `pixel_pipeline.py`. The output is pixel-identical to the studio (checked per sprite). `export_build` was not used. The text path is exact and avoids depending on a download host that was not tested from this container.
- The manifest marks these entries `"generator": "mcp:pixelwright"` with project/asset ids. `gen_raw_assets.py` now skips them, so a regeneration can't overwrite MCP art.

The other 43 sprites are still from the procedural fallback.

## M1-06 · Web export verified, UI sizing fixes

- `export_presets.cfg` added (Web, `thread_support=false`, raw/tools/docs/tests excluded). `godot --headless --export-release "Web"` → `index.pck` 210 KB, wasm 32 MB.
- Checked in headless Chromium (Playwright, WebGL2, Compatibility renderer): boots without page errors, all three minigames, sticky tabs and the collapse ending reachable via the debug overlay.
- Bugs that only showed up in the browser screenshots:
  - Buttons rendered 31 px tall. The theme was applied after sizing, so the stylebox margins grew them. Fixed in `UI.button()`.
  - The Ping AI toggle stretched. It now uses flat styleboxes.
  - The collapse text overlapped the heap. It now sits on a dark card.
  - The tier-2 frame noise was too busy (amplitude 0.9 → 0.55).
- Smoke test after the fixes: 51/51.

## M1-07 · Room tiles redrawn in Pixelwright

`lab_floor` (spr_256dc900) and `lab_wall` (spr_4951497b) were drawn in the same Pixelwright project. The first floor read as brick. The redraw uses long boards with plum.2 knots. Same text-dump import path as M1-05; validation 48/48.
Verdict after looking at the room in the browser: the tiles are clean, but the maze is still a flat grid. Redesign queued (see M1-08+).

## M1-08 · Visual pass after user review

Human feedback on the M1-07 build: still placeholder-grade. Specifically: muddy, cramped type; a weak, flat labyrinth; heavy dither noise around the monitor; the Pile only a corner label; over-aggressive quantization on UI. Each point is handled below as its own commit. The labyrinth is deferred to M1-09.

**Mood frame confined to the bezel.**
- `mood_border.gdshader` was rewritten. It no longer dithers the whole room. It colours a 4 px band on the bezel's outer rim, plus a short glow on the wall.
- The colour is a smooth walk along the mood ramp, with no Bayer dither. The glow alpha is stepped to sixths.
- Two layers share the shader (`part` uniform): the glow sits behind the stand, the band in front of the bezel.
- Below ~45 % mood the band thickens. Rot veins appear, capped at ~46 px from the bezel, and the band pulses with a heartbeat. `collapse` still floods the room.
- New `scripts/ui/backdrop.gd`: a dim wall gradient, a faint cool screen-light, a wooden desk edge and a monitor shadow. These are in-engine gradients and are deliberately not quantized.

**Pile of Life redrawn in Pixelwright and on screen from day one.**
- `pile_base_0..3` (spr_cb93875b, spr_5f91a12c, spr_fc1fd78d, spr_eb2ab3a9) are now 160×28/48/72/104 instead of the 12–76 px noise blobs.
- Content, drawn back to front with `tools/pixelwright/pile.js`: taped delivery boxes with labels, laundry, CartGrave bags, a pizza box, a stack of unread books, crumpled paper and envelopes.
- Iteration: v1 had see-through gaps between objects, so a shadowed back mass (plum.2 with dim shapes) was added behind everything.
- Audit: 1 PX003 stray fixed. PX022 doubled outlines are left where stacked objects meet; they read as contact shadows.
- `export_build` was tried this time. The link host `api.pixelwright.app` is not on this container's network allowlist (proxy 403). The pixels came over by the text-dump path as before. The dumps were extracted verbatim from the session transcript by script, not retyped.
- `pile.gd`: stage 0 is shown at boot (the stuff she never got round to). Stages advance at 6/16/32 items. Dropped items land on the heap's real silhouette (alpha scan), not an ellipse. On collapse the heap slides into the monitor.
- The "PILE OF LIFE" corner label was removed.

**Typography.**
- Micro5 (≈3 px x-height) was replaced by Pixelify Sans (OFL), which is legible at small sizes.
- Rendered directly, Pixelify spaces unevenly in Godot. Its design pixel is ~91 units (crisp at 11 px), but its advances are not whole pixels, so per-glyph rounding produces 1–2 px gaps at random.
- Fix: `tools/make_bitmap_font.py` rasterizes it once at 11 px into BMFont (`assets/fonts/pile_regular|bold.fnt/.png`) with advance = ink width + 1. Output is deterministic (byte-identical across runs). Bold is a 1 px smear, because the wght axis barely changes 11 px rasters.
- Hierarchy: Silkscreen 8 caps for titles, bold for names, regular body, mauve for meta. Line spacing is +2.
- Layout fixes this exposed:
  - Labels are sized after entering the tree, so wrapping works.
  - The Ping composer now docks to the window bottom and the log shrinks above it.
  - The Postbox label column is wider.
  - ClipTok captions get 2 lines and cards clip.
  - Ending stats are right-aligned.
- The smoke test now fails if any character in `data/` or `scripts/` is missing from the fonts; this caught `›` and `€`. Result: 52/52.

**Quantization scoped.**
- Manifest entries carry `palette_mode`. `strict` (38 sprites: items, heap, room, plants, icons) is quantized as before.
- `free` covers the 10 m1-ui chrome sprites plus `mood_noise`. These keep their own shades: box-filtered (generator noise averaged out), rounded to multiples of 4, binary alpha. Result: 7–19 shades per UI sprite instead of 2–3 hard steps.

Checked in headless Chromium: Ping, Postbox, ClipTok at tier 1, and the collapse. Screenshots are in `docs/screenshots/`.

## M1-09 · Modern-UI overhaul attempt (superseded, not shipped as-is)

After user review ("washed out, muddy"), a pass was built but not committed:
- `canvas_items` stretch, the Nunito UI face, anti-aliased StyleBoxFlat chrome, vector app icons, and gradient room lighting.
- Palette v2 (same 32 indices and names, brighter values). The pipeline quantizes against `palette_v1.hex`, then writes the v2 colour at the same index.

User review of its screenshot found four defects:
- Crisp vector UI and toasts mixed with pixel props.
- Red "vein" blobs from the mood shader stamped across the wall.
- A tiny pile.
- An empty right half in ClipTok.

The user then chose strict pixel over vector, which led to M1-10. Kept from M1-09: palette v2, the mood-colour renames (`mood_0_mint` … `mood_7_rot`), and the dock and browser layout. Dropped: Nunito, the anti-aliased chrome, the vector icons, the gradients, the glass sheen, and the vector prop renderer (it was written, then deleted unused).

## M1-10 · Pixel lock

One rendering rule for the whole screen:

| | |
|---|---|
| Viewport | 640×360 root viewport, stretch `viewport`, scale `integer` (2× at 720p, 3× at 1080p), keep aspect, nearest filter, 2D transforms and vertices snapped to pixels. |
| Fonts | Pixelify Sans pre-rasterized to BMFont at 11 px (regular/bold, binary alpha), Silkscreen 8 px for caps labels. `FONT_ANTIALIASING_NONE`, no hinting, no subpixel positioning, no mipmaps. |
| Palette | Exactly the 32 colours of `palette.hex`. All 38 live sprites are strict. UI chrome is flat palette boxes with `anti_aliasing = false`, 2 px stepped corners and no blurred shadows. |
| Mood | Only a hard 2–4 px band outside the bezel plus a 1 px inner line. The colour steps through ramp indices 24..29 with no blending, alpha is 0 or 1, and there is a 1 px heartbeat at critical. Blood (30) and rot (31) are used only by the collapse flood, which spreads in 4×4 px blocks. |
| Room | Flat rectangles: wall `screen_deep`, desk `wood` with lit edges, front face `mood_7_rot`. No glow, no noise, no stamps. |

**Quarantine.** The box-filtered "free" sprites carried 7–19 off-palette shades each: `ui_window`, `ui_titlebar`, `ui_button(_pressed)`, `ui_tab(_active)`, `monitor_bezel`, `monitor_stand`, `app_icon` and `mood_noise`. They are now `status: quarantined`. The pipeline still generates and validates them, but writes them to `assets/quarantine/` (`.gdignore`d), and `Assets` skips them. The project icon is now `icon_home`.

**Bypassed steps.**
- The vector-UI layers of M1-09 skipped the pixel pipeline by design. Those layers are gone.
- The mood shader no longer samples `mood_noise`.
- Nothing on screen bypasses palette quantization any more.

**Icons.** `AppIcon` draws the pipeline's palette-strict icon sprites (16×16 apps, 12×12 status, 8×8 favicons) 1:1 at integer offsets. Hover adds a 1 px frame. Press feedback is a 1 px dip instead of a scale tween. The bell ring is a 1 px shake instead of a rotation.

**Pile.** The Pixelwright heap sprite (`pile_base_1` from day one, then `_2` and `_3` at 10 and 24 items) sits under a stack of in-engine pixel primitives:
- cartons with lid, tape and label;
- book stacks with page blocks;
- bottles with cap, label and highlight;
- shopping bags with a handle loop and tag.

Each is integer `draw_rect` in palette colours with a 1 px ink outline. Placement:
- Day one starts with 15 objects. One more is added for every 2 items that land, and the pile carries across days.
- Objects are biased toward the right edge, so the heap climbs the wall side. Each candidate needs at least 70 % of its base supported, so nothing floats.
- The top is capped at y = 292.

**ClipTok.** Three 140 px columns drifting at different speeds fill the 444 px view, with no empty side. Each card shows a person framed in palette blocks, two-line captions with an ellipsis, and a like count.

**Verification.**
- Smoke test: 54/54. Two new checks: the project-settings pixel lock, and a source scan for anti-aliasing, linear filters, gradients, blurred shadows and anti-aliased draw calls. A planted anti-aliased `draw_line` made the scan fail.
- Web export in headless Chromium at 1280×720, across 9 scenes (desktop, Ping ×2, Postbox ×2, room, debug, collapse): 0 off-palette pixels and 0 non-uniform 2×2 blocks, so every pixel sits on the 2× grid.
- The first pass found 2,144 off-palette pixels from the "dbg" toggle at 55 % alpha. It is now opaque.

## M1-11 · Semi-isometric desk and monitor

User request: "make the pixel art semi-isometric, at least for the desk and the monitor".

- `IsoArt` (`scripts/ui/iso_art.gd`) defines one projection: a depth step moves a point by (+2, −1). Every receding edge is therefore a clean 2:1 pixel stair. Faces are flat palette fills drawn with integer rects (no polygons, so there are no rasterizer edge artefacts). Each box gets a 1 px void outline from a grown copy drawn first. Light comes from the upper left: top faces are lightest, right side faces darkest.
- **Monitor.** The front bezel is unchanged, so the screen keeps its exact pixel layout. Behind it sit a 6-step body (lit top face, shaded right side), a 16-step rear housing visible past the right edge, and a seam line.
- **Stand.** The neck is a box behind the chin; the foot is a slab lying on the desk surface with a lit lip.
- **Desk.** A 22-step top surface (rows 316–337) with a stair-stepped left end, a lit front lip, a few wood-grain rows following the depth rows, and a dark front face.
- The plant and the pile now stand on the desk surface instead of its front edge.
- **Mood frame.** The band moved onto the front bezel's outer edge (inside the front face), so the iso faces stay graphite.
- **Verification.** Smoke test 57/57. In 9 Web scenes: 0 off-palette pixels and 0 non-uniform 2×2 blocks.

## M1-12 · Stand joint, 64×88 plant

User review:
- "Where is the stand connected?" The stand foot's top face was drawn after the neck and painted over its base. Now the foot is drawn first. The neck (30 px wide, 3 depth steps back) lands on the foot's top face at its own depth (row 330), with a contact line, a lit edge and a hinge shadow under the chin.
- "The plant is too small compared to the monitor." The plant was 24×32 (about a tenth of the monitor's height). It was redrawn in Pixelwright at 64×88 with the same pixel density as everything else (no upscaling).
  - Script `tools/pixelwright/plant64.js`, one parametric script for the 5 mood tiers: 9 blades at tiers 4 and 3, yellowing at 2, drooping brown at 1, dead stems and fallen leaves at 0.
  - Assets: spr_2cd4cf70, spr_818ad8b1, spr_a6d37dfe, spr_18dcc127, spr_b886d841.
  - Audit: PX003 and PX007 auto-fixed. PX022 is kept where blades overlap (contact lines). PX027 is kept on tier 1 (a flat, lifeless brown is the point).
- "Why is the stump outside the holder?" At tiers 1 and 0 the stems were rooted 3 px below the soil line and drawn over the rim. Now upright stems are drawn before the pot (it covers their base), and drooping leaves root exactly on the soil line.
- Pixels came over by the text-dump path, as before (the `export_build` host is still blocked by the proxy). Each 88-row sprite took two `pixels_read` calls (0–63 and 64–87), joined by script from the transcript.
- **Placement.** The plant stands on the desk surface at the foot of the heap, in front of it (x 468), clear of the screen. In front of the bezel at 64×88 it would have covered the dock.
- Smoke test 57/57 (the plant check now asserts: in front of the heap, clear of the screen).

## M1-13 · Double-size pile items, bear and swan redraw, a heap that rests on itself

- **Items at heap scale.** The 10 dropped items (tab, mail, notification, shard, bag, plush, perfume, gift, book, decor) were 12–16 px maze sprites, tiny next to the 64×88 plant. They were redrawn in Pixelwright as one 300×32 sheet (`spr_8f13f6bd`, script `tools/pixelwright/pile_items_lg.js`), bottom-aligned, then read back by `pixels_read` and sliced per slot into `assets/raw/pixelwright/pile_<n>_lg.txt`. The manifest gains `pile_<n>_lg` (58 assets). The heap uses the `_lg` drawing; the maze keeps the 1× one.
- **Audit slip.** `fix: ["all"]` removed the bear's and the swan's 1 px eyes as stray pixels (PX003). The eyes were redrawn and their findings accepted instead.
- **User review: "stick-neck swan and ball-body bear".** Both were redrawn by `pixels_write` into the same sheet (v55, v57). These writes now override the script's slots.
  - Bear: one round head with a muzzle and joined ears, arms, sitting legs with foot pads, light from the upper left.
  - Swan: an S-curved neck tapering into a shaped body, wing feather rows. Second pass after "the head is very weird": a round head growing out of the neck, a beak tapering away from the face, the black knob at its base, the eye set back.
- **Floating items.** The heap stored every dropped item as a solid rectangle. The swan's thin neck then claimed its whole 24 px width at full height, and the next item rested in mid-air. The height map now follows each sprite's own columns: where its lowest pixel is (foot) and where its top is (crown), with `flip_h` taken into account.
- **Ceiling.** Past the heap's ceiling (292 px from the desk) items stacked off the top of the screen. Now a full heap makes new things fall in front of it. Each one drops from a random height until at least 30 % of its solid columns (and at least 2) sit on opaque pixels of the heap. The heap keeps a pixel occupancy grid for this.
- **Debug.** A "+pile" button (F1 panel) drops 6 random items, for screenshots of a grown heap.
- **Verification.**
  - Smoke test 59/59. A new check drops 40 items, then tests each against only what landed before it: at least 2 columns must touch, and nothing may sit above the screen.
  - With the fall loop disabled on purpose, the check fails, naming two floating items.
  - The Web desktop and the grown heap: 0 off-palette pixels, 0 non-uniform 2×2 blocks.

## M1-14 · Every live sprite drawn in Pixelwright

User request: "redraw all art" in Pixelwright.

- **Procedural sprites → studio sheets.** 26 sprites were still made by `gen_raw_assets.py`. Each group was drafted as text rows in studio palette tokens (`tools/pixelwright/drafts/`), previewed at 8× in the game palette, then written into one studio sheet per group with `pixels_write`, audited, read back and sliced. `tools/pixelwright/sheets.md` maps the sheets.
  - `dock_icons` (spr_db9326b3): 16 px app tiles with a 2 px chamfer, a lit top row and a shaded bottom row — envelope, two chat bubbles, folder, grid, house; the start orb, the bell, speaker on/muted.
  - `maze_sprites` (spr_9e5505ac): the 1× maze items, matched to the 2× heap drawings (the swan with the new head); favicons (play wedge, film reel, bottle, cart — the first cart read as a trophy and was redrawn); her from above, the bin (it read as an empty screen until it got a lit rim and paper inside), the takeaway trash.
  - The 10 that stay procedural are the quarantined ones the game never loads.
- **In-engine rects → sprites** (`heap_props_people`, spr_253c9713, drafts `props.py`, `people.py`).
  - 9 heap props: three cartons with a 2:1 top face, tape and a label; two book stacks (a skewed top face on the books looked broken and was dropped); two bottles; two shopping bags.
  - 4 ClipTok portraits replace the flat block figures: long hair, short hair with a phone, ginger bob, bun with a mug. The first pass shaded the hair as a stray block; it now follows the face's light.
  - `PixelProp` and the block figures stay as fallbacks when a sprite is missing.
- **Desk, stand, monitor body** (`desk_monitor_back`, spr_f462a50a): one 640×360 back-layer sprite drawn by `run_script` (`tools/pixelwright/desk_monitor.js`), a port of `IsoArt` with the same geometry, plus grain, a coffee ring, a cable out of the stand and vent slots on the housing side. Vent slots first drawn on the housing's top face landed on the body front, where that face is hidden; removed. The bezel stays code-drawn, so the screen layout and the mood band are unchanged; the IsoArt boxes are the fallback.
- **Export path.** The proxy blocked the studio's export host until the user allowed `api.pixelwright.app` for this environment. The first export was compared with the text-dump slices: identical pixels. Big sheets now come over as `export_build` PNGs (manifest `mcp.export`); small ones keep the dump record.
- **Case-insensitive keys.** The studio rejects write keys that differ only by case (`A` and `a`); the drafts send uppercase design letters as symbols.
- **Heap physics, again.** With sprite props, a random-order test (six heaps of 40 drops) found items hanging:
  - The occupancy grid filled each column from foot to crown, so the empty loop inside a bag handle counted as support. It now paints the real alpha.
  - Heights were the row of an item's top pixel, so the next item overlapped it by a row and, on a 1 px handle, hung over the hole. It now sits on top of that pixel.
  - With every random spot bad, the least bad was used: a floating spot under the ceiling scored better than a supported spot over it. Placement now scans every column, and any spot still penalised goes to the in-front fall, which checks real pixels.
- **Verification.**
  - Smoke test 59/59 (the floating check now runs six random drop orders).
  - Web build, 10 scenes (desktop, grown heap, Ping ×2, Postbox ×2, room, debug, desktop tier 1, collapse): 0 off-palette pixels, 0 non-uniform 2×2 blocks.

## M1-15 · Monitor bezel drawn in Pixelwright

User request: draw the bezel too.

- **Sprite.** `monitor_front` (spr_7deedacd), 464×306, drawn by `run_script` (`tools/pixelwright/bezel.js`). It has the same layout as the code bezel, so the screen does not move by a pixel: screen hole at (10,10,444,278), 2 px void recess, chin from y 291, LED at (442,297). What's new:
  - a 1 px chamfer round the recess, lit at top and left, shaded at right and bottom;
  - a shaded right edge;
  - a lit lip under the chin seam;
  - a recessed power slot;
  - the LED sits in a dark socket.
  
  No logo, no gradient. The outer 2–4 px stay plain, because the mood frame shader draws over them.
- **Audit.** Two PX020 notes ("parallel stripes") are the bevel on a straight moulding and the slot's lip. Accepted by key; nothing else was found.
- **Id clash.** `monitor_bezel` is taken by the old quarantined 48×48 nine-slice. The first import overwrote its raw PNG; that was restored from git, and the new sprite got its own id.
- **Fallback.** `monitor.gd` adds a TextureRect when the sprite is in the manifest. The flat ColorRects stay as the fallback.
- **Verification.**
  - Pipeline: 73 sprites, 63 strict.
  - Web build, 9 scenes: 0 off-palette pixels, 0 non-uniform 2×2 blocks.
  - Smoke test: 59/59.

## M1-16 · Style test: three inks, retro-OS windows (not in the game)

The user sent reference boards: two- and three-ink posters, halftone dots, old-OS window frames, close-up crops of faces. They asked for one test screen before anything in the game changes.

- **Sprite.** `style_test_tritone` (spr_174613c2) is 444×278, the game's screen size. It uses three inks from the current palette: paper `skin_light`, red `alert_red` and ink `ink`. It has four layers:
  - `wallpaper`: a red dot grid that thins out downward, plus a checker band (`tools/pixelwright/tritone/wallpaper.js`).
  - `windows`: three windows with ruled red title bars, boxy buttons and hard drop shadows — ClipTok, zoom.gif and Ping — plus the dock (`windows.js`).
  - `art`: the poster card's bust (`bust.js`).
  - `panel`: her eyes cropped at 2× in zoom.gif, and two sparkles (`crop.js`).
- **Bust.** Drafted in `tools/pixelwright/drafts/tritone_bust.py` (polygons without anti-aliasing, hand-made eye, brow, nose and mouth stamps) and sent as a run-length-encoded script. Fixes along the way:
  - The first pass read as a helmet, and hair worn in a bun can't hang below the jaw. The hair now goes up into a bun with a red tie, and the ears and neck show.
  - The eyes were too small for this style; they are now 16 px wide.
  - The jaw shadow first landed on the chin and read as a beard. It now follows the jaw.
  - The cheek shade ran as a uniform stripe from the hairline. It now starts under the eyes and widens toward the jaw.
  
  The references taught the rest: tone comes from dot fields, and black masses get paper strands for highlights.
- **Audit.** About 1,900 findings, nearly all from the style itself: every halftone dot counts as a stray pixel and every black mass as an "ink blob". The studio only accepts these one by one, so they stay unaccepted. Six jaggies on the dock's start button are real slips.
- **Result.** `docs/style_tests/tritone_in_monitor.png` shows the test composited into the real monitor at 2×; `tritone_screen_1x.png` is the bare screen.
  - The game's red is pinker and its paper more peach than the references' vermilion and beige; matching them would mean changing two palette entries.
  - The teal mood frame clashes with the warm screen.

## M1-17 · Three inks in the game: tone layer, room, three desk plants

The user liked the M1-16 test and asked for every item, asset and screen in that style. The two-tone set should change with the game's mood and status. Mid-turn they also asked for a wider, bigger monitor stand foot, a pixel monstera, and then to keep the spiky plant and add another kind such as an avocado.

- **Tone layer.** `shaders/tone_remap.gdshader` with `scripts/ui/tone.gd`, a CanvasLayer at 100 above everything.
  - Every screen pixel is matched to its nearest palette colour.
  - That colour's role picks paper, accent or ink, or a fixed dot or checker mix of two of them.
  - The three inks come from the mood step, the same 0–5 the mood frame uses:
    - calm: blue on pale blue;
    - then sketch blue;
    - then orange, red, red on rot, and blood on rot.
  - Evening swaps the paper to lilac; the collapse ending has its own set.
  - A set change dissolves over 0.5 s in 4×4 blocks along a Bayer threshold, so it never cross-fades into off-palette colours.
  - Art stays on the 32-colour palette, and the procedural fallbacks still work underneath.
- **UI flip.** The first pass came out ink-heavy because the code-drawn panels were dark. `Assets.col()` now translates dark panel names to paper and light text names to ink (`INK_UI`); `Assets.raw()` keeps the old meaning for the tone layer. Buttons lost their rounded corners and gained a 2-px bottom edge.
- **Room.** Redrawn in the three studio inks (outline, red, warm.3) by `tools/pixelwright/ink/desk_monitor.js` and `bezel.js` with run_script. The desk sits on dotted and checkered materials, and the bezel is paper with dotted shade bands. The stand foot is now 148 × 5 + 11 px deep, up from 104 × 4 + 9, as asked.
- **Material converter.** `tools/pixelwright/ink/convert.py` maps each studio token of an existing sprite to K, A, P or a fixed pattern, with per-asset overrides. It writes run-length run_script programs, so a sprite reaches the studio in one call of 2–3 KB.
  - Dumps of ids now exported straight from the studio moved to `tools/pixelwright/ink/src/`, so `pixelwright_import.py` no longer overwrites their PNGs.
- **Three desk plants, five health tiers each, same pot.** `Main` picks one kind per run.
  - `plant_tier_*` is the spiky plant, converted (`ink/spiky_*.js`).
  - `monstera_tier_*` is drawn analytically by `tools/pixelwright/drafts/monstera.py`: heart-based leaves split from the edge, holes by the midrib, a 1-px paper gap around each leaf, sick leaves in accent with rot specks.
    - First draft: small leaves on long stems read as lollipops. Fixed with bigger leaves on shorter stems.
  - `avocado_tier_*` comes from `drafts/avocado.py`: a cracked pit at the rim and a thin trunk with long oval leaves hanging from a crown.
    - First draft: evenly spaced leaves up the whole trunk read as a fishbone fern. Fixed with fewer, larger leaves crowded at the top and a bare lower trunk.
  - Slip: the monstera was first written over the spiky plant's five studio assets. The spiky plant was re-drawn into five new assets, and the monstera kept the old ones; the manifest maps each id.
- **Checks.**
  - Pipeline validation ok: 83 sprites, 73 strict.
  - Web build ok; the desktop screenshot shows the calm blue set.
  - Smoke test 59/59.
  - The studio flags the pot's accent dots as stray pixels; they are on purpose and stay unaccepted.
- **Still to do.**
  - The tab bar and title bar boxes are still ink.
  - Heap, screen sprites and the code screens are not yet in three inks.
  - New references (old-OS error dialogs, cascaded windows, halftone-dither figures) are for the window restyle. Japanese lettering and the slogans are not to be copied.

## M1-18 · ClipTok clips show the lives the player never lived

The user asked for clips richer in personal backgrounds that signal lives never lived, then narrowed it mid-work: "beautiful living room/office/gym spaces which are oozing of wealth and order".

- **First pass, dropped.** Beach, sunlit flat, summit, café abroad, dinner for friends, van trip, concert front row and snowed-in cabin, drafted on one preview sheet. That draft also had "balls on sticks" plants and identical pawn guests.
- **Shipped.** Eight interiors, each 140 × 76 in the three studio inks, from `tools/pixelwright/ink/clip_scenes.js`. They were written with one run_script onto the sheet spr_609ad933, exported as PNG and sliced by slot into `clip_scene_0..7`. The sheet is kept in `tools/pixelwright/ink/src/clip_scenes_sheet.png`.
  - designer living room
  - corner office over the skyline
  - home gym with dumbbells sorted by size
  - marble kitchen with matching labelled jars
  - walk-in wardrobe
  - library with spines sorted by colour
  - spa bathroom with a sea view
  - infinity-pool terrace
- **Composition.** The clip person stands in front at the bottom centre, so each room keeps its story at the edges and above the head: windows, shelves, art, lamps.
- **Preview.** Iterated locally: node runs the same script into a pixel list and PIL renders it with a portrait on top. Only the final pass went to the studio, which saved large round trips.
- **Fixes during the draft.** The gym's round blobs became bar-and-plate dumbbells. The kitchen jars got bigger, with labels. The pool terrace was simplified into calm bands. An arc lamp that crossed the painting became a floor lamp.
- **Game.** `FeedViews.CLIPS` pairs each room with two captions. The captions sell effortless wealth and order: "quit corporate. this is a tuesday.", "closet reorganisation, colour-coded". A card avoids the rooms of the last four cards. The old flat-colour thumbnail stays as the fallback.
- **Checks.**
  - Pipeline: 91 sprites, 81 strict.
  - Web build screenshot shows the rooms behind the clip people in the calm blue set.
  - Smoke test 59/59.
- **Known.** Clip people in paper-coloured tops can merge with paper rooms. A 1-px ink outline on the busts would fix it, and belongs to the portrait redraw (#8).
- **References for later.** These cover hatching, scan-line shading and dense food dither: diagonal hatching as a wall or shadow material, broken scan-lines for tables and water, a diary-style panel with an inventory box.

## M1-18b · ClipTok people mog the viewer
- **Ask.** The clip faces were too plain and too nice. They should show off beauty and an unearned head start.
- **Tool.** Pixelwright `run_script` (agent ag_6760e59f) drew six 44×52 busts on one new studio sheet, `spr_e3717f0e` "clip_people_sheet" (284×52, slot n·48). `export_build` png went to `tools/pixelwright/ink/src/clip_people_sheet.png`, sliced by slot into `assets/raw/clip_person_a..f.png`. Script: `tools/pixelwright/ink/clip_people.js`.
- **Shared face kit.** Hunter-eye stamps with an iris shine, heavy brows, a shadow-side checker band, a few cheekbone pixels, a nose shadow, a half-smile or accent lips, and a 1-px ink outline so paper tops don't merge with paper rooms.
- **People.**
  - heiress: gold hoop, turtleneck, chain
  - founder: stubble, blazer, phone up
  - it-girl: slick bun, sunglasses up
  - wellness girl: matcha in both hands
  - model: curtain hair, coat
  - old money: sweater knotted over the shoulders
- **Iterations.** The first draft had long heads, eyes that looked closed, the mouth on the chin, and neck shading that read as a beard. Fixed with wider and shorter heads, a lower head (DY 3), an iris shine and a softer neck shadow. A cheek contour line read as a scar, so it became three pixels.
- **Game.** `feed_views.gd` picks from six people. The old a–d dumps moved to `tools/pixelwright/ink/src/` so the importer no longer overwrites the studio export.
- **Verify.**
  - Manifest: 93 assets.
  - Pipeline: 93 sprites, 83 strict.
  - Web build feed screenshot shows the busts over the wealthy rooms.
- **References queued.** More boards came in for later passes:
  - one-bit forest, crystal ball, poster portrait, a dithered moon landscape;
  - a red portal card with a caption;
  - a pink OS window, a classic Scrapbook-style window;
  - a grey dialogue portrait, a green shop interior with a clock HUD.
  
  Techniques to take from them: dark-paper night palettes, dither skies, image-in-window framing with a caption bar. No compositions or characters are copied.

## M1-18c · Monitor is a thin flat panel
- **Ask.** The deep rear housing, a full-height ink slab with vent dashes, read as a second monitor behind the first. The user pointed out that no modern monitor has one: the look stays retro, the tech doesn't.
- **Change.** `desk_monitor.js` drops the rear housing and vents. The body is 3 steps deep with a checker side edge, and the cast shadow is narrowed to match.
  - An interim stepped "rear bulge" was tried locally and rejected on the same grounds before it reached the studio.
  - Studio `spr_f462a50a` v120 was exported as png and used directly as the raw (same studio colours).
- **Verify.** Pipeline 93/83 strict. The Web build screenshot shows one slim panel on the stand.

## M1-19 · Window chrome as retro-OS nine-slices
- **Ask.** Standing request to restyle the screens in the three-ink retro style. Reference boards included a chat-client window and a stat card.
- **Tool.** Pixelwright `run_script` (agent ag_14b6a1af) drew six pieces on studio sheet `spr_318e5bea` "ui_chrome_sheet" (96×16, slot n·16). `export_build` png went to `tools/pixelwright/ink/src/ui_chrome_sheet.png` and was sliced into `assets/raw/ui_*.png`. Script: `tools/pixelwright/ink/ui_chrome.js`.
  - window: ink frame, paper face, hard 2-px drop shadow
  - title bar: five pinstripes
  - button: 2-px base
  - pressed button: sunk face
  - tab: paper, closed bottom
  - active tab: accent line, opens into the toolbar
- **Code.**
  - The six ids leave QUARANTINE and `VECTOR_UI` is now empty. `nine_rect` and the theme use the sprites and fall back to the flat `ui_box` / `button_box` only when a sprite is missing.
  - Hover keeps the face and turns the label to the accent.
  - Minigame title bars get a close box and a centred icon and title on a paper cut-out. The body is inset for the shadow.
  - The browser strip gets an ink floor that the active tab opens through.
  - The shop "leave?" dialog becomes an alert box with a pinstripe title.
- **Audit.** PX007 "outline gap" warnings on the title bar's paper ends and the tab corners are intentional, because those pieces tile.
- **Verify.**
  - Pipeline: 93 sprites, 89 strict.
  - Web build screenshots: paper tabs, and Ping/Postbox with pinstripe title bars.
  - Smoke test 59/59.
- **Still open.** The CartGrave view keeps an ink page background, which belongs to the feed-views pass.
- **References queued.** A dithered interior with a lone figure, checker-stitch creatures, and a block-letter headline over a thin-line map: headline type and stitch-dither for the day summary and the heap. No compositions copied.

## M1-19b · Text never sits on dither; the AI toggle becomes a magician's hat
- **Ask.** "The dithering makes the texts a bit unreadable. Work around it but do not lose all dithering from the texty screens." Then: "make the AI button somehow with a magician's hat or something with magic".
- **Rule.** Text sits on solid paper or solid accent. Dither moves to edges that never carry text. Helpers in `scripts/ui/ui.gd`:
  - `UI.plate`: paper in an ink frame, with a 2-px checker drop shadow;
  - `UI.dither`: gutters and rules;
  - `UI.paper_box`: a paper box with a thick ink base.
- **Applied.**
  - Ping: the contact list is paper with a dotted gutter, the selected contact is a plate, header and composer rules are checker, incoming bubbles are paper boxes.
  - Postbox: header fields are plates. The writing area was ink on ink (`lilac_light` maps to ink) and is now a paper page.
  - Address bar and dock search are paper with checker shadows.
  - Labels whose colour renders as a checker are now solid: disabled buttons, the collapse heading, the new-tab hint, the debug heading.
  - The maze's status line used to overflow the window bottom. It now lives in the title bar's paper cut-out.
- **Hat.** Pixelwright `run_script` (agent ag_91c88a30) drew sheet `spr_c6086099` (32×10). Two 14×10 slots, `icon_ai_off` and `icon_ai_on`, sliced from `tools/pixelwright/ink/src/icon_ai_sheet.png`. Script: `tools/pixelwright/ink/icon_ai.js`.
  - The hat is ink with an edge shine. Off: paper band and ink sparkles. On: band and sparkles in the accent.
  - Two drafts were rejected: the shine and band joined into a letter "L", then read as a face. The shine moved to the crown's edge and the band onto the brim.
  - The toggle shows the hat instead of the text "AI"; the hat sinks with the pressed face.
- **Verify.**
  - Pipeline: 95 sprites, 91 strict.
  - Web build crops of Ping, Postbox, the maze title and the collapse card.
  - Smoke test 59/59.
- **References queued.** A street-front scene, a media-player window with transport buttons, a system-config screen, a four-tile menu, a stone-button HUD and a checkbox task list. They are for the day summary and the shop screens; no compositions copied.

## M1-20 · The heap in three inks
- **Ask.** "The heap and after it the shop". The heap's 33 sprites are the four pile bases, ten items at 1× and large, and nine props.
- **Method.**
  - `tools/pixelwright/ink/convert.py` maps each sprite's studio colours to paper, accent, ink or a fixed dot pattern of two of them. A before/after contact sheet showed where the default map failed, and those got new maps:
    - Cartons, which make up most of the pile bases: paper top, ink/paper checker front, solid ink side, paper label with ink lines, accent tape (`CARTON`). Before, every face became dotted paper and the boxes stopped reading as boxes.
    - Book stacks: one ink per spine (paper, accent, ink, checker, accent dots), pages paper.
    - Crumpled mail: dotted shade, checker creases, ink deep folds.
  - `heap_pack.py` packs all 33 onto one studio sheet, `spr_0e852a0c` "heap_ink_sheet" (652×164; `heap_slots.json`), as run-length `run_script` chunks under 20,000 characters. Agent ag_865f7611 wrote it in three calls.
- **Failure and repair.** The chunks are long run-length strings carried through the tool call. Checking the export against the local conversion found 3 bases off in their bottom-right corners, from a copying slip. A generated repair repainted those rows, and a one-row patch fixed the last 6 pixels. `heap_slice.py` now refuses to write any slot that differs from `convert.py`. All 33 were exact before slicing.
- **Pipeline.** The old dumps for the 33 ids moved to `tools/pixelwright/ink/src/` (the converter's input) so the importer no longer overwrites the studio export. The manifest's `mcp` block points the 33 ids at `spr_0e852a0c`.
- **Verify.**
  - Pipeline: 95 sprites, 91 strict.
  - Web build screenshots of the starting heap and a grown heap show boxes with checker fronts, ink sides and accent tape, and the bear, mail, gift and bags in the same inks.
  - Smoke test 59/59.
- **Audit.** PX003/PX007/PX022 notes on the sheet come from the dot patterns and from carton edges touching inside the bases. They are left unaccepted, as with the room art.
- **References queued.** A pizzeria-style shop counter, a street front, a cosy cluttered bedroom, guide pages with stat tables and a dungeon map. Ideas only for the shop and summary passes: checker floors, a counter with a sign board, stat tables in ruled boxes. No characters, titles or layouts copied.

## M1-21 · The shops in three inks
- **Ask.** "...and after it the shop". CartGrave was a plain slab with coloured squares as products; ScentVault was ink cards with ink text that all showed the same perfume sprite.
- **Art.**
  - `tools/pixelwright/ink/shop_items.py` builds the pixel rows of six 24×24 cart thumbnails and five 16×28 bottles. The cart thumbnails are storage boxes, folded bedding, a desk lamp, a footrest, headphones and a planner. Tokens are paper, ink, accent, checker and dots.
  - The script previews the sheet locally and writes `shop_items.js` and `shop_slots.json`.
  - Two lamp drafts were rejected: two stacked boxes read as a shade, then the dotted beam read as a shower head. The shade is now a cone with an accent rim and five dots of light.
  - Agent ag_9f8e52d3 drew `shop_items.js` into studio sprite `spr_13e5e8ca` "shop_ink_sheet" (240×30) in one `run_script`.
  - `shop_slice.py` checks the export pixel for pixel against the generator: 0 mismatches. It then slices the 11 ids into `assets/raw`.
- **Screens** (`feed_views.gd`).
  - A shared shop sign: an ink band with the name in paper and a checker awning edge under it.
  - CartGrave is a ticked checklist on a paper plate. Each line has an accent-filled checkbox, a thumbnail, name, quantity and right-aligned price, with checker rules between lines.
  - Beside it sit two boxes. "Free shipping" has a progress bar that never quite fills, accent on checker, plus the amount still to go. "Low stock" has an accent header.
  - ScentVault cards are plates with a dotted display niche and an ink shelf. Each card shows one of five bottles, varied per card. The price is an accent tag on the shelf, so two-line names keep their room, and "back in stock" sits under the name.
  - Text stays on solid paper or accent; dither appears only in niches, rules, bars and shadows.
- **Verify.**
  - Pipeline: 106 sprites, 102 strict.
  - Web screenshots of both shops. For the ScentVault screenshot, `browser.gd` was patched in a local build to always open ScentVault, then restored; the patch was never committed.
  - Smoke test 59/59.
- **Audit.** PX003 notes on the sheet come from the dot patterns and stay unaccepted.

## M1-21b · Shop tweaks
- **Ask.** "Tweak the shops", with nothing specific named, so these come from my own review of the M1-21 screenshots.
- **ScentVault: bottle repeats.** Each card took bottle `(shape + i) % 5`. With five columns, every column showed the same bottle twice. The index is now `(shape + 2i + i/5) % 5`, so no shape repeats within a row or a column.
- **ScentVault: tally line.** A line under the sign now reads "14 saved · 0 bought · 3 price drops this week": the habit is saving, never buying. To make room, cards are 4 px shorter and start at y 34.
- **CartGrave.** An "also bought" box fills the empty bottom-right corner. It offers a box to store your storage boxes, using the existing `cart_boxes` thumbnail: the heap feeding itself.
- **Verify.**
  - Forced-tab local builds of both shops, then restored; `browser.gd` was not changed.
  - Smoke test 59/59.

## M1-22 · FOMO mechanics in the shops
- **Ask.** "Some more FOMO game mechanics please", plus four follow-ups:
  - A limited winter edition with trend-chasing witchy names that is "never coming back" and then returns under a new name. It parodies how every brand jumps on the same trend at once; no real brand's names or look are used.
  - The comeback has a handful of reviews instead of thousands, and a different bottle from the one on ClipTok and ReelTube.
  - An "it bottle" that every house dupes, but only the original shows up on the feeds.
  - A purchase lifts her mood only until it has been used twice; after that it is clutter that weighs on her mood.
- **Shops keep running.** Browser `tick_shops` runs whenever its tabs are open, even when they are not the active tab.
  - CartGrave runs a 40-s flash deal. When it runs out, a missed deal costs 1 mood and the next deal starts at once.
  - CartGrave stock falls only while you look at it, with a jittering "N people viewing". Selling out costs 1 mood.
  - ScentVault drops a wishlist price by 20 % for 25 s. Letting one expire costs 0.5 mood.
  - The deal and drops raise a `fomo` signal. Main shows it as a toast only when no work notification is waiting. Pressing the toast brings that shop's tab forward, or opens one.
- **Buying** (`GameState.buy`).
  - Now: +3 mood, plus 1.5 owed tomorrow and the item on the heap. A new deal appears the moment one is bought.
  - Each purchase is recorded in `GameState.owned` with two uses. Each of the next two mornings uses it once for a small lift.
  - After the second use it counts as clutter and drains 4× a heap item (`DRAIN_PER_CLUTTER`).
- **Winter edition** (days 1–3).
  - Five scents with original names: Hex & Honey, Frost Altar, Coven Smoke, Plum Ritual, Midnight Moss.
  - An accent "never coming back · ends in 2 d 08:27" banner counts down on the game clock; each scent shows thousands of reviews, and its price is always a buy button.
  - Day 4: an ink banner saying it is gone forever.
  - Day 5 on: "NEW · SPRING RITUALS · back by popular demand". The same scents are renamed, cost 12 % more, have 3–19 reviews, and come in a different bottle.
  - ClipTok shows the original bottle on 30 % of cards, and ReelTube shows it in 45 % of main videos and in one Up Next slot. Their captions follow the phase: the hype, then the mourning ("RIP …"), then "vs the original: NOT the same".
- **The it bottle.**
  - ScentVault's "Second Skin" gets its own Pixelwright sprite: studio `spr_ab3da07a`, a pebble flask with a round accent cap, generated by `shop_items.py` into `shop_it.js`. The export matches the generator exactly.
  - It shows 38,211 reviews and never goes on sale.
  - The feeds show it on 40 % of trend posts.
  - While she doesn't own it, the feed raises a toast every 35–50 s: "everyone on your feed wears Second Skin."
  - Buying it lifts mood double and stops that toast. A CartGrave dupe ("smells like Second Skin. 1/4 the price") lifts by only 1.
- **Day summary** gains three rows: things bought (count and money), deals missed, and things bought that are just stuff now.
- **Fix.** The CartGrave stock line overflowed its box; it is now two short lines.
- **Verify.**
  - Smoke test 72/72, with new checks for the deal, the miss, toasts, drops, the it bottle, edition phases and the two uses before clutter.
  - Web screenshots of ScentVault (edition row, it bottle, a live price drop), CartGrave (deal clock) and ClipTok trend cards.

## M1-22c · Playable artifact
- **Ask.** "Show me a playable artifact as soon as possible."
- **Build.** The Web export is published as a claude.ai artifact, "Pile of Life".
- **Failure and fallback.** The host serves no `.pck` files.
  - `tools/make_artifact.py` turns the pack into `pack.js` (base64).
  - It adds a fetch shim to `index.html` that answers the loader's request for `index.pck` from memory.
  - It also adds the page's title and search description.
- **Verify.**
  - The staged folder ran locally in headless Chromium: the desktop rendered with no console errors.
  - Not yet checked inside the claude.ai viewer frame.

## M1-23 · Clickable feeds, a cart you can empty, plain tab close boxes, a calmer pace
- **Ask.** "I have to be able to click on cliptoks and reel stuff." Also: "it is not straightforward enough how to take something out of a cart or if I can even close the tabs… it is a bit hurried in a bad way."
- **ClipTok.** Clicking a card opens the clip at 2×.
  - The clip shows its room, person and product.
  - Beside it: the caption, likes with a like button, three comments, and "back".
  - A clip with a product adds "shop the bottle ›", which brings ScentVault forward or opens it.
  - The feed holds still while a clip is open.
  - Opening a clip gives +0.4 mood and costs 2 workday minutes; a like adds +0.2.
- **ReelTube.**
  - Clicking an Up Next row plays it; the queue refills, sometimes with a trend video.
  - Clicking the player pauses it.
  - A video lasts 90 s, then autoplay starts the next one. Each video costs 4 workday minutes, so autoplay eats her time.
- **CartGrave.**
  - The cart persists in `GameState.shop["cart"]` instead of a random length per view.
  - Every line has a plain "remove" button, giving +1 mood.
  - The total, the shipping bar and the guilt dialog follow the real cart. An empty cart reads "9 items saved for later."
- **Tabs.** The faint "×" glyph is replaced by a 9×9 close box: a paper box with an ink X, which turns accent with a paper X on hover. Its hit area grew to 14 px.
  - The first two times a low-mood tab resists, a hint toast says: "keep clicking the x, it will close."
- **Pace.**
  - Deals last 60 s (was 40).
  - Price drops come every 25–35 s (was 14–22).
  - The it-bottle toast comes every 60–90 s (was 35–50).
  - At most one shop toast every 20 s.
  - New tabs open every 13–19 s (was 9–15) before the mood scaling.
- **Fixes.**
  - Text on the ink ClipTok header and in the clip player used "white", which the ink layer maps to ink, so it was invisible. It now uses paper.
  - The dupe deal's pitch is shortened to fit its box.
  - A duplicate variable name made the test script fail to parse, so the runner idled until its timeout. Renamed.
- **Verify.**
  - Smoke test 76/76, with new checks for opening and closing a clip, Up Next, and cart removal.
  - Click-through web screenshots: hover on a tab's close box, a cart line removed, a clip opened, Up Next played.

## M1-24 · The evening repack replaces the maze
- **Ask.** If the maze concept is weak, rebuild the scene so the player can repack her clutter and memories in a way that does not cost too much but still makes everything lighter.
- **Why.** Walking a maze to a bin is a poor metaphor for clearing a life. The maze (`labyrinth.gd`) is deleted, and `Game.LABYRINTH` becomes `Game.REPACK`.
- **Scene** (`scripts/minigames/repack.gd`, window "HOME · REPACK · n/energy").
  - A tray offers up to six things: one memory from the room (from `room_items.json`: the plush, the swan, mom's scarf…) and the newest physical things on the heap: perfume, parcel, book, ornament, plush, bag, paper.
  - Tabs, notifications and shards are feelings, not objects, so they cannot be boxed.
  - Pick a thing to read its story. A purchase shows how many of its two uses are spent.
  - Four boxes, drawn with the existing three-ink props:
    - **Memory box:** +1.5 mood, +2.5 for a memory. It holds 8 things for the whole run ("memories need room too").
    - **Out the door** (give away or recycle): +1.5. A memory cannot go out the door at mood tier ≤ 1.
    - **Resale box:** +0.5 and €0–8. A bag of bags sells for nothing.
    - **Not today:** no change and no penalty.
  - Energy is 2–6 things a night, set by mood tier. "Enough for today" ends the scene at any time.
  - A plain line after each choice says what happened.
- **Lighter for real.** `GameState.take_from_pile` removes the thing from the heap. If it was a purchase, its `owned` entry goes too, clutter first, so the clutter drain falls. Main redraws the heap from `GameState.pile`.
- **Summary.** A new "repacked tonight" row; rows are tighter so the log off button still fits.
- **Verify.**
  - Smoke test 75/75; the maze checks are replaced by repack checks: tray contents, door takes it off the heap, heap redrawn, memory lifts mood, nothing picked does nothing, finish.
  - Web screenshot from a local build with a 6-s workday and a seeded heap (reverted, not committed).

## M1-25 — success feedback (Juice)

- Request: a bigger success feeling when closing tabs, answering well, binning — but never for the people's things (boyfriend's, MIL's, mother's).
- New `scripts/ui/juice.gd`: `Juice.win(parent, pos, word, big)` = "win" arpeggio + 6/10 hand-built 9×9 four-point ink/accent stars flying out + an accent word floating up; `Juice.quiet(parent, pos)` = soft falling two-note "let_go" + one fading dot, no sparkle.
- Hooked into: tab close ("closed"), cart remove ("removed"), Ping calm reply ("well said", big), Postbox own reply ("in your own words", big) and hedged reply (small), Repack door ("lighter", big) / memory box ("packed") / resell ("€n").
- Sentimental repack items (plush, swan, scarf from people) always get `Juice.quiet` — letting go of someone's gift is not a win.
- Failure: sparks were invisible in swiftshader screenshots (they finish before capture). Verified with a temporary slow-motion build (backup → sed durations → export → restore). First version too small and the word clipped above the tab strip: stars enlarged 5→9 px, word moved below the spot.
- Smoke test 75/75. No MCP calls in this step (stars are drawn procedurally in code, palette tokens only).

## M1-26 — feed polish (ReelTube, ClipTok, address bar)

- Feedback: "it is still very amateurish looking"; user chose to start with the feeds.
- Diagnosis from screenshots: ReelTube's player was an empty paper rectangle with faint rain, Up Next thumbnails were flat accent blocks, three-line titles ran into the next row, the queue repeated videos; ClipTok like counts were ink-on-art and illegible; the address bar text was clipped by its plate on every tab.
- ReelTube rebuilt: the player shows a clip room (clip_scene_N) at 2× with a portrait talking to camera (trend videos hold the bottle up at 3×), inside a 1 px ink frame. Each REEL_UP_NEXT title is now tied to a room. Up Next thumbnails are 1× crops (48×27) of the same room around the person's face: real Pixelwright art, no placeholder blocks, no non-integer scaling. Titles are capped at 2 lines with an ellipsis; the queue never repeats; scrubber with knob and m:ss time readout; pause badge; autoplay toggle. Rain only on the "brown noise" video.
- ClipTok: like counts on an ink chip with an accent mark; 1 px ink rule between art and caption.
- Address bar and back/forward glyphs moved up 2 px so they sit inside the plate.
- No new MCP calls: everything reuses existing Pixelwright sprites. First thumbnail crop showed only hair; moved the crop 8 px down to frame the face.
- Smoke test 75/75.

## M1-27 — Repack polish

- The user picked Repack next. Before: one plush stranded in a big empty plate, small 1× props floating in form-like boxes, "kept, out of sight" wrapping out of its box, card names cut to "a book, spine…".
- The heap tray: each thing is its own framed card on a dotted shelf, centred as a row; the picked card lifts 3 px with an accent frame; things from people carry a 7×6 accent heart. Cards show a short name (new SHORT map, and a "short" field in data/room_items.json for the people's things); the full name goes into the story line.
- Energy meter: one pip per thing she can face tonight, hollowed as she spends them (the title keeps n/energy).
- Story line: a 2-line plate with an accent bar on the left.
- Boxes: props at 2× (integer scale) standing on a dotted floor; the memory box shows "n of 8 places". With something picked, boxes it can go into get an accent lip; a box it can't go into (the door for his and the mothers' things at low mood, a full memory box) is checkered over.
- Failure: the first export didn't open Repack because of a GDScript type-inference parse error (`var blocked :=` on an untyped expression); fixed with `: bool`. Screenshots used a temporary build that seeded the heap (backup → sed → export → restore, verified).
- No MCP calls: existing Pixelwright props and heap items. Smoke test 75/75.

## M1-28 — tutorial before day 1

- Request: explain what a conflict is in a short tutorial before the game really starts.
- New `scripts/ui/tutorial.gd` (Tutorial extends Minigame): four pages in a desktop window, skippable on every page, shown once per browser (user://settings.cfg), replayable from the debug panel ("intro").
  1. her workday: mood frame, the heap, the tabs (what you play: the gaps in her job).
  2. what is a conflict: a practice Ping chat with Hendrik. Calm / fold / sharp; each shows the reply he'd send and two stat tiles (mood, heap). Sharp plays the conflict sound and shows a shard. Definition: "a reply that turns a request into a fight. it can be true and still cost her." Nothing on the page touches GameState (tested).
  3. the hat: the Saturday-sync mail with her own words vs. the AI draft side by side, and what Hendrik answers to each ("Saturday it is!").
  4. the shops and the evening.
- The run waits in BOOT with the browser frozen until the tutorial closes; DESKTOP_IDLE -> BOOT added to the transition table for the debug replay.
- Style from the user's reference boards, translated to the three inks (no compositions or characters copied): small windows with a caps title bar, close box and hard ink drop shadow, a stacked sheet behind some windows, stat tiles (big value, small caption), a segmented "DAY 1 LOADING" bar as the page indicator.
- Failures: a new class_name isn't visible to the test runner until `--import` refreshes the class cache; duplicate test variable `m0`; first layout let the chat bubble overlap the options and the hat page's reply and footnote overflow, fixed after screenshots.
- No MCP calls: existing sprites (pile_gift_lg, pile_shard_lg, icon_ai_on, scent_it_bottle, prop_carton_a). Smoke test 78/78.

## M1-29 — Secondly, the resale app with critical buyers

- Request: a resale app (fictional, no real brand) with buyers who criticise everything, so she keeps doubting her cleanliness and normality.
- MCP: Pixelwright run_script on new sprite spr_f9232d5f "icon_secondly" (16×16): a paper price tag with a punched hole and two price lines on a rounded accent tile. Source tools/pixelwright/ink/icon_secondly.js; export_build png saved to ink/src/ and checked by ink/secondly_slice.py: 0 mismatched pixels. Manifest now 108 sprites, 104 strict.
- Flow: the evening's resale box no longer sells on the spot. A thing worth something becomes a listing on Secondly (worthless things are given away); during the workday a buyer can write about it (30% of interrupts while something is listed). Toast "Secondly · boxlady88: about your perfume".
- data/resale_buyers.json: four buyers, two rounds each — dust in the photo, smoke/pet smell, "the room behind it looks cluttered. everything ok over there? lol", six more photos and a receipt, "you have 0 reviews. how do I know you're normal?", "€1 and I pick it up today". Every message stings (-0.5). Calm keeps the price; fold apologises, does extra work or drops the price: -1.5 mood and +1 doubt, and one of her thoughts appears in the log ("does my room look like that to everyone?"). Outcomes: sold at full price / half / €1, or the buyer leaves. Block is always offered (+1 mood, the listing stays); leave on read costs a little. At tier 0-1 the calm reply is gone, as in Ping.
- Doubt persists for the run and adds DRAIN_PER_DOUBT 0.004/s per doubt to the desktop drain. Day summary: "sold on Secondly", "times a buyer made her doubt herself".
- Debug panel: "buyer" lists a perfume if nothing is listed and opens a buyer.
- Smoke test 83/83 (new: message arrives, fold adds doubt, round two, calm sells at full price, block keeps the listing).
- Known: the body font's € glyph reads close to a 6 at 1×; affects shops too. Follow-up.

## M1-30 — a readable euro sign

- Problem: Pixelify Sans at 11 px rasterizes € as a 6 with one extra bar; "€4" read as "64" in Secondly and the shops.
- Fix in tools/make_bitmap_font.py: an OVERRIDES table of hand-set glyphs, drawn on the digits' 7-row cap height. € is now an open C (mouth right) with two bars crossing out to the left, 6 px wide (7 in bold via the same 1-px smear). Both .fnt files changed only on the € line; the atlases changed only in the € cell. Still deterministic, still from the OFL source plus a documented override.
- Price tags are sized from UI.text_width, so the wider glyph needs no layout changes. Checked in Secondly's chat and listing tag. No MCP calls. Smoke test 83/83 (glyph coverage check included).

## M1-31 — self-care: a break, and habits

- Request: walk, water, a cheap meal, calling her mother, for mood and a feeling of accomplishment; it has to reward over the longer run.
- MCP: new Pixelwright sprite spr_aa9c751c "care_sheet" (104×24), four 24×24 pictures in the three inks from tools/pixelwright/ink/care_items.py -> care_items.js (run_script): a glass of water, a sneaker, a bowl with steam, a ringing phone. Failure: the first shoe read as a doorstop (a wedge with a stripe); redrawn as a sneaker with collar, tongue, laces, toe cap and sole, cleared and redrawn in its slot. The audit's PX007 notes are the accent heel/laces sitting on the outline, kept on purpose. export_build png checked by ink/care_slice.py: 0 mismatched pixels. Manifest 112 sprites, 108 strict.
- Home in the dock now opens HOME · A BREAK during the workday (scripts/minigames/break_game.gd, data/self_care.json). Water 1 min, +1, three a day; walk 20 min, +4; cook 30 min, +3 (€3, charged once money lands); call mum 15 min, one of four outcomes weighted by mood, call streak and days since the last call (warm +6, fine +2, guilt -1 with a quiet send-off, voicemail +1). Each costs workday minutes.
- The long reward: an action done on consecutive days is a streak; 2+ days is a habit, and each habit eases the desktop drain by 6% (HABIT_EASE), up to four. Streak pips on each card, "habits kept · the drain is n% slower" in the window. A day without it breaks the streak.
- Day summary reorganised into two columns (workday | home and heap) to make room: breaks taken, habits kept.
- Smoke test 89/89 (walk costs time and lifts, once a day, water three times, the call, two days make a habit, a gap breaks it).

## M1-32 — Rungs, the job app, and a second ending

- Request: a job-hunting app on the dock beside self-care (fictional, an invented name and invented companies, no real platform copied).
- MCP: new Pixelwright sprite spr_6a106bc8 "icon_rungs" (16×16), a ladder on an ink tile with an accent top rung, drawn by run_script (tools/pixelwright/ink/icon_rungs.js); export_build png checked by ink/secondly_slice.py: 0 mismatched pixels. Replaces the dead "sheets" dock icon. Manifest 113 sprites, 109 strict.
- RUNGS · JOBS (scripts/minigames/rungs.gd, data/jobs.json): one line of other people's humblebrags on top; three openings a day, fixed for the day; apply in her own words (25 min, -1 mood, 40% interview), with the hat (5 min, 12%) or easy apply (1 min, 5%). At mood tier 0-1 her own words won't come. Answers come a day or two later, in the morning: a Rungs toast and a badge on the ladder; interview +5, rejection -2.
- Interview (30 min): two of three questions, her own answer or the polished one; own answers move the offer odds from 10% to 40% to 75%. Offer +8, no offer -3. Accepting goes to a new state NEW_JOB: a card ("she starts on Monday. the heap comes with her. it's a start.") with run numbers and "start over". The mood check never collapses a NEW_JOB run.
- Day summary: "applied elsewhere · n interviews". Debug panel: "jobs" adds an interview and an offer and opens Rungs.
- Font: Pixelify's 5 rasterizes as an S at 11 px ("35 hours" read as "38"); hand-set 5 added to the OVERRIDES table. Failure: Godot didn't reimport the .fnt because only the atlas changed; fixed by deleting the cached .fontdata and running --import.
- Failures: first layout let the buttons spill past the cards and the company line wrap into the pay; rebuilt as single clipped lines with pay top-right. The ending's rule cut the wrapped line; moved.
- Smoke test 103/103 (openings stable per day, own words cost 25 min, one application per opening, easy apply, no own words at the bottom, resolve with a fixed roll, interview scoring, offer, dock opens Rungs, accept -> NEW_JOB, no collapse there, start over).

## M1-33 — money: rent before payday, an overdraft that weighs

- Request: money as the third long-run system after self-care and jobs.
- GameState: balance starts at €260. Rent and bills (€420, -2 mood) leave on the morning of day 3 and every 7 days after; pay (€700, +4) arrives on day 5 and every 7 days after, so the first week has a stretch in the red if she shops. Each morning below zero costs an €8 fee (-1). While the balance is negative the desktop drain is +0.012/s. Past -€250 the card is declined: nothing bought, -2 mood, "card declined" over the shop (ScentVault, CartGrave) and in the break window ("toast it is" when she can't pay €3 to cook).
- Purchases subtract (GameState.buy now pays first and returns false when declined); Secondly sales add; cooking costs €3.
- The dock shows the balance left of the bell: ink on paper, paper on an accent chip when negative. A morning "Bank" toast lists rent, pay and fees ("payday in n days" when in the red), then Rungs news after it. Day summary and the new-job card show "in the account".
- No MCP calls. Smoke test 107/107 (purchase subtracts, declined past the limit, rent day plus fee, payday).

## M1-34 — the job app is called Connectinn

- Request: rename the job app to "Connectinn" (an invented parody name; no real platform's name, logo or layout used).
- RungsGame -> ConnectinnGame (scripts/minigames/connectinn.gd), dock app id "connectinn", window "CONNECTINN · JOBS", morning toast "Connectinn". The ladder sprite keeps its asset id icon_rungs. Earlier log entries keep the old name as history.
- Cards 1 px shorter and spaced 57 px so the third no longer touches the message plate. No MCP calls. Smoke test 107/107.

## M1-35 — hobbies: Projects, and the thin line

- Request: she throws herself into new hobbies; each starts as a real improvement and can tip into burnout (reading -> writing a novel, outfit videos -> a style channel and invented-brand boots, lifting -> tracking everything, making music). Her intensity is written as personality, not a diagnosis.
- MCP: new Pixelwright sprite spr_9c9eec6c "hobby_sheet" (104×24), four 24×24 pictures in the three inks from tools/pixelwright/ink/hobby_items.py -> hobby_items.js (run_script): an open book with a pen, a lace-up boot, a dumbbell, a small MIDI keyboard. First draft had a ragged page edge and muddled keys; both redrawn before the studio write. Audit: 17 findings, all deliberate (eyelets, spine, black keys, pull loop, cover edge), accepted one by one by key. export_build png checked by ink/hobby_slice.py: 0 mismatched pixels. Manifest 117 sprites, 113 strict.
- Seeding: while she has no hobby, ~30% of ReelTube's Up Next queue are seed videos ("I read 100 books this year (how)", "the only boots you'll ever need"...). Watching one, by click or autoplay, plants that hobby: +2, a Projects toast, a badge on the folder.
- The folder in the dock (dead until now) opens PROJECTS (scripts/minigames/projects.gd, data/hobbies.json). One session a day: "a little" (20 min; +3/+3/+2/0/-1 by stage) or "go deeper" (45 min; +5/+5/+6/+3/-2, one stage on). "Put it down a bit" steps back a stage for -1. Stage 2 -> 3 needs the gear (Stompwell boots €189, special editions €64, lifting shoes €95, a MIDI keyboard €129): money and the pile.
- The thin line: from stage 3 the hobby drains +0.01/s per stage, and each night has a 50% pull one stage deeper (-3 now, +2 debt, a morning line: "02:10. chapter four again."). Deeper than stage 5 is the crash: -10, the hobby is dropped for the run, its gear stays on the pile, no new hobby until tomorrow. The window shows where she's been and only the next step; the line "it stopped being fun about here" appears once she's past it.
- The long reward for restraint: kept at stage 3 or lower with a session on three days, it becomes HERS and counts as a habit (the drain 6% slower).
- Fitness's last stages show disordered tracking only as harm (negative lifts, drain); nothing rewards it and no numbers are given.
- Morning toasts now queue: bank, then last night's project, then Connectinn. Day summary: "her thing · n/5 · hers". Debug panel: "hobby" plants one and opens Projects, "deeper" moves a stage.
- Smoke test 119/119.

## M1-36 — crushes: a kind word that grows, and nothing ever happens

- Request: small kind words at work ("great", "there you go") become huge for her; office or vendor crushes that are never real; they lead into an invented forum with toxic boards and private-mode profile stalking on the job app; she works late for them.
- MCP: new Pixelwright sprite spr_343a49fc "fav_threadbare" (8×8): a paper spool wound with accent thread on an ink tile, its loose end trailing off the edge (tools/pixelwright/ink/fav_threadbare.js, run_script). export_build png checked pixel by pixel: 0 mismatches. Manifest 118 sprites, 114 strict.
- data/crushes.json: kind words, four invented people (two from Ping, one more each from Ping and Postbox; team lead, designer, engineer, client lead) with headlines and posts, her readings of them, five boards, five threads, the 18:00 lines, fade and reality lines.
- Seeding: a reply from a person (not a channel) with a kind word, matched as whole words with the longest first, has a 60% chance to stick while she has no crush. A small card in Ping or Postbox asks: "'legend.' she reads it again." with "read it again" (it starts: heat 2, +3) or "it's just a word". Afterwards each kind word from them feeds it (+1 heat, +2, "she screenshots it. for no reason.") and anything else stings (-2, "no 'legend' this time. what did she do?").
- It spreads: Connectinn shows "view their profile · private mode" (15 min, a rush that shrinks with each look today, +1 heat, +0.5 debt; posts, likes, "they liked a post at 23:14. so they were awake."). At heat 3+ a third of the self-opening tabs are Threadbare: her question as a thread, and each "more replies · 5 min" is hope (+heat), cold (-heat), toxic (-2 and a doubt, like Secondly's buyers) or a spiral ("check if they viewed your profile"). Threads lock with no answer. At heat 3+ the workday ends with PING · 18:00, "they might still write": staying costs +3 debt and ends in a thumbs-up or nothing; logging off cools it. Then the evening room either way. From heat 4 it drains (rumination).
- Nothing ever happens: no romance route, no reply that means what she hopes. Unfed for a day, it cools a step each night and fades ("she noticed she hasn't checked in two days. it feels like air."). Running hot (5+), a night can bring a piece of reality (wedding photos, "legend" to everyone, the wrong name in the stand-up): -6, a doubt, and it's over. The same person never comes back. Morning toasts: "her head".
- Debug: "crush" starts one at heat 4 and opens the forum. Day summary: "stayed late for someone".
- Failures: the forum view had no ground of its own (ink text on the dark screen); the profile button grew past the window; the headline crowded the first post. Fixed after screenshots.
- Smoke test 136/136.

## M1-37 — balancing the week

- Request: tune the numbers so the systems pull against each other over a week.
- Tool: tests/balance_sim.gd (+ .tscn), a headless simulation that drives GameState directly with ten scripted players, 300 runs × 14 days each, 1 s steps. Bots: drifter (does nothing), worker (answers everything, nothing else), shopper, carer (all self-care), maniac (goes deeper every day), steady (keeps one hobby small), limerent (feeds every crush, stays late), hunter (applies in her own words), clicker (easy apply only), balanced. `BOT=name TRACE=1` prints a day-by-day trace. Run: `godot --headless --path . res://tests/balance_sim.tscn` (~20 s). No MCP calls.
- Before: the worker sat at 99 mood all week (lifts from answering and closing tabs far outran the drain), the carer was untouchable, the maniac did better than the steady player, and hunters had an offer by day 5.
- Targets: drifter gone by day 2-3; worker declining slowly and collapsing around day 8-9; steady better than worker; maniac, shopper and limerent worse; carer clearly better but not safe; a job in her own words possible in the second week; easy apply almost never.
- Changes:
  - Every mood lift and hit that was a literal in Ping, Postbox, notifications and tab closing is now a named constant in GameState ("mood economy").
  - Base drain up (0.10 -> 0.19/s); per-day, per-tab and per-pile drain down, so a week declines instead of falling off a cliff.
  - A night restores 26, minus 0.12 per heap item (at least 4), and no morning starts above 80. The cap is what stops self-care being a fortress: good days are spent, not banked.
  - Time away from work: past 30 free minutes a day, each minute adds 0.08 to tomorrow's debt (spend_minutes, used by feeds, breaks, Connectinn, Projects, the forum).
  - Buying: tomorrow's debt per purchase 1.5 -> 3; using a thing lifts 0.75 (was 1.5); clutter drains 0.01.
  - Self-care: walk 3 -> 2, cook 3 -> 2, water 1 -> 0.5; habits ease the drain 3% each (was 6%).
  - Hobbies: deep lifts one lower, drain past the line doubled (0.02/stage), night pull 60%.
  - Jobs: interview odds own 15% / hat 4% / easy 1.2%; offer odds 5/25/50% by own answers; a rejection hurts by how much of her was in it (-2 / -1 / -0.5). Starting balance €520 so the first rent doesn't end the run on its own.
- Final run (average last day; share collapsed by day 7; share alive at day 14; share with a new job; mood on evenings 1/3/5/7):
  - drifter 2 · 100% · 0% · 0%
  - worker 9 · 0% · 0% · 0% · 69/65/65/48
  - shopper 7 · 64% · 0% · 0% · lowest balance -€229
  - carer 15 · 0% · 69% · 0% · 81/82/85/78
  - maniac 8 · 27% · 0% · 0%
  - steady 10 · 0% · 0% · 0% · 73/68/70/61
  - limerent 8 · 3% · 0% · 0%
  - hunter 8 · 0% · 0% · 38%
  - clicker 8 · 0% · 0% · 9%
  - balanced 11 · 0% · 32% · 65%
- Smoke test: three checks had the old numbers written in (deep lift ≥ 5, fixed dice rolls for interview and offer); they now read the constants. 136/136.

## M1-38 — the text vault: a week with a story, and no repeats

- Request: the same dialogues came over and over; hobbies and limerence need far more variety, and it should be exciting what comes next.
- Cause: the whole workday drew from 4 Ping threads and 3 Postbox mails in a fixed loop; crush and hobby lines were 2-6 per pool, picked with repeats. Toasts and several cards showed one clipped line, so longer lines would not have been readable anyway.
- Scheduling: GameState.pick(key, pool) draws without repeats until a pool is spent (and never the last line first after a reshuffle). Ping threads and mails carry `day`, `until` and `arc`: next_story() plays the week's story in day order, then unplayed filler, then the least recently played. Ping's contact list shows the last 8 people who wrote, not every thread.
- Office (data/ping_threads.json, data/postbox_mails.json): 4 -> 33 threads, 3 -> 19 mails. A two-week story: Jonas back and leaving, an all-hands and a restructure, an AI-assistant training made mandatory, a budget freeze, self-assessments and a review, a headcount review in which Sabine is let go and her work becomes yours, Saturdays asked for, the client hinting at a job, the team lead moving abroad. New colleagues with their own voices: Teo (IT, "there you go, you did it!"), Ruth (finance, "Excellent."), Felix (vendor, "brilliant"), Lotte (PM, "you're a star"). All invented.
- Crushes (data/crushes.json): 8 people with details (coffee, weekend, a thing on their desk), 8 posts each released by day (the private-mode profile has something new most days), their own readings and their own reality checks. A ladder of nightly thoughts by heat (noticing, orbiting, consumed, the story; 40 lines) arrives each morning as "her head". 10 fed, 10 cold, 5 ask, 12 stay, 5 leave, 8 fade, 6 reality lines; 20 kind words. Threadbare: 8 boards, 17 threads of 5 replies, each with a heat; the forum offers the darkest unread thread her heat has reached. Replies wrap to two lines; the last three stay on screen.
- Hobbies (data/hobbies.json): every stage has 3 'a little' lines, 3 'go deeper' lines and 3 nightly thoughts that lean towards the next stage; 6 seeds, 6 nights, 3 burnouts each. Two new hobbies: organizing (every new system needs boxes, and the boxes go on the heap) and trading (+€12, +€30 early; -€80, -€240 later; a night pull costs €40).
- MCP: Pixelwright sprite spr_e902f495 "hobby_sheet_2" (50×24): a label maker with accent tape, and a phone with two rising ink candles and one long falling accent candle (tools/pixelwright/ink/hobby_items_2.py -> hobby_items_2.js, run_script). The first phone drew a solid ink block with merged candles; redrawn from coordinates. Audit: 7 findings, all deliberate (the phone's solid body and bezel, the ticker pixels, the tape's cut end), accepted one by one by key. export_build png checked by ink/hobby_slice_2.py: 0 mismatched pixels. Manifest 120 sprites, 116 strict.
- UI: toasts with a long line widen to 224 px and wrap up to four lines, and stay on screen about 16 characters a second; Connectinn posts and crush cards wrap to two lines; the forum's address bar shows the board she is on.
- tools/lint_text.py: every data string uses only glyphs the bitmap font has, placeholders are known, slot lengths hold, ids are unique.
- Smoke test 147/147 (11 new checks). Balance sim unchanged within noise.

## M1-39 — her inner voice in the first person

- Request: her thoughts should be "I", not "she" ("she knows their dog's name now. she has never been told." -> "I know their dog's name now. nobody ever told me.").
- Converted 372 data lines (crushes, hobbies) with a small grammar pass (she reads -> I read, she's been -> I've been, she's not -> I'm not, her + noun -> my, her at a clause end -> me, herself -> myself), then read every line by hand and fixed what the rules got wrong ("does I?", "I actually wears", "me first thought", "I've already looking"). Lines where "she/her" is someone else stay: Dana's husband, Mara's girlfriend, Mara's mug and Lotte's cold brew (person details), her mum on the phone, Dana's status on Connectinn, and every forum stranger and colleague, who keep their own voices.
- Room and self-care narration, which said "you", now says "I" too ("The scarf from my mom.", "third glass. I am almost a person."); the resale thoughts were already first person. In code: the morning toast title "my head", the day summary ("replies in my words", "things I said yes to", "a buyer made me doubt", "my thing", "I feel ..."), the collapse and new-job cards ("I start on Monday. the heap comes with me."), the Projects and Repack lines. The tutorial stays third person: it explains the game to the player.
- Found on screen: wrapped lines are 15 px apart, not 11, so two-line Connectinn posts ran into their likes and the profile sank behind the message bar. The profile now shows the two newest posts with room for two lines and a one-line headline; forum replies, crush cards and toasts use the real line height. Personal readings wait until day 4, so they never refer to a post that doesn't exist yet.
- Smoke test 147/147. Text lint ok.

## M1-40 — the plan: the crush is how she survives, and the heap is the stage

- Request: focus the game on limerence as survival in a meaningless corporate job. She does everything to be liked; her hobbies serve the illusion that one day her crush will see her. The heap becomes the central element: props for a show nobody watches. Keep it enjoyable, never educational or wiki-like.
- Written as docs/DESIGN.md: pillars, tone rules, the core loop (the office drains, the crush warms, she performs, the reveal), the systems (props on the heap with promises and a Monday reveal as a variable reward, glimmers and the hunt, a meeting minigame with escalating daydreams, the fire and the grey gap, hobbies that mirror each crush, the office read through them), five endings, art and text budgets, milestones M1-41 to M1-48 with done criteria, and risks.
- No code or MCP calls.

## M1-41 — the stage: props on the heap

- Request: build M1-41 from docs/DESIGN.md §4.1. The heap becomes props for a show nobody watches.
- GameState: while a crush runs, anything bought (shops, hobby gear) and organizing's extra boxes become props: {item, name, for, promise, day, state}. `pile_prop` runs parallel to `pile`, so each prop on the heap is known exactly. A prop waits ("the Stompwell boots. next time Teo is in, I'm wearing them.") and is not clutter while it waits. Each morning waiting props lift her a little (+0.5 each, at most +2), and one of them sometimes gets a thought in "my head". When the crush ends, by fading or by reality, its props turn "gone": they weigh the most on the heap (DRAIN_PER_GONE_PROP 0.008 each) and sometimes get a morning line ("the parcel, on the heap, dressed for a show that closed.").
- Heap: a prop hangs a 7×10 luggage tag off its top corner: accent while its show is on, paper with two written lines once its person is gone. There is a procedural fallback if the sprite is missing.
- Repack: props come first in the tray, with their tag. The card shows the promise, or "the printouts, for Hendrik. that's over. it's still here." Each box has its own backstage line per state ("the printouts, out the door. it was for Hendrik. the room breathes."). Letting go of a prop for someone gone is the biggest lift on the heap (+4). take_from_pile removes the exact prop by uid; without a uid, plain stuff leaves before props.
- Text: data/props.json holds names, promises (per heap item, per gear hobby, organizing boxes), waiting and gone lines, cards and backstage lines, all first person. Lines avoid verb agreement with {prop} ("the boots" / "the lamp"). Lint knows {prop} {for} {promise}.
- Debug: "+pile" makes props while a crush runs; "crush" pressed again ends it.
- MCP: Pixelwright sprite spr_baa1223e "prop_tags" (16×10) drawn by tools/pixelwright/ink/prop_tags.py -> prop_tags.js (run_script). The first paper tag had a 3×2 ink blot that read as a face; redrawn as two written lines. Audit clean. export_build png sliced by ink/prop_tags_slice.py: 0 mismatched pixels. Manifest 122 sprites, 118 strict.
- On screen: tags are visible on the heap in both states. In the Repack tray, "new perfume" was cut to "new..."; card names now drop "the"/"new", and the full name is in the story line.
- Smoke test 160/160 (13 new checks). Text lint ok. Balance sim within noise (worker 9, carer 15, balanced 12).

## M1-41b — the stage, made visible

- Request (during M1-41): make it visually more complex and compelling, so the player is pulled into the loop.
- A stage light on the heap (scripts/ui/stage_light.gd): a beam from the upper left falls on the newest prop still waiting for its day. Behind the heap it clears the wall's dots to bare paper. It stops at the monitor's cast shadow, which an early version erased. In front, its edges are dotted accent lines, a rim of light sits on the lit thing, and dust drifts down the beam a pixel at a time. The light goes out when nothing is waiting.
- Tags on waiting props sway one pixel, out of step with each other. A new prop lands with a small card over it ("for Hendrik."). Each morning with something waiting, the light sweeps the heap from the left and settles on it: "today?".
- Props for someone gone wash out: shaders/prop_gone.gdshader turns every other fill pixel to paper on the art's own pixel grid and keeps the outline. They also sag 2 px. When the heap topples at the end, the light goes out.
- Pixel lock holds: whole-pixel positions and steps, palette colours only, no rotation or alpha fades.
- Found on screen: the day summary's values ran into the next column ("0 · 0 interviews", "bought, now just stuff"), and "nothing right now" was cut off. Shortened the labels and values; the right column's values start 12 px further left. A hobby that is hers now reads "mine".
- No MCP calls. Smoke test 160/160.

## M1-42 — the reveal: nothing, a crumb, rarely a blow

- Request: build M1-42 from docs/DESIGN.md §4.2. Each promise resolves days later as nothing, a crumb or a blow; crumbs leave keepsakes.
- GameState: a prop comes due 1–3 days after it is bought (`reveal_day`). Each morning, if the crush that prop was for is still on, the oldest due prop has its day:
  - **Nothing:** the prop becomes `shown`, mood −1.5. A shown prop is clutter again and weighs extra (DRAIN_PER_SHOWN_PROP 0.004).
  - **Crumb:** the prop becomes `crumb`, mood +6, heat +2, and a keepsake of them lands on the heap ("the lid off Teo's coffee", "the post-it where Teo wrote 'thx'"). A lucky prop isn't clutter.
  - **Blow:** mood −5, a doubt, heat −3.
  - Odds: crumb 25%, blow 5% +1% per heat above 5, nothing the rest.
- When a crush ends, all its props, keepsakes included, become props for someone gone (M1-41).
- Morning: the reveal comes first. The stage light sweeps to that prop and shows a beat card: "..." for nothing, a red "!" for a crumb, "oh." for a blow after the light stutters three times. The toast is titled with their first name. On a reveal morning, the waiting-prop thought stays quiet.
- Text: data/props.json adds `reveal` (80 lines: for each of 12 prop kinds, 2 nothing, 2 crumb and 1 blow, plus 10/6/4 general ones, drawn without repeats), 4 keepsakes, and cards and backstage lines for shown, crumb and keepsake ("the lid off Hendrik's coffee, in the bin. it was rubbish. it was Hendrik's rubbish.").
- Art: Pixelwright sprite spr_718c36bf "keepsakes" (68×20), drawn by tools/pixelwright/ink/keepsakes.py -> keepsakes.js (run_script). It holds the coffee lid (24×11 and 12×6), the post-it with "thx" (20×20 and 10×10) and the shown tag (paper, its string in accent down into the hole). Audit: 8 findings, all deliberate in the three-ink style (flat paper, tape and string without outline, the lid's dome lines, a scribble pixel), accepted one by one by key. export_build png sliced by ink/keepsakes_slice.py: 0 mismatched pixels. Manifest 127 sprites, 123 strict.
- Sim: new bot "performer" (feeds a crush and shops). First run: 1.4 reveals per run, 16% blows (heat runs high). Tuned: due after 1–3 days instead of 2–4, and blows rise only above heat 5 at +1% per step. Now 2.2 reveals per run: nothing 65%, crumb 25%, blow 8%, 0.6 keepsakes. The other bots are unchanged within noise.
- Found on screen: wide toasts (M1-38) never wrapped. The label had no width when it entered the tree, and its line count was read before layout, so every toast was one clipped line. The label now gets its width up front, and the toast is fitted to the real line count after layout.
- Debug: "reveal: nothing / crumb / blow" plays a reveal on the newest waiting prop now. The panel grew 18 px.
- Smoke test 175/175 (15 new checks). Text lint ok.

## M1-43 — meetings: listen, watch them, or drift off

- Request: build M1-43 from docs/DESIGN.md. Calls arrive on the clock; she can listen, watch the crush's tile, or drift off.
- Schedule (GameState.meetings_today): a stand-up at 09:30 every day; the next due arc meeting at 14:00 (all-hands d3, reorg d4, the Synergo call d4–7, the freeze d5, headcount d7, the handover d10, the kickoff d12); a filler at 11:00 on some days (sync, the Corvane call, the retro, the wellbeing session). If a crush is on, they join every call. When the clock reaches the slot, a "starting now" toast comes up and the meeting window opens.
- The window (scripts/minigames/meeting.gd): the slide deck on the left (a red band, bullets, optional diagram, the footer "HALVORSEN GROUP · INTERNAL · i/n"), a caption strip under it, and camera tiles on the right. Her own tile says "cam off". The speaker's tile has an accent ring, and everyone else shows a mute icon. Each slide runs 4.5 s.
  - **Listen:** mood −0.35 per slide. She catches the key slide.
  - **Watch <crush>:** mood +0.4 per slide, the crush's tile lights as well, and 15% of slides bring a glimmer (+3, "he laughs at my joke in this meeting...").
  - **Drift off:** the slide is veiled in dither and a "SOMEWHERE ELSE" card shows a daydream line that gets worse with heat (rungs 2/4/6/8). Mood +1.2 per slide. M1-44 replaces it with real daydreams.
  - Not listening on the key slide misses it. The end card says so ("something got decided on slide 4. I wasn't there for it. I was there. I wasn't there.").
- As discussed: a missed decision comes back 10–20 s after the call, or the next morning, as a toast from the person who owns it ("as discussed in the sync —"). It adds debt to tomorrow and costs mood.
- Text: data/meetings.json holds 7 arc decks and 4 filler decks, stand-up pools (yesterday, today, blockers, says, asks), 10 glimmers, drift lines by heat and the end lines. Text lint ok.
- Art: Pixelwright sprite spr_e3d0da09 "meeting_kit", drawn by tools/pixelwright/ink/meeting_kit.py -> meeting_kit.js (run_script). It holds the mute icon (9×10) and two slide diagrams, a chart going up and the arrows-in-a-circle (64×40 each). Audit: 16 PX007 findings, all deliberate flat fills in the three-ink style. A group accept was refused, so they were accepted one by one by key. export_build png sliced by ink/meeting_kit_slice.py: 0 mismatched pixels. Manifest 130 sprites, 126 strict.
- Found on screen: "camera off" ran out of the 64 px tile; it is now "cam off". The mute icon was drawn once, so it stayed on whoever spoke next; it now follows the speaker.
- Debug: a "meeting" button (it replaces "mute") starts the stand-up now.
- Smoke test 188/188 (13 new checks). The balance sim does not model meetings yet.

## M1-43b — balancing meetings

- Request: balance meetings before M1-44.
- The sim now plays meetings (tests/balance_sim.gd): the real decks at their real times, slide by slide in each bot's mode. The desktop doesn't run during a call, decisions she missed land 10–20 s later or the next morning, and each run prints meetings, mood per meeting, missed decisions, as-discussed, glimmers and catches. Each bot has a meeting habit: most listen, the drifter drifts, the limerent and the performer watch their crush. A new bot, "dreamer", is the worker who drifts off.
- First run: drifting won outright. The dreamer lasted as long as the worker and was happier all the way (day 7: 59 vs 49), even though she missed every decision. Drifting gave +4.6 a meeting and listening −1.3, and the debt from a missed decision mostly vanished under the morning cap. A drifting player also had no way to tell which slide mattered.
- Changes:
  - **The cue:** on the key slide, if she's away, her name may reach her ("wait. did Hendrik just say my name?"). The caption turns accent and the listen mark blinks. If she switches to listen before the slide ends, she catches it. Chance 60%, minus 4% per heat step, at least 25%.
  - Drift +1.2 → +0.5 a slide.
  - A missed decision lands at ×1.2 its mood, and every third one adds a doubt for the rest of the run ("they'll have noticed").
- After (300 runs each): worker day 9, day-7 mood 49. The dreamer (who comes back 85% of the time when she hears her name) is also day 9: a little happier early (68 vs 64 on day 3), even by day 7 (52 vs 49), missing 48% of decisions. The limerent is day 8 as before, with 10% early collapses (0% before meetings): watching the crush is where the work slips. The performer's early collapses are 67% (74% before). The other bots are unchanged within noise. Meetings take about 50 min a day.
- Text: data/meetings.json adds 5 cue lines. Lint allows {who}.
- Smoke test 190/190 (2 new checks). Text lint ok.
- Also: the web build is zipped for hosting elsewhere (build/pile-of-life-web.zip; build/ is not in git).

## M2-04 / M2-05 — text everywhere, and the heap redrawn from scratch

- Request, continuing the look rework: "text expansion pack based on all the segments", then mid-turn, once the first screenshots were up: "az itemek minőségét is kicsit javítani kellene amúgy" (the items' quality should also be improved a bit).
- **Text (M2-04).** New lines written for every segment that only had a handful or a single fixed line: 15 Ping threads, 10 Postbox mails, 4 meeting decks plus stand-up/glimmer/drift/cue additions, crush posts/readings/moments/fed/cold/fade/reality for all 8 people, 9 forum threads, hobby small/deep/muse lines for all six hobbies, props waiting/gone/reveal lines, 3 resale buyers, job openings/feed/questions/news, care and call lines (the call minigame now picks from a pool instead of one fixed line per outcome), feed clips/reels/deals/comments, and a new `data/lines.json` for the four places that had been a single hard-coded sentence: the evening card, the collapse, the new-job ending and what a heap item says when picked up in repack.
  - Two lines needed gating: crush "readings" that quote a specific dated post now carry that day and wait for it; the crush reality line about a lamp was reworded so it doesn't imply something happened between them.
  - Lint caught three real issues on the first pass (a stray placeholder name, two lines about {first} that spelled out they/them instead of using the filled pronoun) and a pile of lines over their slot's length, mostly 1-3 words long; trimmed rather than changed in meaning.
  - `tests/smoke_test.gd` gained checks for the new pools (no empty pool, evening lines fit their row, crush posts stay in day order, a post's reading waits for its day). 192 checks, 0 failed after the art pass below.
  - Balance sim rerun once (300 games × 12 bots) before the art pass; numbers match M1-43b within noise, so the new meeting and mail content didn't move the economy.
- **Art (M2-05).** The remaining painted-style holdovers on the heap and in the shops were the oldest art still in the game: cartons, books, bags, bottles, the ten double-size heap items and their small versions, the cart/care/hobby thumbnails and the four scent bottles, some of them untouched since the very first Pixelwright pass. Looked at together (`tools/paint/items.py --`, a contact sheet) they had two problems: a flat 50% checker used everywhere instead of light, and silhouettes that needed the label to be read (the "gift" and a carton looked alike; the crumpled-paper sprite read as a ball).
  - Rewrote them as one generator, `tools/paint/items.py`, on the same `Ink`/`Canvas` classes as the room and the cast: one shared light (top left), a shared `box`/`bottle`/`shopbag` helper so cartons, bottles and bags are all the same family of object instead of independent drawings, and dithering used only as the gradient at the edge of a shape, never as a flat fill.
  - First render caught two real mistakes: the bottle-cap function had its width and height swapped, so caps and stoppers vanished into a 1px sliver; and the new "crumpled mail" shape had been drawn as facets around a point, which read exactly like a football. Both were fixed: caps read their own height correctly now, and mail is a small tied bundle of envelopes with one opened and one stamped, which is also closer to what the item actually is ("a stack of paper", per its own label).
  - Two of the four sentimental items (the ex's key, the diary) had been pointed at unrelated placeholder sprites (the crumpled paper, a plain book) since they were written in the text pass above; gave them their own art, `pile_key`/`pile_diary`, and re-pointed the data.
  - `pile_base_0..3` (the heap's base layer at the four pile stages) is now built by placing the finished item sprites themselves (cartons, books, bags, the plush, a bottle) into a shared black mass, instead of being drawn separately from the things it's supposed to be made of.
  - Pipeline: 171 sprites, 167 strict on the 32-colour palette, 4 quarantined (off-style, not loaded; unchanged from before). `tools/make_manifest.py` now marks every `pile_`/`prop_`/`cart_`/`care_`/`hobby_`/`scent_` sprite as painted from `items.py` instead of listing each one by hand.
  - Checked live in the game, not just on the contact sheet: the repack screen, the resale listing, a full heap mid-meeting, the collapse and the tutorial card, across the calm, strained and critical ink sets.

## M3-01 — the whole window, a dark room, a start screen

- Request: "izgalmasabb kinézetet, és teljes desktopos méretet szeretnék és jópofa startképernyőt" (a more exciting look, full desktop size, a fun start screen).
- **Full window.** `main.gd` picks the largest whole-number scale at which everything above the desk still fits (640x302 game pixels) and makes the viewport as big as the window at that scale. The 640x360 core keeps its layout; what is left over shows more of the room. Pixels stay square and equal: no fractional scaling above 640x302. At 1920x1080, 1920x950 and 1920x911 that is x3. The debug button now shows in debug builds only; players use F1. F11 toggles full screen.
- **The room** (tools/paint/room.py) is now 1280x720 around the core and dark at any hour, lit by the monitor. New: a door ajar, a mirror, a shelf of binders, drawers, a coat on a hook, towers of deliveries. Moving: a train across the window, a lit window opposite, a wall clock on game time, and her reflection, which sometimes looks at the player, for longer on bad days. Plants got a one-pixel rim (tools/paint/plants.py), or black leaves vanish on a black wall.
- **Start screen** (scripts/ui/title.gd, tools/paint/title.py): a red poster, the title as parcels that drop in one by one, her face out of the heap. Her eyes follow the cursor or whatever is falling, she blinks, clicks drop things, "not today" is refused in varying words, colleagues ping. Logging in buries the screen under the heap.
- Found while testing: the "full screen" label was wider than its button; the ping bubble's timer outlived the bubble; Godot's `size_changed` did not fire when the window was resized in the browser and left black bars, so the window size is now compared every frame. The engine's KEEP aspect then lost a pixel to float rounding at some sizes (1920x940) and dropped from x3 to x2; the aspect is now IGNORE, which is safe because `_fit()` already chose a matching size.
- `tests/shots.tscn` is a dev tool: the real game in a window of any size, scripted, saved as PNG.

## M3-04 — the company phone

- Request: "a mobilos méretezéshez ugorjon cégessmobil-kijelzővé össze a screen" (for mobile sizes the screen should fold into a company phone's display).
- Pixelwright: asset "phone" (spr_96dd6065, v200, 292x430, run_script): case, speaker, asset sticker, a chipped corner. Fallback: a flat bezel.
- A window taller than 1.15x its width gets the phone. Every app has its own layout; the change waits until nothing is open or asking.
- Fixed after screenshots: the plant pot stood in front of the clock; "log off" grew over the icons (built outside the tree, the theme makes it taller); tutorial cards and a perfume name overran; a toast freed too early raised an error.
- New smoke checks open every window at phone size and list any text or button outside it.

## M3-05 — feed, hobbies, breaks, phone icons

- Request: every drawing redrawn, more elaborate but not overly so.
- Pixelwright (run_script): "feed people" (spr_cf4e0aeb, v203, v205), "feed scenes" (spr_f44e34e9, v204), "close things" (spr_839af5a1, v207).
- First pass of the people was wrong in three places: two smiles read as clowns, the plait as a ladder, the stubble as scratches. Repaired in v205.
- Break and hobby pictures were 24 px shown at x2 and x3. They are now drawn at 72 px. Phone icons are drawn at 32 px, not doubled.
- An empty sheet "feed" (spr_9de999d7) and a rejected set of plants stay in the studio project, unused.

## M1-49 — Yesly

- Request: an agent bought with money that does the work, approves everything, applies and interviews, and leads to different ends: total hoarding, live stalking, or influencer beside a full-time job she can't name.
- Rules in game_state.gd (AGENT_*), text in data/agent.json, window agent_game.gd, card agent_ending.gd.
- Pixelwright: "agent endings" (spr_d6c707e4, v209). The studio stopped answering for some minutes: run_script, render_preview and asset_get each timed out after 60 s. The drawing had landed; checked with a preview before exporting, not run twice. The card falls back to screentone without the pictures.
- Balance, 300 runs each: with the agent hired on day 1 and all free time spent, a run ends on day 6 (shop, film and mixed 100%, live 93% with 3% early collapse). The other bots did not change.
- Smoke test 243/243, text lint ok. Web build checked in Chromium at 390x844 (x3, touch), turned to landscape, and at 1440x790.

## M3-06 — the small drawings

- Request: "Maradék apró rajzok" (the remaining small drawings).
- Pixelwright (run_script): "skies" (spr_ce24fff3, v213), "bottles" (spr_56594eb4, v214, v217, v218), "small things" (spr_59dee5bd, v215, v216).
- **Skies:** one street, six times of day, composed for the panes the window leaves open. The slab keeps the 4x11 window grid the game's walking light uses.
- **Bottles:** they were 16x28, shown at x2 and x3. They are now drawn at all three sizes; `UI.sprite` picks `id_x2` or `id_x3` when it exists.
- **Small things:** 12 icons, speakers, the hat, 5 favicons, 3 tags, 6 cart goods, 6 hobby thumbnails, the muted microphone, two slides.
- Failures: the first ClipTok favicon was a music note, too close to a real app, replaced by a clapperboard. The sixth large bottle fell one pixel outside the sheet and was skipped. One script stopped on a null colour and drew nothing; fixed and run again.
- Left as they were: the plants (kept on request), the title letters, the window frames, the 1x heap items that only serve as a fallback, and five old maze sprites nothing uses.
- Smoke test 243/243, 266 sprites valid.

## M1-45 — mirror hobbies and the audience

- Request: "Build M1-45". No new art; code and text only.
- **Mirror:** each of the eight people has a hobby the feed plants while she's fixed on them, with their own videos and first lines.
- **Audience:** a hobby she already has, unless it is hers, turns towards the crush too. Sessions lift 1 more, going deeper feeds the crush, and passing the thin line makes a prop to show them (chapter one, the ring light, the shaker, the EP's cover, the desk plan, the printed chart).
- **After:** kept small three days it becomes hers (+6, its things stop weighing); left alone two days it collapses (-5); a new crush takes it over.
- Failures: two lines tripped the pronoun lint and were reworded. The name tag in Projects was cut off at the top and moved down a pixel. The screenshot tool passed "true"/"false" as text; fixed.
- Balance, median last day: new bots mirror_small 9, mirror_deep 8 (45% collapse early). No other bot has both a hobby and a crush, so the rules don't touch them.
- Smoke test 264 checks, text lint ok.

## M1-46 — the fire and the grey days

- Request: "Build M1-46". No new art: the grey is a tone set (accent and second colour replaced), so every drawing follows.
- **Fire:** `fire_mult()` multiplies the whole drain and what listening in meetings costs. Kept, it eases; from heat 8 it burns, costs sleep and brings reality sooner; with nobody it slowly gets colder.
- **Grey days:** after a crush the room loses its accent for up to three days, with morning lines by day. The colour returns by itself, or at once with a new kind word (95% stick).
- **Chain:** every name of the run is kept and listed on the collapse card ("it was Teo. then Ruth. then Mara.").
- New bots: starved, tender, bonfire, spender. Median last day: tender 15 (98% alive at day 14), limerent 8, bonfire 7 (it also drifts through meetings and goes deep in a hobby), starved 7, performer 7 (99% in the red).
- Side effect: every bot that refuses crushes and has no habits ends one or two days sooner than before (worker 9 to 7, steady 11 to 8, carer 15 to 13).
- Failures on the way: a doubled drain on grey days ended the hungry bots at day 6; the cold broke two agent endings (99% collapse), so it doesn't count while the agent works. Two lines called things red in a room that is blue when she's calm; reworded.
- Smoke test 273 checks, text lint ok.

## M1-47 — the office through her eyes

- Request: "Build M1-47". No new art.
- **Her reading:** 153 lines in data/eyes.json for 19 threads and 11 mails, four or five people each plus one for anyone else; whoever writes the thread always has their own.
- **The wrong yes:** eight threads and mails where agreeing is easier because they might be there.
- **The hunt:** a detour on the break screen, with places, hits and misses per person. Keepsakes can come of it.
- **Glimmers by themselves:** one small thing a day at most, as a toast.
- Failures: six lines tripped the pronoun lint and were reworded, two more were rewritten for rhythm; three buttons sat too close to their neighbours.
- Balance: no bot's median last day moved by more than one. The feeding bots now also hunt once a day.
- Smoke test 283 checks, text lint ok.
