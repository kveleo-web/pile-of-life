class_name Tutorial
extends Minigame
## Before day 1 (M1-28): four short pages in a desktop window. Her day and what you play; what a
## conflict is, with a practice reply that changes nothing; the AI hat; the shops and the evening.
## Skippable on every page, shown once (user://settings.cfg), replayable from the debug panel.

static var enabled := true    # the smoke test turns it off so the run boots straight to the desk
const CFG := "user://settings.cfg"
const PAGES := 4

var page := 0
var choice := ""
var _page: Control
var _result: Control
var _dots: Array[ColorRect] = []
var _next: Button


static func should_show() -> bool:
	if not enabled:
		return false
	var c := ConfigFile.new()
	return c.load(CFG) != OK or not c.get_value("tutorial", "seen", false)


static func mark_seen() -> void:
	var c := ConfigFile.new()
	c.load(CFG)
	c.set_value("tutorial", "seen", true)
	c.save(CFG)


func _ready() -> void:
	build_frame("BEFORE THE DAY")
	_page = Control.new()
	_page.size = body.size
	body.add_child(_page)
	var by := 316.0 if Monitor.phone else 216.0
	UI.dither(body, Vector2(0, by - 5), Vector2(body.size.x, 1), true)
	UI.button(body, "skip", Vector2(6, by), 40, finish)
	# a segmented loading bar for the pages: day 1 loads as you read
	var lx := 102.0 if Monitor.phone else 232.0
	if not Monitor.phone:
		UI.text(body, "DAY 1 LOADING", Vector2(150, 217), "mauve", 0, true)
	UI.rect(body, Vector2(lx, by + 1), Vector2(4 + PAGES * 14, 10), "ink")
	UI.rect(body, Vector2(lx + 1, by + 2), Vector2(2 + PAGES * 14, 8), "dusk")
	for i in PAGES:
		_dots.append(UI.rect(body, Vector2(lx + 3 + i * 14, by + 4), Vector2(12, 4), "ink"))
	_next = UI.button(body, "next ›", Vector2(body.size.x - 86, by), 80, next_page)
	_show()


func next_page() -> void:
	if page >= PAGES - 1:
		finish()
		return
	Sfx.play("click")
	page += 1
	_show()


var _rows := 0

func _show() -> void:
	_rows = 0
	for c in _page.get_children():
		c.free()
	_result = null
	for i in PAGES:
		_dots[i].color = Assets.col("alert_red" if i <= page else "dusk")
	set_title("BEFORE THE DAY · %d/%d" % [page + 1, PAGES])
	_next.text = "start day 1" if page == PAGES - 1 else "next ›"
	match page:
		0: _page_day()
		1: _page_conflict()
		2: _page_hat()
		3: _page_shops()


func _heading(s: String, sub: String) -> void:
	UI.text(_page, s, Vector2(8, 2), "ink", 0, false, true)
	UI.text(_page, sub, Vector2(8, 16), "mauve", body.size.x - 12)


## A small desktop window: ink title bar with a caps label and a close box, a hard ink drop
## shadow. `stack` lays a second sheet behind it, like a pile of open dialogs.
func window(parent: Control, pos: Vector2, size: Vector2, title: String, stack := false) -> Control:
	var w := Control.new()
	w.position = pos
	w.size = size
	parent.add_child(w)
	if stack:
		UI.rect(w, Vector2(4, -3), size, "ink")
		UI.rect(w, Vector2(5, -2), size - Vector2(2, 2), "dusk")
	UI.rect(w, Vector2(2, 2), size, "ink")                # hard shadow
	UI.rect(w, Vector2.ZERO, size, "ink")
	UI.rect(w, Vector2(1, 10), size - Vector2(2, 11), "dusk")
	UI.text(w, title, Vector2(4, -1), "dusk", 0, true)
	UI.rect(w, Vector2(size.x - 9, 2), Vector2(7, 7), "dusk")
	UI.rect(w, Vector2(size.x - 8, 3), Vector2(5, 5), "ink")
	for i in 3:
		UI.rect(w, Vector2(size.x - 7 + i, 4 + i), Vector2(1, 1), "dusk")
		UI.rect(w, Vector2(size.x - 5 - i, 4 + i), Vector2(1, 1), "dusk")
	return w


## A stat tile: a big bold value over a small caption, in a framed box.
func tile(parent: Control, pos: Vector2, value: String, caption: String, hot := false) -> void:
	UI.rect(parent, pos + Vector2(2, 2), Vector2(58, 30), "ink")
	UI.rect(parent, pos, Vector2(58, 30), "ink")
	UI.rect(parent, pos + Vector2.ONE, Vector2(56, 28), "alert_red" if hot else "dusk")
	UI.text(parent, value, pos + Vector2(4, 0), "dusk" if hot else "ink", 0, false, true)
	UI.text(parent, caption, pos + Vector2(4, 14), "dusk" if hot else "mauve")


