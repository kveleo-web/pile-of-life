class_name RepackGame
extends Minigame
## The evening (M1-24): she sorts a few things off the heap. Each one goes into the memory box,
## out the door (given away, or recycled if it is paper), into the resale box for a few euros,
## or stays for another day. Nothing has to go. Every sorted thing comes off the heap and stops
## counting as clutter, so the room gets lighter a little at a time, never in one expensive fix.
## How many things she has the energy for depends on her mood.

const PHYSICAL := ["pile_perfume", "pile_gift", "pile_book", "pile_decor", "pile_plush", "pile_bag", "pile_mail"]
const NAMES := {
	"pile_perfume": "a perfume, mostly full", "pile_gift": "a parcel, still taped", "pile_book": "a book, spine uncracked",
	"pile_decor": "an ornament", "pile_plush": "a plush", "pile_bag": "a bag of bags", "pile_mail": "a stack of paper",
}
const RESALE := {"pile_perfume": 8, "pile_gift": 4, "pile_book": 2, "pile_decor": 5, "pile_plush": 1, "pile_bag": 0, "pile_mail": 0}
const MEMORY_BOX_SLOTS := 8
const ENERGY := [2, 3, 4, 5, 6]          # things she can face tonight, by mood tier

## [id, label, what it does, sprite]
const BOXES := [
	["memory", "memory box", "kept, out of sight", "prop_carton_a"],
	["door", "out the door", "give or recycle", "prop_bag_a"],
	["resell", "resale box", "a few euros", "prop_carton_b"],
	["stay", "not today", "it can stay", "prop_books_b"],
]

var tray: Array = []          # [{"id", "name", "text", "sentimental": bool, "data"}]
var picked := -1
var done_count := 0
var energy := 4
var _room: Dictionary = {}
var _tray_box: Control
var _line: Label
var _boxes: Array[Control] = []
var _memory_sprite: Control
var _last_eur := 0


func _ready() -> void:
	build_frame("HOME · REPACK")
	var f := FileAccess.open("res://data/room_items.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_room = d
	energy = ENERGY[clampi(tier(), 0, 4)]
	_fill_tray()
	UI.text(body, "tonight: sort a few things off the heap. nothing has to go.", Vector2(6, 2), "ink")
	UI.button(body, "enough for today", Vector2(326, 1), 106, func(): finish())
	_tray_box = Control.new()
	_tray_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_tray_box)
	_line = UI.text(body, "", Vector2(10, 116), "ink", 418)
	for k in BOXES.size():
		_boxes.append(_box(k))
	_draw_tray()
	_update()


## Up to six things: today's memory from the room first, then the newest physical things on the heap.
func _fill_tray() -> void:
	var done: Array = GameState.run_stats.get("sentimental_done", [])
	for s in _room.get("sentimental", []):
		if not done.has(s["id"]):
			tray.append({"id": s["sprite"], "name": s["name"], "text": s["text"], "sentimental": true, "data": s})
			break
	for i in range(GameState.pile.size() - 1, -1, -1):
		if tray.size() >= 6:
			break
		var id: String = GameState.pile[i]
		if id in PHYSICAL:
			tray.append({"id": id, "name": NAMES[id], "text": _story(id), "sentimental": false, "pile_index": i})


func _story(id: String) -> String:
	for o in GameState.owned:
		if o.get("id", "") == id:
			return "bought on a deal. used %d of 2 times. now it just sits there." % (2 - o["uses"]) if o["uses"] > 0 \
				else "bought on a deal. used twice. it has been clutter since."
	return "it has been on the heap for a while."


func _draw_tray() -> void:
	for c in _tray_box.get_children():
		c.queue_free()
	UI.plate(_tray_box, Vector2(6, 18), Vector2(426, 92))
	if tray.is_empty():
		UI.text(_tray_box, "nothing on the heap she can put in a box tonight.", Vector2(14, 56), "ink")
		return
	for k in tray.size():
		var it: Dictionary = tray[k]
		var x := 10.0 + k * 70.0
		var slot := Control.new()
		slot.position = Vector2(x, 22)
		slot.size = Vector2(66, 84)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_tray_box.add_child(slot)
		if k == picked:
			UI.rect(slot, Vector2.ZERO, slot.size, "alert_red")
			UI.rect(slot, Vector2(2, 2), slot.size - Vector2(4, 4), "dusk")
		var sid: String = it["id"] + "_lg" if Assets.entries.has(it["id"] + "_lg") else it["id"]
		var spr := UI.sprite(slot, sid, Vector2.ZERO)
		spr.position = Vector2(floorf((66 - spr.size.x) / 2.0), 44 - spr.size.y)
		var name_l := UI.text(slot, it["name"], Vector2(3, 48), "alert_red" if it["sentimental"] else "ink", 60)
		name_l.max_lines_visible = 2
		var kk := k
		slot.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_pick(kk))


