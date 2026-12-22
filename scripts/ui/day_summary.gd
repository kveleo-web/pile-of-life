class_name DaySummary
extends Control
## End-of-day card on the monitor. Plain numbers, no verdict.

signal log_off


func show_for(day: int, stats: Dictionary, mood_now: float, pile_total: int, tabs_open: int, debt: float) -> void:
	var ph := Monitor.phone
	var x0 := 14.0 if ph else 22.0
	var top := 24.0 if ph else 46.0
	size = Monitor.WIN.size
	mouse_filter = Control.MOUSE_FILTER_STOP
	UI.rect(self, Vector2.ZERO, size, "screen_deep")
	UI.text(self, "DAY %d · 18:00" % day, Vector2(x0, 6 if ph else 28), "white", 0, true)
	# two columns (M1-31): the workday on the left, home and the heap on the right
	var work := [
		["tabs closed", str(stats.get("tabs_closed", 0))],
		["tabs still open", str(tabs_open)],
		["replies in my words", str(stats.get("replies_self", 0))],
		["replies written by AI", str(stats.get("replies_ai", 0))],
		["conflicts", str(stats.get("conflicts", 0))],
		["things I said yes to", str(stats.get("folded", 0))],
		["things bought", "%d · €%.2f" % [stats.get("purchases", 0), stats.get("spent", 0.0)]],
		["deals missed", str(stats.get("deals_missed", 0))],
		["stayed late for someone", str(stats.get("late", 0))],
		["applied · interviews", "%d · %d" % [stats.get("applied", 0), stats.get("interviews", 0)]],
	]
	if GameState.agent_on():   # (M1-49) it does the applying now
		work[9] = ["companies I work at", str(1 + GameState.agent["companies"].size())]
		work[3] = ["yeses it said for me", str(stats.get("agent_yes", 0))]
	var home := [
		["breaks taken", str(stats.get("breaks", 0))],
		["habits kept", str(GameState.habits_kept())],
		["bought, now stuff", str(GameState.clutter())],
		["onto the pile today", str(stats.get("pile_added", 0))],
		["repacked tonight", str(stats.get("repacked", 0))],
		["pile, total", str(pile_total)],
		["sold on Secondly", "%d · €%d" % [stats.get("resold", 0), stats.get("earned", 0)]],
		["a buyer made me doubt", str(stats.get("doubts", 0))],
		["my thing", _hobby()],
		["in the account", ("-€%d" % int(ceilf(-GameState.balance))) if GameState.balance < 0.0 else "€%d" % int(GameState.balance)],
	]
	var y := top
	for col in [[work, x0], [home, x0 if ph else 232.0]]:
		y = y + 6.0 if ph else top
		for r in col[0]:
			UI.text(self, r[0], Vector2(col[1], y), "paper_lilac")
			UI.text(self, r[1], Vector2(180.0 if ph else col[1] + (136 if col[1] < 100 else 124), y), "white")
			y += 12.0
	var delta := mood_now - float(stats.get("mood_start", mood_now))
	var feel := "about the same as this morning."
	if delta <= -12.0:
		feel = "worse than this morning."
	elif delta >= 6.0:
		feel = "a bit lighter than this morning."
	UI.text(self, "I feel " + feel, Vector2(x0, y + 8), "lilac_light")
	var end_kind := "worse" if delta <= -12.0 else ("lighter" if delta >= 6.0 else "same")
	UI.text(self, GameState.line_of("day_end." + end_kind), Vector2(x0, y + 20), "paper_lilac", size.x - x0 * 2.0)   # M2-04
	if debt > 0.0:
		UI.text(self, "tomorrow already has something in it.", Vector2(x0, y + (46 if ph else 32)), "mood_3_amber")
	UI.button(self, "log off", Vector2(floorf(size.x / 2.0) - 36.0, size.y - 34), 72, func(): log_off.emit(), 16)


func _hobby() -> String:
	if GameState.hobby.is_empty():
		return "nothing yet"
	if GameState.hobby.get("hers", false):
		return "%s · mine" % GameState.hobby_def()["name"]
	if GameState.hobby.get("for", "") != "":   # (M1-45)
		return "%s, for %s" % [GameState.hobby_def()["name"], String(GameState.hobby["for"]).get_slice(" ", 0)]
	return "%s %d/5" % [GameState.hobby_def()["name"], GameState.hobby_stage() + 1]
