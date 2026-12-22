class_name SecondlyGame
extends Minigame
## Secondly (M1-29): the resale app. Things from the evening's resale box wait here as listings,
## and buyers write about them during the workday. Every buyer finds something wrong: dust, smell,
## the room behind it, her. A calm reply keeps the price; apologising, doing extra or dropping the
## price adds doubt, which drains her mood for the rest of the run. Blocking is always allowed.
## At low mood the calm reply is gone, as in Ping.

static var _data: Dictionary = {}

var buyer: Dictionary
var listing: Dictionary
var round_i := 0
var rng := RandomNumberGenerator.new()
var outcome := ""            # "", "sold", "gone", "blocked", "read"
var _log: VBoxContainer
var _scroll: ScrollContainer
var _composer: VBoxContainer
var _typing: Label
var _busy := false
var _lx := 98.0        # where the chat starts, and how wide it is
var _lw := 338.0


static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open("res://data/resale_buyers.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d
	return _data


static func buyers() -> Array:
	return data().get("buyers", [])


func setup(p: Dictionary) -> void:
	buyer = p.get("buyer", {})
	listing = p.get("listing", {})
	rng.randomize()


func _fill(s: String) -> String:
	var price: int = listing.get("price", 1)
	return s.replace("{item}", listing.get("name", "thing")).replace("{price}", str(price)) \
		.replace("{low}", str(maxi(1, price / 2)))


func _ready() -> void:
	build_frame("SECONDLY")
	var ly := 16.0
	var cy := 171.0
	if Monitor.phone:
		_lx = 4.0
		_lw = body.size.x - 8.0
		ly = 56.0
		cy = 240.0
		_listing_strip()
	else:
		_listing_card()
	# the chat
	if not Monitor.phone:
		UI.text(body, buyer.get("name", ""), Vector2(98, 0), "ink", 0, false, true)
		UI.text(body, "about your " + String(listing.get("name", "")), Vector2(104 + UI.text_width(buyer.get("name", ""), Assets.BODY_SIZE, true), 0), "mauve")
	UI.dither(body, Vector2(_lx - 2, ly - 3), Vector2(_lw + 4, 2), true)
	_scroll = ScrollContainer.new()
	_scroll.position = Vector2(_lx, ly)
	_scroll.size = Vector2(_lw, cy - 17.0 - ly)
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	body.add_child(_scroll)
	_log = VBoxContainer.new()
	_log.custom_minimum_size.x = _lw - 4.0
	_log.add_theme_constant_override("separation", 3)
	_scroll.add_child(_log)
	_typing = UI.text(body, "", Vector2(_lx + 2, cy - 17), "mauve")
	UI.dither(body, Vector2(_lx - 2, cy - 4), Vector2(_lw + 4, 2), true)
	_composer = VBoxContainer.new()
	_composer.position = Vector2(_lx, cy)
	_composer.size = Vector2(_lw, 62)
	_composer.add_theme_constant_override("separation", 2)
	body.add_child(_composer)
	if buyer.get("rounds", []).is_empty():
		finish()
		return
	_incoming(_round()["in"], 0.5)


func _listing_card() -> void:
	# left: the listing as a card, then who is writing
	UI.dither(body, Vector2(87, 0), Vector2(5, body.size.y))
	UI.rect(body, Vector2(92, 0), Vector2(1, body.size.y), "ink")
	UI.text(body, "YOUR LISTING", Vector2(4, 0), "mauve", 0, true)
	UI.plate(body, Vector2(3, 13), Vector2(80, 76))
	var fl := UI.rect(body, Vector2(4, 50), Vector2(78, 5), "dusk")
	fl.color = Assets.raw("mauve")
	UI.rect(body, Vector2(4, 50), Vector2(78, 1), "ink")
	var id: String = listing.get("id", "")
	var sid := id + "_lg" if Assets.entries.has(id + "_lg") else id
	if Assets.entries.has(sid):
		var sp := UI.sprite(body, sid, Vector2.ZERO)
		sp.position = Vector2(43 - floorf(sp.size.x / 2.0), 52 - sp.size.y)
	var nm := UI.text(body, listing.get("name", ""), Vector2(7, 56), "ink", 72)
	nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	nm.clip_text = true
	UI.rect(body, Vector2(7, 72), Vector2(UI.text_width("€%d" % listing.get("price", 0), Assets.BODY_SIZE, true) + 6, 13), "alert_red")
	UI.text(body, "€%d" % listing.get("price", 0), Vector2(10, 71), "dusk", 0, false, true)
	UI.text(body, "BUYER", Vector2(4, 96), "mauve", 0, true)
	UI.rect(body, Vector2(4, 110), Vector2(12, 12), "ink")
	UI.text(body, String(buyer.get("name", "?")).left(1).to_upper(), Vector2(7, 108), "dusk", 0, false, true)
	var bn := UI.text(body, buyer.get("name", ""), Vector2(19, 108), "ink", 66)
	bn.clip_text = true
	bn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var since := UI.text(body, buyer.get("since", ""), Vector2(4, 124), "mauve", 80)
	since.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.text(body, "%d listed" % GameState.listings.size(), Vector2(4, 222), "mauve")


## The phone: what's for sale and who wants it, in one strip above the chat.
func _listing_strip() -> void:
	UI.plate(body, Vector2(3, 1), Vector2(48, 46))
	var id: String = listing.get("id", "")
	var sid := id + "_lg" if Assets.entries.has(id + "_lg") else id
	if Assets.entries.has(sid):
		var sp := UI.sprite(body, sid, Vector2.ZERO)
		sp.position = (Vector2(27, 24) - sp.size / 2.0).floor()
	var price := "€%d" % listing.get("price", 0)
	var pw := UI.text_width(price, Assets.BODY_SIZE, true) + 6
	UI.rect(body, Vector2(58, 3), Vector2(pw, 13), "alert_red")
	UI.text(body, price, Vector2(61, 2), "dusk", 0, false, true)
	_strip_line(listing.get("name", ""), Vector2(62 + pw, 2), "ink", false)
	_strip_line(buyer.get("name", ""), Vector2(58, 17), "ink", true)
	_strip_line(buyer.get("since", ""), Vector2(58, 31), "mauve", false)


func _strip_line(s: String, at: Vector2, col: String, bold: bool) -> void:
	var l := UI.text(body, s, at, col, 0, false, bold)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size.x = body.size.x - at.x - 4.0


func _round() -> Dictionary:
	return buyer["rounds"][round_i]


func _bubble(text: String, outgoing: bool) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END if outgoing else BoxContainer.ALIGNMENT_BEGIN
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", UI.flat("sketch_ink_light", 3) if outgoing else UI.paper_box(3))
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
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = _lw - 4.0
	_log.add_child(l)
	_scroll_down()


## What she tells herself after giving in: a line in the log, set off with dots.
func _thought() -> void:
	var ts: Array = data().get("thoughts", [])
	if not ts.is_empty():
		_system("· · ·  " + String(ts[rng.randi() % ts.size()]) + "  · · ·")


func _scroll_down() -> void:
	await get_tree().process_frame
	if is_instance_valid(_scroll):
		_scroll.scroll_vertical = int(_scroll.get_v_scroll_bar().max_value)


func _incoming(text: String, delay: float) -> void:
	_busy = true
	_clear_composer()
	_typing.text = "%s is typing..." % buyer.get("name", "someone")
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree():
		return
	_typing.text = ""
	_bubble(_fill(text), false)
	Sfx.play("notify", 1.2)
	GameState.add_mood(-0.5)      # it stings, whatever she answers
	_busy = false
	_present_options()


func _clear_composer() -> void:
	for c in _composer.get_children():
		c.queue_free()


func _present_options() -> void:
	_clear_composer()
	var r := _round()
	if tier() >= 2:
		_composer.add_child(UI.option_button(_fill(r["calm"]), _lw, func(): choose("calm")))
	_composer.add_child(UI.option_button(_fill(r["fold"]), _lw, func(): choose("fold")))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 2)
	var blk := UI.option_button("block buyer", _lw - 218.0 if not Monitor.phone else 100.0, func(): choose("block"))
	row.add_child(blk)
	var later := UI.option_button("(leave it on read)", 216.0 if not Monitor.phone else _lw - 102.0, func(): choose("read"))
	later.add_theme_color_override("font_color", Assets.col("mauve"))
	row.add_child(later)
	_composer.add_child(row)


