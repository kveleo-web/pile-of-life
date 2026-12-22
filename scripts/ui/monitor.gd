class_name Monitor
extends Control
## The one monitor: bezel, screen (browser + windows + toasts + glitch) and dock.

signal toast_pressed

static var phone := false                      # the company phone (M3-04): the same day on a narrow screen
static var POS := Vector2(12, 10)
static var SIZE := Vector2(464, 306)
static var SCREEN := Rect2(10, 10, 444, 278)   # relative to the monitor: 10 px sides/top, 18 px chin
static var WIN := Rect2(0, 0, 444, 254)        # where windows go on the screen: above the dock, under a phone's status bar


## Monitor or phone. Everything on the screen reads its room from here, Minigame and FeedViews, so
## call it before building a Monitor.
static func set_phone(on: bool) -> void:
	phone = on
	POS = Vector2(538, 130) if on else Vector2(12, 10)
	SIZE = Vector2(292, 430) if on else Vector2(464, 306)
	SCREEN = Rect2(6, 12, 280, 408) if on else Rect2(10, 10, 444, 278)
	WIN = Rect2(0, 16, 280, 356) if on else Rect2(0, 0, 444, 254)
	CollapseEnding.CARD = Rect2(20, 90, 240, 196) if on else Rect2(102, 40, 240, 196)
	NewJobEnding.CARD = Rect2(8, 80, 264, 220) if on else Rect2(72, 34, 300, 206)
	Minigame.W = WIN.size.x
	Minigame.H = WIN.size.y
	FeedViews.W = WIN.size.x
	FeedViews.H = WIN.size.y - 32.0

var screen: Control
var browser: Browser
var dock: Dock
var camera: CameraWindow
var windows: Control      # minigame windows live here
var overlay: Control      # summaries / ending text
var _toast: Control
var _toast_timer := 0.0
var _glitch: Glitch
var _off: ColorRect


func _ready() -> void:
	position = POS
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_bezel()
	screen = Control.new()
	screen.position = SCREEN.position
	screen.size = SCREEN.size
	screen.clip_contents = true
	add_child(screen)
	browser = Browser.new()
	screen.add_child(browser)
	browser.position = WIN.position
	dock = Dock.new()
	dock.position = Vector2.ZERO if phone else Vector2(0, SCREEN.size.y - Dock.H)
	screen.add_child(dock)
	camera = CameraWindow.new()
	camera.visible = false
	screen.add_child(camera)
	windows = Control.new()
	windows.position = WIN.position
	windows.size = WIN.size
	windows.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(windows)
	_glitch = Glitch.new()
	_glitch.size = SCREEN.size
	screen.add_child(_glitch)
	_off = UI.rect(screen, Vector2.ZERO, SCREEN.size, "void")
	_off.visible = false
	overlay = Control.new()
	overlay.size = SCREEN.size
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(overlay)


## Graphite monitor in 2:1 semi-iso: a deep back housing and the body's top and right faces sit
## behind/around the front bezel, which stays axis-aligned so the screen keeps its pixel layout.
## Flat palette colours, 1-px void outline, no shadows or gradients (pixel lock, M1-10/11).
func _build_bezel() -> void:
	if phone:
		if Assets.entries.has("phone_front"):
			UI.sprite(self, "phone_front", Vector2.ZERO)
			return
		_flat(Rect2(Vector2.ZERO, SIZE), "ink")
		_flat(Rect2(1, 1, SIZE.x - 2, SIZE.y - 2), "dusk")
		_flat(Rect2(SCREEN.position - Vector2.ONE, SCREEN.size + Vector2(2, 2)), "ink")
		return
	if not Assets.entries.has("desk_monitor_back"):   # else the backdrop sprite draws the body
		var body := IsoBody.new()
		body.size = SIZE
		add_child(body)
	if Assets.entries.has("monitor_front"):
		# Pixelwright (M1-15): the same layout as the flats below, which stay as the fallback
		var face := TextureRect.new()
		face.texture = Assets.tex("monitor_front")
		face.size = SIZE
		face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		face.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(face)
		return
	_flat(Rect2(Vector2.ZERO, SIZE), "dusk")
	_flat(Rect2(0, 0, SIZE.x, 1), "mauve_dark")
	_flat(Rect2(0, 1, 1, SIZE.y - 1), "mauve_dark")
	_flat(Rect2(0, SCREEN.end.y + 3, SIZE.x, SIZE.y - SCREEN.end.y - 3), "shadow")   # chin
	_flat(Rect2(0, SCREEN.end.y + 3, SIZE.x, 1), "ink")
	_flat(Rect2(SCREEN.position - Vector2(2, 2), SCREEN.size + Vector2(4, 4)), "void")   # recess
	_flat(Rect2(SIZE.x - 22, SIZE.y - 9, 2, 2), "mood_0_mint")                           # LED


