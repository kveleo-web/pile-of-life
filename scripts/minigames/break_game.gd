class_name BreakGame
extends Minigame
## A break (M1-31), from Home in the dock during the workday: water, a walk, a cheap meal, a call
## to her mother. Each costs workday minutes and lifts her mood a little now. Done on consecutive
## days, an action becomes a habit, and each habit eases the desktop drain for the rest of the run:
## (M1-47) While a crush runs there is a fifth way to spend ten minutes: the long way, past them.
## the slow reward. Calls to her mother go one of four ways.

static var _data: Dictionary = {}

var _cards: Array[Control] = []
var _line: Label
var _habits_l: Label
var _hunt: Button
var rng := RandomNumberGenerator.new()


static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open("res://data/self_care.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d
	return _data


static func actions() -> Array:
	return data().get("actions", [])


func _ready() -> void:
	rng.randomize()
	build_frame("HOME · A BREAK")
	var on := not GameState.crush.is_empty()
	UI.text(body, "what would help, right now?" if on else "what would help, right now? each one costs a bit of the workday.", Vector2(6, -1 if on and Monitor.phone else 2), "ink", 262.0 if Monitor.phone else 0.0)
	if on:
		var hw := UI.text_width(GameState.hunt_label()) + 12.0
		_hunt = UI.button(body, GameState.hunt_label(), Vector2(6, 13) if Monitor.phone else Vector2(body.size.x - 6.0 - hw, 1), hw, hunt, 16)
		_hunt.disabled = not GameState.can_hunt()
	for k in actions().size():
		_cards.append(Control.new())
		_cards[k].position = Vector2(6 + (k % 2) * 132, 33 + (k / 2) * 113) if Monitor.phone else Vector2(6 + k * 108, 20)
		_cards[k].size = Vector2(130, 112) if Monitor.phone else Vector2(102, 152)
		_cards[k].mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		body.add_child(_cards[k])
		var kk := k
		_cards[k].gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				take(actions()[kk]["id"]))
	var ly := 259.0 if Monitor.phone else 172.0
	var lh := 41.0 if Monitor.phone else 33.0
	UI.plate(body, Vector2(6, ly), Vector2(body.size.x - 12, lh))
	UI.rect(body, Vector2(7, ly + 1), Vector2(3, lh - 2), "alert_red")
	_line = UI.text(body, "a habit is two days in a row. each one makes the workday drain a little slower.", Vector2(14, ly), "ink", body.size.x - 24)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.max_lines_visible = 3 if Monitor.phone else 2
	_habits_l = UI.text(body, "", Vector2(6, 302 if Monitor.phone else 216), "mauve")
	UI.button(body, "back to work", Vector2(body.size.x - 102, 318 if Monitor.phone else 214), 96, finish, 16)
	_draw_cards()


func _done_today(a: Dictionary) -> int:
	return GameState.stats.get("care_" + String(a["id"]), 0)


