class_name ConnectinnGame
extends Minigame
## Connectinn (M1-32), the job app, from the ladder in the dock. Three openings a day. Applying in her
## own words takes 25 minutes and some effort and gets interviews; the hat and easy apply are quick
## and mostly vanish. Answers come in the morning. An interview is two questions; her own answers
## make an offer likely, and accepting one ends the run in a new job. The feed above is everyone
## else's good news.

signal accepted(application: Dictionary)

const STYLES := [["own", "own words", 25], ["hat", "the hat", 5], ["easy", "easy", 1]]
const STATUS := {"sent": "sent", "interview": "interview!", "waiting": "waiting", "rejected": "no",
	"offer": "offer!", "no_offer": "no", "declined": "declined"}

static var _data: Dictionary = {}

var _left: Control
var _right: Control
var _line: Label
var _feed: Label
var _interview: Dictionary = {}
var _q := 0
var _page := 0          # the phone shows one side at a time: 0 openings, 1 hers
var _tabs: Array[Button] = []
var _qs: Array = []
var _profile := false   # private mode on the person she can't stop thinking about (M1-36)
var rng := RandomNumberGenerator.new()


static func data() -> Dictionary:
	if _data.is_empty():
		var f := FileAccess.open("res://data/jobs.json", FileAccess.READ)
		if f:
			var d = JSON.parse_string(f.get_as_text())
			if d is Dictionary:
				_data = d
	return _data


## Today's three openings, the same all day.
static func openings(day: int) -> Array:
	var pool: Array = data().get("openings", [])
	var out: Array = []
	if pool.is_empty():
		return out
	for i in 3:
		out.append(pool[(day * 3 + i * 2) % pool.size()])
	return out


func _ready() -> void:
	rng.randomize()
	build_frame("CONNECTINN · JOBS")
	# the feed: one line of other people's news, on an ink band
	UI.rect(body, Vector2(0, 0), Vector2(body.size.x, 14), "ink")
	var feed: Array = data().get("feed", [""])
	_feed = UI.text(body, feed[(GameState.day + int(GameState.clock_min / 60.0)) % feed.size()], Vector2(6, 0), "dusk", body.size.x - 12)
	_feed.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_feed.clip_text = true
	_left = Control.new()
	_left.position = Vector2(0, 18)
	body.add_child(_left)
	_right = Control.new()
	_right.position = Vector2(240, 18)
	body.add_child(_right)
	var ly := 204.0
	var lh := 27.0
	if Monitor.phone:
		ly = 270.0
		lh = 41.0
		_left.position = Vector2(18, 44)
		_right.position = Vector2(38, 44)
		for i in 2:
			_tabs.append(UI.button(body, ["openings", "mine"][i], Vector2(6 + i * 132, 20), 128, func():
				_page = i
				_draw(), 18))
	UI.plate(body, Vector2(6, ly), Vector2(body.size.x - 122.0 if not Monitor.phone else body.size.x - 12.0, lh))
	UI.rect(body, Vector2(7, ly + 1), Vector2(3, lh - 2), "alert_red")
	_line = UI.text(body, "", Vector2(14, ly), "ink", 304.0 if not Monitor.phone else body.size.x - 24.0)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.max_lines_visible = 3 if Monitor.phone else 2
	UI.button(body, "back to work", Vector2(body.size.x - 104, 318 if Monitor.phone else 211), 98, finish, 16)
	_say_news()
	_draw()


## The morning's answers, read out once.
func _say_news() -> void:
	var news: Dictionary = data().get("news", {})
	var parts: Array = []
	for n in GameState.job_news:
		var lines: Array = news.get(n[0], [""])
		parts.append("%s: %s" % [n[1]["job"]["company"], lines[rng.randi() % lines.size()]])
	GameState.job_news.clear()
	_line.text = " ".join(parts) if not parts.is_empty() else "openings change every day. answers come in the morning."


func _sent_today(job: Dictionary) -> String:
	for a in GameState.applications:
		if a["job"]["title"] == job["title"] and int(a.get("day", 0)) == GameState.day:
			return a["style"]
	return ""


