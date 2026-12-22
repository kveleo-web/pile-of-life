class_name MeetingGame
extends Minigame
## A meeting (M1-43). Slides crawl by on their own; camera tiles on the right, one of them theirs.
## Three ways to sit through it: listen (dull, but she catches the ask that matters), watch their
## tile (warmth, and now and then a glimmer) or drift off (a lift, a daydream, and she misses
## things). Miss the key slide and an "as discussed" lands later. Effects apply per slide.

const SLIDE_SECONDS := 6.0
static var SLIDE := Rect2(6, 4, 284, 150)
const TILE := Vector2(64, 52)

var meeting := {}
var mode := "listen"
var slide_i := -1
var missed := false
var glimmers: Array = []
var _t := 0.0
var _over := false
var _cue := false        # her name is coming on this slide (key slide, she is away, the roll said so)
var _cue_shown := false
const CUE_AT := 1.2      # seconds into the slide
var _slide_box: Control
var _caption: Label
var _dream: Daydream
var _watch_box: Control   # watching: the slide is gone, there is only the face
var _watch_pic: TextureRect
var _tiles: Array[Control] = []
var _pics := {}          # name -> their picture
var _cast: Array = []
var _mode_btns := {}
var _mode_marks := {}


func setup(m: Dictionary) -> void:
	meeting = m


func _ready() -> void:
	build_frame("MEETING · " + String(meeting.get("title", "sync")))
	SLIDE = Rect2(3, 4, 268, 150) if Monitor.phone else Rect2(6, 4, 284, 150)
	var my := 314.0 if Monitor.phone else 206.0     # the ways to sit through it
	_cast = meeting.get("cast", [])
	_slide_box = Control.new()
	_slide_box.position = SLIDE.position
	_slide_box.size = SLIDE.size
	body.add_child(_slide_box)
	# the caption: who is talking, and what they're saying
	UI.plate(body, Vector2(SLIDE.position.x, 158), Vector2(SLIDE.size.x, 40))
	UI.rect(body, Vector2(SLIDE.position.x + 1, 159), Vector2(3, 38), "alert_red")
	_caption = UI.text(body, "", Vector2(SLIDE.position.x + 8, 160), "ink", SLIDE.size.x - 12)
	_caption.max_lines_visible = 2
	_build_tiles()
	_dream = Daydream.new()
	_dream.position = SLIDE.position
	_dream.visible = false
	body.add_child(_dream)
	_watch_box = Control.new()
	_watch_box.position = SLIDE.position
	_watch_box.size = SLIDE.size
	_watch_box.visible = false
	body.add_child(_watch_box)
	UI.rect(_watch_box, Vector2.ZERO, SLIDE.size, "ink")
	if not GameState.crush.is_empty():
		_watch_pic = People.portrait(_watch_box, String(GameState.crush["name"]), Vector2.ZERO, SLIDE.size)
		if _watch_pic:   # twice the size, eyes at the middle of the frame
			_watch_pic.size = Vector2(176, 200)
			_watch_pic.position = Vector2((SLIDE.size.x - 2.0 - 176.0) / 2.0, -20)
	var modes := [["listen", "listen", 6.0, 70.0]]
	if not GameState.crush.is_empty() and _cast.has(GameState.crush["name"]):
		modes.append(["watch", "watch " + String(GameState.crush["name"]).get_slice(" ", 0), 82.0, 100.0])
	modes.append(["drift", "drift off", 82.0 + (106.0 if modes.size() > 1 else 0.0), 76.0])
	for md in modes:
		var k: String = md[0]
		_mode_btns[k] = UI.button(body, md[1], Vector2(md[2], my), md[3], func(): set_mode(k), 16)
		_mode_marks[k] = UI.rect(body, Vector2(md[2], my + 18), Vector2(md[3], 2), "alert_red")
	_next_slide()
	_update_mode()


