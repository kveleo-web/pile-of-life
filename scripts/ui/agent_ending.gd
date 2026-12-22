class_name AgentEnding
extends Control
## Where the free time went (M1-49): the heap, the bus stop or the ring light. She still has the job. All of them.

signal restart


func show_for(how: String, day: int, pile_total: int) -> void:
	size = Monitor.SCREEN.size
	if Monitor.phone:
		position = -Monitor.WIN.position
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate.a = 0.0
	var a := GameState.agent
	var d: Dictionary = GameState.agent_data()["endings"][how]
	var card := Rect2(floorf((size.x - 272.0) / 2.0), 70.0 if Monitor.phone else 6.0, 272, 264)
	UI.rect(self, Vector2.ZERO, size, "void")
	UI.dither(self, Vector2.ZERO, size, true)
	UI.rect(self, card.position + Vector2(3, 3), card.size, "white")
	UI.plate(self, card.position, card.size)
	UI.rect(self, card.position, Vector2(card.size.x, 15), "white")
	UI.text(self, "%s · DAY %d" % [d["title"], day], card.position + Vector2(6, 0), "dusk", 0, true)
	if Assets.entries.has("end_" + how):
		UI.sprite(self, "end_" + how, card.position + Vector2(4, 18))
	else:   # no picture yet: the heap will do
		UI.dither(self, card.position + Vector2(4, 18), Vector2(264, 100), true)
	var x := card.position.x + 10
	var y := card.position.y + 121
	var names: Array = a["companies"]
	var l := UI.text(self, GameState.fill(String(d["line"])).replace("{company}", names.back() if not names.is_empty() else "Corvane"), Vector2(x, y), "ink", 252)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var rows := [["companies I work at", str(1 + names.size())], ["yeses it said for me", str(a["yes"])],
		{"things": ["things I looked at", str(a["free"]["things"])], "live": ["buses I let go", str(int(a["free"]["live"]) * 9)], "film": ["people watching", str(GameState.agent_followers())]}[how],
		["things on the pile", str(pile_total)]]
	y += 42
	for r in rows:
		UI.text(self, r[0], Vector2(x, y), "mauve")
		var v := UI.text(self, r[1], Vector2(x + 192, y), "ink")
		v.size.x = 60.0
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		y += 14.0
	UI.button(self, "start over", Vector2(card.get_center().x - 40, card.end.y - 36), 80, func(): restart.emit(), 16)
	create_tween().tween_property(self, "modulate:a", 1.0, 0.8)
