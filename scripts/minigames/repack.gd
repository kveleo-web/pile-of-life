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
const SHORT := {
	"pile_perfume": "perfume", "pile_gift": "a parcel", "pile_book": "a book", "pile_decor": "ornament",
	"pile_plush": "a plush", "pile_bag": "bags", "pile_mail": "paper",
}
const RESALE := {"pile_key": 0, "pile_diary": 0, "pile_lid": 0, "pile_postit": 0, "pile_perfume": 8, "pile_gift": 4, "pile_book": 2, "pile_decor": 5, "pile_plush": 1, "pile_bag": 0, "pile_mail": 0}
const MEMORY_BOX_SLOTS := 8
const ENERGY := [2, 3, 4, 5, 6]          # things she can face tonight, by mood tier

## [id, label, what it does, sprite]
const BOXES := [
	["memory", "memory box", "out of sight", "prop_carton_a"],
	["door", "out the door", "give or recycle", "prop_bag_a"],
	["resell", "resale box", "on Secondly", "prop_carton_b"],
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
	UI.text(body, "tonight: sort a few things off the heap. nothing has to go.", Vector2(6, 2), "ink", 262.0 if Monitor.phone else 0.0)
	UI.button(body, "enough for today", Vector2(162, 320) if Monitor.phone else Vector2(326, 1), 106, func(): finish())
	var ly := 173.0 if Monitor.phone else 98.0
	var lh := 41.0 if Monitor.phone else 26.0
	_tray_box = Control.new()
	_tray_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(_tray_box)
	# the story line: one plain sentence about the thing in her hand
	UI.plate(body, Vector2(6, ly), Vector2(body.size.x - 12, lh))
	UI.rect(body, Vector2(7, ly + 1), Vector2(3, lh - 2), "alert_red")
	_line = UI.text(body, "", Vector2(14, ly), "ink", body.size.x - 24)
	_line.max_lines_visible = 3 if Monitor.phone else 2
	_line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for k in BOXES.size():
		_boxes.append(_box(k))
	_draw_tray()
	_update()


## Up to six things: today's memory from the room first, then the newest physical things on the heap.
func _fill_tray() -> void:
	var done: Array = GameState.run_stats.get("sentimental_done", [])
	for s in _room.get("sentimental", []):
		if not done.has(s["id"]):
			tray.append({"id": s["sprite"], "name": s.get("short", s["name"]), "text": s["text"], "sentimental": true, "data": s})
			break
	# props first (M1-41): the things bought for someone's eyes, newest first
	for i in range(GameState.pile.size() - 1, -1, -1):
		var u := int(GameState.pile_prop[i])
		if tray.size() >= 6 or u == 0:
			continue
		var p: Dictionary = GameState.props[u]
		tray.append({"id": GameState.pile[i], "name": String(p["name"]).trim_prefix("the ").trim_prefix("new "), "text": GameState.prop_card(u),
			"sentimental": false, "pile_index": i, "uid": u, "state": String(p["state"])})
	for i in range(GameState.pile.size() - 1, -1, -1):
		if tray.size() >= 6:
			break
		var id: String = GameState.pile[i]
		if id in PHYSICAL and int(GameState.pile_prop[i]) == 0:
			tray.append({"id": id, "name": SHORT[id], "text": NAMES[id] + ". " + _story(id), "sentimental": false, "pile_index": i})


func _story(id: String) -> String:
	for o in GameState.owned:
		if o.get("id", "") == id:
			return "bought on a deal. used %d of 2 times. now it just sits there." % (2 - o["uses"]) if o["uses"] > 0 \
				else "bought on a deal. used twice. it has been clutter since."
	return GameState.line_of("heap")


## The heap tonight (M1-27): each thing on its own card standing on a dotted shelf, centred,
## with an energy meter in the corner. The picked card lifts and takes an accent frame.
func _draw_tray() -> void:
	for c in _tray_box.get_children():
		c.queue_free()
	_tray_box.position.y = 12.0 if Monitor.phone else 0.0
	var pw := body.size.x - 12.0
	UI.plate(_tray_box, Vector2(6, 18), Vector2(pw, 138.0 if Monitor.phone else 76.0))
	UI.text(_tray_box, "THE HEAP", Vector2(12, 20), "mauve", 0, true)
	UI.text(_tray_box, "ENERGY", Vector2(pw - 88, 20), "mauve", 0, true)
	for i in energy:
		var px := pw - 46.0 + i * 8
		UI.rect(_tray_box, Vector2(px, 23), Vector2(6, 6), "ink")
		if i >= energy - done_count:
			UI.rect(_tray_box, Vector2(px + 1, 24), Vector2(4, 4), "dusk")   # spent
	if tray.is_empty():
		UI.text(_tray_box, "nothing on the heap I can put in a box tonight.", Vector2(14, 52), "ink", pw - 20)
		return
	var per := 3 if Monitor.phone else 6
	var x0 := 6.0 + floorf((pw - (mini(per, tray.size()) * 70.0 - 6.0)) / 2.0)
	for k in tray.size():
		var it: Dictionary = tray[k]
		var up := k == picked
		var slot := Control.new()
		slot.position = Vector2(x0 + (k % per) * 70.0, 34 + (k / per) * 61 - (3 if up else 0))
		slot.size = Vector2(64, 56)
		slot.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_tray_box.add_child(slot)
		var sh := UI.rect(slot, Vector2(2, 2 + (3 if up else 0)), slot.size, "dusk")
		sh.color = Assets.raw("dusk")
		UI.rect(slot, Vector2.ZERO, slot.size, "alert_red" if up else "ink")
		UI.rect(slot, Vector2(2, 2) if up else Vector2.ONE, slot.size - (Vector2(4, 4) if up else Vector2(2, 2)), "dusk")
		var shelf := UI.rect(slot, Vector2(3, 32), Vector2(58, 6), "dusk")
		shelf.color = Assets.raw("mauve")
		UI.rect(slot, Vector2(3, 32), Vector2(58, 1), "ink")
		var sid: String = it["id"] + "_lg" if Assets.entries.has(it["id"] + "_lg") else it["id"]
		var spr := UI.sprite(slot, sid, Vector2.ZERO)
		spr.position = Vector2(floorf((64 - spr.size.x) / 2.0), 34 - spr.size.y)
		if it["sentimental"]:
			_heart(slot, Vector2(53, 4))
		elif it.has("uid"):
			_prop_tag(slot, Vector2(55, 3), GameState.prop_tag_at(int(it["pile_index"])))
		var name_l := UI.text(slot, it["name"], Vector2(4, 39), "alert_red" if it["sentimental"] or it.get("state", "") in ["waiting", "crumb", "keepsake"] else "ink", 58)
		name_l.max_lines_visible = 1
		name_l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var kk := k
		slot.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_pick(kk))


