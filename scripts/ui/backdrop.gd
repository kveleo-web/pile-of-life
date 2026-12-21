class_name Backdrop
extends Control
## The room behind the monitor (M2-01): a wall, a window on the city, the desk. The window keeps
## the time of day and, on the worse days, rains. The heap grows up in front of it.

const DESK_FRONT := Rect2i(0, 338, 700, 12)   # front face of the desk top; runs off the right edge
const DESK_DEPTH := 22                        # top surface rows 316..337, back edge meets the wall
const DESK_Y := 316.0                         # back edge of the desk surface
const WINDOW := Rect2(504, 24, 120, 126)
const RAIN_STEP := 0.09

var sky := "morning"
var _drops: Array[Vector2i] = []
var _t := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	_rng.seed = 24
	for i in 34:
		_drops.append(Vector2i(_rng.randi_range(0, 119), _rng.randi_range(0, 125)))


## What the window shows at a minute of the day; rain while she's low and it's still light.
static func sky_for(minutes: float, evening: bool, low: bool) -> String:
	if evening:
		return "night"
	if minutes >= 1035.0:
		return "dusk"
	if low:
		return "rain"
	if minutes >= 930.0:
		return "gold"
	return "morning" if minutes < 630.0 else "day"


func update(minutes: float, evening: bool, low: bool, delta: float) -> void:
	var want := sky_for(minutes, evening, low)
	if want != sky:
		sky = want
		queue_redraw()
	if sky == "rain":
		_t += delta
		if _t >= RAIN_STEP:
			_t = 0.0
			for i in _drops.size():
				var d := _drops[i] + Vector2i(-1, 7 + i % 3)
				_drops[i] = Vector2i(posmod(d.x, 120), d.y % 126)
			queue_redraw()


func _draw_window() -> void:
	if not Assets.entries.has("sky_" + sky):
		draw_rect(WINDOW, Assets.raw("screen_light"))
		return
	draw_texture(Assets.tex("sky_" + sky), WINDOW.position)
	if sky == "rain":
		var c := Assets.raw("screen_glare")
		for i in _drops.size():
			var h := mini(3 + i % 3, 126 - _drops[i].y)
			draw_rect(Rect2(WINDOW.position + Vector2(_drops[i]), Vector2(1, h)), c)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Assets.col("screen_deep"))     # wall
	draw_rect(Rect2(0, DESK_Y, 640, 44), Assets.col("void"))         # floor shadow beyond the desk end
	if Assets.entries.has("desk_monitor_back"):
		# the painted room is one sprite with holes for the panes; the IsoArt boxes below stay as
		# the fallback
		_draw_window()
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
