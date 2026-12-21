class_name Pile
extends Control
## The Pile of Life. Everything closed, missed, unsent or not dealt with lands here and stays,
## and it carries over from day to day. Pixel lock (M1-10): a Pixelwright heap sprite at the
## base, then a stack of pixel primitives (cartons, book stacks, bottles, bags; integer rects in
## palette colours, 1-px ink outline) that leans on the right edge and climbs as the pile grows.
## Dropped item sprites land on the same height map.

const WIDTH := 160
const START_STACK := 15         # day one already has the boxes she never got round to
const ITEMS_PER_STACK := 2      # one more stacked object for every two things that land here
const MAX_TOP := 292.0
# heap sprite under the stack: day one already shows a real heap
const STAGES := [[0, "pile_base_1"], [10, "pile_base_2"], [24, "pile_base_3"]]
const KINDS := ["carton", "books", "carton", "bag", "bottle", "carton", "books", "bottle", "bag", "carton"]

var heights := PackedFloat32Array()
var _last_score := 0.0          # score of the last _place: 500 and up means no good spot
var _solid := PackedByteArray()   # every opaque pixel so far; row 0 is the bottom row
var items: Array[TextureRect] = []
var stack: Array[Control] = []
var rng := RandomNumberGenerator.new()
var _base: TextureRect
var _stage := -1
var _layer: Control
# the stage (M1-41b): a light on the prop still waiting, swaying tags, washed-out props for someone gone
const SWAY_SECONDS := 0.6
const MOTE_SECONDS := 0.28
const GONE_SHADER := preload("res://shaders/prop_gone.gdshader")
var _beam_back: StageLight
var _beam_front: StageLight
var _tags: Array[Control] = []    # tags on props whose show is on: they sway
var _lead: Rect2 = Rect2()        # the newest waiting prop, where the light falls
var _sway_t := 0.0
var _mote_t := 0.0
var _sway := false
var _gone_mat: ShaderMaterial


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base = TextureRect.new()
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.visible = false
	add_child(_base)
	_beam_back = StageLight.new(false)
	add_child(_beam_back)
	_layer = Control.new()
	_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_layer)
	_beam_front = StageLight.new(true)
	add_child(_beam_front)
	_gone_mat = ShaderMaterial.new()
	_gone_mat.shader = GONE_SHADER
	_gone_mat.set_shader_parameter("paper", Assets.raw("paper_lilac"))   # fades into the wall
	reset()


func reset() -> void:
	rng.seed = 1312
	for it in items:
		it.queue_free()
	for s in stack:
		s.queue_free()
	items.clear()
	stack.clear()
	_tags.clear()
	_lead = Rect2()
	_light()
	heights.resize(WIDTH)
	heights.fill(0.0)
	_solid.resize(WIDTH * int(size.y))
	_solid.fill(0)
	_stage = -1
	_base.visible = false
	_update_stage(0)
	for i in START_STACK:
		_add_stack_object(false)


func _update_stage(count: int) -> void:
	var s := -1
	for i in STAGES.size():
		if count >= STAGES[i][0]:
			s = i
	if s == _stage or s < 0:
		return
	_stage = s
	var t := Assets.tex(STAGES[s][1])
	_base.texture = t
	_base.size = t.get_size()
	_base.position = Vector2(0, size.y - t.get_height())
	_base.visible = true
	var img := t.get_image()
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	for x in mini(WIDTH, img.get_width()):
		var top := img.get_height()
		for y in img.get_height():
			if img.get_pixel(x, y).a > 0.5:
				top = y
				break
		heights[x] = maxf(heights[x], img.get_height() - top - 3.0)
	var shape := _outline(t, false)
	_paint(0, 0.0, shape[2], t.get_width())


## Lowest resting place among a few candidates, biased toward the right edge so the heap
## climbs against the wall side instead of spreading into the monitor.
## `foot[i]` is how far column i of the thing starts above its bottom row (-1: nothing there),
## so a swan's neck or a bag's knot never props up what lands next.
func _place(foot: PackedInt32Array) -> Vector2:
	var w := foot.size()
	var best := Vector3(WIDTH - w, 0.0, INF)   # x, top, score
	for c in 12:
		var x := int(clampf(WIDTH - w - absf(rng.randfn(0.0, 64.0)), 0.0, WIDTH - w))
		var s := _score(x, foot)
		if s.y < best.z:
			best = Vector3(x, s.x, s.y)
	if best.z >= 500.0:
		# every candidate would balance on a point or float: look at every column instead
		for x in range(0, WIDTH - w + 1):
			var s := _score(x, foot)
			if s.y < best.z:
				best = Vector3(x, s.x, s.y)
	_last_score = best.z
	return Vector2(best.x, best.y)


