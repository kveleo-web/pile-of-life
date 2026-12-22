class_name PostboxGame
extends Minigame
## Postbox (mail). Typing writes her own reply one word per key. The self-worth gate is the mood
## tier: at 3-4 she writes the clear draft, at 2 the words come out hedged, at 0-1 the draft
## deletes itself and only the AI draft can be sent. AI drafts are polite and agree to things.

static var _data: Array = []

var mail: Dictionary
var _mode := ""            # "", "own", "hedged", "erase", "ai"
var _words: PackedStringArray = PackedStringArray()
var _typed := 0
var _attempts := 0
var _erasing := false
var _complete := false
var _sent := false
var _text: Label
var _hint: Label
var _status: Label
var _thought: Label
var _send: Button
var _ai: Button
var _drafts: Button
var _yes: Button           # (M1-47) agreeing because they might be there
var _reply_area: Control
var _caret_t := 0.0
var _pic: TextureRect


static func mails() -> Array:
	if _data.is_empty():
		var f := FileAccess.open("res://data/postbox_mails.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d.get("mails", [])
	return _data


func setup(m: Dictionary) -> void:
	mail = m


func _ready() -> void:
	build_frame("POSTBOX")
	var bw := body.size.x - 2.0
	var ch := 132.0 if Monitor.phone else 98.0     # the page she writes on
	var by := 293.0 if Monitor.phone else 216.0    # the buttons
	var rows := [["To", mail["from"]], ["Cc", mail["cc"]], ["Subject", "RE: " + mail["subject"]]]
	for i in rows.size():
		var y := 2 + i * 14
		UI.plate(body, Vector2(2, y), Vector2(bw - 60 - i * 12, 12), false)
		UI.text(body, rows[i][0], Vector2(6, y - 1), "mauve")
		var rl := UI.text(body, rows[i][1], Vector2(54, y - 1), "lilac_light")
		rl.clip_text = true
		rl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		rl.size.x = bw - 114 - i * 12
	if People.who(mail["from"]) != "":
		_pic = People.portrait(body, mail["from"], Vector2(bw - 50, 0), Vector2(52, 43))
	var compose := Control.new()
	compose.position = Vector2(2, 46)
	compose.size = Vector2(bw, ch)
	compose.mouse_filter = Control.MOUSE_FILTER_STOP
	compose.mouse_default_cursor_shape = Control.CURSOR_IBEAM
	compose.gui_input.connect(func(e: InputEvent):
		if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
			_type_word())
	body.add_child(compose)
	UI.rect(compose, Vector2.ZERO, compose.size, "ink")
	UI.rect(compose, Vector2.ONE, compose.size - Vector2(2, 2), "dusk")   # paper page: ink text must read on it
	_text = UI.text(compose, "", Vector2(5, 3), "ink", bw - 10)
	_hint = UI.text(compose, "tap here to write." if Monitor.phone else "type to write. any key, or click here.", Vector2(5, 3), "mauve")
	var th := GameState.eyes_line("mail", String(mail.get("id", "")))
	if th != "":   # (M1-47) an empty page, and what's on her mind instead
		_thought = UI.text(compose, th, Vector2(5, 24), "alert_red", bw - 12)
		_thought.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status = UI.text(body, "", Vector2(4, 48 + ch), "mauve", bw - 6)
	_reply_area = Control.new()
	_reply_area.position = Vector2(2, 60 + ch)
	_reply_area.size = Vector2(bw, 56)
	body.add_child(_reply_area)
	var quote := "> %s wrote:\n> %s" % [mail["from"], mail["body"]]
	UI.text(_reply_area, quote, Vector2(4, 0), "mauve", bw - 8)
	_send = UI.button(body, "send", Vector2(2, by), 54, _on_send, 16)
	_ai = UI.button(body, "AI draft", Vector2(60, by), 64, _on_ai, 16)
	_drafts = UI.button(body, "leave in drafts", Vector2(128, by), 92, _on_drafts, 16)
	_send.disabled = true
	if GameState.eyes_yes("mail", String(mail.get("id", ""))):
		_yes = UI.button(body, "yes, for " + String(GameState.crush["name"]).get_slice(" ", 0), Vector2(2, by + 21) if Monitor.phone else Vector2(226, by), 96, _on_yes, 16)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_F1, KEY_QUOTELEFT, KEY_M, KEY_ESCAPE]:
			return
		_type_word()
		get_viewport().set_input_as_handled()


## The page writes itself: the hedged yes, whatever her mood.
func _on_yes() -> void:
	if _sent or _erasing:
		return
	_hide_hint()
	_mode = "yes"
	_text.text = mail["draft_hedged"]
	_complete = true
	_on_send()


