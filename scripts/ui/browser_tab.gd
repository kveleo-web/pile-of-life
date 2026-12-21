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
var _bg: Control
var _icon: AppIcon
var _label: Label
var _close: CloseBox
var _close_nudge := Vector2.ZERO


func setup(k: String, t: String) -> void:
	kind = k
	title = t
	mouse_filter = Control.MOUSE_FILTER_STOP
	_bg = Assets.nine_rect("ui_tab")
	add_child(_bg)
	_icon = AppIcon.make(k, 9.0)
	add_child(_icon)
	_label = UI.text(self, t, Vector2(16, 2), "lilac_light")
	_label.clip_text = true
	_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_close = CloseBox.new()
	add_child(_close)
	set_active(false)


func set_active(a: bool) -> void:
	active = a
	var id := "ui_tab_active" if a else "ui_tab"
	if _bg is NinePatchRect:
		(_bg as NinePatchRect).texture = Assets.tex(id)
	else:
		_bg.add_theme_stylebox_override("panel", Assets.ui_box(id))
	_label.add_theme_color_override("font_color", Assets.col("white" if a else "paper_lilac"))
	_layout()


func set_width(w: float) -> void:
	size = Vector2(w, H)
	_layout()


func _layout() -> void:
	if _bg == null:
		return
	var w := size.x
	_bg.size = Vector2(w - 1, H)
	_icon.position = Vector2(4 if w >= 22 else floor((w - 9) / 2.0), 2.5)
	_label.visible = w >= 44
	_label.size = Vector2(maxf(0.0, w - 28), 10)
	_close.visible = w >= 26 or active
	_close.position = Vector2(w - 12, 2) + _close_nudge


func close_rect() -> Rect2:
	return Rect2(Vector2(size.x - 14, 0) + _close_nudge, Vector2(14, H))


func nudge_close() -> void:
	# low mood: the x slides away from the cursor a little
	_close_nudge = Vector2(randi_range(-3, 1), randi_range(-1, 1))
	_layout()
	var t := create_tween()
	t.tween_property(self, "position:y", 2.0, 0.05)
	t.tween_property(self, "position:y", 0.0, 0.08)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_close.set_hover(_close.visible and close_rect().has_point(event.position))
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_MIDDLE or (event.button_index == MOUSE_BUTTON_LEFT and _close.visible and close_rect().has_point(event.position)):
			close_requested.emit(self)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			activate.emit(self)
		accept_event()


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_EXIT and _close:
		_close.set_hover(false)


## The tab's close box (M1-23): a 9x9 paper box with an ink x, in the accent when hovered,
## so it is plain where to click and that the click lands.
class CloseBox extends Control:
	var hover := false

	func _init() -> void:
		size = Vector2(9, 9)
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func set_hover(h: bool) -> void:
		if h != hover:
			hover = h
			queue_redraw()

	func _draw() -> void:
		var bg := Assets.col("alert_red" if hover else "dusk")
		var ink := Assets.col("ink")
		draw_rect(Rect2(Vector2.ZERO, size), ink)
		draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), bg)
		var fg := Assets.col("dusk") if hover else ink
		for k in 5:
			draw_rect(Rect2(Vector2(2 + k, 2 + k), Vector2.ONE), fg)
			draw_rect(Rect2(Vector2(6 - k, 2 + k), Vector2.ONE), fg)