class IsoBody extends Control:
	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _draw() -> void:
		# rear housing: narrower, further back, so the monitor reads as having a real back
		IsoArt.outlined(self, Rect2i(30, 24, 440, 258), 4, 16, "ink", "shadow", "ink")
		# body: top face lit, right side face in shade
		IsoArt.outlined(self, Rect2i(0, 0, int(size.x), int(size.y)), 0, 6, "dusk", "mauve_dark", "shadow")
		# seam where the body meets the rear housing
		draw_rect(Rect2(size.x + 12, 0, 1, size.y - 6), Assets.col("ink"))
		IsoArt.lip(self, Rect2i(0, 0, int(size.x), int(size.y)), 0, "mauve")


func _flat(r: Rect2, colour: String) -> void:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.color = Assets.col(colour)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(c)


func play_glitch(seconds: float) -> void:
	Sfx.play("transition")
	_glitch.play(seconds)


func set_power(on: bool) -> void:
	_off.visible = not on


## Toast above the dock. Clicking it calls toast_pressed.
func show_toast(icon_id: String, who: String, line: String, seconds: float) -> void:
	hide_toast()
	# a long line (her head, her project) gets a wider toast that wraps, up to four lines (M1-38)
	var wide := UI.text_width(line) > 126.0
	var tw := 224.0 if wide else 164.0
	_toast = Control.new()
	_toast.mouse_filter = Control.MOUSE_FILTER_STOP
	_toast.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	var bg := Assets.nine_rect("ui_window")
	_toast.add_child(bg)
	if People.who(who) != "" and icon_id in ["icon_ping", "icon_postbox"]:
		People.avatar(_toast, who, Vector2(4, 4))   # a person's message comes with their face (M2-02)
	else:
		var ic := AppIcon.make(icon_id.trim_prefix("icon_"), 16.0)
		ic.position = Vector2(8, 8)
		_toast.add_child(ic)
	var w := UI.text(_toast, who, Vector2(31, 5), "white", 0.0, false, true)
	w.clip_text = true
	w.size = Vector2(tw - 38.0, 10)
	var l := UI.text(_toast, line, Vector2(31, 16), "paper_lilac", tw - 38.0 if wide else 0.0)   # width set up front, or it never wraps
	if wide:
		l.max_lines_visible = 4
	else:
		l.size = Vector2(tw - 38.0, 10)
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var lines := mini(4, wrap_count(line, tw - 38.0)) if wide else 1   # the label isn't laid out yet
	_toast.size = Vector2(tw, 21.0 + l.get_line_height() * lines - (l.get_line_height() - 11.0))
	bg.size = _toast.size
	_toast.position = Vector2(WIN.end.x - tw - 4, WIN.end.y - 6 - _toast.size.y)
	_toast.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			toast_pressed.emit())
	screen.add_child(_toast)
	screen.move_child(_toast, windows.get_index() + 1)
	if wide:
		_fit_toast.call_deferred(l, bg)
	_toast_timer = maxf(seconds, toast_seconds(line))
	_toast.position.x += tw + 6
	create_tween().tween_property(_toast, "position:x", WIN.end.x - tw - 4, 0.18).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	Sfx.play("notify")


## Someone needs her (M3-03): a card nobody can miss. Who, what, one big button, and the time left,
## because it opens by itself when that runs out.
const TASK := Vector2(236, 104)
var _task_bar: ColorRect
var _task_left: Label
var _task_edge: Array[ColorRect] = []
var _task_t := 0.0
var _task_len := 1.0

