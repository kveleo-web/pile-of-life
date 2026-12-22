class_name DebugOverlay
extends CanvasLayer
## Collapsed debug panel. Toggle with F1 or ` (backtick), or click "dbg" bottom-left.
## Jump Mood tiers, force minigames, end the day, test the blood-black ending.

signal force_game(game: int)
signal force_end_day
signal force_collapse
signal spawn_tab(kind: String)
signal show_tutorial
signal force_reveal(roll: float)
signal force_meeting

var _panel: Control
var _info: Label
var _freeze: Button


func _ready() -> void:
	layer = 50
	var toggle := UI.button(_root(), "dbg", Vector2(2, 342), 28, toggle_panel, 15)
	toggle.visible = OS.is_debug_build()   # players use F1 (M3-01)
	_panel = Control.new()
	_panel.position = Vector2(2, 126)
	_panel.size = Vector2(176, 218)
	_panel.visible = false
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root().add_child(_panel)
	var bg := Assets.nine_rect("ui_window")
	bg.size = _panel.size
	_panel.add_child(bg)
	UI.text(_panel, "DEBUG", Vector2(6, 4), "alert_red", 0, true)
	_info = UI.text(_panel, "", Vector2(6, 14), "paper_lilac", 166)
	UI.text(_panel, "mood tier", Vector2(6, 52), "mauve")
	var levels := [[4, 85.0], [3, 60.0], [2, 40.0], [1, 15.0], [0, 0.0]]
	for i in levels.size():
		var v: float = levels[i][1]
		UI.button(_panel, str(levels[i][0]), Vector2(6 + i * 22, 64), 20, func(): GameState.set_mood(v))
	UI.button(_panel, "-10", Vector2(118, 64), 24, func(): GameState.add_mood(-10.0))
	UI.button(_panel, "+10", Vector2(144, 64), 24, func(): GameState.set_mood(GameState.mood + 10.0))
	UI.text(_panel, "force", Vector2(6, 82), "mauve")
	UI.button(_panel, "ping", Vector2(6, 94), 40, func(): force_game.emit(GameState.Game.PING))
	UI.button(_panel, "postbox", Vector2(48, 94), 50, func(): force_game.emit(GameState.Game.POSTBOX))
	UI.button(_panel, "room", Vector2(100, 94), 40, func(): force_game.emit(GameState.Game.REPACK))
	UI.button(_panel, "+tab", Vector2(142, 94), 28, func(): spawn_tab.emit(""))
	UI.button(_panel, "end day", Vector2(6, 112), 52, func(): force_end_day.emit())
	UI.button(_panel, "collapse", Vector2(60, 112), 58, func(): force_collapse.emit())
	UI.button(_panel, "meeting", Vector2(120, 112), 50, func(): force_meeting.emit())   # M mutes
	_freeze = UI.button(_panel, "freeze mood: off", Vector2(6, 130), 110, _toggle_freeze)
	UI.button(_panel, "+pile", Vector2(118, 130), 52, func():   # six random things land on the heap
		var ids := ["pile_tab", "pile_mail", "pile_notif", "pile_shard", "pile_bag", "pile_plush", "pile_perfume", "pile_gift", "pile_book", "pile_decor"]
		for i in 6:   # with a crush running, the physical ones are props (M1-41)
			var id: String = ids[randi() % ids.size()]
			GameState.add_to_pile(id, GameState.make_prop(id) if id in RepackGame.PHYSICAL else 0))
	UI.button(_panel, "intro", Vector2(6, 148), 52, func(): show_tutorial.emit())
	UI.button(_panel, "buyer", Vector2(60, 148), 52, func():   # list something if needed, then a buyer writes
		if GameState.listings.is_empty():
			GameState.list_item("pile_perfume", "perfume", 8)
		force_game.emit(GameState.Game.RESALE))
	UI.button(_panel, "jobs", Vector2(114, 148), 56, func():   # an interview and an offer waiting in Connectinn
		var ops := ConnectinnGame.openings(GameState.day + 1)
		GameState.apply_job(ops[0], "own")["status"] = "interview"
		GameState.apply_job(ops[1], "hat")["status"] = "offer"
		force_game.emit(GameState.Game.JOBS))
	UI.button(_panel, "hobby", Vector2(6, 166), 52, func():   # plant one and open Projects (M1-35)
		if GameState.hobby.is_empty():
			GameState.hobby_cool = 0
			var ids := GameState.hobby_open_ids()
			if not ids.is_empty():
				GameState.start_hobby(ids[0])
		force_game.emit(GameState.Game.PROJECTS))
	UI.button(_panel, "deeper", Vector2(60, 166), 52, func():   # one stage deeper, gear included
		if not GameState.hobby.is_empty():
			GameState.hobby["gear"] = true
			GameState.hobby["stage"] = mini(GameState.hobby_stage() + 1, GameState.HOBBY_TOP))
	UI.button(_panel, "crush", Vector2(114, 166), 56, func():   # a crush running hot, and the forum (M1-36)
		if GameState.crush_heat() >= 4:   # pressed again: it ends, its props stay (M1-41)
			GameState._end_crush()
			return
		if GameState.crush.is_empty():
			GameState.crushes_over.clear()
			GameState.start_crush("Hendrik Vos", "legend")
		GameState.crush["heat"] = 4
		spawn_tab.emit("threadbare"))
	UI.text(_panel, "reveal", Vector2(6, 186), "mauve")   # (M1-42) a prop has its day, now
	for i in 3:
		var roll: float = [0.99, 0.0, 0.27][i]
		UI.button(_panel, ["nothing", "crumb", "blow"][i], Vector2(48 + i * 42, 184), 40, func(): force_reveal.emit(roll))
	UI.text(_panel, "F1 / ` toggles  ·  M mutes", Vector2(6, 202), "mauve")


func _root() -> Control:
	if get_child_count() == 0:
		var c := Control.new()
		c.size = Vector2(640, 360)
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	return get_child(0)


func toggle_panel() -> void:
	_panel.visible = not _panel.visible


func _toggle_freeze() -> void:
	GameState.debug_freeze_mood = not GameState.debug_freeze_mood
	_freeze.text = "freeze mood: " + ("on" if GameState.debug_freeze_mood else "off")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F1 or event.keycode == KEY_QUOTELEFT:
			toggle_panel()
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if not _panel.visible:
		return
	var miss := Assets.missing.size()
	_info.text = "%s · mood %.1f · tier %d (%s)\npile %d · debt %.0f · fallback sprites %d" % [
		GameState.state_name(), GameState.mood, GameState.tier, GameState.TIER_NAMES[GameState.tier],
		GameState.pile.size(), GameState.next_day_debt, miss]
