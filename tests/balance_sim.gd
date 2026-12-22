extends Node
## Balance simulation (M1-37). Bots play two-week runs through the real GameState rules: desktop
## drain, tabs, interrupts, shopping, self-care, the evening room, nights, money, jobs, hobbies and
## crushes. The window games are modelled by their mood numbers (ping.gd, postbox.gd, browser.gd,
## repack.gd), not played. Run: godot --headless --path . res://tests/balance_sim.tscn
## Prints a table per bot: how long she lasts, how the run ends, how it feels along the way.

const RUNS := 300
const DAYS := 14
const DT := 1.0
const PEOPLE := ["Hendrik Vos", "Mara Lind", "Jonas Beck", "Dana Okafor"]

# a bot: what kind of player
const BOTS := {
	"drifter":   {"close": false, "answer": 0.5, "reply": "ai",  "shop": 1, "care": false, "repack": 0, "hobby": "", "crush": "refuse", "jobs": "", "meet": "drift"},
	"worker":    {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": ""},
	"shopper":   {"close": true,  "answer": 1.0, "reply": "own", "shop": 2, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": ""},
	"carer":     {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": true,  "repack": 3, "hobby": "", "crush": "refuse", "jobs": ""},
	"maniac":    {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "deep", "crush": "refuse", "jobs": ""},
	"steady":    {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "small", "crush": "refuse", "jobs": ""},
	"limerent":  {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "feed", "jobs": "", "meet": "watch", "react": 0.5},
	"dreamer":   {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": "", "meet": "drift", "react": 0.85},
	"romantic":  {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "feed", "jobs": "", "meet": "drift", "react": 0.5},
	"performer": {"close": true,  "answer": 1.0, "reply": "own", "shop": 1, "care": false, "repack": 1, "hobby": "", "crush": "feed", "jobs": "", "meet": "watch", "react": 0.5},
	# (M1-46) four ways to treat the fire
	"starved":   {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": ""},
	"tender":    {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": true,  "repack": 2, "hobby": "small", "crush": "tender", "jobs": ""},
	"bonfire":   {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "deep", "crush": "feed", "jobs": "", "meet": "drift", "react": 0.5},
	"spender":   {"close": true,  "answer": 1.0, "reply": "own", "shop": 2, "care": false, "repack": 1, "hobby": "deep", "crush": "feed", "jobs": "", "meet": "watch", "react": 0.5},
	"agent_shop":  {"close": true, "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": "", "agent": "things"},
	"agent_live":  {"close": true, "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "feed", "jobs": "", "meet": "watch", "agent": "live"},
	"agent_film":  {"close": true, "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": "", "agent": "film"},
	"agent_mix":   {"close": true, "answer": 1.0, "reply": "own", "shop": 0, "care": true, "repack": 2, "hobby": "", "crush": "refuse", "jobs": "", "agent": "mix"},
	"hunter":    {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": "own"},
	"clicker":   {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "", "crush": "refuse", "jobs": "easy"},
	"mirror_deep":  {"close": true, "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "deep", "crush": "feed", "jobs": "", "meet": "watch", "react": 0.5},
	"mirror_small": {"close": true, "answer": 1.0, "reply": "own", "shop": 0, "care": false, "repack": 1, "hobby": "small", "crush": "feed", "jobs": "", "meet": "watch", "react": 0.5},
	"balanced":  {"close": true,  "answer": 1.0, "reply": "own", "shop": 0, "care": true,  "repack": 2, "hobby": "small", "crush": "refuse", "jobs": "own"},
}

var rng := RandomNumberGenerator.new()
var _reveals := {"nothing": 0, "crumb": 0, "blow": 0, "keepsakes": 0}
var _fire := {"crushes": 0, "grey": 0, "hot": 0, "red": 0}
var _meet := {"n": 0, "mood": 0.0, "missed": 0, "landed": 0, "glimmers": 0, "min": 0.0, "days": 0, "cues": 0, "dreams": 0}


func _ready() -> void:
	rng.seed = 2026
	seed(2026)
	var only := OS.get_environment("BOT")
	print("bot        last day  collapse<=7  alive@14  new job  mood d1/d3/d5/d7   minEUR  pile@7  away/day")
	for name in BOTS:
		if only != "" and only != name:
			continue
		_report(name, BOTS[name])
	get_tree().quit(0)


func _report(name: String, bot: Dictionary) -> void:
	var lasts: Array = []
	var early := 0
	var alive := 0
	var jobs := 0
	var mood_at := {1: [], 3: [], 5: [], 7: []}
	var min_eur := 0.0
	var pile7 := 0.0
	var away := 0.0
	for r in RUNS:
		var res := _run(bot)
		lasts.append(res["day"])
		if res["end"] == "collapse" and res["day"] <= 7:
			early += 1
		if res["end"] == "alive":
			alive += 1
		if res["end"] == "job":
			jobs += 1
		for d in mood_at:
			if res["moods"].size() >= d:
				mood_at[d].append(res["moods"][d - 1])
		min_eur += res["min_eur"]
		pile7 += res["pile7"]
		away += res["away"]
	lasts.sort()
	var ms := ""
	for d in [1, 3, 5, 7]:
		var a: Array = mood_at[d]
		ms += ("%3d" % int(a.reduce(func(x, y): return x + y, 0.0) / a.size()) if not a.is_empty() else "  -") + "/"
	print("%-10s %5.1f  %9d%%  %7d%%  %6d%%  %s  %7d  %6.1f  %6.0f" % [name, float(lasts[lasts.size() / 2]),
		100 * early / RUNS, 100 * alive / RUNS, 100 * jobs / RUNS, ms.trim_suffix("/"),
		int(min_eur / RUNS), pile7 / RUNS, away / RUNS])
	print("           fire: crushes/run %.1f · grey days/run %.1f · hot days/run %.1f · in the red %d%%" % [_fire["crushes"] / float(RUNS), _fire["grey"] / float(RUNS), _fire["hot"] / float(RUNS), 100 * _fire["red"] / RUNS])
	_fire = {"crushes": 0, "grey": 0, "hot": 0, "red": 0}
	var rv: Dictionary = _reveals
	var tot := float(rv["nothing"] + rv["crumb"] + rv["blow"])
	if tot > 0.0:   # (M1-42) the reveals this bot met, per run, and the share of each outcome
		print("           reveals/run %.1f: nothing %d%% · crumb %d%% · blow %d%% · keepsakes/run %.1f" % [tot / RUNS,
			int(100 * rv["nothing"] / tot), int(100 * rv["crumb"] / tot), int(100 * rv["blow"] / tot), rv["keepsakes"] / float(RUNS)])
	_reveals = {"nothing": 0, "crumb": 0, "blow": 0, "keepsakes": 0}
	var mt: Dictionary = _meet
	if mt["n"] > 0:   # (M1-43) meetings met per run, their mood on the spot, and the asks that came back
		print("           meetings/run %.1f (%.0f min/day): mood %+.1f each · missed %d%% · as-discussed/run %.1f · glimmers/run %.1f · caught by name %.1f · dreams %.1f" % [
			mt["n"] / float(RUNS), mt["min"] / maxf(1.0, mt["days"]), mt["mood"] / mt["n"], int(100.0 * mt["missed"] / mt["n"]),
			mt["landed"] / float(RUNS), mt["glimmers"] / float(RUNS), mt["cues"] / float(RUNS), mt["dreams"] / float(RUNS)])
	_meet = {"n": 0, "mood": 0.0, "missed": 0, "landed": 0, "glimmers": 0, "min": 0.0, "days": 0, "cues": 0, "dreams": 0}


## One run. Returns {"day", "end": collapse|alive|job, "moods": end-of-day moods, ...}.
func _run(bot: Dictionary) -> Dictionary:
	var G := GameState
	G.reset_run()
	var moods: Array = []
	var min_eur := G.balance
	var pile7 := 0
	var away_total := 0.0
	for d in DAYS:
		var morning_mood := G.mood
		_fire["grey"] += 1 if G.gap > 0 else 0
		_fire["hot"] += 1 if G.crush_heat() >= G.FIRE_HOT else 0
		var away := G.clock_min
		_morning(bot)
		away = G.clock_min - away
		away_total += away
		var tabs := 2
		var tab_in := rng.randf_range(4.0, 7.0)
		var int_in := rng.randf_range(10.0, 16.0)
		var shop_left: int = bot["shop"]
		var shop_at := rng.randf_range(20.0, 120.0)
		var t := 0.0
		var meetings := G.meetings_today()
		var discussed_in := -1.0
		_meet["days"] += 1
		while not G.as_discussed.is_empty():   # yesterday's misses land first thing
			_land()
		while not G.day_over():
			if not meetings.is_empty() and G.clock_min >= float(meetings[0]["at"]):
				_meeting(bot, meetings.pop_front())
				if not G.as_discussed.is_empty() and discussed_in <= 0.0:
					discussed_in = rng.randf_range(10.0, 20.0)
				if G.mood <= 0.0:
					return _end("collapse", moods, min_eur, pile7, away_total)
				continue
			if discussed_in > 0.0:
				discussed_in -= DT
				if discussed_in <= 0.0:
					_land()
					if not G.as_discussed.is_empty():
						discussed_in = rng.randf_range(14.0, 24.0)
			G.tick_desktop(DT, tabs)
			t += DT
			tab_in -= DT
			if tab_in <= 0.0:
				tabs = mini(tabs + 1, 16)
				var pace := lerpf(0.55, 1.0, G.mood01()) / (1.0 + 0.12 * (G.day - 1))
				tab_in = rng.randf_range(16.0, 23.0) * pace
				if G.crush_heat() >= 3 and rng.randf() < 0.35 and bot["crush"] == "feed":
					for i in 2:
						G.forum_read_more()
			if bot["close"] and tabs > 0 and rng.randf() < 0.25:
				tabs -= 1
				G.add_mood(G.TAB_CLOSE_LIFT[G.tier])
				G.count("tabs_closed")
				G.add_to_pile("pile_tab")
			int_in -= DT
			if int_in <= 0.0:
				_interrupt(bot)
				int_in = rng.randf_range(22.0, 32.0) / (1.0 + 0.1 * (G.day - 1))
			if shop_left > 0 and t >= shop_at:
				shop_left -= 1
				shop_at = t + rng.randf_range(20.0, 60.0)
				var price := rng.randf_range(21.0, 120.0)
				if G.can_afford(price):
					G.buy("pile_perfume", price)
				else:
					G.pay(INF)
			if G.mood <= 0.0:
				return _end("collapse", moods, min_eur, pile7, away_total)
		# 18:00
		if G.crush_heat() >= 3:
			G.stay_late(bot["crush"] == "feed")
		for i in bot["repack"]:
			if not G.pile.is_empty():
				G.take_from_pile(G.pile[rng.randi() % G.pile.size()])
				G.add_mood(1.5)
				G.count("repacked")
		if G.mood <= 0.0:
			return _end("collapse", moods, min_eur, pile7, away_total)
		moods.append(G.mood)
		if G.agent_ending() != "":
			return _end("job", moods, min_eur, pile7, away_total)
		if OS.get_environment("TRACE") != "" and _trace_left > 0:
			print("  day %2d  morning %5.1f  evening %5.1f  pile %3d  tabs %2d  debt %4.1f  habits %d  bal %6.0f" % [G.day, morning_mood, G.mood, G.pile.size(), tabs, G.next_day_debt, G.habits_kept(), G.balance])
		if G.day == 7:
			pile7 = G.pile.size()
		G.end_day_and_sleep()
		min_eur = minf(min_eur, G.balance)
		for a in G.applications:
			if a["status"] == "offer" and bot["jobs"] != "":
				return _end("job", moods, min_eur, pile7, away_total)
		if G.mood <= 0.0:
			return _end("collapse", moods, min_eur, pile7, away_total)
	_trace_left -= 1
	return _end("alive", moods, min_eur, pile7, away_total)


var _trace_left := 1


func _end(kind: String, moods: Array, min_eur: float, pile7: int, away: float) -> Dictionary:
	_trace_left -= 1
	_fire["crushes"] += GameState.chain.size()
	_fire["red"] += 1 if min_eur < 0.0 else 0
	for k in ["nothing", "crumb", "blow"]:
		_reveals[k] += int(GameState.run_stats.get("reveal_" + k, 0))
	_reveals["keepsakes"] += int(GameState.run_stats.get("keepsakes", 0))
	return {"day": GameState.day, "end": kind, "moods": moods, "min_eur": min_eur, "pile7": pile7, "away": away / maxf(1.0, GameState.day)}


## What she does with the time between: breaks, her hobby, applications, interviews, private mode.
func _morning(bot: Dictionary) -> void:
	var G := GameState
	if bot.has("agent"):   # (M1-49; its ending is counted under "new job")
		if not G.agent_on():
			G.agent_hire()
		if bot["agent"] == "live" and G.crush.is_empty() and G.day >= 2:
			G.start_crush(PEOPLE[rng.randi() % PEOPLE.size()], "perfect")
		for i in 3:
			G.agent_spend(["things", "film"][rng.randi() % 2] if bot["agent"] == "mix" else bot["agent"])
	if bot["care"]:
		for a in [["water", 1, 0.5], ["water", 1, 0.5], ["water", 1, 0.5], ["walk", 20, 2.0], ["cook", 30, 2.0], ["call", 15, 2.0]]:
			if a[0] == "cook" and not G.pay(3.0):
				continue
			G.count("care_" + a[0])
			G.count("breaks")
			G.spend_minutes(a[1])
			G.add_mood(a[2])
	if bot["hobby"] != "":
		if G.hobby.is_empty():
			var open := G.hobby_seed_ids()
			if not open.is_empty() and rng.randf() < 0.6:   # a seed video, watched
				G.start_hobby(open[rng.randi() % open.size()])
		if not G.hobby.is_empty():
			if bot["hobby"] == "deep":
				if G.hobby_needs_gear():
					G.buy_hobby_gear()
				G.hobby_session(true)
			else:
				G.hobby_session(false)
	if bot["jobs"] != "":
		var ops := ConnectinnGame.openings(G.day)
		var style: String = bot["jobs"]
		if style == "own" and G.tier <= 1:
			style = "hat"
		var mins := {"own": 25.0, "hat": 5.0, "easy": 1.0}
		for o in (ops.slice(0, 1) if style == "own" else ops):
			G.spend_minutes(mins[style])
			G.apply_job(o, style)
			if style == "own":
				G.add_mood(-1.0)
		for a in G.applications:
			if a["status"] == "interview":
				G.spend_minutes(30.0)
				a["score"] = 2 if G.tier >= 2 else 0
				a["status"] = "waiting"
				a["due"] = G.day + 1
	if bot["crush"] == "feed" and not G.crush.is_empty():
		G.lurk()
		G.lurk()
		G.hunt()
	if rng.randf() < G.GLIMMER_DAY:
		G.day_glimmer()
	G.clock_min = minf(G.clock_min, G.DAY_END_MIN)


## A Ping, a Postbox mail. Answered or missed; in her own words, folded, or by the hat.
func _interrupt(bot: Dictionary) -> void:
	var G := GameState
	if G.agent_on():
		G.agent_handle("ping", "Mara Lind")
		return
	if rng.randf() > bot["answer"]:
		G.add_mood(G.MISS_HIT)
		G.count("notifications_missed")
		G.add_to_pile("pile_notif")
		return
	G.add_mood(G.ANSWER_LIFT)
	var person: String = PEOPLE[rng.randi() % PEOPLE.size()]
	if rng.randf() < 0.55:   # Ping: two rounds
		var channel := rng.randf() < 0.25
		for round in 2:
			var t := G.tier
			if bot["reply"] == "ai":
				G.add_mood(-1.0 if t >= 3 else 0.0)
				G.count("replies_ai")
			elif t >= 2:
				if t == 2 and rng.randf() < 0.35:
					G.add_mood(G.PING_BACKFIRE)
					G.count("conflicts")
					G.add_to_pile("pile_shard")
				else:
					G.add_mood(G.PING_CALM)
					G.count("replies_self")
			else:
				G.add_mood(G.PING_FOLD)   # fold
				G.count("folded")
			if not channel and rng.randf() < 0.6:
				_kind(bot, person)
	else:                     # Postbox
		var t := G.tier
		if bot["reply"] == "ai" or t <= 1:
			G.add_mood(-1.0 if t >= 3 else 0.0)
			G.next_day_debt += 5.0
		elif t == 2:
			G.add_mood(G.MAIL_HEDGED)
			G.next_day_debt += 3.0
		else:
			G.add_mood(G.MAIL_OWN)
		if rng.randf() < 0.5:
			_kind(bot, person)


func _kind(bot: Dictionary, person: String) -> void:
	var G := GameState
	var what := G.notice_reply(person, "perfect, thank you!" if rng.randf() < 0.8 or G.crush.get("name", "") != person else "ok")
	if what == "seed":
		if bot["crush"] != "refuse":
			G.start_crush(person, "perfect")
		else:
			G.add_mood(0.5)


## A meeting (M1-43), played slide by slide the bot's way: "listen", "watch" (their tile, when
## they're on the call; otherwise drift) or "drift". The desktop doesn't run while the call is up.
func _meeting(bot: Dictionary, m: Dictionary) -> void:
	var G := GameState
	if G.agent_on():
		G.agent_handle("meet", "standup")
		return
	var before := G.mood
	var g0 := int(G.stats.get("glimmers", 0))
	var mode: String = bot.get("meet", "listen")
	if mode == "watch" and not (m.get("cast", []) as Array).has(G.crush.get("name", "-")):
		mode = "drift"
	var missed := false
	var slides: Array = m.get("slides", [])
	var react: float = bot.get("react", 0.0)   # how often she comes back when her name reaches her
	for i in slides.size():
		var here := mode
		if mode == "drift":   # (M1-44) about two slides to a beat
			var v := G.dream_view()
			if v["beat"] in ["a", "b"]:
				G.dream_choose(rng.randi() % 3)
			elif v["beat"] == "end":
				G.dream_finish()
				_meet["dreams"] += 1
		if i == int(m.get("key", -1)) and mode != "listen":
			if G.meeting_cue() and rng.randf() < react:
				here = "listen"
				_meet["cues"] += 1
			else:
				missed = true
		G.meeting_slide(here)
	G.meeting_done(m, missed)
	_meet["n"] += 1
	_meet["mood"] += G.mood - before
	_meet["min"] += float(m.get("min", 30))
	_meet["missed"] += 1 if missed else 0
	_meet["glimmers"] += int(G.stats.get("glimmers", 0)) - g0


func _land() -> void:
	if not GameState.land_discussed().is_empty():
		_meet["landed"] += 1