func _hide_hint() -> void:
	_hint.visible = false
	if _thought:
		_thought.visible = false


func _type_word() -> void:
	if _sent or _erasing or _complete or _mode == "ai":
		return
	var t := tier()
	if _mode == "" or (t <= 1 and _mode != "erase"):
		_mode = "own" if t >= 3 else ("hedged" if t == 2 else "erase")
		_words = (mail["draft_hedged"] if _mode == "hedged" else mail["draft"]).split(" ")
		_typed = 0
		_hide_hint()
	_typed += 1
	_text.text = " ".join(_words.slice(0, _typed))
	Sfx.play("type", randf_range(0.9, 1.15))
	if _mode == "erase" and _typed >= 5 + _attempts * 2:
		_erase()
	elif _typed >= _words.size():
		_complete = true
		_send.disabled = false
		_status.text = "" if _mode == "own" else "it sounds ok. probably."


func _erase() -> void:
	_erasing = true
	await get_tree().create_timer(0.5).timeout
	while _typed > 0 and is_inside_tree():
		_typed -= 1
		_text.text = " ".join(_words.slice(0, _typed))
		Sfx.play("erase", 1.0 + _typed * 0.03)
		await get_tree().create_timer(0.07).timeout
	if not is_inside_tree():
		return
	_attempts += 1
	_status.text = ["deleted.", "deleted again.", "you have written the first line %d times." % (_attempts + 1)][mini(_attempts - 1, 2)]
	_ai.add_theme_color_override("font_color", Assets.col("amber_light"))
	_erasing = false


func _on_ai() -> void:
	if _sent or _erasing:
		return
	_mode = "ai"
	_hide_hint()
	_complete = false
	_send.disabled = true
	var s: String = mail["ai"]
	_status.text = "drafting..."
	for i in range(0, s.length(), 3):
		_text.text = s.substr(0, i)
		await get_tree().create_timer(0.012).timeout
		if not is_inside_tree():
			return
	_text.text = s
	_status.text = "AI draft. ready to send."
	_complete = true
	_send.disabled = false


func _on_send() -> void:
	if _sent or not _complete:
		return
	_sent = true
	_send.disabled = true
	_ai.disabled = true
	_drafts.disabled = true
	if _yes:
		_yes.queue_free()
	Sfx.play("send")
	var reply := ""
	var said := "sent."
	match _mode:
		"yes":
			said = GameState.say_yes()
			GameState.count("replies_self")
			GameState.count("folded")
			reply = mail["reply_hedged"]
		"own":
			GameState.add_mood(GameState.MAIL_OWN)
			Juice.win(self, Vector2(W / 2.0, H - 40.0), "in your own words", true)
			GameState.count("replies_self")
			reply = mail["reply_own"]
		"hedged":
			GameState.add_mood(GameState.MAIL_HEDGED)
			Juice.win(self, Vector2(W / 2.0, H - 40.0))
			GameState.count("replies_self")
			GameState.next_day_debt += float(mail.get("debt_hedged", 0))
			reply = mail["reply_hedged"]
		"ai":
			GameState.add_mood(-1.0 if tier() >= 3 else 0.0)
			GameState.count("replies_ai")
			GameState.next_day_debt += float(mail.get("debt_ai", 0))
			reply = mail["reply_ai"]
	_status.text = said
	for c in _reply_area.get_children():
		c.queue_free()
	await get_tree().create_timer(1.1).timeout
	if not is_inside_tree():
		return
	if reply != "":
		Sfx.play("notify", 1.1)
		UI.text(_reply_area, mail["from"] + ":", Vector2(4, 0), "white")
		UI.text(_reply_area, reply, Vector2(4, 11), "lilac_light", body.size.x - 10)
		crush_moment(mail["from"], reply, Vector2(W - 214, 240 if Monitor.phone else 120))   # M1-36
	else:
		UI.text(_reply_area, "(no reply)", Vector2(4, 0), "mauve")
	UI.button(body, "back to work", Vector2(body.size.x - 98, 320 if Monitor.phone else 216), 96, finish, 16)


func _on_drafts() -> void:
	if _sent:
		return
	_sent = true
	GameState.add_mood(-3.0)
	GameState.count("drafts_abandoned")
	GameState.add_to_pile("pile_mail")
	finish()


func _process(delta: float) -> void:
	_caret_t += delta
	if _text and not _sent and _mode != "" and not _complete:
		var base := _text.text.trim_suffix("_")
		_text.text = base + ("_" if int(_caret_t * 3.0) % 2 == 0 else "")
