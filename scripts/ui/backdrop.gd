class_name Backdrop
extends Control
## The room behind the monitor: a flat dark wall and a semi-isometric desk with the monitor stand.
## Pixel lock (M1-10) plus 2:1 iso (M1-11): flat palette faces on the 640x360 grid, no gradients,
## glow, noise or stamps. Mood lives only on the bezel frame (mood_border.gdshader).

const DESK_FRONT := Rect2i(0, 338, 700, 12)   # front face of the desk top; runs off the right edge
const DESK_DEPTH := 22                        # top surface rows 316..337, back edge meets the wall
const DESK_Y := 316.0                         # back edge of the desk surface


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Assets.col("screen_deep"))     # wall
	draw_rect(Rect2(0, DESK_Y, 640, 44), Assets.col("void"))         # floor shadow beyond the desk end
	IsoArt.outlined(self, DESK_FRONT, 0, DESK_DEPTH, "mood_7_rot", "wood", "mood_7_rot")
	IsoArt.lip(self, DESK_FRONT, 0, "skin_mid")
	# wood grain: a few long 1-px streaks on the top face, following the 2:1 depth rows
	for g in [[5, 40, 120], [9, 210, 160], [14, 90, 70], [17, 420, 140], [12, 560, 60]]:
		draw_rect(Rect2(g[1] + 2 * g[0], DESK_FRONT.position.y - g[0], g[2], 1), Assets.col("mood_7_rot"))
	# monitor stand: neck behind the panel, foot on the desk surface
	var cx := int(Monitor.POS.x + Monitor.SIZE.x / 2.0)
	IsoArt.outlined(self, Rect2i(cx - 12, 312, 24, 22), 3, 5, "dusk", "mauve_dark", "shadow")
	draw_rect(Rect2(cx - 6, 316, 2, 14), Assets.col("mauve_dark"))      # lit edge on the neck
	IsoArt.outlined(self, Rect2i(cx - 56, 333, 104, 4), 0, 9, "dusk", "mauve_dark", "shadow")
	IsoArt.lip(self, Rect2i(cx - 56, 333, 104, 4), 0, "mauve")
