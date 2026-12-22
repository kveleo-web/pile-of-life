class_name CameraWindow
extends Control
## Her own camera (M3-03): a small window she can switch on from the dock and drag around. It's a
## drawing of her in the game; it never touches the player's real camera. On in a meeting, it puts
## her face in her own tile.

signal mirror_pressed

const BOX := Vector2(176, 168)
const PIC := Vector2(168, 100)
const LINE_SECONDS := 9.0

static var on := false

var live := true:                # the window waits out of the way while something else is open
	set(v):
		live = v
		visible = on and live
var _face: HerFace
var _line: Label
var _rec: ColorRect
var _t := 0.0
var _drag := Vector2(-1, -1)


func _ready() -> void:
	size = BOX
	position = Vector2(10, 40)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.rect(self, Vector2(3, 3), BOX, "ink")
	UI.rect(self, Vector2.ZERO, BOX, "ink")
	UI.rect(self, Vector2.ONE, BOX - Vector2(2, 2), "dusk")
	UI.rect(self, Vector2.ONE, Vector2(BOX.x - 2, 14), "ink")
	_rec = UI.rect(self, Vector2(6, 6), Vector2(5, 5), "alert_red")
	UI.text(self, "camera", Vector2(16, 0), "dusk")
	UI.button(self, "x", Vector2(BOX.x - 17, 1), 15, toggle, 14)
	var box := Control.new()
	box.position = Vector2(4, 17)
	box.size = PIC
	box.clip_contents = true
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	UI.sprite(box, "mirror_big", Vector2(-54, -56))
	_face = HerFace.new()
	_face.position = Vector2(-4, -44)
	box.add_child(_face)
	_line = UI.text(self, "", Vector2(6, 118), "ink", BOX.x - 12)
	_line.max_lines_visible = 2
	UI.button(self, "mirror", Vector2(BOX.x - 50, 149), 46, func(): mirror_pressed.emit(), 15)


func toggle() -> void:
	on = not on
	visible = on and live
	if on:
		_say("on")


func _say(key: String) -> void:
	_t = 0.0
	_line.text = GameState.line_of("camera." + key)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	_rec.visible = int(_t * 1.2) % 2 == 0
	_face.look_at_point(_face.get_parent().get_local_mouse_position())
	if _t >= LINE_SECONDS:
		_say(HerFace.mood_key())


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		_drag = e.position if e.pressed and e.position.y < 16.0 else Vector2(-1, -1)
		if e.pressed and e.position.y >= 16.0:
			_say(HerFace.mood_key())
	elif e is InputEventMouseMotion and _drag.x >= 0.0:
		var to: Vector2 = position + e.position - _drag
		position = to.clamp(Monitor.WIN.position, Monitor.WIN.end - BOX).round()
