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
# the bigger room (M3-01): the core 640x360 is the middle of a 1280x720 drawing
const ROOM_AT := Vector2(-320, -180)
const MIRROR_AT := Vector2(-147, 23)
const CLOCK_AT := Vector2(564, -44)
const TRAIN_EVERY := 22.0
const TRAIN_W := 96
var _train := 8.0          # seconds until the next train, then its run across
var _train_x := 999
var _look := 0             # the mirror: 0 she's at the screen, 1 she's looking at you
var _look_t := 9.0
var _minute := 0
var _lit := 0              # which window across the street has someone in it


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
	_live(minutes, low, delta)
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


## The small things that move without her: a train, a light across the street, the clock, the mirror.
func _live(minutes: float, low: bool, delta: float) -> void:
	var dirty := false
	if int(minutes) != _minute:
		_minute = int(minutes)
		dirty = true
		if _minute % 7 == 0:
			_lit = _rng.randi_range(0, 43)
	_train -= delta
	if _train <= 0.0:
		var x := int(-TRAIN_W + -_train * 70.0)
		if x != _train_x:
			_train_x = x
			dirty = true
		if x > 120:
			_train = TRAIN_EVERY + _rng.randf_range(0.0, 14.0)
			_train_x = 999
	_look_t -= delta
	if _look_t <= 0.0:   # now and then she looks up. on bad days she forgets to look back
		_look = 1 - _look
		_look_t = (_rng.randf_range(2.5, 6.0) if low else 0.5) if _look == 1 else _rng.randf_range(5.0, 11.0) * (0.5 if low else 3.0)
		dirty = true
	if dirty:
		queue_redraw()


func _draw_train() -> void:
	var o := WINDOW.position + Vector2(0, 104)
	draw_rect(Rect2(o + Vector2(0, 10), Vector2(120, 3)), Assets.raw("ink"))
	draw_rect(Rect2(o + Vector2(0, 11), Vector2(120, 1)), Assets.raw("white"))
	for i in 5:
		draw_rect(Rect2(o + Vector2(8 + i * 26, 13), Vector2(3, 9)), Assets.raw("ink"))
	if _lit < 44:   # the white slab's grid of windows
		draw_rect(Rect2(WINDOW.position + Vector2(94 + (_lit % 4) * 7, 44 + int(_lit / 4) * 7), Vector2(4, 4)), Assets.raw("alert_red"))
	if _train_x > 120:
		return
	for x in range(maxi(0, _train_x), mini(120, _train_x + TRAIN_W)):   # cut to the pane, column by column
		var k := x - _train_x
		draw_rect(Rect2(o + Vector2(x, 0), Vector2(1, 10)), Assets.raw("ink" if k % 32 < 31 else "white"))
		if k % 32 < 31 and k % 8 in [2, 3, 4, 5, 6]:
			draw_rect(Rect2(o + Vector2(x, 2), Vector2(1, 4)), Assets.raw("white"))
		draw_rect(Rect2(o + Vector2(x, 8), Vector2(1, 1)), Assets.raw("alert_red"))


func _draw_clock() -> void:
	for y in range(-17, 18):   # a round clock, in rows
		var w := int(sqrt(17.5 * 17.5 - y * y))
		draw_rect(Rect2(CLOCK_AT + Vector2(-w, y), Vector2(w * 2 + 1, 1)), Assets.raw("dusk"))
		if absi(y) < 16:
			var v := int(sqrt(15.5 * 15.5 - y * y))
			draw_rect(Rect2(CLOCK_AT + Vector2(-v, y), Vector2(v * 2 + 1, 1)), Assets.raw("white"))
	for i in 12:
		draw_rect(Rect2((CLOCK_AT + Vector2.from_angle(i * TAU / 12.0) * 12.5).round(), Vector2.ONE * (2 if i % 3 == 0 else 1)), Assets.raw("ink"))
	_hand(TAU * _minute / 720.0, 7, "ink")
	_hand(TAU * (_minute % 60) / 60.0, 11, "alert_red")


func _hand(a: float, n: int, colour: String) -> void:
	for i in n + 1:
		draw_rect(Rect2((CLOCK_AT + Vector2(sin(a), -cos(a)) * i).round(), Vector2.ONE), Assets.raw(colour))


func _draw_window() -> void:
	if not Assets.entries.has("sky_" + sky):
		draw_rect(WINDOW, Assets.raw("screen_light"))
		return
	draw_texture(Assets.tex("sky_" + sky), WINDOW.position)
	if sky == "rain":
		var c := Assets.raw("white")
		for i in _drops.size():
			var h := mini(3 + i % 3, 126 - _drops[i].y)
			draw_rect(Rect2(WINDOW.position + Vector2(_drops[i]), Vector2(1, h)), c)


func _draw() -> void:
	draw_rect(Rect2(-2000, -2000, 4640, 4360), Assets.raw("ink"))     # wall and floor, however big the window is
	if Assets.entries.has("desk_monitor_back"):
		# the painted room is one sprite with holes for the panes; the IsoArt boxes below stay as
		# the fallback
		_draw_window()
		_draw_train()
		draw_texture(Assets.tex("desk_monitor_back"), ROOM_AT)
		if Assets.entries.has("mirror_0"):
			draw_texture(Assets.tex("mirror_%d" % _look), MIRROR_AT)
		_draw_clock()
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