## A prop's tag (M1-41): accent while its show is on, paper once that person is gone.
func _prop_tag(parent: Control, at: Vector2, tag: String) -> void:
	var on := tag != "off"
	var sid := "prop_tag_" + tag
	if Assets.entries.has(sid):
		UI.sprite(parent, sid, at)
		return
	UI.rect(parent, at, Vector2(6, 8), "ink")
	UI.rect(parent, at + Vector2.ONE, Vector2(4, 6), "alert_red" if on else "dusk")
	UI.rect(parent, at + Vector2(2, 2), Vector2(2, 1), "ink")


## A 7x6 pixel heart: someone gave her this.
func _heart(parent: Control, at: Vector2) -> void:
	for r in [[1, 0, 2], [4, 0, 2], [0, 1, 7], [0, 2, 7], [1, 3, 5], [2, 4, 3], [3, 5, 1]]:
		UI.rect(parent, at + Vector2(r[0], r[1]), Vector2(r[2], 1), "alert_red")


## A box (M1-27): its prop at 2x standing on a dotted floor, name and one short line under it.
## When something is picked, the boxes it can go in get an accent lip; a box it cannot go in is dotted over.
func _box(k: int) -> Control:
	if Monitor.phone:
		return _box_small(k)
	var b: Array = BOXES[k]
	var c := Control.new()
	c.position = Vector2(6 + k * 108, 128)
	c.size = Vector2(102, 92)
	c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	body.add_child(c)
	UI.plate(c, Vector2.ZERO, Vector2(100, 90))
	var lip := UI.rect(c, Vector2(1, 1), Vector2(98, 3), "alert_red")
	lip.name = "lip"
	lip.visible = false
	var floor_r := UI.rect(c, Vector2(1, 50), Vector2(98, 8), "dusk")
	floor_r.color = Assets.raw("mauve")
	UI.rect(c, Vector2(1, 50), Vector2(98, 1), "ink")
	if b[3] != "" and Assets.entries.has(b[3]):
		var s := UI.sprite(c, b[3], Vector2.ZERO, 2)
		if k == 0:
			_memory_sprite = s
		s.position = Vector2(floorf((100 - s.size.x) / 2.0), 54 - s.size.y)
	if b[0] == "resell":
		UI.rect(c, Vector2(78, 8), Vector2(14, 13), "ink")
		UI.rect(c, Vector2(79, 9), Vector2(12, 11), "alert_red")
		UI.text(c, "€", Vector2(82, 8), "dusk", 0, false, true)
	UI.text(c, b[1], Vector2(5, 60), "ink", 0, false, true)
	var sub := UI.text(c, b[2], Vector2(5, 74), "ink", 92)
	sub.name = "sub"
	sub.max_lines_visible = 1
	var shut := UI.rect(c, Vector2(1, 1), Vector2(98, 88), "dusk")
	shut.color = Assets.raw("dusk")
	shut.name = "shut"
	shut.visible = false
	c.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			place(b[0]))
	return c