## Resting height and score of a thing at column x: low and toward the wall is good; less than
## 70 % of its base held, fewer than two columns in real contact, or past the ceiling is bad.
func _score(x: int, foot: PackedInt32Array) -> Vector2:
	var w := foot.size()
	var top := 0.0
	for i in w:
		if foot[i] >= 0:
			top = maxf(top, heights[x + i] - foot[i])
	var score := top - float(x) * 0.3   # mild lean to the wall side; valleys fill first
	var held := 0
	var solid := 0
	var touching := 0   # columns in real contact: a ball balanced on one pixel would roll off
	for i in w:
		if foot[i] >= 0:
			solid += 1
			if heights[x + i] - foot[i] >= top - 3.0:
				held += 1
			if heights[x + i] - foot[i] >= top - 1.0:
				touching += 1
	if float(held) < solid * 0.7 or touching < 2:
		score += 500.0
	if top > MAX_TOP:
		score += 1000.0
	return Vector2(top, score)


## Full heap: nothing more fits under the top of the screen, so the thing lands in front of
## the heap's face instead, resting on what is already there. The height map stays as it is:
## it is in front, not on top.
func _full(at: Vector2, h: float) -> bool:
	return at.y + h > MAX_TOP or _last_score >= 500.0


## Once the heap is full a thing falls in front of it: from a random height it drops until
## the pixels right under it are part of the heap (or the desk), so it visibly rests on them.
func _in_front(foot: PackedInt32Array, h: float) -> Vector2:
	var w := foot.size()
	var x := rng.randi_range(0, WIDTH - w)
	var b := floori(rng.randf_range(0.0, maxf(0.0, MAX_TOP - h)))
	while b > 0:
		var held := 0
		var solid := 0
		for i in w:
			if foot[i] < 0:
				continue
			solid += 1
			var under := b + foot[i] - 1
			if under < 0 or _solid[under * WIDTH + x + i] != 0:
				held += 1
		if solid > 0 and held >= maxi(2, ceili(solid * 0.3)):
			break
		b -= 1
	return Vector2(x, b)


func _paint(x: int, bottom: float, mask: PackedByteArray, w: int) -> void:
	var rows := int(size.y)
	var h := mask.size() / maxi(1, w)
	for k in h:
		var gy := int(bottom) + k
		if gy < 0 or gy >= rows:
			continue
		for i in w:
			if mask[k * w + i] != 0 and x + i >= 0 and x + i < WIDTH:
				_solid[gy * WIDTH + x + i] = 1


## Column outline of a texture: per column, the rows of air under it (foot) and its top
## measured from the bottom row (crown); -1 where the column is empty.
static func _outline(t: Texture2D, flip: bool) -> Array:
	var w := t.get_width()
	var h := t.get_height()
	var foot := PackedInt32Array()
	var crown := PackedInt32Array()
	foot.resize(w)
	crown.resize(w)
	foot.fill(-1)
	crown.fill(-1)
	var mask := PackedByteArray()   # opaque pixels, row 0 = the bottom row
	mask.resize(w * h)
	var img := t.get_image()
	if img == null:
		foot.fill(0)
		crown.fill(h)
		mask.fill(1)
		return [foot, crown, mask]
	if img.is_compressed():
		img.decompress()
	for x in w:
		var col := w - 1 - x if flip else x
		for y in range(h - 1, -1, -1):
			if img.get_pixel(col, y).a > 0.5:
				mask[(h - 1 - y) * w + x] = 1
				if foot[x] < 0:
					foot[x] = h - 1 - y
				crown[x] = h - y
	return [foot, crown, mask]


func _rest(x: int, top: float, crown: PackedInt32Array) -> void:
	for i in crown.size():
		if crown[i] >= 0:
			heights[x + i] = maxf(heights[x + i], top + crown[i])   # next thing sits on, not in, the top pixel


const PROP_SPRITES := {
	"carton": ["prop_carton_a", "prop_carton_b", "prop_carton_c"],
	"books": ["prop_books_a", "prop_books_b"],
	"bottle": ["prop_bottle_a", "prop_bottle_b"],
	"bag": ["prop_bag_a", "prop_bag_b"],
}


