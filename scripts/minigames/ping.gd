class_name PingGame
extends Minigame
## Ping (chat). Low mood narrows what she can say: the calm reply disappears and only the sharp
## one or folding is left. The AI toggle swaps her words for a sanitised reply that never starts
## a conflict, and never says what she meant either.

static var ai_on := false
static var _data: Array = []

var thread: Dictionary
var round_i := 0
var rng := RandomNumberGenerator.new()
var _log: VBoxContainer
var _scroll: ScrollContainer
var _composer: VBoxContainer
var _ai_btn: Button
var _ai_hat: TextureRect
var _typing: Label
var _divider: ColorRect
var _busy := false
var _pic: TextureRect
var _pic_name := ""
var _lx := 98.0        # where the chat starts, and how wide it is
var _lw := 338.0
var _ly := 16.0
var _reaction := ""      # how the next message lands on their face


static func threads() -> Array:
	if _data.is_empty():
		var f := FileAccess.open("res://data/ping_threads.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d.get("threads", [])
	return _data


func setup(t: Dictionary) -> void:
	thread = t
	rng.randomize()


func _ready() -> void:
	build_frame("PING")
	if Monitor.phone:   # no room for the list: who's writing sits on top of the chat
		_lx = 4.0
		_lw = body.size.x - 8.0
		_ly = 52.0
	else:
		_contacts()
	_face_for(thread["contact"])
	# header
	var hx := 58.0 if Monitor.phone else 98.0
	var hy := 6.0 if Monitor.phone else 0.0
	UI.text(body, thread["contact"], Vector2(hx, hy), "white", 0.0, false, true)
	UI.text(body, thread["role"], Vector2(hx, 21) if Monitor.phone else Vector2(hx + UI.text_width(thread["contact"], Assets.BODY_SIZE, true) + 6, 0), "mauve")
	UI.dither(body, Vector2(_lx - 2, _ly - 3), Vector2(_lw + 4, 2), true)
	# the AI toggle is a magician's hat: ink sparkles when off, accent band and sparkles when on
	_ai_btn = Button.new()
	_ai_btn.theme = Assets.theme
	_ai_btn.toggle_mode = true
	_ai_btn.button_pressed = ai_on
	_ai_btn.focus_mode = Control.FOCUS_NONE
	_ai_btn.tooltip_text = "AI"
	_ai_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_ai_btn.toggled.connect(_on_ai_toggled)
	body.add_child(_ai_btn)
	_ai_btn.position = Vector2(body.size.x - 26, 0)
	_ai_btn.size = Vector2(24, 15)
	_ai_hat = UI.sprite(_ai_btn, "icon_ai_on" if ai_on else "icon_ai_off", Vector2(5, 2))
	_ai_btn.toggled.connect(func(on: bool):
		_ai_hat.texture = Assets.tex("icon_ai_on" if on else "icon_ai_off")
		_ai_hat.position.y = 3 if on else 2)   # follows the face as it sinks
	# log + composer
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(_lx, _ly)
	_scroll.size = Vector2(_lw, 148)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(_scroll)
	_log = VBoxContainer.new()
	_log.custom_minimum_size.x = _lw - 4.0
	_log.add_theme_constant_override("separation", 3)
	_scroll.add_child(_log)
	_typing = UI.text(body, "", Vector2(_lx + 2, 164), "mauve")
	_divider = UI.dither(body, Vector2(_lx - 2, 175), Vector2(_lw + 4, 2), true)
	_composer = VBoxContainer.new()
	_composer.position = Vector2(_lx, 178)
	_composer.size = Vector2(_lw, 62)
	_composer.add_theme_constant_override("separation", 2)
	body.add_child(_composer)
	_incoming(thread["rounds"][0]["in"], 0.5)


func _contacts() -> void:
	# contact list on paper: heads, first names; its texture is a dotted gutter down the right edge
	UI.dither(body, Vector2(87, 0), Vector2(5, body.size.y))
	UI.rect(body, Vector2(92, 0), Vector2(1, body.size.y), "ink")
	# recent chats, newest first (M1-38): the current one on top, then who wrote lately
	var who := [[thread["contact"], thread["role"]]]
	for c in GameState.ping_recent:
		if c[0] != thread["contact"] and who.size() < 4:
			who.append(c)
	GameState.ping_recent = who.duplicate()
	var y := 1.0
	for i in who.size():
		if i == 0:
			UI.plate(body, Vector2(1, y - 1), Vector2(84, 27))
		People.avatar(body, who[i][0], Vector2(2, y + 0.0))
		var nm: String = who[i][0] if String(who[i][0]).begins_with("#") else String(who[i][0]).get_slice(" ", 0)
		var n := UI.text(body, nm, Vector2(29, y - 1), "ink", 0.0, false, i == 0)
		n.clip_text = true
		n.size = Vector2(55, 10)
		var r := UI.text(body, who[i][1], Vector2(29, y + 10), "mauve")
		r.clip_text = true
		r.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		r.size = Vector2(55, 10)
		y += 28.0


## Show this person at the foot of the contact list (a channel shows whoever just wrote in it).
func _face_for(name: String, mood: String = "") -> void:
	var n := People.who(name)
	if n == "":
		return
	if n != _pic_name:
		_pic_name = n
		_pic = People.portrait(body, n, Vector2(4, 0) if Monitor.phone else Vector2(0, 131), Vector2(48, 48) if Monitor.phone else Vector2(86, 103), mood)
	else:
		People.set_mood(_pic, n, mood)


func _round() -> Dictionary:
	return thread["rounds"][round_i]


# ---------------------------------------------------------------- log
func _bubble(text: String, outgoing: bool, style: String = "") -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END if outgoing else BoxContainer.ALIGNMENT_BEGIN
	var p := PanelContainer.new()
	# incoming: paper box with a thick ink base; outgoing: solid accent (the AI's in a framed accent)
	var sb: StyleBoxFlat = UI.paper_box(3)
	if outgoing:
		sb = UI.flat("mauve" if style == "ai" else "sketch_ink_light", 3, "mauve_dark" if style == "ai" else "")
	p.add_theme_stylebox_override("panel", sb)
	var l := Assets.label(text, "white" if outgoing else "lilac_light")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = minf(UI.text_width(text) + 2.0, 230.0)
	p.add_child(l)
	row.add_child(p)
	_log.add_child(row)
	_scroll_down()


func _system(text: String) -> void:
	var l := Assets.label(text, "mauve")
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = _lw - 4.0
	_log.add_child(l)
	_scroll_down()


## Her own head, between the messages: a bar and small accent text, never a bubble.
func _thought(text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	var bar := ColorRect.new()
	bar.color = Assets.col("alert_red")
	bar.custom_minimum_size = Vector2(2, 0)
	row.add_child(bar)
	var l := Assets.label(text, "alert_red")
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = _lw - 40.0
	row.add_child(l)
	_log.add_child(row)
	_scroll_down()


func _for_them() -> bool:
	return GameState.eyes_yes("ping", String(thread.get("id", "")), round_i)


func _scroll_down() -> void:
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _incoming(text: String, delay: float, then_options: bool = true) -> void:
	_busy = true
	_clear_composer()
	var who: String = thread["contact"]
	_typing.text = ("someone is typing..." if who.begins_with("#") else "%s is typing..." % who.split(" ")[0])
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree():
		return
	_typing.text = ""
	if text != "":
		_bubble(text, false)
		_face_for(text if who.begins_with("#") else who, _reaction)
		_reaction = ""
		Sfx.play("notify", 1.2)
	if then_options and round_i == 0:   # (M1-47) what she makes of it, before she answers
		var th := GameState.eyes_line("ping", String(thread.get("id", "")))
		if th != "":
			await get_tree().create_timer(0.7).timeout
			if not is_inside_tree():
				return
			_thought(th)
	_busy = false
	if then_options:
		_present_options()


# ---------------------------------------------------------------- composer
func _clear_composer() -> void:
	for c in _composer.get_children():
		c.queue_free()


func _present_options() -> void:
	_clear_composer()
	var r := _round()
	var t := tier()
	var fold: String = r["fold"]
	if _for_them():
		fold += "  (for %s)" % String(GameState.crush["name"]).get_slice(" ", 0)
	if ai_on:
		_composer.add_child(UI.option_button(r["ai"], _lw, func(): _choose("ai")))
	elif t >= 2:
		_composer.add_child(UI.option_button(r["calm"], _lw, func(): _choose("calm")))
		_composer.add_child(UI.option_button(fold, _lw, func(): _choose("fold")))
	else:
		_composer.add_child(UI.option_button(r["sharp"], _lw, func(): _choose("sharp")))
		_composer.add_child(UI.option_button(fold, _lw, func(): _choose("fold")))
	if not ai_on:
		var later := UI.option_button("(leave it on read)", _lw, func(): _choose("read"))
		later.add_theme_color_override("font_color", Assets.col("mauve"))
		_composer.add_child(later)
	_relayout.call_deferred()


## Reply options grow with the text; the composer sits on the window bottom and the log shrinks above it.
func _relayout() -> void:
	if not is_instance_valid(_composer):
		return
	var h := 0.0
	for c in _composer.get_children():
		if not c.is_queued_for_deletion():
			h += (c as Control).get_combined_minimum_size().y + 2.0
	var top := body.size.y - maxf(h, 16.0) - 2.0
	_composer.position.y = top
	_composer.size.y = h
	_divider.position.y = top - 3.0
	_typing.position.y = top - 16.0
	_scroll.size.y = top - 16.0 - _ly - 2.0
	_scroll_down()


func _on_ai_toggled(on: bool) -> void:
	ai_on = on
	Sfx.play("click", 1.3 if on else 0.9)
	if not _busy and not _done and round_i < thread["rounds"].size():
		_present_options()


func _choose(kind: String) -> void:
	if _busy:
		return
	_busy = true
	_clear_composer()
	var r := _round()
	var reply_key := "after_" + kind
	match kind:
		"calm":
			if tier() == 2 and rng.randf() < 0.35:
				_bubble(r["calm"], true)
				await get_tree().create_timer(0.5).timeout
				_system("it reads shorter than you meant it.")
				_conflict(GameState.PING_BACKFIRE)
				reply_key = "after_sharp"
			else:
				_bubble(r["calm"], true)
				GameState.add_mood(GameState.PING_CALM)
				Juice.win(self, Vector2(W / 2.0, H - 40.0), "well said", true)
				GameState.count("replies_self")
		"fold":
			_bubble(r["fold"], true)
			if _for_them():
				_thought(GameState.say_yes())
			else:
				GameState.add_mood(GameState.PING_FOLD)
			GameState.count("folded")
			GameState.count("replies_self")
		"sharp":
			_bubble(r["sharp"], true)
			_conflict(GameState.PING_SHARP)
		"ai":
			_bubble(r["ai"], true, "ai")
			GameState.add_mood(-1.0 if tier() >= 3 else 0.0)
			GameState.count("replies_ai")
		"read":
			_system("seen")
			GameState.add_mood(-1.0)
			GameState.count("notifications_missed")
			GameState.add_to_pile("pile_notif")
			reply_key = ""
	Sfx.play("send")
	if not is_inside_tree():
		return
	round_i += 1
	var more: bool = round_i < thread["rounds"].size()
	var reply: String = r.get(reply_key, "") if reply_key != "" else ""
	if reply != "":
		_reaction = "tense" if reply_key == "after_sharp" else ("warm" if GameState.kind_word(reply) != "" or kind == "fold" else "")
		await _incoming(reply, 0.9, false)
	if not is_inside_tree():
		return
	if reply != "":
		crush_moment(thread["contact"], reply, Vector2(W - 214, _ly + 14))   # M1-36
	if more:
		await get_tree().create_timer(0.6).timeout
		if is_inside_tree():
			_incoming(_round()["in"], 0.8)
	else:
		_busy = false
		_clear_composer()
		_composer.add_child(UI.option_button("back to work", 120, finish))
		_relayout.call_deferred()


func _conflict(delta: float) -> void:
	Sfx.play("conflict")
	GameState.add_mood(delta)
	GameState.count("conflicts")
	GameState.add_to_pile("pile_shard")