func _draw_cards() -> void:
	for k in _cards.size():
		var c := _cards[k]
		var a: Dictionary = actions()[k]
		for ch in c.get_children():
			ch.free()
		var used := _done_today(a) >= int(a.get("per_day", 1))
		var ph := Monitor.phone
		var ys: Array = [3, 17, 42, 57, 93] if ph else [75, 88, 104, 119, 132]   # name, cost, streak, pips, today
		UI.plate(c, Vector2.ZERO, Vector2(128, 110) if ph else Vector2(100, 150))
		if not ph:
			var fl := UI.rect(c, Vector2(1, 66), Vector2(98, 6), "dusk")
			fl.color = Assets.raw("mauve")
			UI.rect(c, Vector2(1, 66), Vector2(98, 1), "ink")
		if Assets.entries.has(a["sprite"]):
			UI.sprite(c, a["sprite"] + "_lg", Vector2(54, 20) if ph else Vector2(14, 1))
		UI.text(c, a["name"], Vector2(5, ys[0]), "ink", 0, false, true)
		var cost := "%d min" % int(a["minutes"])
		if a.has("price"):
			cost += " · €%d" % int(a["price"])
		UI.text(c, cost, Vector2(5, ys[1]), "mauve")
		# the streak, as pips: one per day in a row, up to seven
		var streak: int = GameState.habits.get(a["id"], 0)
		UI.text(c, "habit" if streak >= 2 else "streak", Vector2(5, ys[2]), "ink" if streak >= 2 else "mauve", 0, true)
		for i in 7:
			var px := Vector2(5 + i * (6 if ph else 9), ys[3])
			UI.rect(c, px, Vector2(7, 7), "ink")
			if i >= streak:
				UI.rect(c, px + Vector2.ONE, Vector2(5, 5), "dusk")
		var today := "done today" if used else ("%d of %d today" % [_done_today(a), int(a["per_day"])] if int(a.get("per_day", 1)) > 1 else "not yet today")
		UI.text(c, today, Vector2(5, ys[4]), "alert_red" if used else "mauve")
		if used:   # a stamp, not a cover: the picture stays
			var r := 122.0 if ph else 94.0
			var sw := UI.text_width("done", Assets.BODY_SIZE, true) + 8
			UI.rect(c, Vector2(r - sw, 5), Vector2(sw + 2, 15), "ink")
			UI.rect(c, Vector2(r + 1 - sw, 6), Vector2(sw, 13), "alert_red")
			UI.text(c, "done", Vector2(r + 4 - sw, 5), "dusk", 0, false, true)
	var n := GameState.habits_kept()
	_habits_l.text = "habits kept: %d · the drain is %d%% slower" % [n, roundi(GameState.HABIT_EASE * n * 100)] if n > 0 \
		else "no habits yet. tomorrow counts too."


## The long way, past them, in case.
func hunt() -> String:
	var r := GameState.hunt()
	if r.is_empty():
		return ""
	_line.text = r["line"]
	if r["hit"]:
		Juice.win(self, _hunt.global_position - global_position + Vector2(40, 20), "there", true)
	else:
		Sfx.play("let_go")
	_hunt.disabled = not GameState.can_hunt()
	return r["line"]


## Do one thing. Returns false when it is used up for today.
func take(id: String) -> bool:
	var a: Dictionary = {}
	for x in actions():
		if x["id"] == id:
			a = x
	if a.is_empty() or _done_today(a) >= int(a.get("per_day", 1)):
		Sfx.play("click", 0.8)
		return false
	if a.has("price") and not GameState.pay(float(a["price"])):   # money (M1-33)
		Sfx.play("erase")
		_line.text = "card declined. toast it is."
		return false
	var n := _done_today(a)
	GameState.count("care_" + id)
	GameState.count("breaks")
	GameState.spend_minutes(float(a["minutes"]))
	var spot := body.position + _cards[actions().find(a)].position + Vector2(50, 40)
	var line := ""
	if id == "call":
		var r := _call()
		GameState.add_mood(float(r["lift"]))
		GameState.last_call_day = GameState.day
		line = GameState.pick("call." + String(r["kind"]), r.get("lines", [""]))
		if r["kind"] == "guilt":
			Juice.quiet(self, spot)
		else:
			Juice.win(self, spot, "she's glad" if r["kind"] == "warm" else "", r["kind"] == "warm")
	else:
		GameState.add_mood(float(a["lift"]))
		var lines: Array = a.get("lines", [""])
		line = lines[mini(n, lines.size() - 1)] if id == "water" else lines[rng.randi() % lines.size()]
		Juice.win(self, spot, a.get("word", ""), id == "walk")
	_line.text = line
	_draw_cards()
	return true


## How the call goes: warmer when she is steadier and calls often; guiltier the longer it has been.
func _call() -> Dictionary:
	var outs: Array = data().get("call", [])
	var since := GameState.day - GameState.last_call_day if GameState.last_call_day > 0 else 4
	var w := {"warm": 2 + GameState.habits.get("call", 0) + (2 if tier() >= 3 else 0),
		"fine": 3, "guilt": 1 + mini(since, 4), "voicemail": 2}
	var total := 0
	for o in outs:
		total += int(w.get(o["kind"], 1))
	var roll := rng.randi() % maxi(total, 1)
	for o in outs:
		roll -= int(w.get(o["kind"], 1))
		if roll < 0:
			return o
	return outs[0] if not outs.is_empty() else {"kind": "fine", "lift": 1.0, "lines": [""]}
