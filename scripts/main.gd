extends Control
## Director. Builds the desk, runs the state machine and the day:
## DESKTOP_IDLE -> INTERRUPT_TRANSITION -> MINIGAME (PING | POSTBOX | REPACK) -> DAY_SUMMARY
## and COLLAPSE_ENDING when mood reaches zero.

const S := GameState.State
const G := GameState.Game
const NOTIFY_SECONDS := 14.0
const TAB_EVERY := Vector2(16.0, 23.0)     # seconds between tabs that open themselves, on a good day
const TASK_EVERY := Vector2(22.0, 32.0)    # and between people who need her
const TRANSITION_SECONDS := 0.45
const PLANT_KINDS := ["plant", "monstera", "avocado"]   # each run gets one desk plant

var frame: ColorRect
var monitor: Monitor
var pile: Pile
var plant: TextureRect
var debug: DebugOverlay
var tone: Tone
var backdrop: Backdrop
var rng := RandomNumberGenerator.new()
var plant_kind := "plant"

const CORE := Vector2(640, 360)      # what every layout is drawn for
const PHONE := Vector2(292, 430)     # the least a phone needs: all of it
const NEED := Vector2(640, 302)      # the least of it that has to be on screen: everything above the desk
var view := CORE                     # the whole picture, in game pixels: the core and the room around it
var title: TitleScreen
var mirror: MirrorView
var _swap_later := false             # the window changed shape in the middle of something
var _win := Vector2i.ZERO            # the window _fit() last laid out for
var _title_layer: CanvasLayer
var _shown_mood := 1.0
var _tab_in := 6.0
var _interrupt_in := 14.0
var _pending := {}          # {"game": int, "payload": Dictionary, "t": float}
var _window: Minigame
var _evening := false
var _buyer_i := 0
var _overlay: Control
var _collapse_t := 0.0
var _last_shop_toast := -100000
var _meetings: Array = []  # (M1-43) today's meetings still to come, each with "at" (minute of the day)
var _glimmer_at := -1.0     # (M1-47) minute of the day a small thing arrives by itself
var _discussed_in := -1.0   # seconds until a missed ask lands as "as discussed"
var _shop_toast := ""       # the shop whose toast is up, so pressing it opens that tab (M1-22)


func _ready() -> void:
	rng.randomize()
	size = Vector2(640, 360)
	theme = Assets.theme
	_build()
	_fit()
	GameState.pile_added.connect(func(id): pile.add_item(id, true, GameState.prop_tag_at(GameState.pile.size() - 1)))
	GameState.hobby_started.connect(_on_hobby_started)
	GameState.pile_changed.connect(func():
		pile.reset()
		for i in GameState.pile.size():
			pile.add_item(GameState.pile[i], false, GameState.prop_tag_at(i)))
	GameState.tier_changed.connect(func(_o, n): plant.texture = Assets.tex("%s_tier_%d" % [plant_kind, n]))
	_wire_monitor()
	debug.force_game.connect(func(g): _force(g))
	debug.force_end_day.connect(func(): GameState.clock_min = GameState.DAY_END_MIN)
	debug.force_collapse.connect(func(): GameState.set_mood(0.0))
	debug.spawn_tab.connect(func(kind): monitor.browser.open_tab(kind))
	debug.show_tutorial.connect(func(): show_tutorial())
	debug.force_meeting.connect(func():
		if GameState.state == S.DESKTOP_IDLE:
			var ms := GameState.meetings_today()
			_pending.clear()
			_open_game(G.MEET, ms[ms.size() - 1]))
	debug.force_reveal.connect(func(roll: float):   # (M1-42) the newest waiting prop has its day now
		if GameState.crush.is_empty():
			return
		var uid := 0
		for u in GameState.props:
			if GameState.props[u]["state"] == "waiting":
				uid = u
		if uid == 0:
			uid = GameState.make_prop("pile_bag")
			GameState.add_to_pile("pile_bag", uid)
		GameState.reveal_news.clear()
		GameState.reveal(uid, roll)
		_morning())
	if TitleScreen.enabled:
		_open_title()
	else:
		_start_run()


## The picture fills the window (M3-01): the biggest whole-number scale that still shows the core,
## and more of the room wherever there is space left over. Pixels stay square and equal.
static func fit_scale(win: Vector2) -> int:
	var n := PHONE if Monitor.phone else NEED
	return maxi(1, int(minf(win.x / n.x, win.y / n.y)))


