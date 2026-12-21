class_name ProjectsGame
extends Minigame
## Projects (M1-35), the folder in the dock: her hobby. A video planted it. Each day she can do
## a little or go deeper; deeper lifts more, now. The gear opens stage 3, and from there it takes
## more than it gives: it drains, little sessions stop counting, nights pull her further, and
## stage 5 is the crash. Kept small for three days, it becomes hers and eases the drain.

var _line: Label
var _main: Control


func _ready() -> void:
	build_frame("PROJECTS")
	_main = Control.new()
	body.add_child(_main)
	UI.plate(body, Vector2(6, 200), Vector2(316, 31))
	UI.rect(body, Vector2(7, 201), Vector2(3, 29), "alert_red")
	_line = UI.text(body, "", Vector2(14, 201), "ink", 304)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.max_lines_visible = 2
	UI.button(body, "back to work", Vector2(334, 211), 98, finish, 16)
	if GameState.hobby.is_empty():
		_line.text = "nothing has her yet. the feed will find something."
	else:
		_line.text = "one session a day. a little keeps it light; deeper feels better, now."
	_draw()


func _draw() -> void:
	for c in _main.get_children():
		c.free()
	if GameState.hobby.is_empty():
		_empty()
		return
	var d := GameState.hobby_def()
	var h := GameState.hobby
	var st := GameState.hobby_stage()
	set_title("PROJECTS · " + String(d["name"]).to_upper())
	# the picture, on a little stage of its own
	UI.plate(_main, Vector2(6, 4), Vector2(140, 150))
	var fl := UI.rect(_main, Vector2(7, 86), Vector2(138, 8), "dusk")
	fl.color = Assets.raw("mauve")
	UI.rect(_main, Vector2(7, 86), Vector2(138, 1), "ink")
	if Assets.entries.has(d["sprite"]):
		UI.sprite(_main, d["sprite"], Vector2(40, 14), 3)
	UI.text(_main, d["name"], Vector2(12, 98), "ink", 0, false, true)
	UI.text(_main, "since day %d" % int(h["since"]), Vector2(12, 110), "mauve")
	# kept small: three pips, then it's hers
	if h.get("hers", false):
		UI.rect(_main, Vector2(12, 128), Vector2(UI.text_width("HERS") + 6, 11), "alert_red")
		UI.text(_main, "HERS", Vector2(15, 126), "dusk", 0, true)
		UI.text(_main, "the drain is gentler", Vector2(12, 140), "mauve")
	elif st >= GameState.HOBBY_LINE:
		var t := UI.text(_main, "it takes more than it gives now", Vector2(12, 122), "alert_red", 128)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		UI.text(_main, "KEPT SMALL %d/%d" % [int(h["small_days"]), GameState.HOBBY_HERS_DAYS], Vector2(12, 124), "mauve", 0, true)
		for i in GameState.HOBBY_HERS_DAYS:
			var filled := i < int(h["small_days"])
			UI.rect(_main, Vector2(12 + i * 10, 140), Vector2(8, 8), "ink")
			if not filled:
				UI.rect(_main, Vector2(13 + i * 10, 141), Vector2(6, 6), "dusk")
		UI.text(_main, "then it's hers", Vector2(46, 137), "mauve")
	_stages(d, st)
	_actions(d, st)


