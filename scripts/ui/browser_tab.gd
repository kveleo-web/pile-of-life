class_name BrowserTab
extends Control
## One tab in the browser strip. Width shrinks as more tabs open, like a real browser.

signal activate(tab: BrowserTab)
signal close_requested(tab: BrowserTab)

const H := 14

var kind := ""
var title := ""
var active := false
var sticky_left := -1          # -1 = not decided yet; >0 = clicks still needed on the close button
var guilt_passed := false
var _bg: NinePatchRect
var _icon: TextureRect
var _label: Label
var _close: Label
var _close_nudge := Vector2.ZERO


func setup(k: String, t: String) -> void:
	kind = k
	title = t
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bg = Assets.nine_rect("ui_tab")
	add_child(_bg)
	_icon = UI.sprite(self, "fav_" + k, Vector2(4, 4))
	_label = UI.text(self, t, Vector2(14, 2), "lilac_light")
	_label.clip_text = true
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_close = UI.text(self, "x", Vector2(0, 2), "paper_lilac")
	set_active(false)


func set_active(a: bool) -> void:
	active = a
	_bg.texture = Assets.tex("ui_tab_active" if a else "ui_tab")
	_label.add_theme_color_override("font_color", Assets.col("white" if a else "paper_lilac"))
	_layout()


func set_width(w: float) -> void:
	size = Vector2(w, H)
	_layout()


func _layout() -> void:
	if _bg == null:
		return
	var w := size.x
	_bg.size = Vector2(w, H)
	_icon.position = Vector2(4 if w >= 20 else floor((w - 8) / 2.0), 4)
	_label.visible = w >= 40
	_label.size = Vector2(maxf(0.0, w - 26), 10)
	_close.visible = w >= 26 or active
	_close.position = Vector2(w - 9, 2) + _close_nudge


func close_rect() -> Rect2:
	return Rect2(Vector2(size.x - 12, 0) + _close_nudge, Vector2(12, H))


func nudge_close() -> void:
	# low mood: the x slides away from the cursor a little
	_close_nudge = Vector2(randi_range(-3, 1), randi_range(-1, 1))
	_layout()
	var t := create_tween()
	t.tween_property(self, "position:y", 2.0, 0.05)
	t.tween_property(self, "position:y", 0.0, 0.08)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_MIDDLE or (event.button_index == MOUSE_BUTTON_LEFT and _close.visible and close_rect().has_point(event.position)):
			close_requested.emit(self)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			activate.emit(self)
		accept_event()
