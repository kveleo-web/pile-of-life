class_name Daydream
extends Control
## Drifting off in a meeting (M1-44): a small picture with the two of them in it, three ways to go
## on, and then the room she was really in. The picture opens and shuts like eyelids. All the rules
## are in GameState.dream_*; this only shows them.

static var PIC := Vector2(284, 86)
var _dx := 0.0              # a phone shows the middle of the picture
const FRAME_SECONDS := 0.5
const LID_SECONDS := 0.35

var view := {}
var _pic: Control
var _back: TextureRect
var _front: TextureRect
var _face: TextureRect
var _lids: Array[ColorRect] = []
var _text: Label
var _row: Control
var _t := 0.0
var _lid := 1.0            # 1 shut, 0 open
var _want := 0.0
var _slides := 0


func _init() -> void:
	PIC.x = 268.0 if Monitor.phone else 284.0
	_dx = (PIC.x - 284.0) / 2.0
	size = Vector2(PIC.x, 150)


func _ready() -> void:
	UI.rect(self, Vector2.ZERO, size, "ink")
	_pic = Control.new()
	_pic.size = PIC
	_pic.clip_contents = true
	_pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_pic)
	_back = UI.sprite(_pic, "dream_none_b0", Vector2(_dx, 0))
	_front = UI.sprite(_pic, "dream_none_f0", Vector2(_dx, 0))
	for i in 2:
		var l := UI.rect(_pic, Vector2.ZERO, Vector2(PIC.x, 0), "ink")
		l.color = Assets.raw("ink")
		_lids.append(l)
	UI.rect(self, Vector2(1, PIC.y + 1), Vector2(size.x - 2, size.y - PIC.y - 2), "dusk")
	_text = UI.text(self, "", Vector2(8, PIC.y + 1), "ink", PIC.x - 16.0)
	_text.max_lines_visible = 3
	_row = Control.new()
	_row.position = Vector2(3, size.y - 18)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_row)
	_draw_lids()


## Her eyes close on the meeting and open somewhere else.
func enter() -> void:
	_lid = 1.0
	_slides = 0
	show_view(GameState.dream_view())


func slide_passed() -> void:
	_slides += 1
	if view.get("beat", "") in ["none", "back", "flat"] and _slides % 2 == 0:
		show_view(GameState.dream_view())


func show_view(v: Dictionary) -> void:
	view = v
	_want = 1.0 if v["beat"] == "back" else 0.0
	if v["beat"] != "back":
		_stage(String(v["id"]))
	_say(String(v["text"]))
	for c in _row.get_children():
		c.queue_free()
	var opts: Array = v["options"]
	if v["beat"] == "b" or v["beat"] == "end":   # what came of it first, then what happens next
		_button(1, "and then", _turn)
		return
	for i in opts.size():
		_button(i, String(opts[i]), func(): show_view(GameState.dream_choose(i)))
	if v["beat"] == "back":
		_button(1, "again", func(): show_view(GameState.dream_view()))


func _turn() -> void:
	for c in _row.get_children():
		c.queue_free()
	_say(String(view["turn"]))
	var opts: Array = view["options"]
	for i in opts.size():
		_button(i, String(opts[i]), func(): show_view(GameState.dream_choose(i)))
	if opts.is_empty():
		_button(1, "stay here", func():
			show_view(GameState.dream_finish())
			Sfx.play("sticky", 0.6))


func _button(i: int, s: String, cb: Callable) -> void:
	UI.button(_row, s, Vector2(i * floorf((PIC.x - 4.0) / 3.0), 0), floorf((PIC.x - 4.0) / 3.0) - 1.0, cb, 16)


func _say(s: String) -> void:
	_text.text = s


func _stage(id: String) -> void:
	_back.texture = Assets.tex("dream_%s_b0" % id)
	_front.texture = Assets.tex("dream_%s_f0" % id)
	var name := String(GameState.crush.get("name", ""))
	if _face == null and name != "" and People.face(name) != "":
		_face = UI.sprite(_pic, People.face(name, "warm"), Vector2(150 + _dx, -3))
		_pic.move_child(_face, 1)
	if _face:
		_face.visible = id != "none"
	_front.set_meta("id", id)


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	var f := int(_t / FRAME_SECONDS) % 2
	var id := String(_front.get_meta("id", "none"))
	_back.texture = Assets.tex("dream_%s_b%d" % [id, f])
	_front.texture = Assets.tex("dream_%s_f%d" % [id, f])
	if _lid != _want:
		_lid = move_toward(_lid, _want, delta / LID_SECONDS)
		_draw_lids()


func _draw_lids() -> void:
	var h := roundf(PIC.y / 2.0 * _lid)
	_lids[0].size.y = h
	_lids[1].position.y = PIC.y - h
	_lids[1].size.y = h