## Taller than wide: the monitor folds up into the company phone (M3-04).
static func wants_phone(win: Vector2) -> bool:
	return win.y > win.x * 1.15


static func fit_view(win: Vector2) -> Vector2:
	var n := PHONE if Monitor.phone else NEED
	if win.x < n.x or win.y < n.y:
		return n if Monitor.phone else CORE
	return (win / fit_scale(win)).floor()


static func fit_origin(v: Vector2) -> Vector2:
	if Monitor.phone:   # the phone stands at the bottom; what is left above it is her room
		return Vector2(floorf(v.x / 2.0), v.y) - Monitor.POS - Vector2(Monitor.SIZE.x / 2.0, Monitor.SIZE.y)
	var y := floorf((v.y - CORE.y) * 0.6) if v.y > CORE.y else maxf(v.y - 319.0, -3.0) if v.y < 319.0 else 0.0
	return Vector2(floorf((v.x - CORE.x) / 2.0), y)


func _fit() -> void:
	var w := get_window()
	_win = w.size
	var win := Vector2(_win)
	if DisplayServer.get_name() != "headless" and wants_phone(win) != Monitor.phone:
		_swap(not Monitor.phone)
	view = fit_view(win) if DisplayServer.get_name() != "headless" else (PHONE if Monitor.phone else CORE)
	var n := PHONE if Monitor.phone else NEED
	var whole := win.x >= n.x and win.y >= n.y
	w.content_scale_stretch = Window.CONTENT_SCALE_STRETCH_INTEGER if whole else Window.CONTENT_SCALE_STRETCH_FRACTIONAL
	# KEEP derives one side from the other in floats and can lose a pixel, and with it a whole step of scale
	w.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE if whole else Window.CONTENT_SCALE_ASPECT_KEEP
	w.content_scale_size = Vector2i(view)
	position = fit_origin(view)
	debug.get_child(0).position = Vector2(position.x, position.y + minf(0.0, view.y - position.y - CORE.y))
	frame.position = -position
	frame.size = view
	var m := frame.material as ShaderMaterial
	m.set_shader_parameter("rect_size", view)
	m.set_shader_parameter("monitor", Vector4(Monitor.POS.x + position.x, Monitor.POS.y + position.y, Monitor.SIZE.x, Monitor.SIZE.y))
	tone.rect.size = view
	if title:
		title.fit(view)
	if mirror:
		mirror.fit(position, view)


## Only between things: never under an open window, a waiting task or an ending.
func _can_swap() -> bool:
	return title != null or (GameState.state == S.DESKTOP_IDLE and _window == null and _pending.is_empty() and mirror == null)


## Put the monitor away and take the phone out, or back (M3-04). Her tabs come along.
func _swap(on: bool) -> void:
	_swap_later = not _can_swap()
	if _swap_later:
		return
	var tabs: Array = []
	var at := -1
	for t in monitor.browser.tabs:
		if t == monitor.browser.active:
			at = tabs.size()
		tabs.append([t.kind, t.title, t.sticky_left])
	remove_child(monitor)
	monitor.queue_free()
	Monitor.set_phone(on)
	monitor = Monitor.new()
	add_child(monitor)
	_wire_monitor()
	for t in tabs:
		monitor.browser.open_tab(t[0], false, t[1])
		monitor.browser.tabs[-1].sticky_left = t[2]
	if at >= 0:
		monitor.browser._set_active(monitor.browser.tabs[at])
	monitor.camera.visible = CameraWindow.on
	_order()


## On the desk the heap grows in front of everything; the phone is held up in front of the heap.
func _order() -> void:
	for n in ([pile, plant, monitor, frame] if Monitor.phone else [monitor, frame, pile, plant]):
		var at: int = debug.get_index()
		move_child(n, at - 1 if n.get_index() < at else at)   # each one just under the debug layer
	if Monitor.phone:
		plant.position = Vector2(Monitor.POS.x + 8, Monitor.POS.y - 70)
		_place_pile(true)
	else:
		plant.position = Vector2(468, 247)
		pile.position = Vector2(480, 0)


