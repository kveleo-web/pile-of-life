class_name Juice
## Feedback for good choices (M1-25): a bright chime, a burst of three-ink sparks and a short
## word, all on the pixel grid. Letting go of the people's things (his plush, his mother's
## swan, her mother's scarf) gets none of that: a low tone and one dot that slowly fades.


## A win at `pos` (in `parent`'s space). `big` for the best outcomes: more sparks, a word.
static func win(parent: Node, pos: Vector2, word: String = "", big: bool = false) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	Sfx.play("win", 1.0 if not big else 1.12)
	var n := 10 if big else 6
	for i in n:
		var s := Spark.new()
		s.position = pos.floor()
		s.accent = i % 2 == 0
		parent.add_child(s)
		var a := TAU * float(i) / n + 0.3
		var r := (40.0 if big else 26.0) + 6.0 * (i % 3)
		s.fly(Vector2(cos(a), sin(a) * 0.7) * r, 0.45 if not big else 0.6)
	if word != "":
		var l := UI.text(parent, word, pos + Vector2(-UI.text_width(word, Assets.BODY_SIZE, true) / 2.0, 6), "alert_red", 0, false, true)
		l.z_index = 5
		var t := l.create_tween()
		t.tween_property(l, "position:y", l.position.y - 10, 0.7)
		t.parallel().tween_property(l, "modulate:a", 0.0, 0.7).set_delay(0.3)
		t.tween_callback(l.queue_free)


## Letting go of someone's thing: no fanfare.
static func quiet(parent: Node, pos: Vector2) -> void:
	if parent == null or not parent.is_inside_tree():
		return
	Sfx.play("let_go")
	var s := Spark.new()
	s.position = pos.floor()
	s.single = true
	parent.add_child(s)
	var t := s.create_tween()
	t.tween_property(s, "modulate:a", 0.0, 1.6)
	t.tween_callback(s.queue_free)


## One pixel spark: a plus of paper or accent in an ink outline, or a lone paper dot.
class Spark extends Control:
	var accent := false
	var single := false
	var _p := Vector2.ZERO

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		z_index = 5

	func fly(to: Vector2, secs: float) -> void:
		var t := create_tween()
		t.tween_method(func(v: Vector2):
			_p = v.floor()
			queue_redraw(), Vector2.ZERO, to, secs).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
		t.parallel().tween_property(self, "modulate:a", 0.0, secs * 0.5).set_delay(secs * 0.5)
		t.tween_callback(queue_free)

	func _draw() -> void:
		var ink := Assets.col("ink")
		if single:
			draw_rect(Rect2(_p - Vector2.ONE, Vector2(3, 3)), ink)
			draw_rect(Rect2(_p, Vector2.ONE), Assets.col("dusk"))
			return
		# a 9x9 four-point star: ink outline, accent or paper arms, a paper heart
		var c := Assets.col("alert_red" if accent else "dusk")
		draw_rect(Rect2(_p + Vector2(-4, -1), Vector2(9, 3)), ink)
		draw_rect(Rect2(_p + Vector2(-1, -4), Vector2(3, 9)), ink)
		draw_rect(Rect2(_p + Vector2(-2, -2), Vector2(5, 5)), ink)
		draw_rect(Rect2(_p + Vector2(-3, 0), Vector2(7, 1)), c)
		draw_rect(Rect2(_p + Vector2(0, -3), Vector2(1, 7)), c)
		draw_rect(Rect2(_p + Vector2(-1, -1), Vector2(3, 3)), c)
		draw_rect(Rect2(_p, Vector2.ONE), Assets.col("dusk") if accent else Assets.col("alert_red"))
