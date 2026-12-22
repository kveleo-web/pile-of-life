class_name TitleScreen
extends Control
## The start screen (M3-01): a poster of her under the heap. Her eyes follow the cursor, she blinks,
## every click drops one more thing on the heap, and a colleague never quite leaves her alone.

signal start(tutorial: bool)

const KINDS := ["prop_carton_a", "prop_carton_b", "prop_books_b", "prop_bag_a", "pile_bag_lg", "pile_gift_lg", "pile_book_lg",
	"pile_plush_lg", "pile_perfume_lg", "pile_mail_lg", "pile_decor_lg", "pile_diary_lg", "pile_key_lg", "scent_it_bottle"]
const HEAP_H := 260
const HER := Vector2(88, 228)            # her sprite: middle, and height above the bottom edge
const EYE := Vector2(24, 144)            # pupil from her middle, and above the bottom edge
const GRAVITY := 900.0
const MAX_DROPS := 90

static var enabled := true

var count := 0
var _face: Control
var _drops: Control                      # behind her menu, in front of the heap
var _irises: Array[TextureRect] = []
var _lids: TextureRect
var _letters: Array[TextureRect] = []
var _homes: Array[Vector2] = []
var _falling: Array = []                 # [sprite, speed, resting y]
var _tops := PackedInt32Array()          # heap surface by column, from the top of the picture
var _menu: Control
var _count_l: Label
var _bubble: Control
var _t := 0.0
var _blink := 2.0
var _nag := 4.0
var _idle := 5.0
var _refused := 0
var _leaving := false
var _rng := RandomNumberGenerator.new()
var _sun := Vector2.ZERO


func _ready() -> void:
	_rng.randomize()
	mouse_filter = Control.MOUSE_FILTER_STOP


## Lay everything out for a window this big; called again when the window changes.
func fit(view: Vector2) -> void:
	size = view
	for c in get_children():
		c.queue_free()
	_irises.clear()
	_letters.clear()
	_homes.clear()
	_falling.clear()
	var w := int(view.x)
	var h := int(view.y)
	UI.rect(self, Vector2.ZERO, view, "alert_red")
	_sun = Vector2(int(w * 0.66), h - 190)
	UI.sprite(self, "title_back", _sun - Vector2(840, 360))
	var hx := int(w / 2.0) - 640
	_heap("title_heap_back", hx, h)
	_face = Control.new()
	_face.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_face)
	UI.rect(_face, Vector2(_sun.x - 46, h - 156), Vector2(92, 26), "white").color = Assets.raw("white")
	for s in [-1, 1]:
		_irises.append(UI.sprite(_face, "title_iris", Vector2(_sun.x + s * EYE.x - 7, h - EYE.y - 7)))
	UI.sprite(_face, "title_her", Vector2(_sun.x - HER.x, h - HER.y))
	_lids = UI.sprite(_face, "title_lids", Vector2(_sun.x - HER.x, h - HER.y))
	_lids.visible = false
	_heap("title_heap_front", hx, h)
	_drops = Control.new()
	_drops.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_drops)
	_measure(hx, w, h)
	_title(w)
	_build_menu(h)


func _heap(id: String, x: int, h: int) -> void:
	UI.sprite(self, id, Vector2(x, h - HEAP_H))


## The heap's surface under every column, so things land on it and not in it.
func _measure(hx: int, w: int, h: int) -> void:
	_tops.resize(w)
	var img := Assets.tex("title_heap_front").get_image()
	if img and img.is_compressed():
		img.decompress()
	for x in w:
		_tops[x] = h - 50
		if img == null or x - hx < 0 or x - hx >= img.get_width():
			continue
		for y in HEAP_H:
			if img.get_pixel(x - hx, y).a > 0.5:
				_tops[x] = h - HEAP_H + y
				break


func _title(w: int) -> void:
	var total := 0.0
	for i in 8:
		total += Assets.tex("title_l%d" % i).get_width() - 6
	var x := floorf((w - total - 44.0) / 2.0)
	for i in 8:
		var id := "title_l%d" % i
		var bob := [0, 5, -2, 3, 2, -3, 4, 0][i] as int
		_letters.append(UI.sprite(self, id, Vector2(x, 14 + bob)))
		_homes.append(Vector2(x, 14 + bob))
		x += Assets.tex(id).get_width() - 6
		if i == 3:
			_letters.append(UI.sprite(self, "title_of", Vector2(x, 38)))
			_homes.append(Vector2(x, 38))
			x += 44
	for i in _letters.size():   # they arrive like deliveries: one by one, with a thud
		if _t > 0.0:
			continue
		var l := _letters[i]
		l.position.y = -130.0
		var tw := l.create_tween()
		tw.tween_interval(0.25 + i * 0.13)
		tw.tween_property(l, "position:y", _homes[i].y, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tw.tween_callback(func():
			Sfx.play("sticky", 0.8 + i * 0.05)
			_jolt())
		tw.tween_property(l, "position:y", _homes[i].y - 5.0, 0.07)
		tw.tween_property(l, "position:y", _homes[i].y, 0.07)


func _jolt() -> void:
	_blink = minf(_blink, 0.02)


func _build_menu(h: int) -> void:
	_menu = Control.new()
	_menu.position = Vector2(maxf(28.0, size.x * 0.5 - 290.0), clampf(h * 0.36, 112.0, 190.0))
	_menu.size = Vector2(188, 116)
	add_child(_menu)
	UI.plate(_menu, Vector2.ZERO, Vector2(188, 116))
	UI.rect(_menu, Vector2(0, 0), Vector2(188, 15), "ink").color = Assets.raw("ink")
	UI.text(_menu, "MONDAY · 08:59", Vector2(6, 1), "dusk", 0, true)
	_count_l = UI.text(_menu, "", Vector2(8, 96), "mauve")
	UI.button(_menu, "log in", Vector2(8, 21), 172, func(): _go(false), 22)
	UI.button(_menu, "how this works", Vector2(8, 48), 98, func(): _go(true), 18)
	var snd := UI.button(_menu, _sound_label(), Vector2(110, 48), 70, func(): pass, 18)
	snd.pressed.connect(func():
		Sfx.toggle_mute()
		snd.text = _sound_label())
	var no := UI.button(_menu, "not today", Vector2(8, 71), 98, func(): pass, 18)
	no.pressed.connect(func():
		no.text = String(GameState.pick("title.no", _lines("no")))
		_refused += 1
		for i in mini(_refused, 6):
			drop(_rng.randf_range(20.0, size.x - 50.0), -20.0 - i * 40.0))
	UI.button(_menu, "full screen", Vector2(110, 71), 70, toggle_fullscreen, 18)
	_say_count()


func _sound_label() -> String:
	return "sound off" if Sfx.muted else "sound on"


static func toggle_fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)


