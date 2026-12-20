class_name CollapseEnding
extends Control
## Shown on the dead monitor after the collapse sequence.

signal restart


func show_for(day: int, clock: String, run: Dictionary, pile_total: int) -> void:
	size = Vector2(444, 278)
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate.a = 0.0
	# a dark card so the toppled pile stays visible around the text without covering it
	UI.rect(self, Vector2(140, 44), Vector2(186, 186), "void")
	UI.text(self, "DAY %d · %s" % [day, clock], Vector2(160, 54), "mood_6_blood", 0, true)
	UI.text(self, "the screen stayed on for a while after.", Vector2(160, 70), "mauve")
	var rows := [
		["days", str(day)],
		["tabs closed", str(run.get("tabs_closed", 0))],
		["replies in your words", str(run.get("replies_self", 0))],
		["replies written by AI", str(run.get("replies_ai", 0))],
		["conflicts", str(run.get("conflicts", 0))],
		["things you couldn't throw away", str(run.get("items_piled", 0))],
		["pile", str(pile_total)],
	]
	var y := 96.0
	for r in rows:
		UI.text(self, r[0], Vector2(160, y), "mauve")
		UI.text(self, r[1], Vector2(300, y), "paper_lilac")
		y += 12.0
	UI.button(self, "start over", Vector2(182, 200), 80, func(): restart.emit(), 16)
	create_tween().tween_property(self, "modulate:a", 1.0, 1.5)
