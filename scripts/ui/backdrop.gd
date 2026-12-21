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
	if Assets.entries.has("desk_monitor_back"):
		# Pixelwright (M1-14): desk, stand and monitor body as one back-layer sprite, same geometry
		# as the IsoArt boxes below, which stay as the fallback
		draw_texture(Assets.tex("desk_monitor_back"), Vector2.ZERO)
		return
	IsoArt.outlined(self, DESK_FRONT, 0, DESK_DEPTH, "mood_7_rot", "wood", "mood_7_rot")
	IsoArt.lip(self, DESK_FRONT, 0, "skin_mid")
	# wood grain: a few long 1-px streaks on the top face, following the 2:1 depth rows
	for g in [[5, 40, 120], [9, 210, 160], [14, 90, 70], [17, 420, 140], [12, 560, 60]]:
		draw_rect(Rect2(g[1] + 2 * g[0], DESK_FRONT.position.y - g[0], g[2], 1), Assets.col("mood_7_rot"))
	# monitor stand, back to front: the foot lies on the desk; the neck stands on the foot's top
	# face 3 depth steps in (row 330), and its top meets the body's underside behind the chin
	var cx := int(Monitor.POS.x + Monitor.SIZE.x / 2.0)
	var foot := Rect2i(cx - 56, 333, 104, 4)
	IsoArt.outlined(self, foot, 0, 9, "dusk", "mauve_dark", "shadow")
	IsoArt.lip(self, foot, 0, "mauve")
	var neck := Rect2i(cx - 18, 312, 30, 22)    # front face rows 309..330 once pushed back 3 steps
	IsoArt.outlined(self, neck, 3, 4, "dusk", "mauve_dark", "shadow")
	draw_rect(Rect2(neck.position.x + 6, 316, 2, 14), Assets.col("mauve_dark"))    # lit edge
	draw_rect(Rect2(neck.position.x + 6, 316, neck.size.x, 2), Assets.col("ink"))  # hinge shadow under the chin
	draw_rect(Rect2(neck.position.x + 5, 330, neck.size.x + 2, 1), Assets.col("void"))  # contact line on the foot