## The heap rises over the top edge of the phone, a full heap to the top of the picture.
func _place_pile(at_once := false) -> void:
	if GameState.state == S.COLLAPSE_ENDING:
		return
	var h := pile.top_height()
	var room := maxf(0.0, view.y - Monitor.SIZE.y - 6.0)
	var shown := minf(h, 12.0 + (room - 12.0) * h / Pile.MAX_TOP) if room > 12.0 else 0.0
	var want := Monitor.POS.y - 334.0 + h - shown
	pile.position.x = Monitor.POS.x + 126.0
	pile.position.y = want if at_once else move_toward(pile.position.y, want, 1.0)


func _wire_monitor() -> void:
	monitor.camera.mirror_pressed.connect(open_mirror)
	monitor.toast_pressed.connect(func():
		if _pending.is_empty() and _shop_toast != "":
			monitor.hide_toast()
			monitor.browser.focus_kind(_shop_toast)
			_shop_toast = ""
		else:
			_answer_pending(true))
	monitor.browser.fomo.connect(_on_fomo)
	monitor.browser.hint.connect(func(line):
		if _pending.is_empty() and GameState.state == S.DESKTOP_IDLE:
			_shop_toast = ""
			monitor.show_toast("icon_alert", "Hint", line, 3.5))
	monitor.dock.app_pressed.connect(_on_app)
	monitor.dock.alert_pressed.connect(func():
		if not _pending.is_empty():
			_answer_pending(true))
	monitor.dock.mute_pressed.connect(Sfx.toggle_mute)


# ---------------------------------------------------------------- start screen (M3-01)
func _open_title() -> void:
	_title_layer = CanvasLayer.new()
	_title_layer.layer = 60
	add_child(_title_layer)
	title = TitleScreen.new()
	_title_layer.add_child(title)
	title.fit(view)
	title.start.connect(_leave_title)
	tone.poster = true
	tone.update(1.0, false, false, 1.0)
	tone.update(1.0, false, false, 1.0)