## The ladder of stages. She sees where she's been, the next step, and nothing past it.
func _stages(d: Dictionary, st: int) -> void:
	UI.text(_main, "WHERE IT'S GOING", Vector2(158, 2), "mauve", 0, true)
	var y := 16.0
	for i in d["stages"].size():
		var name: String = d["stages"][i]["name"]
		if i == GameState.HOBBY_LINE and st >= GameState.HOBBY_LINE:
			# she only sees the line once she's past it
			for x in range(158, 430, 4):
				UI.rect(_main, Vector2(x, y), Vector2(2, 1), "alert_red")
			UI.text(_main, "it stopped being fun about here", Vector2(160, y + 1), "alert_red")
			y += 18.0
		if i < st:
			UI.text(_main, "%d  %s" % [i + 1, name], Vector2(160, y), "mauve")
		elif i == st:
			UI.rect(_main, Vector2(158, y + 1), Vector2(UI.text_width("%d  %s" % [i + 1, name], Assets.BODY_SIZE, true) + 6, 12), "alert_red")
			UI.text(_main, "%d  %s" % [i + 1, name], Vector2(161, y), "dusk", 0, false, true)
		elif i == st + 1:
			UI.text(_main, "%d  %s" % [i + 1, name], Vector2(160, y), "ink")
		else:
			UI.text(_main, "%d  · · ·" % [i + 1], Vector2(160, y), "mauve")
		y += 15.0
	if GameState.hobby_needs_gear():
		var g: Dictionary = d["gear"]
		var t := UI.text(_main, "to go on she'd need %s." % g["name"], Vector2(158, y + 4), "ink", 270)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func _actions(d: Dictionary, st: int) -> void:
	var y := 170.0
	if not GameState.hobby_free_today():
		UI.rect(_main, Vector2(6, y + 1), Vector2(UI.text_width("DONE FOR TODAY") + 6, 12), "ink")
		UI.text(_main, "DONE FOR TODAY", Vector2(9, y), "dusk", 0, true)
		return
	var x := 6.0
	var small := "a little · %dm" % int(GameState.HOBBY_SMALL_MIN)
	var w := UI.text_width(small) + 10
	UI.button(_main, small, Vector2(x, y), w, func(): session(false), 16)
	x += w + 4
	if GameState.hobby_needs_gear():
		var g: Dictionary = d["gear"]
		var label := "buy the gear · €%d" % int(g["price"])
		w = UI.text_width(label) + 10
		UI.button(_main, label, Vector2(x, y), w, gear, 16)
	else:
		var label := "go deeper · %dm" % int(GameState.HOBBY_DEEP_MIN)
		w = UI.text_width(label) + 10
		UI.button(_main, label, Vector2(x, y), w, func(): session(true), 16)
	x += w + 4
	if st > 0:
		var label := "put it down a bit"
		UI.button(_main, label, Vector2(x, y), UI.text_width(label) + 10, put_down, 16)


func _empty() -> void:
	set_title("PROJECTS")
	UI.plate(_main, Vector2(6, 4), Vector2(426, 150))
	UI.text(_main, "NOTHING YET", Vector2(16, 12), "mauve", 0, true)
	var t := UI.text(_main, "she doesn't have a thing right now. one video is usually all it takes.", Vector2(16, 28), "ink", 400)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not GameState.hobbies_dropped.is_empty():
		var names: Array = []
		for id in GameState.hobbies_dropped:
			names.append(GameState.hobby_defs()[id]["name"])
		UI.text(_main, "PUT AWAY", Vector2(16, 70), "mauve", 0, true)
		var x := 16.0
		for id in GameState.hobbies_dropped:
			var sp: String = GameState.hobby_defs()[id]["sprite"]
			if Assets.entries.has(sp):
				var s := UI.sprite(_main, sp, Vector2(x, 84))
				s.modulate.a = 1.0
			x += 30.0
		UI.text(_main, ", ".join(names), Vector2(16, 112), "mauve")


func session(deep: bool) -> String:
	var had := GameState.hobby.duplicate()
	var line := GameState.hobby_session(deep)
	if line == "":
		return ""
	if GameState.hobby.is_empty():
		# that was the crash
		Juice.quiet(self, Vector2(80, 60))
		Sfx.play("let_go")
		line += " " + String(GameState.hobby_news.pop_back() if not GameState.hobby_news.is_empty() else "")
	elif deep and int(had["stage"]) < GameState.HOBBY_LINE:
		Juice.win(self, Vector2(80, 60), "deeper", true)
	elif deep:
		Juice.quiet(self, Vector2(80, 60))
	else:
		Sfx.play("pickup")
	_line.text = line
	_draw()
	return line


func gear() -> bool:
	var g: Dictionary = GameState.hobby_def()["gear"]
	if not GameState.can_afford(float(g["price"])):
		GameState.pay(INF)
		Sfx.play("erase")
		_line.text = "card declined. she looked at %s for a long time anyway." % g["name"]
		return false
	GameState.buy_hobby_gear()
	Juice.win(self, Vector2(80, 60), "it's here", true)
	_line.text = "%s. now it's serious." % g["name"]
	_draw()
	return true


func put_down() -> bool:
	if not GameState.hobby_put_down():
		return false
	Sfx.play("let_go")
	_line.text = "she put it down a little. it itches. it's fine."
	_draw()
	return true
