class_name Minigame
extends Control
## Base for an app window that interrupts the desktop. Effects (mood, pile) are applied as they
## happen, so the mood frame reacts live; `finished` only says the window is done.

signal finished

const W := 444.0
const H := 254.0   # 278 screen - 24 dock

var body: Control
var _title: Label
var _icon: Control
var _cut: ColorRect
var _done := false


func build_frame(title: String) -> void:
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var frame := Assets.nine_rect("ui_window")
	frame.size = size
	add_child(frame)
	# retro-OS title bar (M1-19): ink pinstripes across, a close box on the left, and the app icon
	# and title centred on a paper cut-out that interrupts the stripes
	var bar := Assets.nine_rect("ui_titlebar")
	bar.position = Vector2(1, 1)
	bar.size = Vector2(W - 4, 14)
	add_child(bar)
	UI.rect(self, Vector2(5, 2), Vector2(13, 12), "dusk")
	var box := Panel.new()
	var bs := UI.flat("dusk", 0, "ink")
	bs.set_corner_radius_all(0)
	box.add_theme_stylebox_override("panel", bs)
	box.position = Vector2(7, 4)
	box.size = Vector2(9, 9)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_cut = UI.rect(self, Vector2.ZERO, Vector2(0, 12), "dusk")
	_icon = AppIcon.make(_app_kind(title), 9.0)
	add_child(_icon)
	_title = UI.text(self, title, Vector2.ZERO, "lilac_light", 0, true)
	_layout_title()
	body = Control.new()
	body.position = Vector2(2, 16)
	body.size = Vector2(W - 6, H - 20)   # inside the frame and its 2-px drop shadow
	add_child(body)


func _app_kind(title: String) -> String:
	var t := title.to_lower()
	for k in ["postbox", "ping", "secondly", "connectinn", "projects"]:
		if t.begins_with(k):
			return k
	return "home"


func set_title(t: String) -> void:
	_title.text = t
	_layout_title()


func _layout_title() -> void:
	var tw := Assets.font_label.get_string_size(_title.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, Assets.LABEL_SIZE).x
	var w := 12.0 + ceilf(tw)
	var x := floorf((W - 2.0 - w) / 2.0)
	_cut.position = Vector2(x - 5, 2)
	_cut.size = Vector2(w + 10, 12)
	_icon.position = Vector2(x, 3)
	_title.position = Vector2(x + 13, 3)


func finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


## Mood tier read at the moment of the choice, not at window open.
func tier() -> int:
	return GameState.tier
