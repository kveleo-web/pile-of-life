class_name Minigame
extends Control
## Base for an app window that interrupts the desktop. Effects (mood, pile) are applied as they
## happen, so the mood frame reacts live; `finished` only says the window is done.

signal finished

static var W := 444.0   # Monitor.set_phone() changes both
static var H := 254.0   # 278 screen - 24 dock

var body: Control
var _title: Label
var _icon: Control
var _cut: ColorRect
var _done := false


func build_frame(title: String) -> void:
	size = Vector2(W, H)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var frame := Assets.nine_rect("ui_window")
	frame.size = size
	add_child(frame)
	# retro-OS title bar (M1-19): ink pinstripes across, a close box on the left, and the app icon
	# and title centred on a paper cut-out that interrupts the stripes
	var bar := Assets.nine_rect("ui_titlebar")
	bar.position = Vector2(1, 1)
	bar.size = Vector2(W - 4, 14)
	add_child(bar)
	UI.rect(self, Vector2(5, 2), Vector2(13, 12), "dusk")
	var box := Panel.new()
	var bs := UI.flat("dusk", 0, "ink")
	bs.set_corner_radius_all(0)
	box.add_theme_stylebox_override("panel", bs)
	box.position = Vector2(7, 4)
	box.size = Vector2(9, 9)
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(box)
	_cut = UI.rect(self, Vector2.ZERO, Vector2(0, 12), "dusk")
	_icon = AppIcon.make(_app_kind(title), 9.0)
	add_child(_icon)
	_title = UI.text(self, title, Vector2.ZERO, "lilac_light", 0, true)
	_layout_title()
	body = Control.new()
	body.position = Vector2(2, 16)
	body.size = Vector2(W - 6, H - 20)   # inside the frame and its 2-px drop shadow
	add_child(body)


func _app_kind(title: String) -> String:
	var t := title.to_lower()
	if t.begins_with("yesly"):
		return "agent"
	for k in ["postbox", "ping", "secondly", "connectinn", "projects", "meeting"]:
		if t.begins_with(k):
			return k
	return "home"


func set_title(t: String) -> void:
	_title.text = t
	_layout_title()


func _layout_title() -> void:
	var tw := Assets.font_label.get_string_size(_title.text.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, Assets.LABEL_SIZE).x
	var w := 14.0 + ceilf(tw)
	var x := floorf((W - 2.0 - w) / 2.0)
	_cut.position = Vector2(x - 5, 2)
	_cut.size = Vector2(w + 10, 12)
	_icon.position = Vector2(x, 3)
	_title.position = Vector2(x + 15, 1)


func finish() -> void:
	if _done:
		return
	_done = true
	finished.emit()


## Mood tier read at the moment of the choice, not at window open.
func tier() -> int:
	return GameState.tier


## A reply from a person, read the way she reads it (M1-36). A kind word can stick: a small card
## asks "read it again" or "it's just a word". From the person she has a crush on, a kind word
## feeds it and anything else stings. Returns what happened: "seed", "fed", "cold" or "".
func crush_moment(name: String, reply: String, at: Vector2) -> String:
	var what := GameState.notice_reply(name, reply)
	if what == "":
		return ""
	var card := Control.new()
	card.position = at
	card.z_index = 10
	add_child(card)
	var word := GameState.kind_word(reply)
	if what == "seed":
		UI.rect(card, Vector2(3, 3), Vector2(196, 54), "ink")
		UI.plate(card, Vector2.ZERO, Vector2(196, 54))
		var seed := GameState.pick("crush.seed_gap" if GameState.gap > 0 else "crush.seed", GameState.crush_data().get("seed_gap" if GameState.gap > 0 else "seed_line", "")).replace("{word}", word)
		var st := UI.text(card, seed, Vector2(6, 1), "ink", 186, false, true)
		st.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		st.max_lines_visible = 2
		UI.button(card, "read it again", Vector2(6, 34), 86, func():
			GameState.start_crush(name, word)
			Juice.win(self, at + Vector2(98, 10), "again")
			card.queue_free(), 15)
		UI.button(card, "it's just a word", Vector2(96, 34), 94, func():
			GameState.add_mood(0.5)
			card.queue_free(), 15)
		return what
	var line := GameState.crush_line("fed_lines" if what == "fed" else "cold_lines")
	var two := UI.text_width(line) > 186.0   # a longer line gets a second row (M1-38)
	UI.rect(card, Vector2(3, 3), Vector2(196, 33 if two else 18), "ink")
	UI.plate(card, Vector2.ZERO, Vector2(196, 33 if two else 18))
	var l := UI.text(card, line, Vector2(6, 1), "ink" if what == "fed" else "alert_red", 186)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.max_lines_visible = 2
	l.size.x = 186.0
	var tw := card.create_tween()
	tw.tween_interval(3.5)
	tw.tween_property(card, "modulate:a", 0.0, 0.6)
	tw.tween_callback(card.queue_free)
	return what
