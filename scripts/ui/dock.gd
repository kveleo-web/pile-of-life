class_name Dock
extends Control
## Bottom bar inside the monitor: system button, search, work apps, alert bell, speaker, clock.

signal app_pressed(app: String)
signal alert_pressed
signal mute_pressed

const H := 20.0
const APPS := ["files", "sheets", "postbox", "ping", "home"]

var _icons: Dictionary = {}
var _badges: Dictionary = {}
var _bell: TextureRect
var _bell_badge: ColorRect
var _speaker: TextureRect
var _clock: Label
var _pulse := 0.0


func _ready() -> void:
	size = Vector2(444, H)
	UI.rect(self, Vector2.ZERO, size, "screen_deep")
	UI.rect(self, Vector2.ZERO, Vector2(444, 1), "screen_dark")
	_make_icon("start", "icon_start", Vector2(4, 2))
	UI.rect(self, Vector2(24, 4), Vector2(64, 12), "screen_dark")
	UI.text(self, "search", Vector2(29, 4), "screen_mid")
	var x := 120.0
	for a in APPS:
		_make_icon(a, "icon_" + a, Vector2(x, 2))
		x += 22.0
	_bell = _make_icon("alert", "icon_alert", Vector2(336, 2))
	_bell_badge = UI.rect(_bell, Vector2(11, 0), Vector2(4, 4), "alert_red")
	_bell_badge.visible = false
	_speaker = _make_icon("speaker", "icon_speaker_on", Vector2(356, 4))
	_clock = UI.text(self, "", Vector2(374, 4), "lilac_light")
	Sfx.mute_changed.connect(func(m): _speaker.texture = Assets.tex("icon_speaker_off" if m else "icon_speaker_on"))


func _make_icon(id: String, tex_id: String, pos: Vector2) -> TextureRect:
	var t := UI.sprite(self, tex_id, pos)
	t.mouse_filter = Control.MOUSE_FILTER_STOP
	t.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	t.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_on_icon(id))
	_icons[id] = t
	if id in APPS:
		var b := UI.rect(t, Vector2(11, -1), Vector2(5, 5), "alert_red")
		b.visible = false
		_badges[id] = b
	return t


func _on_icon(id: String) -> void:
	match id:
		"alert":
			alert_pressed.emit()
		"speaker":
			mute_pressed.emit()
		"start", "files", "sheets":
			Sfx.play("click", 0.8)
			var t: TextureRect = _icons[id]
			var tw := create_tween()
			tw.tween_property(t, "position:y", 3.0, 0.05)
			tw.tween_property(t, "position:y", 2.0, 0.05)
		_:
			app_pressed.emit(id)


func set_badge(app: String, on: bool) -> void:
	if _badges.has(app):
		_badges[app].visible = on
	_bell_badge.visible = on or _any_badge()


func clear_badges() -> void:
	for b in _badges.values():
		b.visible = false
	_bell_badge.visible = false


func _any_badge() -> bool:
	for b in _badges.values():
		if b.visible:
			return true
	return false


func set_clock(day: int, text: String) -> void:
	_clock.text = "day %d  %s" % [day, text]


func _process(delta: float) -> void:
	if _bell_badge.visible:
		_pulse += delta
		_bell.position.y = 2.0 - float(int(_pulse * 4.0) % 2)
	else:
		_bell.position.y = 2.0