## One stacked object: a Pixelwright prop sprite (M1-14); the rect-drawn PixelProp is the fallback.
func _add_stack_object(animate: bool) -> void:
	var kind: String = KINDS[stack.size() % KINDS.size()]
	var seed_v := rng.randi()
	var ids: Array = PROP_SPRITES[kind]
	var id: String = ids[seed_v % ids.size()]
	var n: Control
	var foot: PackedInt32Array
	var crown: PackedInt32Array
	var mask: PackedByteArray
	if Assets.entries.has(id):
		var t := Assets.tex(id)
		var r := TextureRect.new()
		r.texture = t
		r.size = t.get_size()
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var shape := _outline(t, false)
		foot = shape[0]
		crown = shape[1]
		mask = shape[2]
		n = r
	else:
		var p := PixelProp.new()
		p.kind = kind
		p.seed_v = seed_v
		p.setup()
		foot = PackedInt32Array()
		crown = PackedInt32Array()
		foot.resize(int(p.size.x))
		crown.resize(int(p.size.x))
		foot.fill(0)
		crown.fill(int(p.size.y))
		mask.resize(int(p.size.x) * int(p.size.y))
		mask.fill(1)
		n = p
	var h := n.size.y
	var at := _place(foot)
	if _full(at, h):
		at = _in_front(foot, h)
	else:
		_rest(int(at.x), at.y, crown)
	_paint(int(at.x), at.y, mask, foot.size())
	_land(n, Vector2(at.x, size.y - at.y - h), animate)
	stack.append(n)