func _build_tiles() -> void:
	var people: Array = ["me"]
	for c in _cast:
		if people.size() < 6:
			people.append(c)
	for i in people.size():
		var who: String = people[i]
		var t := Control.new()
		t.position = Vector2(4 + (i % 4) * 67, 202 + (i / 4) * 55) if Monitor.phone else Vector2(298 + (i % 2) * 68, 4 + (i / 2) * 56)
		t.size = TILE
		t.set_meta("who", who)
		body.add_child(t)
		UI.rect(t, Vector2.ZERO, TILE, "ink")
		if who == "me" and CameraWindow.on:   # she switched it on. everyone can see
			var box := Control.new()
			box.position = Vector2.ONE
			box.size = TILE - Vector2(2, 2)
			box.clip_contents = true
			t.add_child(box)
			var room := UI.sprite(box, "mirror_big", Vector2(-90, -60))
			room.name = "room"
			var f := HerFace.new()
			f.position = Vector2(-57, -52)
			box.add_child(f)
		elif who == "me":   # her camera is off; it has been off since March
			UI.rect(t, Vector2.ONE, TILE - Vector2(2, 2), "ink")
			UI.text(t, "cam off", Vector2(14, 16), "dusk")
		else:
			_pics[who] = People.portrait(t, who, Vector2.ZERO, TILE)   # the same face as in Ping (M2-02)
		UI.rect(t, Vector2(1, TILE.y - 12), Vector2(TILE.x - 2, 11), "ink")
		UI.text(t, "me" if who == "me" else who.get_slice(" ", 0), Vector2(4, TILE.y - 14), "dusk")
		if Assets.entries.has("meet_mute"):
			var mute := UI.rect(t, Vector2(TILE.x - 12, TILE.y - 12), Vector2(11, 11), "dusk")
			UI.sprite(mute, "meet_mute", Vector2(1, 1))
			mute.name = "mute"
		var ring := Control.new()   # speaking, or watched: an accent frame of four bars, the face shows through
		ring.size = TILE
		ring.name = "ring"
		ring.visible = false
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		t.add_child(ring)
		for r in [Rect2(0, 0, TILE.x, 2), Rect2(0, TILE.y - 2, TILE.x, 2), Rect2(0, 0, 2, TILE.y), Rect2(TILE.x - 2, 0, 2, TILE.y)]:
			UI.rect(ring, r.position, r.size, "alert_red")
		_tiles.append(t)


func _speaker() -> String:
	var ss: Array = meeting.get("slides", [])
	return String(ss[slide_i].get("who", "")) if slide_i >= 0 and slide_i < ss.size() else ""


func _process(delta: float) -> void:
	if _over:
		return
	_t += delta
	if _cue and not _cue_shown and _t >= CUE_AT and mode != "listen":
		_cue_shown = true
		_caption.text = GameState.meeting_cue_line(_speaker())
		_caption.add_theme_color_override("font_color", Assets.col("alert_red"))
		Sfx.play("notify", 0.8)
	if _cue_shown and mode != "listen":   # the listen mark blinks: come back
		_mode_marks["listen"].visible = int(_t / 0.3) % 2 == 0
	if _t >= SLIDE_SECONDS:
		_t = 0.0
		_end_slide()
		_next_slide()


## The slide that just ended counts in the mode she was in at its end.
func _end_slide() -> void:
	if slide_i < 0:
		return
	if slide_i == int(meeting.get("key", -1)) and mode != "listen":
		missed = true
	var g := GameState.meeting_slide(mode)
	if g != "":
		glimmers.append(g)
		_caption.text = g
		_react(String(GameState.crush.get("name", "")), "warm")
		Sfx.play("notify", 1.4)
	if mode == "drift":
		_dream.slide_passed()


func _next_slide() -> void:
	var ss: Array = meeting.get("slides", [])
	slide_i += 1
	if slide_i >= ss.size():
		_end()
		return
	_draw_slide(ss[slide_i], ss.size())
	_cue = slide_i == int(meeting.get("key", -1)) and mode != "listen" and GameState.meeting_cue()
	_cue_shown = false
	_caption.add_theme_color_override("font_color", Assets.col("ink"))
	var who := _speaker()
	for p in _pics:
		if glimmers.is_empty() or p != String(GameState.crush.get("name", "")):
			_react(p, "warm" if p == who and "!" in String(ss[slide_i].get("says", "")) else "")
	if glimmers.size() == 0 or not _caption.text in glimmers:
		_caption.text = "%s: %s" % [who.get_slice(" ", 0), GameState.fill(String(ss[slide_i].get("says", "")))] \
			if mode == "listen" else ("%s is talking. I'm not." % who.get_slice(" ", 0) if mode == "drift" else "%s is talking. I'm watching %s." % [who.get_slice(" ", 0), String(GameState.crush.get("name", "")).get_slice(" ", 0)])
	else:
		glimmers.clear()
	_update_mode()
	set_title("MEETING · %s · %d/%d" % [String(meeting.get("title", "")), slide_i + 1, ss.size()])


