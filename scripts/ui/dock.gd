class_name Dock
extends Control
## Bottom bar inside the monitor: launcher, search, work apps, alert bell, speaker, clock.
## Layout: 24 high, 16x16 pixel icons on a 6-px gap, centred app group, status group on the right.

signal app_pressed(app: String)
signal alert_pressed
signal mute_pressed

const H := 24.0
const ICON := 16.0
const GAP := 6.0
const APPS := ["files", "connectinn", "postbox", "ping", "home", "camera", "agent"]

var _icons: Dictionary = {}
var _badges: Dictionary = {}
var _bell: AppIcon
var _bell_badge: Panel
var _speaker: AppIcon
var _clock: Label
var _money: Label
var _money_bg: ColorRect
var _pulse := 0.0
var _calling := ""
var _hop := 0.0


var _bell_x := 338.0
var _apps_y := 4.0


## The phone (M3-04): a status bar on top, big app icons at the bottom, the screen between them free.
func _build_phone() -> void:
	size = Monitor.SCREEN.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var y := Monitor.WIN.end.y
	UI.rect(self, Vector2.ZERO, Vector2(size.x, 16), "void")
	UI.rect(self, Vector2(0, 15), Vector2(size.x, 1), "ink")
	UI.rect(self, Vector2(0, y), Vector2(size.x, size.y - y), "void")
	UI.rect(self, Vector2(0, y), Vector2(size.x, 1), "ink")
	_apps_y = y + 3.0
	var step := floorf(size.x / APPS.size())
	for i in APPS.size():
		var t := _make_icon(APPS[i], Vector2(floorf((step - 32.0) / 2.0) + i * step, _apps_y))
		t.zoom = 2
		t.size = Vector2(32, 32)
		_badges[APPS[i]].position = Vector2(27, -1)
	_bell_x = 180.0
	_bell = _make_icon("alert", Vector2(_bell_x, 0), false)
	_speaker = _make_icon("speaker", Vector2(200, 0), false)
	_clock = UI.text(self, "", Vector2(6, 0), "lilac_light")


func _ready() -> void:
	if Monitor.phone:
		_build_phone()
	else:
		_build_bar()
	_bell_badge = _dot(_bell, Vector2(11, -1))
	_bell_badge.visible = false
	# the balance (M1-33): ink on paper, paper on the accent when she is in the red
	var my := 1.0 if Monitor.phone else 6.0
	_money_right = size.x - 4.0 if Monitor.phone else 334.0
	_money_bg = UI.rect(self, Vector2(300, my), Vector2(34, 12), "alert_red")
	_money = UI.text(self, "", Vector2(_money_right - 34.0, my - 1.0), "lilac_light")
	_money.size.x = 32.0
	_money.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	GameState.balance_changed.connect(set_balance)
	set_balance(GameState.balance)
	Sfx.mute_changed.connect(func(m):
		_speaker.muted = m
		_speaker.queue_redraw())


var _money_right := 334.0

func _build_bar() -> void:
	size = Vector2(444, H)
	var bar := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Assets.col("void")
	sb.border_color = Assets.col("dusk")
	sb.border_width_top = 1
	bar.add_theme_stylebox_override("panel", sb)
	bar.size = size
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar)
	_make_icon("start", Vector2(6, 4))
	var search := Panel.new()
	var ss := StyleBoxFlat.new()
	ss.bg_color = Assets.col("dusk")       # paper field; its dither is the checker shadow below
	ss.border_color = Assets.col("ink")
	ss.set_border_width_all(1)
	ss.set_corner_radius_all(0)
	ss.anti_aliasing = false
	search.add_theme_stylebox_override("panel", ss)
	search.position = Vector2(30, 5)
	search.size = Vector2(78, 14)
	search.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UI.dither(self, Vector2(32, 7), Vector2(78, 14), true)
	add_child(search)
	UI.text(self, "Search", Vector2(38, 6), "mauve")
	var group_w := APPS.size() * ICON + (APPS.size() - 1) * GAP
	var x := floorf((size.x - group_w) / 2.0)
	for a in APPS:
		_make_icon(a, Vector2(x, 4))
		x += ICON + GAP
	_bell = _make_icon("alert", Vector2(338, 4), false)
	_speaker = _make_icon("speaker", Vector2(356, 4), false)
	_clock = UI.text(self, "", Vector2(374, 5), "lilac_light")


func _make_icon(id: String, pos: Vector2, tile: bool = true) -> AppIcon:
	var t := AppIcon.make(id, ICON, tile)
	t.position = pos
	t.mouse_filter = Control.MOUSE_FILTER_STOP
	t.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	t.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_press(t)
			_on_icon(id))
	add_child(t)
	_icons[id] = t
	if id in APPS:
		var b := _dot(t, Vector2(13, -2))
		b.visible = false
		_badges[id] = b
	return t


func _dot(parent: Control, pos: Vector2) -> Panel:
	var d := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Assets.col("alert_red")
	sb.border_color = Assets.col("void")
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(2)
	sb.anti_aliasing = false
	d.add_theme_stylebox_override("panel", sb)
	d.position = pos
	d.size = Vector2(6, 6)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(d)
	return d


## tactile feedback: the icon dips one pixel and comes back (whole pixels only)
func _press(t: Control) -> void:
	var y := t.position.y
	t.position.y = y + 1.0
	get_tree().create_timer(0.09).timeout.connect(func(): t.position.y = y)


func _on_icon(id: String) -> void:
	match id:
		"alert":
			alert_pressed.emit()
		"speaker":
			mute_pressed.emit()
		"start":
			Sfx.play("click", 0.8)
		_:
			app_pressed.emit(id)


func set_badge(app: String, on: bool) -> void:
	if _badges.has(app):
		_badges[app].visible = on
	_bell_badge.visible = on or _any_badge()


## The app a task is waiting in hops on the dock; "" for none.
func call_app(app: String) -> void:
	if _calling != "":
		_icons[_calling].position.y = _apps_y
	_calling = app if _icons.has(app) else ""


func clear_badges() -> void:
	call_app("")
	for b in _badges.values():
		b.visible = false
	_bell_badge.visible = false


func _any_badge() -> bool:
	for b in _badges.values():
		if b.visible:
			return true
	return false


func set_balance(eur: float) -> void:
	var red := eur < 0.0
	_money.text = ("-€%d" % int(ceilf(-eur))) if red else "€%d" % int(eur)
	_money_bg.visible = red
	var w := UI.text_width(_money.text) + 4
	_money_bg.position.x = _money_right - w
	_money_bg.size.x = w
	_money.add_theme_color_override("font_color", Assets.col("dusk" if red else "lilac_light"))


func set_clock(day: int, text: String) -> void:
	_clock.text = "Day %d · %s" % [day, text]


func _process(delta: float) -> void:
	if _calling != "":   # a task is waiting: its icon hops until she answers (M3-03)
		_hop += delta
		_icons[_calling].position.y = _apps_y - (2.0 if int(_hop * 5.0) % 2 == 0 else 0.0)
	if _bell_badge.visible:
		_pulse += delta
		# ring: a 1-px shake in bursts, on the pixel grid
		var ring := int(_pulse * 1.5) % 2 == 0
		_bell.position.x = _bell_x + (float(int(_pulse * 16.0) % 2) if ring else 0.0)
	else:
		_bell.position.x = _bell_x
