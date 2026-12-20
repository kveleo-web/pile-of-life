class_name Pile
extends Control
## The Pile of Life. Everything closed, missed, unsent or not dealt with lands here and stays.
## Items stack on a column height map; heap-stage sprites fill in underneath as it grows.

const WIDTH := 160
# stage 0 is already there on day one: the boxes and laundry she never got round to
const STAGES := [[0, "pile_base_0"], [6, "pile_base_1"], [16, "pile_base_2"], [32, "pile_base_3"]]

var heights := PackedFloat32Array()
var items: Array[TextureRect] = []
var rng := RandomNumberGenerator.new()
var _base: TextureRect
var _stage := -1
var _items_layer: Control


func _ready() -> void:
	rng.seed = 1312
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base = TextureRect.new()
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_base.visible = false
	add_child(_base)
	_items_layer = Control.new()
	_items_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_items_layer)
	reset()


func reset() -> void:
	for it in items:
		it.queue_free()
	items.clear()
	heights.resize(WIDTH)
	heights.fill(0.0)
	_stage = -1
	_base.visible = false
	_update_stage(0)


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
	# the heap supports items: raise the height map to the heap's real silhouette (minus a little sink)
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


func add_item(id: String, animate: bool = true) -> void:
	var t := Assets.tex(id)
	var w := int(t.get_width())
	var h := float(t.get_height())
	var x := int(clampf(rng.randfn(WIDTH / 2.0 - w / 2.0, 34.0), 0.0, WIDTH - w))
	var top := 0.0
	for i in range(x, x + w):
		top = maxf(top, heights[i])
	for i in range(x, x + w):
		heights[i] = top + h - 2.0
	var r := TextureRect.new()
	r.texture = t
	r.size = t.get_size()
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.flip_h = rng.randf() < 0.5 and id != "pile_tab"
	var target := Vector2(x, size.y - top - h)
	_items_layer.add_child(r)
	items.append(r)
	_update_stage(items.size())
	if animate:
		r.position = Vector2(x, -h - 4.0)
		var tw := create_tween()
		tw.tween_property(r, "position", target, 0.45).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		r.position = target


func top_height() -> float:
	var m := 0.0
	for v in heights:
		m = maxf(m, v)
	return m


## Ending: the pile slides over the monitor. `onto` is in this node's local space.
func topple(onto: Rect2, seconds: float) -> void:
	# the heap itself slumps sideways into the monitor
	if _base.visible:
		var bt := create_tween().set_parallel()
		bt.tween_property(_base, "position", (_base.position + Vector2(-64, 6)).floor(), seconds * 0.8) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	for i in items.size():
		var it := items[items.size() - 1 - i]
		var target := Vector2(rng.randf_range(onto.position.x, onto.end.x), rng.randf_range(onto.position.y, onto.end.y))
		var tw := create_tween()
		tw.tween_interval(i * seconds / maxf(1.0, items.size()) * 0.6)
		tw.tween_property(it, "position", target.floor(), 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
