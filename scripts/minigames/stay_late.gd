class_name StayLate
extends Minigame
## 18:00, and the person she can't stop thinking about is still online (M1-36). Staying is unpaid
## time for a feeling; it feeds the crush and costs tomorrow. Leaving cools it a little.

var _line: Label
var _done_choice := false
var _pic: TextureRect


func _ready() -> void:
	build_frame("PING · 18:00")
	var name := String(GameState.crush.get("name", ""))
	var ph := Monitor.phone
	var o := Vector2(6, 126) if ph else Vector2(116, 40)
	UI.plate(body, o, Vector2(262, 118) if ph else Vector2(278, 102))
	_pic = People.portrait(body, name, Vector2(90, 14) if ph else Vector2(22, 40), Vector2(90, 102))
	UI.rect(body, o + Vector2(12, 16), Vector2(8, 8), "alert_red")   # the online dot
	UI.text(body, name, o + Vector2(26, 12), "ink", 0, false, true)
	UI.text(body, String(GameState.crush.get("role", "")), o + Vector2(26, 24), "mauve")
	UI.text(body, "online", o + Vector2(214 if ph else 220, 12), "alert_red", 0, true)
	_line = UI.text(body, GameState.fill(GameState.pick("crush.ask", GameState.crush_data().get("late", {}).get("ask", ""))), o + Vector2(12, 42), "ink", 240.0 if ph else 254.0)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.button(body, "stay a bit longer", o + Vector2(12, 92 if ph else 76), 120, func(): choose(true), 16)
	UI.button(body, "log off", o + Vector2(140, 92 if ph else 76), 70, func(): choose(false), 16)


func choose(stay: bool) -> String:
	if _done_choice:
		return ""
	_done_choice = true
	for c in body.get_children():
		if c is Button:
			c.queue_free()
	var line := GameState.stay_late(stay)
	_line.text = line
	if stay:
		Sfx.play("notify", 0.8)
	else:
		Sfx.play("let_go")
	UI.button(body, "go home", Vector2(100, 262) if Monitor.phone else Vector2(184, 176), 70, finish, 16)
	return line