func _draw() -> void:
	for c in _left.get_children():
		c.free()
	for c in _right.get_children():
		c.free()
	if Monitor.phone:
		if not _interview.is_empty() or _profile:
			_page = 1
		_left.visible = _page == 0
		_right.visible = _page == 1
		for i in _tabs.size():
			_tabs[i].add_theme_color_override("font_color", Assets.col("alert_red" if i == _page else "ink"))
	UI.text(_left, "TODAY'S OPENINGS", Vector2(6, 0), "mauve", 0, true)
	var ops := openings(GameState.day)
	for i in ops.size():
		_opening(ops[i], Vector2(6, 12 + i * 57))
	if not _interview.is_empty():
		_draw_interview()
		return
	if _profile and not GameState.crush.is_empty():
		_draw_profile()
		return
	var y0 := 0.0
	if not GameState.crush.is_empty():
		# no reason to look. she looks.
		var who := String(GameState.crush["name"])
		People.avatar(_right, who, Vector2(0, 4))
		_one_line(_right, who, Vector2(28, 0), "ink", 166, true)
		UI.button(_right, "view %s profile · private mode" % People.pronouns("{their}", who), Vector2(28, 14), 166, func(): view_profile(), 15)
		UI.rect(_right, Vector2(0, 34), Vector2(194, 1), "ink")
		y0 = 40.0
	UI.text(_right, "YOUR APPLICATIONS", Vector2(0, y0), "mauve", 0, true)
	var apps := GameState.applications.duplicate()
	apps.reverse()
	if apps.is_empty():
		UI.text(_right, "none yet.", Vector2(0, y0 + 16), "mauve")
	var y := y0 + 14.0
	for a in apps.slice(0, 6):
		_application(a, y)
		y += 32.0 if a["status"] in ["interview", "offer"] else 14.0
		if y > 160.0:
			break


## 15 minutes in private mode. Their posts, their likes, and what she reads into them.
func view_profile() -> String:
	var line := GameState.lurk()
	if line == "":
		return ""
	_profile = true
	_line.text = line
	Sfx.play("pickup", 0.8)
	_draw()
	return line


func _draw_profile() -> void:
	var name := String(GameState.crush["name"])
	var p: Dictionary = GameState.crush_data().get("people", {}).get(name, {})
	var w := UI.text_width("PRIVATE MODE") + 6
	UI.rect(_right, Vector2(0, 1), Vector2(w, 11), "ink")
	UI.text(_right, "PRIVATE MODE", Vector2(3, -1), "dusk", 0, true)
	UI.text(_right, People.pronouns("{they} won't see you", name), Vector2(w + 6, 0), "mauve")
	People.avatar(_right, name, Vector2(0, 16))
	UI.text(_right, name, Vector2(28, 14), "ink", 0, false, true)
	_one_line(_right, p.get("headline", ""), Vector2(28, 27), "mauve", 166)
	var y := 44.0
	for post in GameState.crush_posts(2):   # newest first; most days there's something new (M1-38)
		UI.plate(_right, Vector2(0, y), Vector2(194, 44))
		var t := UI.text(_right, post[0], Vector2(4, y), "ink", 186)
		t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		t.max_lines_visible = 2
		var ago := GameState.day - int(post[2]) if post.size() > 2 else 9
		UI.text(_right, "%d likes · %s" % [int(post[1]), "today" if ago <= 0 else ("%dd" % ago)], Vector2(4, y + 29), "mauve")
		y += 46.0
	_one_line(_right, "endorsed for: " + String(p.get("endorsed", "")), Vector2(0, y), "mauve", 194)
	UI.button(_right, "close it", Vector2(0, y + 14), 60, func():
		_profile = false
		_draw(), 13)
	UI.button(_right, "look again · 15 min", Vector2(64, y + 14), 110, func(): view_profile(), 13)


func _opening(job: Dictionary, at: Vector2) -> void:
	var c := Control.new()
	c.position = at
	_left.add_child(c)
	UI.plate(c, Vector2.ZERO, Vector2(226, 56))
	_one_line(c, job["title"], Vector2(5, 0), "ink", 160, true)
	var pay := UI.text(c, job["pay"], Vector2(150, 0), "ink")
	pay.size.x = 70.0
	pay.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_one_line(c, job["company"], Vector2(5, 11), "ink", 212)
	_one_line(c, job["line"], Vector2(5, 22), "mauve", 212)
	var sent := _sent_today(job)
	if sent != "":
		UI.rect(c, Vector2(5, 39), Vector2(UI.text_width("SENT") + 6, 11), "alert_red")
		UI.text(c, "SENT", Vector2(8, 37), "dusk", 0, true)
		UI.text(c, "in " + {"own": "your own words", "hat": "the hat's words", "easy": "one click"}[sent], Vector2(UI.text_width("SENT") + 16, 37), "mauve")
		return
	var x := 5.0
	for s in STYLES:
		var label := "%s %dm" % [s[1], s[2]]
		var w := UI.text_width(label) + 8
		var b := UI.button(c, label, Vector2(x, 38), w, func(): apply(job, s[0]), 13)
		if s[0] == "own" and tier() <= 1:
			b.disabled = true
			b.tooltip_text = "the words won't come today"
		x += w + 2


