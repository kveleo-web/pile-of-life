class_name StageLight
extends Control
## The stage light on the heap (M1-41b). A beam from the upper left falls on the prop still
## waiting for its day: behind the heap it clears the wall to bare paper; in front, its edges are
## dotted accent lines and dust drifts down through it a pixel at a time. Two nodes share one
## beam: `front` false sits behind the heap's things, true in front of them. Whole pixels only.

const WALL_X := 26        # left of this, the heap's space is the monitor's cast shadow
var front := false
var target := Rect2()     # the lit prop, in the heap's space
var cx := 0.0             # where the beam lands now (moves during a sweep)
var motes: Array[Vector2i] = []
var _rng := RandomNumberGenerator.new()


func _init(is_front: bool = false) -> void:
	front = is_front
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_rng.seed = 41
	visible = false


## Row y of the beam: [left, right], or [] above the top.
func row(y: int) -> Array:
	var by := maxf(8.0, target.end.y)
	var t := clampf(y / by, 0.0, 1.0)
	var ax := clampf(cx - 40.0, 3.0, size.x - 3.0)
	var c := lerpf(ax, cx, t)
	var hw := lerpf(2.0, target.size.x / 2.0 + 5.0, t)
	return [int(floorf(c - hw)), int(floorf(c + hw))]


func step_motes() -> void:
	var by := int(target.end.y)
	if motes.size() < 7:
		motes.append(Vector2i(_rng.randi_range(-3, 3), _rng.randi_range(0, by)))
	for i in motes.size():
		var m := motes[i]
		m.y += 1
		if m.y > by - 2:
			m = Vector2i(_rng.randi_range(-3, 3), _rng.randi_range(0, 12))
		motes[i] = m
	queue_redraw()


func _draw() -> void:
	if target.size == Vector2.ZERO:
		return
	var lamp := Assets.raw("skin_light")
	var accent := Assets.raw("alert_red")
	var by := int(target.end.y) - 2
	for y in by:
		var r := row(y)
		if not front:
			var x0: int = maxi(int(r[0]), WALL_X)   # the monitor's shadow stays; only the wall lights up
			if int(r[1]) >= x0:
				if y > 164:   # below the window the wall is cleared to bare paper
					draw_rect(Rect2(x0, y, int(r[1]) - x0 + 1, 1), lamp)
					continue
				for x in range(x0 + (x0 + y) % 2, int(r[1]) + 1, 2):
					draw_rect(Rect2(x, y, 1, 1), lamp)
		elif y % 2 == 0:
			draw_rect(Rect2(r[0], y, 1, 1), accent)
			draw_rect(Rect2(r[1], y, 1, 1), accent)
	if front:   # a rim of light on the lit thing
		for x in range(int(target.position.x) + 1, int(target.end.x) - 1, 2):
			draw_rect(Rect2(x, int(target.position.y) - 2, 1, 1), accent)
		for m in motes:
			var r := row(m.y)
			var mid: int = (int(r[0]) + int(r[1])) / 2
			var half: int = maxi(1, (int(r[1]) - int(r[0])) / 2 - 1)
			draw_rect(Rect2(clampi(mid + m.x * half / 3, int(r[0]) + 1, int(r[1]) - 1), m.y, 1, 1), accent)
