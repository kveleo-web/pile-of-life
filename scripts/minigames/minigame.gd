class_name Minigame
extends Control
## Base for an app window that interrupts the desktop. Effects (mood, pile) are applied as they
## happen, so the mood frame reacts live; `finished` only says the window is done.

signal finished

const W := 444.0
const H := 254.0   # 278 screen - 24 dock

var body: Control
var _title: Label
var _done := false


func build_frame(title: String) -> void:
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var frame := Assets.nine_rect("ui_window")
	frame.size = size
	add_child(frame)
	var bar := Assets.nine_rect("ui_titlebar")
	bar.position = Vector2(1, 1)
	bar.size = Vector2(W - 2, 14)
	add_child(bar)
	var icon := AppIcon.make(_app_kind(title), 9.0)
	icon.position = Vector2(6, 3)
	add_child(icon)
	_title = UI.text(self, title, Vector2(19, 3), "lilac_light", 0, true)
	for i in 3:   # window controls, quiet
		var dot := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Assets.col("mauve_dark")
		sb.set_corner_radius_all(2)
		sb.anti_aliasing = false
		dot.add_theme_stylebox_override("panel", sb)
		dot.position = Vector2(W - 34 + i * 10, 5)
		dot.size = Vector2(6, 6)
		dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dot)
	body = Control.new()
	body.position = Vector2(2, 16)
	body.size = Vector2(W - 4, H - 18)
	add_child(body)


func _app_kind(title: String) -> String:
	var t := title.to_lower()
	for k in ["postbox", "ping"]:
		if t.begins_with(k):
			return k
	return "home"


func set_title(t: String) -> void:
	_title.text = t


func finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


## Mood tier read at the moment of the choice, not at window open.
func tier() -> int:
	return GameState.tier