## Send it. Her own words cost time and a little effort; the quick ways cost almost nothing.
func _one_line(parent: Control, s: String, at: Vector2, col: String, w: float, bold := false) -> void:
	var l := UI.text(parent, s, at, col, 0, false, bold)
	l.clip_text = true
	l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	l.size.x = w


func apply(job: Dictionary, style: String) -> bool:
	if _sent_today(job) != "" or (style == "own" and tier() <= 1):
		return false
	var mins := 25 if style == "own" else (5 if style == "hat" else 1)
	GameState.spend_minutes(mins)
	GameState.apply_job(job, style)
	if style == "own":
		GameState.add_mood(-1.0)
		Juice.win(self, Vector2(120, 60), "sent", true)
		_line.text = "%s: written in your own words. it took a while. it sounds like you." % job["company"]
	else:
		Sfx.play("send")
		_line.text = "%s: sent. %d other people did the same today." % [job["company"], rng.randi_range(80, 900)]
	_draw()
	return true


func _application(a: Dictionary, y: float) -> void:
	var st: String = a["status"]
	var hot: bool = st in ["interview", "offer"]
	var co := UI.text(_right, a["job"]["company"], Vector2(0, y), "ink", 120)
	co.clip_text = true
	co.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var pill: String = STATUS.get(st, st)
	var pw := UI.text_width(pill) + 6
	UI.rect(_right, Vector2(192 - pw, y + 1), Vector2(pw, 12), "alert_red" if hot else ("ink" if st in ["sent", "waiting"] else "dusk"))
	UI.text(_right, pill, Vector2(195 - pw, y), "dusk" if hot or st in ["sent", "waiting"] else "mauve")
	if st == "interview":
		UI.button(_right, "do the interview · 30 min", Vector2(0, y + 15), 160, func(): start_interview(a), 13)
	elif st == "offer":
		UI.button(_right, "accept", Vector2(0, y + 15), 60, func(): accept(a), 13)
		UI.button(_right, "not this one", Vector2(64, y + 15), 84, func():
			a["status"] = "declined"
			_line.text = "you said no to %s. it's allowed." % a["job"]["company"]
			_draw(), 13)


func start_interview(a: Dictionary) -> void:
	GameState.spend_minutes(30.0)
	_interview = a
	_q = 0
	a["score"] = 0
	var qs: Array = data().get("questions", []).duplicate()
	qs.shuffle()
	_qs = qs.slice(0, 2)
	_draw()


func _draw_interview() -> void:
	UI.text(_right, "INTERVIEW · " + String(_interview["job"]["company"]).to_upper(), Vector2(0, 0), "mauve", 196, true)
	if _q >= _qs.size():
		UI.text(_right, "'thanks. we'll be in touch.'", Vector2(0, 18), "ink", 194)
		UI.button(_right, "done", Vector2(0, 40), 60, func():
			_interview = {}
			_draw(), 13)
		return
	var qd: Dictionary = _qs[_q]
	var ql := UI.text(_right, "'%s'" % qd["q"], Vector2(0, 16), "ink", 196, false, true)
	ql.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var box := VBoxContainer.new()
	box.position = Vector2(0, 62)
	box.add_theme_constant_override("separation", 3)
	_right.add_child(box)
	if tier() >= 2:
		box.add_child(UI.option_button(qd["own"], 194, func(): answer(true)))
	box.add_child(UI.option_button(qd["polished"], 194, func(): answer(false)))


## One answer. Her own words count toward an offer; the polished line is safe and forgettable.
func answer(own: bool) -> void:
	if _interview.is_empty():
		return
	if own:
		_interview["score"] = int(_interview["score"]) + 1
		Juice.win(self, Vector2(330, 60), "that's you")
	else:
		Sfx.play("click")
	_q += 1
	if _q >= _qs.size():
		_interview["status"] = "waiting"
		_interview["due"] = GameState.day + 1
		_line.text = "%s will answer tomorrow." % _interview["job"]["company"]
	_draw()


func accept(a: Dictionary) -> void:
	a["status"] = "accepted"
	Juice.win(self, Vector2(W / 2.0, 100), "yes", true)
	accepted.emit(a)