## One reply. Returns false while a message is still arriving.
func choose(kind: String) -> bool:
	if _busy or outcome != "":
		return false
	_busy = true
	_clear_composer()
	var r := _round()
	match kind:
		"calm":
			_bubble(_fill(r["calm"]), true)
			GameState.count("replies_self")
		"fold":
			_bubble(_fill(r["fold"]), true)
			GameState.add_mood(-1.5)
			GameState.add_doubt()
			GameState.count("folded")
			_thought()
		"block":
			_system("you blocked %s. the listing stays up." % buyer.get("name", ""))
			GameState.add_mood(1.0)
			GameState.count("blocked")
			Juice.win(self, Vector2(W / 2.0, H - 40.0), "blocked")
			_end("blocked")
			return true
		"read":
			_system("seen")
			GameState.add_mood(-1.0)
			GameState.count("notifications_missed")
			_end("read")
			return true
	Sfx.play("send")
	var key: String = r.get("sold_" + kind, "")
	var answer := _fill(r.get("after_" + kind, ""))
	round_i += 1
	_answer(answer, key, kind)
	return true


func _answer(answer: String, key: String, kind: String) -> void:
	if answer != "":
		await get_tree().create_timer(0.8).timeout
		if not is_inside_tree():
			return
		_bubble(answer, false)
		Sfx.play("notify", 1.2)
	if key != "":
		_settle(key, kind)
	elif round_i < buyer["rounds"].size():
		await get_tree().create_timer(0.6).timeout
		if is_inside_tree():
			_incoming(_round()["in"], 0.8)
	else:
		_end("gone")


## The thread ends in a sale at the full price, half, a euro, or the buyer walking off.
func _settle(key: String, kind: String) -> void:
	if key == "gone":
		_system("%s left the chat." % buyer.get("name", ""))
		GameState.add_mood(-1.0)
		_end("gone")
		return
	var price: int = listing.get("price", 1)
	var eur := price if key == "price" else (1 if key == "one" else maxi(1, price / 2))
	GameState.sell(listing, eur)
	GameState.add_mood(2.0 if kind == "calm" else 0.5)
	_system("sold for €%d. one thing less." % eur)
	if kind == "calm":
		Juice.win(self, Vector2(W / 2.0, H - 40.0), "sold €%d" % eur, true)
	else:
		Juice.win(self, Vector2(W / 2.0, H - 40.0), "€%d" % eur)
	_end("sold")


func _end(how: String) -> void:
	outcome = how
	_busy = false
	_clear_composer()
	_composer.add_child(UI.option_button("back to work", 120, finish))
