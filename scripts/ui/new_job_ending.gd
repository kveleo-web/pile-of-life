class_name NewJobEnding
extends Control
## The other way out (M1-32): she accepted an offer from Connectinn. Not a happy ending, a start.
## The heap comes with her.

signal restart

static var CARD := Rect2(72, 34, 300, 206)


func show_for(day: int, a: Dictionary, run: Dictionary, pile_total: int) -> void:
	size = Monitor.SCREEN.size
	if Monitor.phone:
		position = -Monitor.WIN.position
	var tw := CARD.size.x - 28.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate.a = 0.0
	UI.rect(self, Vector2.ZERO, size, "void")
	UI.dither(self, Vector2.ZERO, size, true)
	UI.rect(self, CARD.position + Vector2(3, 3), CARD.size, "white")   # drop shadow
	UI.plate(self, CARD.position, CARD.size)
	UI.rect(self, CARD.position, Vector2(CARD.size.x, 14), "white")
	UI.sprite(self, "icon_rungs", CARD.position + Vector2(4, 2))
	UI.text(self, "NEW JOB · DAY %d" % day, CARD.position + Vector2(18, 0), "dusk", 0, true)
	var job: Dictionary = a["job"]
	var x := CARD.position.x + 14
	UI.text(self, job["title"], Vector2(x, CARD.position.y + 22), "ink", tw, false, true)
	UI.text(self, "%s · %s" % [job["company"], job["pay"]], Vector2(x, CARD.position.y + 35), "mauve", tw)
	var l := UI.text(self, GameState.line_of("new_job"), Vector2(x, CARD.position.y + 52), "ink", tw)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.rect(self, Vector2(x, CARD.position.y + 84), Vector2(tw, 1), "ink")
	var rows := [
		["applications sent", str(run.get("applied", 0))],
		["no's along the way", str(run.get("rejections", 0))],
		["interviews", str(run.get("interviews", 0))],
		["replies in my words", str(run.get("replies_self", 0))],
		["breaks taken", str(run.get("breaks", 0))],
		["things on the pile", str(pile_total)],
		["in the account", ("-€%d" % int(ceilf(-GameState.balance))) if GameState.balance < 0.0 else "€%d" % int(GameState.balance)],
	]
	var y := CARD.position.y + 90
	for r in rows:
		UI.text(self, r[0], Vector2(x, y), "mauve")
		var v := UI.text(self, r[1], Vector2(x + tw - 40, y), "ink")
		v.size.x = 40.0
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 13.0
	UI.button(self, "start over", Vector2(CARD.position.x + CARD.size.x / 2.0 - 40, CARD.end.y - 28), 80, func(): restart.emit(), 16)
	create_tween().tween_property(self, "modulate:a", 1.0, 0.8)
