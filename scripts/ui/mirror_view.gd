class_name MirrorView
extends Control
## The mirror, close up (M3-03): her face on the kind of day she's having, looking back at the
## cursor. She can lean in, or try the smile; it doesn't stay on.

signal closed

const SMILE_SECONDS := 1.6

var _stage: Control
var _face: HerFace
var _line: Label
var _smile := 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var wall := UI.rect(self, Vector2(-2000, -2000), Vector2(4640, 4360), "ink")
	wall.color = Assets.raw("shadow")
	_stage = Control.new()
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	UI.sprite(_stage, "mirror_big", Vector2.ZERO)
	var glass := Control.new()
	glass.position = Vector2(14, 14)
	glass.size = Vector2(210, 200)
	glass.clip_contents = true
	glass.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(glass)
	_face = HerFace.new()
	_face.position = Vector2(18, 50)
	glass.add_child(_face)
	var p := Vector2(22, 256) if Monitor.phone else Vector2(256, 66)
	UI.plate(_stage, p, Vector2(196, 56))
	_line = UI.text(_stage, "", p + Vector2(8, 4), "ink", 180)
	_line.max_lines_visible = 3
	UI.button(_stage, "look closer", p + Vector2(0, 66), 94, func(): _say("closer"), 20)
	UI.button(_stage, "smile", p + Vector2(102, 66), 94, _try_smile, 20)
	UI.button(_stage, "back to work", p + Vector2(0, 94), 196, func(): closed.emit(), 20)
	_say(HerFace.mood_key())
	_place()


var _at := Vector2.ZERO

func fit(origin: Vector2, view: Vector2) -> void:
	size = view
	position = -origin
	_at = ((view - (Vector2(240, 372) if Monitor.phone else Vector2(452, 250))) / 2.0).floor()
	if _stage:
		_place()


func _place() -> void:
	_stage.position = _at


func _say(key: String) -> void:
	_line.text = GameState.fill(GameState.line_of("mirror." + key))


func _try_smile() -> void:
	_smile = SMILE_SECONDS
	_face.step = 0
	_face.blink()
	_line.text = ""


func _process(delta: float) -> void:
	_face.look_at_point(_face.get_parent().get_local_mouse_position())
	if _smile > 0.0:
		_smile -= delta
		if _smile <= 0.0:
			_face.step = -1
			_say("smile" if not GameState.crush.is_empty() else "smile_none")