## A column: a window with a small picture on a dotted floor, and a few lines under it.
func _column(x: float, w: float, title: String, lines: String) -> Control:
	if Monitor.phone:   # one under the other, the picture on the left
		var r := _rows
		_rows += 1
		var h := 88.0 if page == 0 else 134.0
		var p := window(_page, Vector2(6, 34 + r * (h + 4)), Vector2(258, h), title)
		var fl2 := UI.rect(p, Vector2(1, 76), Vector2(134, 6), "dusk")
		fl2.color = Assets.raw("mauve")
		UI.rect(p, Vector2(1, 76), Vector2(134, 1), "ink")
		UI.text(p, lines, Vector2(138, 12), "ink", 116)
		return p
	var c := window(_page, Vector2(x, 36), Vector2(w - 6, 166), title)
	var fl := UI.rect(c, Vector2(1, 76), Vector2(w - 8, 6), "dusk")
	fl.color = Assets.raw("mauve")
	UI.rect(c, Vector2(1, 76), Vector2(w - 8, 1), "ink")
	var l := UI.text(c, lines, Vector2(6, 84), "ink", w - 18)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return c


func _page_day() -> void:
	_heading("her workday, 09:00 to 18:00", "you don't play her job. you play the gaps in it.")
	var a := _column(6, 142, "her mood",
		"the frame around the screen. it drains on its own. at zero, the day stops.")
	# a small screen inside a thick accent frame
	UI.rect(a, Vector2(20, 18), Vector2(96, 56), "alert_red")
	UI.rect(a, Vector2(26, 24), Vector2(84, 44), "ink")
	for r in [[32, 30, 44], [32, 38, 60], [32, 46, 30], [32, 54, 50]]:
		UI.rect(a, Vector2(r[0], r[1]), Vector2(r[2], 3), "dusk")
	var b := _column(150, 142, "the heap",
		"what she doesn't deal with lands here. the bigger it gets, the more it weighs on her.")
	for s in [["pile_gift_lg", 14], ["pile_shard_lg", 72]]:
		if Assets.entries.has(s[0]):
			var sp := UI.sprite(b, s[0], Vector2(s[1], 0), 2)
			sp.position.y = 78 - sp.size.y
	var c := _column(294, 142, "the tabs",
		"they open by themselves. close them with the x. at low mood they resist: keep clicking.")
	UI.rect(c, Vector2(10, 34), Vector2(118, 26), "ink")
	UI.rect(c, Vector2(11, 35), Vector2(116, 25), "dusk")
	UI.text(c, "ClipTok · for you", Vector2(16, 40), "ink")
	UI.rect(c, Vector2(10, 60), Vector2(118, 1), "ink")
	UI.rect(c, Vector2(108, 38), Vector2(15, 15), "ink")
	UI.rect(c, Vector2(109, 39), Vector2(13, 13), "alert_red")
	for i in 7:
		UI.rect(c, Vector2(112 + i, 42 + i), Vector2(1, 1), "dusk")
		UI.rect(c, Vector2(118 - i, 42 + i), Vector2(1, 1), "dusk")


## The one that matters: a practice reply. Nothing on this page touches the run.
func _page_conflict() -> void:
	_heading("what is a conflict?", "pick a reply: nothing here counts." if Monitor.phone else "a practice chat. pick a reply: nothing here counts.")
	var ph := Monitor.phone
	window(_page, Vector2(6, 38), Vector2(258 if ph else 222, 150 if ph else 166), "ping · practice", true)
	UI.text(_page, "Hendrik Vos", Vector2(12, 49), "ink", 0, false, true)
	UI.text(_page, "team lead", Vector2(14 + UI.text_width("Hendrik Vos", Assets.BODY_SIZE, true), 49), "mauve")
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", UI.paper_box(3))
	bubble.position = Vector2(12, 62)
	var bl := Assets.label("can you take over the vendor migration? Jonas is out till the 30th.", "lilac_light")
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.custom_minimum_size.x = 240 if ph else 200
	bubble.add_child(bl)
	_page.add_child(bubble)
	var opts := VBoxContainer.new()
	opts.position = Vector2(12, 98 if ph else 112)
	opts.add_theme_constant_override("separation", 3)
	_page.add_child(opts)
	for o in [["calm", "I can, if the Q3 report moves. Not both by Friday."],
			["fold", "sure, no problem!"],
			["sharp", "that's the third handover this month."]]:
		var k: String = o[0]
		opts.add_child(UI.option_button(o[1], 246 if ph else 210, func(): practise(k)))
	window(_page, Vector2(6, 196) if ph else Vector2(236, 38), Vector2(258, 108) if ph else Vector2(196, 166), "what it does")
	var d := UI.text(_page, "a conflict is a reply that turns a request into a fight. it can be true and still cost her.",
		Vector2(242, 48), "ink", 186)
	d.visible = not ph      # the heading and the practice say it on a phone
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if not ph:
		UI.dither(_page, Vector2(242, 106), Vector2(184, 1), true)
	_result = Control.new()
	_result.position = Vector2(12, 206) if ph else Vector2(242, 110)
	_page.add_child(_result)
	UI.text(_result, "pick a reply above. it can be true and still cost her." if ph else "pick a reply on the left.", Vector2.ZERO, "mauve", 240.0 if ph else 0.0)