func show_task(icon: String, head: String, who: String, line: String, action: String, seconds: float) -> void:
	hide_toast()
	_toast = Control.new()
	_toast.size = TASK
	_toast.position = Vector2(floorf((WIN.size.x - TASK.x) / 2.0) if phone else 202.0, WIN.end.y - 8 - TASK.y)
	_toast.mouse_filter = Control.MOUSE_FILTER_STOP
	screen.add_child(_toast)   # before its button: outside the tree the theme makes it taller
	screen.move_child(_toast, windows.get_index() + 1)
	UI.rect(_toast, Vector2(4, 4), TASK, "ink")
	UI.rect(_toast, Vector2.ZERO, TASK, "ink")
	_task_edge = [UI.rect(_toast, Vector2.ONE, TASK - Vector2(2, 2), "alert_red")]
	UI.rect(_toast, Vector2(4, 20), TASK - Vector2(8, 24), "dusk")
	var ic := AppIcon.make(icon, 16.0)
	ic.position = Vector2(4, 2)
	_toast.add_child(ic)
	UI.text(_toast, head, Vector2(25, 3), "dusk", 0, false, true)
	var x := 10.0
	if People.who(who) != "":
		People.portrait(_toast, who, Vector2(8, 24), Vector2(44, 48))
		x = 58.0
	var w := UI.text(_toast, who, Vector2(x, 22), "ink", 0, false, true)
	w.clip_text = true
	w.size.x = TASK.x - x - 8
	var l := UI.text(_toast, line, Vector2(x, 37), "ink", TASK.x - x - 10)
	l.max_lines_visible = 2
	UI.button(_toast, action, Vector2(TASK.x - 98, 76), 90, func(): toast_pressed.emit(), 20)
	_task_left = UI.text(_toast, "", Vector2(9, 74), "mauve")
	UI.rect(_toast, Vector2(9, 90), Vector2(118, 5), "ink")
	_task_bar = UI.rect(_toast, Vector2(10, 91), Vector2(116, 3), "alert_red")
	_toast.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			toast_pressed.emit())
	_task_len = seconds
	_task_t = seconds
	_toast_timer = seconds + 1.0
	var y := _toast.position.y
	_toast.position.y = SCREEN.size.y
	var tw := _toast.create_tween()
	tw.tween_property(_toast, "position:y", y - 5.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(_toast, "position:y", y, 0.08)
	Sfx.play("notify")


func _tick_task(delta: float) -> void:
	if not is_instance_valid(_task_bar) or _task_bar.get_parent() != _toast:
		return
	_task_t = maxf(0.0, _task_t - delta)
	_task_bar.size.x = roundf(116.0 * _task_t / _task_len)
	_task_left.text = "opens in %d" % ceili(_task_t)
	var hot := _task_len - _task_t < 1.2 or _task_t < 4.0   # it flashes as it lands, and again near the end
	_task_edge[0].color = Assets.col("ink" if hot and int(_task_t * 5.0) % 2 == 0 else "alert_red")


## Once the label is laid out, the toast takes its real line count (the estimate can be one over).
func _fit_toast(l, bg) -> void:   # untyped: a toast can be gone by the time this runs
	if not is_instance_valid(l) or not is_instance_valid(_toast) or l.get_parent() != _toast:
		return
	var h: float = 19.0 + l.get_line_height() * mini(4, l.get_line_count())
	_toast.position.y += _toast.size.y - h
	_toast.size.y = h
	bg.size = _toast.size


## How many lines `line` wraps to at `width`, word by word, in the body font.
static func wrap_count(line: String, width: float) -> int:
	var n := 1
	var cur := ""
	for word in line.split(" ", false):
		var tryl := word if cur == "" else cur + " " + word
		if cur != "" and UI.text_width(tryl) > width:
			n += 1
			cur = word
		else:
			cur = tryl
	return n


## Long enough to read: about 16 characters a second, never under 3.5 s.
static func toast_seconds(line: String) -> float:
	return clampf(line.length() / 16.0, 3.5, 8.0)


func hide_toast() -> void:
	if _toast:
		_toast.queue_free()
		_toast = null


func _process(delta: float) -> void:
	if _toast:
		_tick_task(delta)
		_toast_timer -= delta
		if _toast_timer <= 0.0:
			hide_toast()


class Glitch extends Control:
	## Horizontal bar noise for the interrupt transition. Palette colours only.
	var _t := 0.0
	var _rng := RandomNumberGenerator.new()

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		visible = false

	func play(seconds: float) -> void:
		_t = seconds
		visible = true

	func _process(delta: float) -> void:
		if _t > 0.0:
			_t -= delta
			queue_redraw()
			if _t <= 0.0:
				visible = false

	func _draw() -> void:
		var cols := ["screen_mid", "screen_glare", "void", "mood_5_red", "alert_red", "screen_dark"]
		var y := 0.0
		while y < size.y:
			var h := float(_rng.randi_range(1, 9))
			if _rng.randf() < 0.55:
				var x := float(_rng.randi_range(-40, 40))
				draw_rect(Rect2(x, y, size.x, h), Assets.col(cols[_rng.randi() % cols.size()]))
			y += h
