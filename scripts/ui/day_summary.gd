class_name DaySummary
extends Control
## End-of-day card on the monitor. Plain numbers, no verdict.

signal log_off


func show_for(day: int, stats: Dictionary, mood_now: float, pile_total: int, tabs_open: int, debt: float) -> void:
	size = Vector2(444, 254)
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.rect(self, Vector2.ZERO, size, "screen_deep")
	UI.text(self, "DAY %d · 18:00" % day, Vector2(150, 30), "white", 0, true)
	var rows := [
		["tabs closed", str(stats.get("tabs_closed", 0))],
		["tabs still open", str(tabs_open)],
		["replies in your words", str(stats.get("replies_self", 0))],
		["replies written by AI", str(stats.get("replies_ai", 0))],
		["conflicts", str(stats.get("conflicts", 0))],
		["things you said yes to", str(stats.get("folded", 0))],
		["things bought", "%d · €%.2f" % [stats.get("purchases", 0), stats.get("spent", 0.0)]],
		["deals missed", str(stats.get("deals_missed", 0))],
		["things bought that are just stuff now", str(GameState.clutter())],
		["onto the pile today", str(stats.get("pile_added", 0))],
		["repacked tonight", str(stats.get("repacked", 0))],
		["sold on Secondly", "%d · €%d" % [stats.get("resold", 0), stats.get("earned", 0)]],
		["times a buyer made her doubt herself", str(stats.get("doubts", 0))],
		["pile, total", str(pile_total)],
	]
	var y := 44.0
	for r in rows:
		UI.text(self, r[0], Vector2(150, y), "paper_lilac")
		UI.text(self, r[1], Vector2(280, y), "white")
		y += 11.0
	var delta := mood_now - float(stats.get("mood_start", mood_now))
	var feel := "about the same as this morning."
	if delta <= -12.0:
		feel = "worse than this morning."
	elif delta >= 6.0:
		feel = "a bit lighter than this morning."
	UI.text(self, "you feel " + feel, Vector2(150, y + 8), "lilac_light")
	if debt > 0.0:
		UI.text(self, "tomorrow already has something in it.", Vector2(150, y + 20), "mood_3_amber")
	UI.button(self, "log off", Vector2(186, 234), 72, func(): log_off.emit(), 16)