## Show what a reply would do. Sound and sparkle only: the mood and the heap stay as they are.
func practise(kind: String) -> void:
	choice = kind
	if not _result:
		return
	for c in _result.get_children():
		c.free()
	var r: Array = {
		"calm": ["calm: no conflict", "'fair. report moves to the 12th.' she asked for something back."],
		"fold": ["fold: no conflict", "'legend.' she took on both. it's still there tomorrow."],
		"sharp": ["sharp: a conflict", "'let's not do this in chat. 1:1 at 4?' true, and a fight."],
	}[kind]
	UI.text(_result, r[0], Vector2.ZERO, "alert_red" if kind == "sharp" else "ink", 0, false, true)
	var t := UI.text(_result, r[1], Vector2(0, 14), "ink", 244.0 if Monitor.phone else 184.0)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.max_lines_visible = 2
	t.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var st: Array = {"calm": ["+4", "+0"], "fold": ["-2", "+0"], "sharp": ["-8", "+1"]}[kind]
	tile(_result, Vector2(0, 46), st[0], "mood", kind == "sharp")
	tile(_result, Vector2(64, 46), st[1], "heap", kind == "sharp")
	var spot := body.position + _page.position + _result.position + Vector2(60, 60)
	match kind:
		"sharp":
			Sfx.play("conflict")
			if Assets.entries.has("pile_shard_lg"):
				UI.sprite(_result, "pile_shard_lg", Vector2(140, 48))
		"calm":
			Juice.win(self, spot, "well said", true)
		_:
			Sfx.play("click")


func _page_hat() -> void:
	_heading("the hat", "")
	if Assets.entries.has("icon_ai_on"):
		UI.sprite(_page, "icon_ai_on", Vector2(14 + UI.text_width("the hat", Assets.BODY_SIZE, true), 4))
	UI.text(_page, "it writes for her. it never starts a conflict. it also never says no.", Vector2(8, 16), "mauve", body.size.x - 12)
	var ph := Monitor.phone
	window(_page, Vector2(6, 48 if ph else 34), Vector2(258 if ph else 424, 48 if ph else 34), "postbox · Saturday, quick sync?")
	UI.text(_page, "Hendrik Vos:", Vector2(10, 58 if ph else 45), "ink", 0, false, true)
	UI.text(_page, "quick sync Saturday 10:00? 30 min max." if ph else "could you join a quick sync Saturday 10:00? 30 min max.", Vector2(10, 73) if ph else Vector2(16 + UI.text_width("Hendrik Vos:", Assets.BODY_SIZE, true), 45), "ink")
	var own := _reply_card(6, "her own words", "I can't do Saturday. Friday 16:00 works, or Monday first thing.",
		"ok, Friday 16:00 then. thanks")
	var ai := _reply_card(224, "the hat", "Thank you for reaching out! I'm happy to explore options that work for everyone.",
		"Great, Saturday it is! Invite sent.")
	var foot := UI.text(_page, "at low mood her own draft deletes itself. then only the hat sends.",
		Vector2(8, 283 if ph else 192), "ink", body.size.x - 12)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	own.name = "own"


func _reply_card(x: float, title: String, draft: String, reply: String) -> Control:
	var ph := Monitor.phone
	var w := 246.0 if ph else 196.0
	var u := -18.0 if ph else 0.0
	var c := window(_page, Vector2(6, 102 + (90 if x > 100 else 0)) if ph else Vector2(x, 74), Vector2(w + 10, 86 if ph else 112), title, title == "the hat" and not ph)
	var d := UI.text(c, draft, Vector2(5, 11), "ink", w)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UI.dither(c, Vector2(5, 60 + u), Vector2(w, 1), true)
	UI.text(c, "Hendrik:", Vector2(5, 61 + u), "mauve")
	var r := UI.text(c, reply, Vector2(5, 74 + u), "ink", w, false, true)
	r.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return c


func _page_shops() -> void:
	_heading("the shops, and the evening", "the last two things. then her day starts.")
	var a := _column(6, 218, "the shops",
		"every countdown is made up. 'never coming back' comes back under a new name. a purchase lifts her mood for two uses. after that it's clutter.")
	if Assets.entries.has("scent_it_bottle"):
		var s := UI.sprite(a, "scent_it_bottle", Vector2(0, 0), 2)
		s.position = Vector2(floorf(((134 if Monitor.phone else 210) - s.size.x) / 2.0), 78 - s.size.y)
	var b := _column(224, 214, "18:00 · home",
		"she repacks a few things off the heap. never all of it. what people gave her goes quietly.")
	if Assets.entries.has("prop_carton_a"):
		var s := UI.sprite(b, "prop_carton_a", Vector2(0, 0), 2)
		s.position = Vector2(floorf(((134 if Monitor.phone else 206) - s.size.x) / 2.0), 78 - s.size.y)
