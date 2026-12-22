class_name HerFace
extends Control
## Her face (M3-02): one of six, by the kind of day she's having. The sprite has holes for the eyes;
## behind them a white, two irises that look at things, and in front lids that blink.

const EYE := Vector2(22, 84)      # pupil from the middle (x 88), and from the top

var step := -1                    # 0 a good day .. 5 the worst; -1 follows her mood
var _pic: TextureRect
var _irises: Array[TextureRect] = []
var _lids: TextureRect
var _blink := 2.0
var _shown := -1


func _init() -> void:
	size = Vector2(176, 150)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	UI.rect(self, Vector2(48, 70), Vector2(80, 28), "white").color = Assets.raw("white")
	for s in [-1, 1]:
		_irises.append(UI.sprite(self, "title_iris", Vector2(88 + s * EYE.x - 7, EYE.y - 7)))
	_pic = UI.sprite(self, "her_2", Vector2.ZERO)
	_lids = UI.sprite(self, "title_lids", Vector2.ZERO)
	_lids.visible = false
	_process(0.0)


## `p` in the parent's coordinates.
func look_at_point(p: Vector2) -> void:
	for i in _irises.size():
		var home := Vector2(88 + (-1 if i == 0 else 1) * EYE.x, EYE.y)
		var d := p - position - home
		_irises[i].position = (home + Vector2(clampf(d.x / 26.0, -8, 8), clampf(d.y / 40.0, -4, 3)) - Vector2(7, 7)).round()


func blink() -> void:
	_blink = minf(_blink, 0.02)


func _process(delta: float) -> void:
	var want := step if step >= 0 else Tone.mood_step(GameState.mood01())
	if want != _shown:
		_shown = want
		_pic.texture = Assets.tex("her_%d" % want)
	_blink -= delta
	if _blink <= 0.0:
		_lids.visible = not _lids.visible
		_blink = 0.11 if _lids.visible else (0.14 if randf() < 0.2 else randf_range(1.6, 5.0))


## Which of the line pools fits the day she's having.
static func mood_key() -> String:
	var s := Tone.mood_step(GameState.mood01())
	return "fine" if s <= 1 else "tired" if s <= 3 else "bad"