func _land(n: Control, target: Vector2, animate: bool) -> void:
	_layer.add_child(n)
	if animate:
		n.position = Vector2(target.x, -n.size.y - 4.0)
		var tw := create_tween()
		tw.tween_property(n, "position", target, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		n.position = target


## `tag` (M1-41): "on" hangs an accent tag on a prop for the current crush, "off" a paper one on a
## prop for someone gone.
func add_item(id: String, animate: bool = true, tag: String = "") -> void:
	# the heap shows the double-size drawing when there is one (the 1x sprite is for the maze grid)
	if Assets.entries.has(id + "_lg"):
		id += "_lg"
	var t := Assets.tex(id)
	var h := float(t.get_height())
	var flip := rng.randf() < 0.5 and not id.begins_with("pile_tab")
	var shape := _outline(t, flip)
	var at := _place(shape[0])
	if _full(at, h):
		at = _in_front(shape[0], h)
	else:
		_rest(int(at.x), at.y, shape[1])
	_paint(int(at.x), at.y, shape[2], t.get_width())
	var rest := Vector2(at.x, size.y - at.y - h)
	var r := TextureRect.new()
	r.texture = t
	r.size = t.get_size()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.flip_h = flip
	if tag != "":
		_tag(r, tag, flip)
	if tag == "off":   # the show closed: washed out, and it sags a little
		r.material = _gone_mat
		rest += Vector2(0, 2)
	items.append(r)
	_land(r, rest, animate)
	if tag == "on":
		_lead = Rect2(rest, r.size)
		_light()
		if animate and not GameState.pile_prop.is_empty() and GameState.prop_state(int(GameState.pile_prop.back())) == "waiting":   # a keepsake lands quietly
			var who := String(GameState.crush.get("name", "")).get_slice(" ", 0)
			get_tree().create_timer(0.5).timeout.connect(func(): beat("for %s." % who if who != "" else "for later."))
	_update_stage(items.size())
	if items.size() % ITEMS_PER_STACK == 0:
		_add_stack_object(animate)


## A prop's luggage tag, hanging off the item's top corner by its string.
func _tag(r: TextureRect, tag: String, flip: bool) -> void:
	var sid := "prop_tag_" + tag
	var t: Control
	if Assets.entries.has(sid):
		var tr := TextureRect.new()
		tr.texture = Assets.tex(sid)
		tr.size = tr.texture.get_size()
		t = tr
	else:   # procedural fallback: a 6x8 card with a punched hole
		t = Control.new()
		t.size = Vector2(6, 8)
		UI.rect(t, Vector2.ZERO, t.size, "ink")
		UI.rect(t, Vector2.ONE, Vector2(4, 6), "alert_red" if tag == "on" else "dusk")
		UI.rect(t, Vector2(2, 2), Vector2(2, 1), "ink")
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.position = Vector2(1 if flip else r.size.x - t.size.x - 1, -2)
	r.add_child(t)
	if tag == "on":
		t.set_meta("x0", t.position.x)
		_tags.append(t)


## The light goes to the lead prop, or out when no prop is waiting.
func _light() -> void:
	for b in [_beam_back, _beam_front]:
		if b == null:
			continue
		b.size = size
		b.target = _lead
		b.cx = _lead.get_center().x
		b.visible = _lead.size != Vector2.ZERO
		b.queue_redraw()


## Tags sway a pixel at a time; dust drifts down the beam.
func _process(delta: float) -> void:
	_sway_t += delta
	_mote_t += delta
	if _sway_t >= SWAY_SECONDS:
		_sway_t = 0.0
		_sway = not _sway
		for i in _tags.size():
			if is_instance_valid(_tags[i]):
				_tags[i].position.x = float(_tags[i].get_meta("x0")) + (1.0 if _sway == (i % 2 == 0) else 0.0)
	if _mote_t >= MOTE_SECONDS and _beam_front.visible:
		_mote_t = 0.0
		_beam_front.step_motes()


## A short card over the lit prop: "for Teo." when it lands, "today?" in the morning.
func beat(text: String, at: Rect2 = Rect2(), loud: bool = false) -> void:
	if at.size == Vector2.ZERO:
		at = _lead
	if at.size == Vector2.ZERO:
		return
	var w := UI.text_width(text) + 8.0
	var card := Control.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.position = Vector2(clampf(floorf(at.get_center().x - w / 2.0), 0.0, size.x - w), maxf(0.0, at.position.y - 18.0))
	add_child(card)
	UI.rect(card, Vector2.ZERO, Vector2(w, 13), "ink")
	UI.rect(card, Vector2.ONE, Vector2(w - 2, 11), "alert_red" if loud else "dusk")
	UI.rect(card, Vector2(floorf(w / 2.0) - 1, 13), Vector2(3, 1), "ink")
	UI.rect(card, Vector2(floorf(w / 2.0), 14), Vector2(1, 1), "ink")
	UI.text(card, text, Vector2(4, -1), "dusk" if loud else "ink", 0, false, loud)
	get_tree().create_timer(3.4 if loud else 2.6).timeout.connect(card.queue_free)


## Morning (M1-41b): the light sweeps the heap from the left and settles on the waiting prop.
func sweep(then_text: String = "today?") -> void:
	if _lead.size == Vector2.ZERO:
		return
	_sweep_to(_lead, then_text, "")


## The reveal (M1-42): the light finds the prop whose day it was (heap item i) and says how it went.
## A crumb gets an accent card; a blow makes the light stutter first.
func reveal_at(i: int, text: String, outcome: String) -> void:
	if i < 0 or i >= items.size():
		return
	var r := items[i]
	var at := Rect2(r.position, r.size)
	for b in [_beam_back, _beam_front]:
		b.size = size
		b.target = at
		b.visible = true
	_sweep_to(at, text, outcome)
	get_tree().create_timer(5.0).timeout.connect(_light)   # then back to whatever still waits


func _sweep_to(at: Rect2, text: String, outcome: String) -> void:
	var tw := create_tween()
	tw.tween_method(func(x: float):
		for b in [_beam_back, _beam_front]:
			b.cx = floorf(x)
			b.queue_redraw(), 8.0, at.get_center().x, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if outcome == "blow":
		for k in 3:
			tw.tween_callback(func(): _beam_front.visible = false; _beam_back.visible = false)
			tw.tween_interval(0.12)
			tw.tween_callback(func(): _beam_front.visible = true; _beam_back.visible = true)
			tw.tween_interval(0.18)
	tw.tween_callback(func(): beat(text, at, outcome == "crumb"))


## Everything on the pile: the stacked objects plus every item that landed.
func total() -> int:
	return stack.size() + items.size()


func top_height() -> float:
	var m := 0.0
	for v in heights:
		m = maxf(m, v)
	return m


## Ending: the pile slides over the monitor. `onto` is in this node's local space.
func topple(onto: Rect2, seconds: float, avoid: Rect2 = Rect2()) -> void:
	_beam_back.visible = false   # the show is over
	_beam_front.visible = false
	if _base.visible:
		var bt := create_tween()
		bt.tween_property(_base, "position", (_base.position + Vector2(-64, 6)).floor(), seconds * 0.8) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	var all: Array[Control] = []
	all.append_array(stack)
	all.append_array(items)
	all.sort_custom(func(a, b): return a.position.y < b.position.y)   # top of the heap falls first
	for i in all.size():
		var target := Vector2.ZERO
		for attempt in 24:   # land around the ending card, not hidden under it
			target = Vector2(rng.randf_range(onto.position.x, onto.end.x - all[i].size.x),
				rng.randf_range(onto.position.y, onto.end.y - all[i].size.y))
			if not Rect2(target, all[i].size).grow(2.0).intersects(avoid):
				break
		var tw := create_tween()
		tw.tween_interval(i * seconds / maxf(1.0, all.size()) * 0.6)
		tw.tween_property(all[i], "position", target.floor(), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


## One stacked object, drawn with integer rects only: 1-px ink outline, flat fill, a light top
## face and a darker right side. Sizes and colours vary by seed, always from the palette.
class PixelProp extends Control:
	var kind := "carton"
	var seed_v := 0
	var _r := RandomNumberGenerator.new()

	func setup() -> void:
		_r.seed = seed_v
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		match kind:
			"carton": size = Vector2(_r.randi_range(14, 22) * 2, _r.randi_range(9, 13) * 2)
			"books": size = Vector2(_r.randi_range(22, 30), _r.randi_range(4, 7) * 4 + 1)
			"bottle": size = Vector2(_r.randi_range(5, 7) * 2, _r.randi_range(10, 14) * 2)
			"bag": size = Vector2(_r.randi_range(11, 15) * 2, _r.randi_range(12, 16) * 2)

	func _px(x: float, y: float, w: float, h: float, c: String) -> void:
		draw_rect(Rect2(x, y, w, h), Assets.col(c))

	func _boxed(x: float, y: float, w: float, h: float, fill: String) -> void:
		_px(x, y, w, h, "ink")
		_px(x + 1, y + 1, w - 2, h - 2, fill)

	func _draw() -> void:
		_r.seed = seed_v
		var w := size.x
		var h := size.y
		match kind:
			"carton":
				_boxed(0, 0, w, h, "skin_mid")
				_px(1, 1, w - 2, 4, "peach")                     # lid
				_px(1, 5, w - 2, 1, "wood")                      # lid seam
				_px(w - 5, 6, 4, h - 7, "wood")                  # shaded side
				var tx := floorf(w / 2.0) - 1.0
				_px(tx, 1, 3, 7, "paper_lilac")                  # tape
				if w >= 30 and h >= 18:
					_px(4, 9, 10, 6, "white")                    # shipping label
					_px(5, 11, 7, 1, "mauve")
					_px(5, 13, 5, 1, "mauve")
			"books":
				var cols := ["screen_mid", "alert_red", "sketch_ink_light", "amber_light", "perfume_pink"]
				var n := int((h - 1.0) / 4.0)
				for i in n:
					var bw := w - float(_r.randi_range(0, 4))
					var bx := float(_r.randi_range(0, int(w - bw)))
					var y := h - 5.0 - i * 4.0
					_boxed(bx, y, bw, 5, cols[(i + seed_v) % cols.size()])
					_px(bx + bw - 4, y + 1, 2, 3, "lilac_light")  # page block
			"bottle":
				var cols := ["perfume_pink", "screen_light", "leaf", "amber_light"]
				var c: String = cols[seed_v % cols.size()]
				var nw := floorf(w / 2.0)
				_boxed(floorf((w - nw) / 2.0), 0, nw, 6, "mauve")      # cap
				_boxed(0, 5, w, h - 5, c)
				_px(2, 7, 1, h - 10, "white")                          # highlight
				_px(1, h - 7, w - 2, 3, "lilac_light")                 # label
			"bag":
				var cols := ["alert_red", "screen_mid", "amber_light"]
				var c: String = cols[seed_v % cols.size()]
				var hx := floorf(w / 2.0) - 4.0
				_px(hx, 0, 8, 2, "ink")                                # handle loop
				_px(hx, 0, 2, 7, "ink")
				_px(hx + 6, 0, 2, 7, "ink")
				_boxed(0, 5, w, h - 5, c)
				_px(1, 6, w - 2, 1, "white")                           # rim light
				_px(1, 8, w - 2, 2, "ink")                             # folded top edge
				_px(w - 5, 10, 4, h - 11, "dusk")                      # side gusset
				_px(4, 13, 6, 5, "white")                              # shop tag
				_px(5, 15, 4, 1, c)