## The same box on a phone: lying on its side, two by two.
func _box_small(k: int) -> Control:
	var b: Array = BOXES[k]
	var c := Control.new()
	c.position = Vector2(6 + (k % 2) * 132, 217 + (k / 2) * 53)
	c.size = Vector2(130, 50)
	body.add_child(c)
	UI.plate(c, Vector2.ZERO, Vector2(128, 48))
	var lip := UI.rect(c, Vector2(1, 1), Vector2(126, 3), "alert_red")
	lip.name = "lip"
	lip.visible = false
	if Assets.entries.has(b[3]):
		var s := UI.sprite(c, b[3], Vector2.ZERO)
		s.position = Vector2(24 - floorf(s.size.x / 2.0), 40 - s.size.y)
		if k == 0:
			_memory_sprite = s
	UI.text(c, b[1], Vector2(48, 4), "ink", 0, false, true)
	var sub := UI.text(c, b[2], Vector2(48, 17), "ink", 78)
	sub.name = "sub"
	sub.max_lines_visible = 2
	var shut := UI.rect(c, Vector2(1, 1), Vector2(126, 46), "dusk")
	shut.color = Assets.raw("dusk")
	shut.name = "shut"
	shut.visible = false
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
	var has := picked >= 0 and picked < tray.size() and done_count < energy
	for k in _boxes.size():
		var where: String = BOXES[k][0]
		var blocked: bool = has and ((where == "door" and tray[picked]["sentimental"] and tier() <= 1) \
			or (where == "memory" and box_full))
		_boxes[k].get_node("lip").visible = has and not blocked
		_boxes[k].get_node("shut").visible = blocked
	(_boxes[0].get_node("sub") as Label).text = "%d of %d places" % [GameState.run_stats.get("memory_box", 0), MEMORY_BOX_SLOTS]
	if _memory_sprite:
		_memory_sprite.visible = not box_full or Time.get_ticks_msec() % 1000 < 500
	if box_full and picked >= 0:
		_line.text += "  (the memory box is full.)"


## Put the picked thing in a box. Returns false when nothing happened.
func place(where: String) -> bool:
	if picked < 0 or picked >= tray.size() or done_count >= energy:
		return false
	var it: Dictionary = tray[picked]
	var uid := int(it.get("uid", 0))
	var backstage := GameState.prop_backstage(uid, where) if uid > 0 else ""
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
			# letting go of a prop for someone gone is the biggest lift the heap has (M1-41)
			GameState.add_mood(GameState.PROP_GONE_DOOR_LIFT if it.get("state", "") == "gone" else 1.5)
			GameState.count("items_binned")
			if uid > 0:
				GameState.count("props_let_go")
		"resell":
			# onto Secondly (M1-29): it waits there for a buyer; worthless things are given away
			var eur: int = RESALE.get(it["id"], 1)
			GameState.add_mood(0.5)
			if eur > 0:
				GameState.list_item(it["id"], it["name"], eur)
			else:
				GameState.count("items_binned")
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
		Juice.win(self, spot, "packed" if where == "memory" else ("listed" if _last_eur > 0 else "gone"))
	else:
		Sfx.play("pickup")
	if where != "stay":
		if it["sentimental"]:
			var done: Array = GameState.run_stats.get("sentimental_done", [])
			done.append(it["data"]["id"])
			GameState.run_stats["sentimental_done"] = done
		else:
			GameState.take_from_pile(it["id"], uid)
	tray.remove_at(picked)
	picked = -1
	done_count += 1
	_draw_tray()
	_update()
	_line.text = backstage if backstage != "" else _said(where, it)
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
			return "listed on Secondly for €%d. buyers will write." % _last_eur if _last_eur > 0 \
				else "nobody would pay for it. given away, gone."
	return (_room.get("keep_lines", ["It stays."]) as Array).pick_random()