func _lines(key: String) -> Array:
	return GameState.lines_at("title." + key)


func _say_count() -> void:
	_count_l.text = "things on the heap: %d" % (214 + count)


func _go(tutorial: bool) -> void:
	if _leaving:
		return
	_leaving = true
	Sfx.play("transition")
	start.emit(tutorial)


## One more thing, from above.
func drop(x: float, from_y: float = -40.0) -> void:
	if _drops == null or _drops.get_child_count() >= MAX_DROPS:
		return
	var s := UI.sprite(_drops, KINDS[_rng.randi() % KINDS.size()], Vector2.ZERO)
	s.flip_h = _rng.randf() < 0.5
	var sw := int(s.size.x)
	var px := clampi(int(x) - sw / 2, 0, int(size.x) - sw)
	if absf(px + sw / 2.0 - _sun.x) < 62.0 + sw / 2.0:   # not on her face. she has a meeting
		px = clampi(int(_sun.x + (66 if x > _sun.x else -66 - sw)), 0, int(size.x) - sw)
	s.position = Vector2(px, from_y - s.size.y)
	var top := int(size.y)
	for i in range(px + 3, px + sw - 3):
		top = mini(top, _tops[i])
	var rest := top - s.size.y + 5
	for i in range(px + 2, px + sw - 2):
		_tops[i] = mini(_tops[i], int(rest) + 3)
	_falling.append([s, 60.0, rest])
	count += 1
	_say_count()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and not _leaving:
		_idle = 5.0
		drop(event.position.x, minf(event.position.y, 60.0))


func _unhandled_key_input(event: InputEvent) -> void:
	if event.pressed and event.keycode in [KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]:
		_go(false)


func _process(delta: float) -> void:
	if _face == null:
		return
	_t += delta
	var h := size.y
	# her eyes: the thing falling nearest her first, then the cursor
	var look := get_local_mouse_position()
	if not _falling.is_empty():
		look = (_falling[0][0] as Control).position
	for i in _irises.size():
		var home := Vector2(_sun.x + (-1 if i == 0 else 1) * EYE.x, h - EYE.y)
		var d := look - home
		_irises[i].position = (home + Vector2(clampf(d.x / 26.0, -8, 8), clampf(d.y / 40.0, -4, 3)) - Vector2(7, 7)).round()
	_blink -= delta
	if _blink <= 0.0:
		_lids.visible = not _lids.visible
		_blink = 0.11 if _lids.visible else (0.14 if _rng.randf() < 0.2 else _rng.randf_range(1.6, 5.0))
	for f in _falling.duplicate():
		var s: Control = f[0]
		f[1] += GRAVITY * delta
		s.position.y = roundf(s.position.y + f[1] * delta)
		if s.position.y >= f[2]:
			s.position.y = f[2]
			_falling.erase(f)
			Sfx.play("bin", _rng.randf_range(0.7, 1.2))
			if absf(s.position.x - _sun.x) < 130.0:
				_jolt()
	_idle -= delta
	if _idle <= 0.0:   # it grows by itself, too
		_idle = _rng.randf_range(4.0, 7.0)
		drop(_rng.randf_range(20.0, size.x - 20.0))
	_nag -= delta
	if _nag <= 0.0:
		_nag = 6.5
		_ping()


## Someone needs a quick one.
func _ping() -> void:
	if is_instance_valid(_bubble):
		_bubble.queue_free()
	var l: Array = _lines("ping")
	if l.is_empty():
		return
	var p: Array = l[GameState.pick_i("title.ping", l.size())]
	var tw := maxf(UI.text_width(p[1]), UI.text_width(p[0], Assets.BODY_SIZE, true)) + 38.0
	_bubble = Control.new()
	_bubble.position = Vector2(minf(_sun.x + 82.0, size.x - tw - 10.0), size.y - 262.0 if size.y > 380.0 else 104.0)
	_bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bubble)
	UI.plate(_bubble, Vector2.ZERO, Vector2(tw, 32))
	People.avatar(_bubble, p[0], Vector2(4, 4))
	UI.text(_bubble, p[0], Vector2(32, 2), "white", 0, false, true)
	UI.text(_bubble, p[1], Vector2(32, 15), "white")
	Sfx.play("notify", 0.9)
	var tw2 := _bubble.create_tween()
	tw2.tween_interval(4.2)
	tw2.tween_callback(_bubble.queue_free)