func _box(k: int) -> Control:
	var b: Array = BOXES[k]
	var c := Control.new()
	c.position = Vector2(6 + k * 108, 134)
	c.size = Vector2(102, 82)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	body.add_child(c)
	UI.plate(c, Vector2.ZERO, Vector2(100, 80))
	if b[3] != "":
		var s := UI.sprite(c, b[3], Vector2.ZERO)
		if k == 0:
			_memory_sprite = s
		s.position = Vector2(floorf((100 - s.size.x) / 2.0), 34 - s.size.y)
	if b[0] == "resell":
		UI.rect(c, Vector2(64, 6), Vector2(12, 11), "alert_red")
		UI.text(c, "€", Vector2(67, 5), "dusk", 0, false, true)
	UI.text(c, b[1], Vector2(5, 38), "ink", 0, false, true)
	var sub := UI.text(c, b[2], Vector2(5, 52), "ink", 90)
	sub.name = "sub"
	c.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			place(b[0]))
	return c


func _pick(k: int) -> void:
	Sfx.play("pickup")
	picked = k
	_draw_tray()
	_update()


func _update() -> void:
	set_title("HOME · REPACK · %d/%d" % [done_count, energy])
	if picked >= 0 and picked < tray.size():
		_line.text = tray[picked]["text"]
	elif tray.is_empty():
		_line.text = ""
	else:
		_line.text = "pick something from the heap, then a box."
	var box_full: bool = GameState.run_stats.get("memory_box", 0) >= MEMORY_BOX_SLOTS
	_memory_sprite.visible = not box_full or Time.get_ticks_msec() % 1000 < 500
	if box_full and picked >= 0:
		_line.text += "  (the memory box is full.)"


## Put the picked thing in a box. Returns false when nothing happened.
func place(where: String) -> bool:
	if picked < 0 or picked >= tray.size() or done_count >= energy:
		return false
	var it: Dictionary = tray[picked]
	match where:
		"memory":
			if GameState.run_stats.get("memory_box", 0) >= MEMORY_BOX_SLOTS:
				_line.text = "the memory box is full. memories need room too."
				return false
			GameState.run_stats["memory_box"] = GameState.run_stats.get("memory_box", 0) + 1
			GameState.add_mood(2.5 if it["sentimental"] else 1.5)
			GameState.count("items_kept")
		"door":
			if it["sentimental"] and tier() <= 1:
				_line.text = (_room.get("blocked_lines", ["Not today."]) as Array).pick_random()
				return false
			GameState.add_mood(1.5)
			GameState.count("items_binned")
		"resell":
			var eur: int = RESALE.get(it["id"], 1)
			GameState.add_mood(0.5)
			GameState.count("resold")
			GameState.count("earned", eur)
			_last_eur = eur
		"stay":
			GameState.count("items_piled")
	# a win for clearing things; his, his mother's and her mother's things go quietly
	var spot := body.position + _boxes[["memory", "door", "resell", "stay"].find(where)].position + Vector2(50, 20)
	if it["sentimental"] and where != "stay":
		Juice.quiet(self, spot)
	elif where == "door":
		Sfx.play("bin")
		Juice.win(self, spot, "lighter", true)
	elif where != "stay":
		Juice.win(self, spot, "packed" if where == "memory" else "€%d" % _last_eur)
	else:
		Sfx.play("pickup")
	if where != "stay":
		if it["sentimental"]:
			var done: Array = GameState.run_stats.get("sentimental_done", [])
			done.append(it["data"]["id"])
			GameState.run_stats["sentimental_done"] = done
		else:
			GameState.take_from_pile(it["id"])
	tray.remove_at(picked)
	picked = -1
	done_count += 1
	_draw_tray()
	_update()
	_line.text = _said(where, it)
	if done_count >= energy:
		_line.text = "that's enough for tonight. the room is a little lighter."
	return true


## What happened, in one plain line.
func _said(where: String, it: Dictionary) -> String:
	match where:
		"memory":
			return "in the memory box, lid on. %d of %d places used." % [GameState.run_stats.get("memory_box", 0), MEMORY_BOX_SLOTS]
		"door":
			return (_room.get("bin_lines", ["Gone. The shelf looks bigger."]) as Array).pick_random()
		"resell":
			return "listed. sold for €%d. %s" % [_last_eur, "nobody wanted it, but it's gone." if _last_eur == 0 else "it's something."]
	return (_room.get("keep_lines", ["It stays."]) as Array).pick_random()