func _react(who: String, mood: String) -> void:
	if _pics.get(who) != null:
		People.set_mood(_pics[who], who, mood)
	if who == String(GameState.crush.get("name", "")):
		People.set_mood(_watch_pic, who, mood)


func _draw_slide(sl: Dictionary, n: int) -> void:
	for c in _slide_box.get_children():
		c.queue_free()
	UI.rect(_slide_box, Vector2.ZERO, SLIDE.size, "ink")
	UI.rect(_slide_box, Vector2.ONE, SLIDE.size - Vector2(2, 2), "dusk")
	UI.rect(_slide_box, Vector2(1, 1), Vector2(SLIDE.size.x - 2, 3), "alert_red")   # the template's band
	UI.text(_slide_box, String(sl.get("title", "")), Vector2(10, 9), "ink", 0, false, true)
	var dg := String(sl.get("diagram", ""))
	var has_dg := dg != "" and Assets.entries.has("meet_" + dg)
	var y := 30.0
	for b in sl.get("bullets", []):
		UI.rect(_slide_box, Vector2(12, y + 6), Vector2(3, 3), "alert_red")
		UI.text(_slide_box, String(b), Vector2(20, y), "ink", (SLIDE.size.x - 134.0) if has_dg else SLIDE.size.x - 32.0)
		y += 16.0 * maxf(1.0, Monitor.wrap_count(String(b), (SLIDE.size.x - 134.0) if has_dg else SLIDE.size.x - 32.0))
	if has_dg:
		UI.sprite(_slide_box, "meet_" + dg, Vector2(SLIDE.size.x - 80, 34), 1)
	UI.text(_slide_box, "HALVORSEN GROUP · INTERNAL · %d/%d" % [slide_i + 1, n], Vector2(10, SLIDE.size.y - 16), "mauve", 0, true)


func set_mode(m: String) -> void:
	if _over or not _mode_btns.has(m):
		return
	if m == "drift" and mode != "drift":
		_dream.enter()
	mode = m
	Sfx.play("click")
	_update_mode()


func _update_mode() -> void:
	for k in _mode_marks:
		_mode_marks[k].visible = k == mode
	_dream.visible = mode == "drift"
	_watch_box.visible = mode == "watch"
	var crush_name := String(GameState.crush.get("name", ""))
	for t in _tiles:
		var w: String = t.get_meta("who")
		t.get_node("ring").visible = w == _speaker() or (mode == "watch" and w == crush_name)
		if t.has_node("mute"):
			t.get_node("mute").visible = w != _speaker()   # everyone's muted but whoever's talking


func _end() -> void:
	_over = true
	_dream.visible = false
	_watch_box.visible = false
	var cut := GameState.dream_cut_line() if mode == "drift" else ""
	var line := GameState.meeting_done(meeting, missed)
	for p in _pics:
		_react(p, "warm" if not missed else "")   # everyone waves at the camera
	for c in _slide_box.get_children():
		c.queue_free()
	UI.rect(_slide_box, Vector2.ZERO, SLIDE.size, "ink")
	UI.rect(_slide_box, Vector2.ONE, SLIDE.size - Vector2(2, 2), "dusk")
	UI.text(_slide_box, "THE MEETING HAS ENDED", Vector2(10, 9), "alert_red", 0, true)
	var l := UI.text(_slide_box, line, Vector2(10, 30), "ink", SLIDE.size.x - 20)
	l.max_lines_visible = 5
	if cut != "":
		UI.text(_slide_box, cut, Vector2(10, 110), "mauve", SLIDE.size.x - 20).max_lines_visible = 2
	_caption.text = "%d minutes. it could have been an email. it was an email, too." % int(meeting.get("min", 30))
	for k in _mode_btns:
		_mode_btns[k].queue_free()
		_mode_marks[k].queue_free()
	UI.button(body, "leave meeting", Vector2(6, 314 if Monitor.phone else 206), 104, finish, 16)
