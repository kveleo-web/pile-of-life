class_name AgentGame
extends Minigame
## Yesly (M1-49): the agent she can pay to be her at work. Hired, this window is where she decides
## what to do with the time it leaves her. It never says which of the three is the bad idea.

var _main: Control
var _line: Label


func _ready() -> void:
	build_frame("YESLY")
	_main = Control.new()
	body.add_child(_main)
	var ph := Monitor.phone
	var ly := 270.0 if ph else 178.0
	var lh := 45.0 if ph else 32.0
	UI.plate(body, Vector2(6, ly), Vector2(body.size.x - 12, lh))
	UI.rect(body, Vector2(7, ly + 1), Vector2(3, lh - 2), "alert_red")
	_line = UI.text(body, "", Vector2(14, ly), "ink", body.size.x - 26)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.max_lines_visible = 3 if ph else 2
	UI.button(body, "back to work", Vector2(body.size.x - 104, 318 if ph else 214), 98, finish, 16)
	_draw_all()
	if not GameState.agent_on():
		_line.text = GameState.agent_data()["pitch"][2]
	elif GameState.agent_free_left() <= 0:
		_line.text = GameState.agent_data()["enough"]
	else:
		_line.text = "nobody needs me until 18:00. nobody has noticed."


func _draw_all() -> void:
	for c in _main.get_children():
		c.free()
	var d := GameState.agent_data()
	var ph := Monitor.phone
	var w := body.size.x - 12.0
	UI.plate(_main, Vector2(6, 4), Vector2(w if ph else 152.0, 78 if ph else 168))
	UI.sprite(_main, "icon_agent_lg", Vector2(14, 10) if ph else Vector2(50, 12), 2)
	if not GameState.agent_on():
		var x := 84.0 if ph else 170.0
		UI.text(_main, "Yesly", Vector2(x, 8), "ink", 0, false, true)
		var hi := UI.text(_main, d["pitch"][0], Vector2(x, 24), "ink", 176.0 if ph else 250.0)
		hi.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var p := UI.text(_main, d["pitch"][1], Vector2(10 if ph else 170, 92 if ph else 50), "mauve", w - 8.0 if ph else 250.0)
		p.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UI.button(_main, "hire it · €%d a week" % int(d["price"]), Vector2(10 if ph else 170, 150 if ph else 112), 140, hire, 18)
		if not ph:
			UI.text(_main, "0 complaints", Vector2(38, 90), "mauve")
			UI.text(_main, "0 opinions", Vector2(38, 104), "mauve")
		return
	var a := GameState.agent
	var rows := [["yes", str(a["yes"])], ["no", "0"], ["jobs", str(1 + a["companies"].size())]]
	for i in rows.size():
		var at := Vector2(90, 8 + i * 15) if ph else Vector2(14, 84 + i * 15)
		UI.text(_main, rows[i][0], at, "mauve")
		UI.text(_main, rows[i][1], at + Vector2(40, 0), "ink", 0, false, true)
	var last := UI.text(_main, "at %s" % a["companies"].back() if not a["companies"].is_empty() else "one, for now", Vector2(90, 53) if ph else Vector2(14, 129), "mauve", 170.0 if ph else 140.0)
	last.clip_text = true
	last.autowrap_mode = TextServer.AUTOWRAP_OFF
	last.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	UI.button(_main, "cancel", Vector2(202, 10) if ph else Vector2(14, 148), 58, cancel, 16)
	var x0 := 6.0 if ph else 166.0
	var ow := w if ph else body.size.x - 172.0
	UI.text(_main, "MEANWHILE · %d LEFT TODAY" % maxi(0, GameState.agent_free_left()), Vector2(x0 + 2, 86 if ph else 2), "mauve", 0, true)
	var i := 0
	for k in ["things", "live", "film"]:
		var o: Dictionary = d["options"][k]
		var off: bool = GameState.agent_free_left() <= 0 or (k == "live" and GameState.crush.is_empty())
		var y := (102.0 if ph else 18.0) + i * (55.0 if ph else 52.0)
		UI.plate(_main, Vector2(x0, y), Vector2(ow, 48))
		var name: String = GameState.fill(o["name"]) if k != "live" or not GameState.crush.is_empty() else "see where they are"
		UI.text(_main, name, Vector2(x0 + 8, y + 5), "ink", 0, false, true)
		var sub: String = o["none"] if k == "live" and GameState.crush.is_empty() else String(o["sub"]).replace("{n}", str(GameState.agent_followers()))
		UI.text(_main, sub, Vector2(x0 + 8, y + 22), "mauve")
		if not off:
			UI.button(_main, "40 min", Vector2(x0 + ow - 62, y + 15), 54, spend.bind(k), 17)
		i += 1


func hire() -> void:
	if not GameState.agent_hire():
		Sfx.play("erase")
		_line.text = "card declined. I'll have to go on being me."
		return
	Juice.win(self, Vector2(W / 2.0, 90), "yes!")
	_line.text = GameState.agent_data()["hired"]
	_draw_all.call_deferred()   # not from inside the button that is about to go


func cancel() -> void:
	Sfx.play("click")
	_line.text = GameState.agent_cancel()
	_draw_all.call_deferred()


func spend(what: String) -> void:
	var l := GameState.agent_spend(what)
	if l == "":
		return
	Sfx.play("click", 0.9)
	_line.text = l
	_draw_all.call_deferred()
