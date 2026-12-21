# Pixelwright sheets (project prj_568b5225dba5f03a)

Hand-placed sprites are drawn with `pixels_write` into one studio sheet per group, read back with
`pixels_read`, and sliced by slot into `assets/raw/pixelwright/<id>.txt`. The layouts were drafted
as text rows in `drafts/` (studio palette tokens, previewed in the game palette) before writing;
the studio sheet is the source, the drafts are the record.

| sheet | asset | sprites (x, y, w, h) |
|---|---|---|
| dock_icons 152×16 | spr_db9326b3 | icon_postbox 0, icon_ping 18, icon_files 36, icon_sheets 54, icon_home 72, icon_start 90, icon_alert 108 (16×16); icon_speaker_on 126, icon_speaker_off 140 (12×12) |
| maze_sprites 240×16 | spr_9e5505ac | see `drafts/maze.py` order, 2 px apart: pile_tab … pile_decor (1× maze items), fav_* (8×8), lab_player, lab_bin, lab_trash (12×12) |
| pile_items_lg 300×32 | spr_8f13f6bd | `pile_items_lg.js` slots; bear and swan redrawn by `pixels_write` (v55, v57) |
| monitor_bezel 464×306 | spr_7deedacd | whole sprite → `monitor_front`; `bezel.js` (run_script), raw from export_build png |

The studio's write keys are case-insensitive, so `drafts/pal.py` sends uppercase design letters
as symbols (`A`→`$`, `I`→`%`, …).
