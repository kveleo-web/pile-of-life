class_name Backdrop
extends Control
## The room behind the monitor: a flat dark wall, a wooden desk, the monitor stand.
## Pixel lock (M1-10): flat palette rectangles on the 640x360 grid. No gradients, no glow,
## no noise, no stamps. Mood lives only on the bezel frame (mood_border.gdshader).

const DESK_Y := 336.0       # desk top edge; the heap and stand stand on it


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	_rect(Rect2(0, 0, 640, DESK_Y), "screen_deep")             # wall
	_rect(Rect2(0, DESK_Y - 2, 640, 2), "void")                # skirting shadow
	_rect(Rect2(0, DESK_Y, 640, 9), "wood")                    # desk top
	_rect(Rect2(0, DESK_Y, 640, 1), "skin_mid")                # lit back edge
	_rect(Rect2(0, DESK_Y + 9, 640, 1), "peach")               # lit front edge
	_rect(Rect2(0, DESK_Y + 10, 640, 14), "mood_7_rot")        # desk front face (darkest brown)
	# monitor stand: neck + foot, flat graphite with a 1-px top light
	var cx := floorf(Monitor.POS.x + Monitor.SIZE.x / 2.0)
	var neck_y := Monitor.POS.y + Monitor.SIZE.y
	_rect(Rect2(cx - 14, neck_y, 28, DESK_Y - neck_y + 2), "shadow")
	_rect(Rect2(cx - 14, neck_y, 2, DESK_Y - neck_y + 2), "dusk")
	_rect(Rect2(cx - 58, DESK_Y + 1, 116, 5), "dusk")
	_rect(Rect2(cx - 58, DESK_Y + 1, 116, 1), "mauve_dark")
	_rect(Rect2(cx - 60, DESK_Y + 6, 120, 1), "mood_7_rot")    # contact shadow


func _rect(r: Rect2, colour: String) -> void:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.color = Assets.col(colour)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)