## Everything that was above her comes down; when it has passed, it's Monday.
func _leave_title(tutorial: bool) -> void:
	var fall := Control.new()
	fall.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_title_layer.add_child(fall)
	var h := view.y
	UI.rect(fall, Vector2.ZERO, Vector2(view.x, h), "ink").color = Assets.raw("ink")
	for r in ceili((h + 260.0) / 150.0):
		UI.sprite(fall, "title_heap_front" if r % 2 else "title_heap_back", Vector2(floorf(view.x / 2.0) - 640.0, h - 170.0 - r * 150.0))
	fall.position.y = -h - 200.0
	var tw := create_tween()
	tw.tween_property(fall, "position:y", 0.0, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(func():
		Sfx.play("collapse", 1.8)
		title.queue_free()
		title = null
		tone.poster = false
		_start_run()
		if tutorial:
			show_tutorial())
	tw.tween_interval(0.35)
	tw.tween_property(fall, "position:y", h + 260.0, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_callback(_title_layer.queue_free)


## The mirror, close up (M3-03): from the one on the wall, or from the camera window.
func open_mirror() -> void:
	if mirror or title or GameState.state != S.DESKTOP_IDLE:
		return
	Sfx.play("click")
	monitor.browser.set_interactive(false)
	mirror = MirrorView.new()
	mirror.fit(position, view)
	mirror.closed.connect(func():
		mirror.queue_free()
		mirror = null
		monitor.browser.set_interactive(GameState.state == S.DESKTOP_IDLE))
	add_child(mirror)
	move_child(mirror, debug.get_index())


func _build() -> void:
	backdrop = Backdrop.new()
	add_child(backdrop)
	var glass := Control.new()   # the mirror on the wall can be clicked
	glass.position = Backdrop.MIRROR_AT
	glass.size = Vector2(94, 282)
	glass.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	glass.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			open_mirror())
	add_child(glass)
	if DisplayServer.get_name() != "headless":
		Monitor.set_phone(wants_phone(Vector2(get_window().size)))
	monitor = Monitor.new()
	add_child(monitor)
	frame = ColorRect.new()
	frame.size = size
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/mood_border.gdshader")
	mat.set_shader_parameter("ramp", Assets.tex("mood_ramp"))
	mat.set_shader_parameter("rect_size", size)
	mat.set_shader_parameter("monitor", Vector4(Monitor.POS.x, Monitor.POS.y, Monitor.SIZE.x, Monitor.SIZE.y))
	frame.material = mat
	add_child(frame)
	# the plant (64x88) stands on the desk surface at the foot of the heap, in front of it and
	# clear of the screen, so it never covers the dock
	plant = UI.sprite(self, "plant_tier_4", Vector2(468, 247))
	pile = Pile.new()
	pile.position = Vector2(480, 0)
	pile.size = Vector2(160, 334)   # bottom rests on the desk surface
	add_child(pile)
	move_child(pile, plant.get_index())   # pile behind, plant in front of it
	debug = DebugOverlay.new()
	add_child(debug)
	_order()
	tone = Tone.new()   # the mood grade over everything, overlays included (M2-01)
	add_child(tone)


# ---------------------------------------------------------------- run / day
func _start_run() -> void:
	if GameState.state != S.BOOT:
		GameState.transition(S.BOOT)
	GameState.reset_run()
	pile.reset()
	_order()
	monitor.browser.clear()
	monitor.browser.set_interactive(true)
	monitor.set_power(true)
	monitor.camera.visible = false
	monitor.dock.clear_badges()
	_set_collapse(0.0)
	_shown_mood = GameState.mood01()
	plant_kind = PLANT_KINDS[rng.randi() % PLANT_KINDS.size()]
	plant.texture = Assets.tex("%s_tier_%d" % [plant_kind, GameState.tier])
	_begin_day()
	if Tutorial.should_show():
		show_tutorial()
	else:
		GameState.transition(S.DESKTOP_IDLE)


## Before day 1 (M1-28): the run waits in BOOT, the browser frozen, until the tutorial closes.
func show_tutorial() -> void:
	if _window or title or (GameState.state != S.BOOT and GameState.state != S.DESKTOP_IDLE):
		return
	if GameState.state == S.DESKTOP_IDLE:
		GameState.transition(S.BOOT)
	monitor.browser.set_interactive(false)
	var t := Tutorial.new()
	_window = t
	t.finished.connect(func():
		Tutorial.mark_seen()
		_close_window()
		monitor.browser.set_interactive(true)
		GameState.transition(S.DESKTOP_IDLE))
	monitor.windows.add_child(t)


## Which tab opens itself next. With a crush running hot, sometimes it's the forum (M1-36).
func _next_tab_kind() -> String:
	if GameState.crush_heat() >= 3 and rng.randf() < (0.35 if GameState.crush_heat() < GameState.FIRE_HOT else 0.55):
		for t in monitor.browser.tabs:
			if t.kind == "threadbare":
				return ""
		return "threadbare"
	return ""


func _on_hobby_started(id: String) -> void:
	monitor.show_toast("icon_files", "Projects", GameState.hobby_seeded_line(id), 3.5)
	monitor.dock.set_badge("files", true)


func _begin_day() -> void:
	_evening = false
	_pending.clear()
	_tab_in = rng.randf_range(4.0, 7.0)
	_interrupt_in = rng.randf_range(10.0, 16.0)
	_meetings = GameState.meetings_today()
	_glimmer_at = rng.randf_range(600.0, 1020.0) if rng.randf() < GameState.GLIMMER_DAY else -1.0
	if monitor.browser.tabs.is_empty():
		monitor.browser.open_tab("reeltube", false)
		monitor.browser.open_tab("cliptok", true)


func _process(delta: float) -> void:
	if get_window().size != _win:   # size_changed stays silent when the scaled picture keeps its size
		_fit()
	elif _swap_later and _can_swap():
		_fit()
	if Monitor.phone:
		_place_pile()
	_shown_mood = move_toward(_shown_mood, GameState.mood01(), delta * 0.6)
	(frame.material as ShaderMaterial).set_shader_parameter("mood", _shown_mood)
	tone.grey = GameState.gap > 0 and not tone.poster   # (M1-46)
	tone.update(_shown_mood, _evening, GameState.state == S.COLLAPSE_ENDING, delta)
	backdrop.update(GameState.clock_min, _evening, GameState.tier_for(GameState.mood) <= 1, delta)
	if title:
		return
	monitor.camera.live = GameState.state == S.DESKTOP_IDLE and mirror == null
	if GameState.state != S.COLLAPSE_ENDING:
		Sfx.update_drone(_shown_mood)
	monitor.dock.set_clock(GameState.day, GameState.clock_text())
	match GameState.state:
		S.DESKTOP_IDLE:
			if mirror == null:   # the day waits while she looks
				_tick_desktop(delta)
	if GameState.mood <= 0.0 and not GameState.state in [S.COLLAPSE_ENDING, S.BOOT, S.NEW_JOB]:
		_collapse()


func _tick_desktop(delta: float) -> void:
	GameState.tick_desktop(delta, monitor.browser.tabs.size())
	if _pending.is_empty():   # one thing at a time: no new tabs while somebody's waiting (M3-03)
		_tab_in -= delta
	if _tab_in <= 0.0:
		monitor.browser.open_tab(_next_tab_kind(), true)
		var pace := lerpf(0.55, 1.0, GameState.mood01()) / (1.0 + 0.12 * (GameState.day - 1))
		_tab_in = rng.randf_range(TAB_EVERY.x, TAB_EVERY.y) * pace
	if GameState.day_over():
		_end_of_workday()
		return
	if _pending.is_empty() and not _meetings.is_empty() and GameState.clock_min >= float(_meetings[0]["at"]):
		_raise_meeting(_meetings.pop_front())   # (M1-43) the calendar wins
		return
	if _pending.is_empty() and _glimmer_at > 0.0 and GameState.clock_min >= _glimmer_at:
		_glimmer_at = -1.0
		var gl := GameState.day_glimmer()
		if gl != "":
			_last_shop_toast = Time.get_ticks_msec()   # the shops wait their turn
			_shop_toast = ""
			Sfx.play("notify", 1.4)
			monitor.show_toast("icon_ping", "my head", gl, Monitor.toast_seconds(gl))
	if _pending.is_empty() and _discussed_in > 0.0:
		_discussed_in -= delta
		if _discussed_in <= 0.0:
			_land_discussed()
	if _pending.is_empty():
		_interrupt_in -= delta
		if _interrupt_in <= 0.0:
			var roll := rng.randf()
			if not GameState.listings.is_empty() and roll < 0.3:
				_raise_notification(G.RESALE)    # a buyer writes about something she listed (M1-29)
			else:
				_raise_notification(G.PING if rng.randf() < 0.55 else G.POSTBOX)
	else:
		_pending["t"] -= delta
		if _pending["t"] <= 0.0:
			_answer_pending(false)


# ---------------------------------------------------------------- notifications
func _payload(game: int) -> Dictionary:
	match game:
		G.PING:
			return GameState.next_story("ping", PingGame.threads())   # M1-38: the week has a story
		G.POSTBOX:
			return GameState.next_story("mail", PostboxGame.mails())
		G.RESALE:
			var bs := SecondlyGame.buyers()
			if bs.is_empty() or GameState.listings.is_empty():
				return {}
			_buyer_i += 1
			return {"buyer": bs[(_buyer_i - 1) % bs.size()],
				"listing": GameState.listings[rng.randi() % GameState.listings.size()]}
	return {}


## A shop calls you back. Work notifications always win the toast slot.
func _on_fomo(kind: String, line: String) -> void:
	if not _pending.is_empty() or GameState.state != S.DESKTOP_IDLE:
		return
	# at most one shop toast every 20 s: pressure, not noise
	var now := Time.get_ticks_msec()
	if now - _last_shop_toast < 20000:
		return
	_last_shop_toast = now
	_shop_toast = kind
	Sfx.play("notify", 1.25)
	monitor.show_toast(kind, "CartGrave" if kind == "cartgrave" else "ScentVault", line, 3.0)


## A meeting is starting (M1-43). Join now, or a few seconds late (and they notice).
func _raise_meeting(m: Dictionary) -> void:
	_shop_toast = ""
	if GameState.agent_on():
		_agent_says(GameState.agent_handle("meet", String(m.get("title", "meeting"))))
		return
	_pending = {"game": G.MEET, "payload": m, "t": NOTIFY_SECONDS}
	monitor.show_task("meeting", "meeting, now", String(m.get("title", "meeting")), "they're all in there already.", "join", NOTIFY_SECONDS)


## "As discussed" (M1-43): the ask she missed lands, in the voice of whoever made it.
func _land_discussed() -> void:
	var d := GameState.land_discussed()
	if d.is_empty():
		return
	Sfx.play("conflict")
	monitor.show_toast("icon_ping", String(d.get("from", "")), String(d.get("line", "")), 6.0)
	if not GameState.as_discussed.is_empty():
		_discussed_in = rng.randf_range(14.0, 24.0)


func _agent_says(line: String) -> void:
	Sfx.play("notify", 1.4)
	monitor.show_toast("icon_agent", "Yesly", line, 4.0)


func _raise_notification(game: int) -> void:
	_shop_toast = ""
	var p := _payload(game)
	if p.is_empty():
		_interrupt_in = 20.0
		return
	if GameState.agent_on() and game in [G.PING, G.POSTBOX]:   # (M1-49) not her problem any more
		_agent_says(GameState.agent_handle("ping" if game == G.PING else "mail", String(p["contact"] if game == G.PING else p["from"])))
		_interrupt_in = rng.randf_range(TASK_EVERY.x, TASK_EVERY.y) * 0.8
		return
	_pending = {"game": game, "payload": p, "t": NOTIFY_SECONDS}
	if game == G.RESALE:
		monitor.show_task("secondly", "a buyer on Secondly", String(p["buyer"]["name"]), "about your %s" % p["listing"]["name"], "reply", NOTIFY_SECONDS)
	elif game == G.PING:
		monitor.dock.set_badge("ping", true)
		monitor.dock.call_app("ping")
		monitor.show_task("ping", "new message on Ping", p["contact"], p["toast"], "answer", NOTIFY_SECONDS)
	else:
		monitor.dock.set_badge("postbox", true)
		monitor.dock.call_app("postbox")
		monitor.show_task("postbox", "new mail in Postbox", p["from"], p["toast"], "answer", NOTIFY_SECONDS)


func _answer_pending(by_player: bool) -> void:
	if _pending.is_empty() or GameState.state != S.DESKTOP_IDLE:
		return
	var p: Dictionary = _pending
	_pending = {}
	monitor.hide_toast()
	monitor.dock.clear_badges()
	if by_player:
		GameState.add_mood(GameState.ANSWER_LIFT)
	else:
		GameState.add_mood(GameState.MISS_HIT)
		GameState.count("notifications_missed")
		GameState.add_to_pile("pile_notif")
	_open_game(p["game"], p["payload"])


func _on_app(app: String) -> void:
	if GameState.state != S.DESKTOP_IDLE:
		return
	match app:
		"camera":
			Sfx.play("click")
			monitor.camera.toggle()
		"ping", "postbox":
			var g: int = G.PING if app == "ping" else G.POSTBOX
			if not _pending.is_empty() and _pending["game"] == g:
				_answer_pending(true)
			else:
				Sfx.play("click")
				monitor.show_toast("icon_" + app, app.capitalize(), "nothing new. for now.", 2.0)
		"home":   # a break (M1-31): water, a walk, a meal, a call
			Sfx.play("click")
			_pending.clear()
			monitor.hide_toast()
			monitor.dock.clear_badges()
			_open_game(G.BREAK, {})
		"files":   # her projects: the hobby (M1-35)
			Sfx.play("click")
			_pending.clear()
			monitor.hide_toast()
			monitor.dock.set_badge("files", false)
			_open_game(G.PROJECTS, {})
		"agent":   # Yesly (M1-49)
			Sfx.play("click")
			_pending.clear()
			monitor.hide_toast()
			monitor.dock.set_badge("agent", false)
			_open_game(G.AGENT, {})
		"connectinn":   # the job app (M1-32)
			Sfx.play("click")
			_pending.clear()
			monitor.hide_toast()
			monitor.dock.set_badge("connectinn", false)
			_open_game(G.JOBS, {})


func _force(game: int) -> void:
	if GameState.state != S.DESKTOP_IDLE:
		return
	_pending.clear()
	monitor.hide_toast()
	monitor.dock.clear_badges()
	_open_game(game, _payload(game))


# ---------------------------------------------------------------- minigames
func _open_game(game: int, payload: Dictionary) -> void:
	if not GameState.transition(S.INTERRUPT_TRANSITION, game):
		return
	monitor.browser.set_interactive(false)
	monitor.play_glitch(TRANSITION_SECONDS)
	await get_tree().create_timer(TRANSITION_SECONDS).timeout
	if GameState.state != S.INTERRUPT_TRANSITION:
		return
	var w: Minigame
	match game:
		G.PING:
			var p := PingGame.new()
			p.setup(payload)
			w = p
		G.POSTBOX:
			var m := PostboxGame.new()
			m.setup(payload)
			w = m
		G.RESALE:
			var sg := SecondlyGame.new()
			sg.setup(payload)
			w = sg
		G.BREAK:
			w = BreakGame.new()
		G.PROJECTS:
			w = ProjectsGame.new()
		G.LATE:
			w = StayLate.new()
		G.MEET:
			var mg := MeetingGame.new()
			mg.setup(payload)
			w = mg
		G.AGENT:
			w = AgentGame.new()
		G.JOBS:
			var rg := ConnectinnGame.new()
			rg.accepted.connect(_new_job)
			w = rg
		_:
			w = RepackGame.new()
	_window = w
	w.finished.connect(_on_game_finished)
	monitor.windows.add_child(w)
	w.position.y = 10.0
	create_tween().tween_property(w, "position:y", 0.0, 0.12)
	GameState.transition(S.MINIGAME, game)


func _close_window() -> void:
	if _window and is_instance_valid(_window):
		_window.queue_free()
	_window = null


func _on_game_finished() -> void:
	if GameState.state != S.MINIGAME:
		return
	if GameState.game == G.LATE:   # she stayed or she didn't; the room is waiting either way
		_close_window()
		GameState.transition(S.DESKTOP_IDLE)
		_open_game(G.REPACK, {})
		return
	_close_window()
	monitor.browser.set_interactive(true)
	if _evening:
		var how := GameState.agent_ending()
		if how != "":
			_agent_end(how)
		else:
			_show_summary()
	else:
		_interrupt_in = rng.randf_range(TASK_EVERY.x, TASK_EVERY.y) / (1.0 + 0.1 * (GameState.day - 1))
		if not GameState.as_discussed.is_empty() and _discussed_in <= 0.0:
			_discussed_in = rng.randf_range(10.0, 20.0)
		GameState.transition(S.DESKTOP_IDLE)


func _end_of_workday() -> void:
	_evening = true
	_pending.clear()
	monitor.dock.clear_badges()
	if GameState.crush_heat() >= 3:   # they're still online (M1-36)
		_open_game(G.LATE, {})
		return
	monitor.show_toast("icon_home", "18:00", "log off. the room is waiting.", 2.5)
	_open_game(G.REPACK, {})


# ---------------------------------------------------------------- day summary
func _show_summary() -> void:
	GameState.transition(S.DAY_SUMMARY)
	Sfx.play("day_end")
	GameState.stats["tabs_left"] = monitor.browser.tabs.size()
	var s := DaySummary.new()
	s.show_for(GameState.day, GameState.stats, GameState.mood, GameState.pile.size(),
		monitor.browser.tabs.size(), GameState.next_day_debt)
	s.log_off.connect(func():
		s.queue_free()
		GameState.end_day_and_sleep()
		if GameState.state == S.DAY_SUMMARY:
			_begin_day()
			GameState.transition(S.DESKTOP_IDLE)
			_morning())
	monitor.windows.add_child(s)


## Morning: the bank first (M1-33), then last night's project (M1-35), then Connectinn.
func _morning() -> void:
	var queue: Array = []
	if not GameState.reveal_news.is_empty():   # (M1-42) a prop had its day: the light finds it, then the news
		var rv: Dictionary = GameState.reveal_news[0]
		var beats: Dictionary = GameState.props_data().get("beats", {})
		pile.reveal_at(GameState.pile_prop.find(rv["uid"]), String(beats.get(rv["outcome"], "...")), rv["outcome"])
		queue.append(["icon_ping", rv["who"], rv["line"]])
		GameState.reveal_news.clear()
	elif GameState.props_in("waiting") > 0:   # (M1-41b) the light finds the thing waiting for its day
		pile.sweep()
	if not GameState.money_news.is_empty():
		var parts: Array = []
		for n in GameState.money_news:
			parts.append({"rent": "rent and bills -€%d", "pay": "payday +€%d", "fee": "overdraft fee -€%d"}[n[0]] % int(n[1]))
		GameState.money_news.clear()
		var line := " · ".join(parts)
		if GameState.balance < 0.0:
			line += ". payday in %d days." % GameState.days_to_pay()
		queue.append(["icon_alert", "Bank", line])
	while not GameState.as_discussed.is_empty():   # (M1-43) yesterday's meetings, catching up with her
		var d := GameState.land_discussed()
		queue.append(["icon_ping", String(d.get("from", "")), String(d.get("line", ""))])
	for l in GameState.agent_news:
		queue.append(["icon_agent", "Yesly", l])
	GameState.agent_news.clear()
	if GameState.day == 2 and GameState.agent.is_empty():   # an advert, before anything else goes wrong
		queue.append(["icon_agent", "Yesly", GameState.agent_data()["pitch"][0]])
		monitor.dock.set_badge("agent", true)
	for l in GameState.hobby_news:
		queue.append(["icon_files", "Projects", l])
	GameState.hobby_news.clear()
	for l in GameState.crush_news:
		queue.append(["icon_ping", "my head", l])
	GameState.crush_news.clear()
	for q in queue:
		monitor.show_toast(q[0], q[1], q[2], 3.5)
		await get_tree().create_timer(Monitor.toast_seconds(q[2]) + 0.3).timeout
		if GameState.state != S.DESKTOP_IDLE or not _pending.is_empty():
			return
	_job_news()


## Morning: answers from Connectinn arrive as a toast and a badge on the ladder (M1-32).
func _job_news() -> void:
	if GameState.job_news.is_empty():
		return
	var best: Array = GameState.job_news[0]
	for n in GameState.job_news:
		if n[0] in ["offer", "interview"]:
			best = n
			break
	var lines := {"offer": "an offer from %s.", "interview": "%s wants to talk.", "rejected": "an answer from %s.", "no_offer": "an answer from %s."}
	var more := GameState.job_news.size() - 1
	var line: String = lines.get(best[0], "%s.") % best[1]["job"]["company"]
	if more > 0:
		line += " +%d more" % more
	monitor.show_toast("icon_rungs", "Connectinn", line, 3.5)
	monitor.dock.set_badge("connectinn", true)


# ---------------------------------------------------------------- new job ending (M1-32)
func _new_job(a: Dictionary) -> void:
	if GameState.state != S.MINIGAME or not GameState.transition(S.NEW_JOB):
		return
	_pending.clear()
	monitor.hide_toast()
	monitor.browser.set_interactive(false)
	await get_tree().create_timer(0.6).timeout
	_close_window()
	Sfx.play("win")
	var e := NewJobEnding.new()
	e.show_for(GameState.day, a, GameState.run_stats, pile.total())
	e.restart.connect(func():
		e.queue_free()
		_start_run())
	monitor.windows.add_child(e)


## Where the free time went (M1-49).
func _agent_end(how: String) -> void:
	if not GameState.transition(S.NEW_JOB):
		return
	monitor.hide_toast()
	monitor.browser.set_interactive(false)
	Sfx.play("day_end")
	var e := AgentEnding.new()
	e.show_for(how, GameState.day, pile.total())
	e.restart.connect(func():
		e.queue_free()
		_start_run())
	monitor.windows.add_child(e)


# ---------------------------------------------------------------- collapse ending
func _set_collapse(v: float) -> void:
	_collapse_t = v
	(frame.material as ShaderMaterial).set_shader_parameter("collapse", v)


func _collapse() -> void:
	if not GameState.transition(S.COLLAPSE_ENDING):
		return
	_pending.clear()
	monitor.hide_toast()
	monitor.browser.set_interactive(false)
	for c in monitor.windows.get_children():
		c.queue_free()
	_window = null
	Sfx.stop_drone()
	Sfx.play("collapse")
	var tw := create_tween()
	tw.tween_method(_set_collapse, 0.0, 1.0, 2.6)
	monitor.play_glitch(0.9)
	await get_tree().create_timer(0.9).timeout
	monitor.set_power(false)
	var screen_in_pile := Rect2(Monitor.POS + Monitor.SCREEN.position - pile.position, Monitor.SCREEN.size - Vector2(24, 24))
	var card_in_pile := Rect2(Monitor.POS + Monitor.SCREEN.position + CollapseEnding.CARD.position - pile.position, CollapseEnding.CARD.size)
	if Monitor.phone:   # it was behind the phone all day
		move_child(pile, frame.get_index())
	pile.topple(screen_in_pile, 2.0, card_in_pile)
	await get_tree().create_timer(2.4).timeout
	if GameState.state != S.COLLAPSE_ENDING:
		return
	var e := CollapseEnding.new()
	e.show_for(GameState.day, GameState.clock_text(), GameState.run_stats, pile.total())
	e.restart.connect(func():
		e.queue_free()
		_start_run())
	# the ending text sits above the toppled pile
	_overlay = Control.new()
	_overlay.position = Monitor.POS + Monitor.SCREEN.position
	_overlay.size = Monitor.SCREEN.size
	add_child(_overlay)
	move_child(_overlay, debug.get_index())
	_overlay.add_child(e)
	e.restart.connect(func(): _overlay.queue_free())


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		Sfx.toggle_mute()
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		TitleScreen.toggle_fullscreen()
