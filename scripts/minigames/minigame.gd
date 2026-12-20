class_name Minigame
extends Control
## Base for an app window that interrupts the desktop. Effects (mood, pile) are applied as they
## happen, so the mood frame reacts live; `finished` only says the window is done.

signal finished

const W := 444.0
const H := 258.0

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
	bar.position = Vector2(2, 2)
	bar.size = Vector2(W - 4, 12)
	add_child(bar)
	_title = UI.text(self, title, Vector2(6, 3), "white", 0, true)
	body = Control.new()
	body.position = Vector2(2, 14)
	body.size = Vector2(W - 4, H - 16)
	add_child(body)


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
