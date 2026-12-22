extends Node
## Headless smoke test. Drives the real main scene through every state and minigame.
## godot --headless --path . res://tests/smoke_test.tscn   (exit code 0 = pass)

const S := GameState.State
const G := GameState.Game

var main: Control
var failures: Array[String] = []
var checks := 0


func check(cond: bool, what: String) -> void:
	checks += 1
	if cond:
		print("  ok   ", what)
	else:
		print("  FAIL ", what)
		failures.append(what)


func wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func wait_state(s: int, timeout: float = 3.0) -> bool:
	var t := 0.0
	while GameState.state != s and t < timeout:
		await get_tree().process_frame
		t += get_process_delta_time()
	return GameState.state == s


## Time-based, not frame-based: headless frames run uncapped.
func wait_until(cond: Callable, timeout: float) -> bool:
	var t0 := Time.get_ticks_msec()
	while not cond.call() and Time.get_ticks_msec() - t0 < timeout * 1000.0:
		await get_tree().process_frame
	return cond.call()


func _ready() -> void:
	# watchdog: a script error inside a coroutine must not hang CI
	get_tree().create_timer(180.0).timeout.connect(func():
		print("FAIL watchdog: test did not finish")
		get_tree().quit(2))
	print("== unit: tiers and transitions")
	check(GameState.tier_for(100.0) == 4 and GameState.tier_for(70.0) == 4, "tier 4 at >= 70")
	check(GameState.tier_for(69.9) == 3 and GameState.tier_for(30.0) == 2, "tier 3 / 2 floors")
	check(GameState.tier_for(29.9) == 1 and GameState.tier_for(0.5) == 1, "tier 1 below 30")
	check(GameState.tier_for(0.0) == 0, "tier 0 at zero")
	check(not (S.MINIGAME in GameState.TRANSITIONS[S.DESKTOP_IDLE]), "desktop cannot skip the interrupt transition")
	check(S.COLLAPSE_ENDING in GameState.TRANSITIONS[S.MINIGAME], "minigame can collapse")
	check(ProjectSettings.get_setting("display/window/stretch/mode") == "viewport" \
		and ProjectSettings.get_setting("display/window/stretch/scale_mode") == "integer" \
		and int(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter")) == 0,
		"pixel lock: 640x360 viewport, integer scale, nearest filter")
	check(_smooth_rendering().is_empty(), "pixel lock: no anti-aliasing, linear filters, gradients or blurred shadows %s" % str(_smooth_rendering()))
	check(_missing_glyphs().is_empty(), "body/bold fonts cover every character in data/ and scripts/ %s" % str(_missing_glyphs()))

	print("== tutorial")
	var tut := Tutorial.new()
	add_child(tut)
	var tm0 := GameState.mood
	var heap_t := GameState.pile.size()
	var tut_done := [false]
	tut.finished.connect(func(): tut_done[0] = true)
	tut.next_page()
	tut.practise("sharp")
	check(tut.page == 1 and tut.choice == "sharp" and GameState.mood == tm0 and GameState.pile.size() == heap_t,
		"tutorial: a practice conflict explains itself and changes nothing")
	tut.next_page()
	tut.next_page()
	check(tut.page == 3, "tutorial: four pages")
	tut.next_page()
	check(tut_done[0], "tutorial: start day 1 closes it")
	tut.queue_free()
	Tutorial.enabled = false   # the run below boots straight to the desk
	TitleScreen.enabled = false
	print("== the window and the start screen (M3-01)")
	var main_s: GDScript = load("res://scripts/main.gd")
	var fits := true
	for win in [Vector2(1920, 1080), Vector2(1920, 945), Vector2(1920, 911), Vector2(1536, 730), Vector2(1440, 780), Vector2(1366, 650), Vector2(2560, 1300), Vector2(2880, 1600), Vector2(3440, 1300)]:
		var k: int = main_s.fit_scale(win)
		var v: Vector2 = main_s.fit_view(win)
		var o: Vector2 = main_s.fit_origin(v)
		# no bars beyond the rounding of one pixel, and everything down to the monitor's chin is on screen
		if win.x - v.x * k >= k or win.y - v.y * k >= k or o.x < 0 or o.y + 10 < 5 or v.y < o.y + 300 or k < 2:
			fits = false
			print("   bad fit ", win, " x", k, " ", v, " ", o)
	check(fits, "the picture fills common desktop windows at a whole-number scale")
	var ts := TitleScreen.new()
	add_child(ts)
	ts.fit(Vector2(960, 475))
	var went := []
	ts.start.connect(func(t): went.append(t))
	for i in 5:
		ts.drop(ts._sun.x)
	check(ts.count == 5 and ts._falling.size() == 5, "title: things fall on the heap and are counted")
	var clear := true
	for f in ts._falling:
		clear = clear and absf(f[0].position.x + f[0].size.x / 2.0 - ts._sun.x) > 60.0
	check(clear, "title: never on her face")
	ts.fit(Vector2(640, 316))
	check(ts._letters.size() == 9 and ts._face._irises.size() == 2, "title: laid out again for a smaller window")
	ts._go(false)
	ts._go(true)
	check(went == [false], "title: log in starts the day once")
	ts.queue_free()

	print("== boot")
	await get_tree().process_frame
	main = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child(main)
	await wait(0.2)
	check(GameState.state == S.DESKTOP_IDLE, "boots into DESKTOP_IDLE")
	check(main.monitor.browser.tabs.size() == 2, "day starts with two escapist tabs")
	check(Assets.missing.is_empty(), "no fallback sprites used (missing: %s)" % [Assets.missing])
	check(main.plant.get_index() > main.pile.get_index() and not Rect2(main.plant.position, main.plant.size).intersects(Rect2(Monitor.POS + Monitor.SCREEN.position, Monitor.SCREEN.size)),
		"plant stands in front of the heap and clear of the screen")
	GameState.debug_freeze_mood = false

	print("== camera, mirror, task card")
	main.monitor.dock.app_pressed.emit("camera")
	await get_tree().process_frame
	check(CameraWindow.on and main.monitor.camera.visible and main.monitor.camera._line.text != "", "the dock switches her camera on")
	main.open_mirror()
	var before_mirror := GameState.clock_min
	await wait(0.3)
	check(main.mirror != null and GameState.clock_min == before_mirror and not main.monitor.camera.visible, "the mirror opens and the day waits")
	main.mirror._try_smile()
	check(main.mirror._face.step == 0, "she tries the smile")
	main.mirror._process(5.0)
	check(main.mirror._face.step == -1 and main.mirror._line.text != "", "it doesn't stay on")
	main.mirror.closed.emit()
	main.monitor.camera.toggle()
	check(main.mirror == null and not CameraWindow.on, "and both close again")
	var fits_lines := true
	for k in GameState._lines["camera"]:
		for l in GameState._lines["camera"][k]:
			fits_lines = fits_lines and Monitor.wrap_count(l, 164.0) <= 2
	for k in GameState._lines["mirror"]:
		for l in GameState._lines["mirror"][k]:
			fits_lines = fits_lines and Monitor.wrap_count(String(l).replace("{first}", "Annelies"), 180.0) <= 3
	check(fits_lines, "every camera and mirror line fits its box")
	main._raise_notification(G.PING)
	check(is_instance_valid(main.monitor._task_bar) and main.monitor.dock._calling == "ping", "a task is a card with a clock on it, and its icon hops")
	main._pending.clear()
	main.monitor.hide_toast()
	main.monitor.dock.clear_badges()

	await _phone()

	print("== tabs")
	GameState.set_mood(80.0)
	var b: Browser = main.monitor.browser
	var pile_before := GameState.pile.size()
	var mood_before := GameState.mood
	b._on_close_requested(b.tabs[0])
	check(b.tabs.size() == 1, "tier 4: one click closes a tab")
	check(GameState.mood > mood_before, "closing a tab recovers mood")
	check(GameState.pile.size() == pile_before + 1 and GameState.pile[-1] == "pile_tab", "closed tab lands on the pile")
	check(main.pile.items.size() > 0 and main.pile.items[-1].texture == Assets.tex("pile_tab_lg"), "the heap shows the double-size drawing of a dropped item")
	var calm := true
	for run in 6:
		calm = _nothing_floats(run) and calm
	check(calm, "six heaps of 40 random drops rest on themselves: every item touches what is under it")
	GameState.set_mood(15.0)
	b.open_tab("cliptok")
	var t: BrowserTab = b.tabs[-1]
	b._on_close_requested(t)
	check(b.tabs.has(t), "tier 1: close button is sticky")
	for i in 4:
		if b.tabs.has(t):
			b._on_close_requested(t)
	check(not b.tabs.has(t), "tier 1: sticky tab closes after repeated clicks")
	b.open_tab("cartgrave")
	t = b.tabs[-1]
	t.sticky_left = 0
	b._on_close_requested(t)
	check(b._guilt != null, "tier 1: shop tab shows a guilt prompt")
	b._dismiss_guilt(t, true)
	check(not b.tabs.has(t), "guilt prompt: leave anyway closes")

	print("== shop fomo")
	GameState.set_mood(60.0)
	var pile0 := GameState.pile.size()
	var debt0 := GameState.next_day_debt
	var deal0: int = GameState.shop["deal"]
	FeedViews.buy_deal()
	check(GameState.pile.size() == pile0 + 1 and GameState.stats["purchases"] >= 1, "buying the deal puts it on the heap and counts it")
	check(GameState.mood > 60.0 and GameState.next_day_debt > debt0, "buying lifts mood now and adds debt for tomorrow")
	check(GameState.shop["deal"] == deal0 + 1, "a new deal starts the moment one is bought")
	b.open_tab("cartgrave")
	var missed0: int = GameState.stats["deals_missed"]
	var told := []
	var on_fomo := func(k, _l): told.append(k)
	b.fomo.connect(on_fomo)
	GameState.shop["deal_left"] = 0.05
	b.tick_shops(0.1)
	check(GameState.stats["deals_missed"] == missed0 + 1 and GameState.shop["deal_left"] > 30.0, "a deal that runs out counts as missed and restarts")
	check(told.has("cartgrave"), "a missed deal calls the player back")
	b.open_tab("scentvault")
	b.open_tab("cliptok")
	GameState.shop["drop_in"] = 0.0
	b.tick_shops(0.01)
	check(GameState.shop["drops"].size() >= 1 and told.has("scentvault"), "ScentVault drops a price and calls the player back")
	GameState.shop["it_in"] = 0.0
	GameState.shop["has_it"] = false
	b.open_tab("cliptok")
	told.clear()
	b.tick_shops(0.01)
	check(told.has("scentvault"), "the feed keeps calling while the it bottle is not yours")
	var sv := FeedViews.ScentVaultView.new(RandomNumberGenerator.new())
	var m1 := GameState.mood
	sv._buy(FeedViews.IT_CARD, 98)
	check(GameState.shop["has_it"] and GameState.mood - m1 > GameState.BUY_LIFT, "the it bottle lifts more than an ordinary buy")
	sv.free()
	GameState.shop["has_it"] = true
	GameState.shop["it_in"] = 0.0
	GameState.shop["drop_in"] = 99.0
	told.clear()
	b.tick_shops(0.01)
	check(not told.has("scentvault"), "owning it quiets the feed's call")
	check(FeedViews.edition_phase() == "live" and FeedViews.scent(0)[2] > 1000, "the winter edition is live with thousands of reviews on day 1")
	var day0 := GameState.day
	GameState.day = FeedViews.EDITION_RETURN_DAY
	check(FeedViews.scent(0)[0] != FeedViews.EDITION[0][0] and FeedViews.scent(0)[2] < 50, "the edition comes back renamed, with a handful of reviews")
	GameState.day = day0
	var ct := FeedViews.ClipTokView.new(RandomNumberGenerator.new())
	var clip_card: Control = ct._cols[0][0]
	var clock0 := GameState.clock_min
	ct._open(clip_card)
	check(ct._player != null and GameState.clock_min > clock0, "clicking a ClipTok clip opens it and costs a few minutes")
	ct._close()
	check(ct._player == null, "back closes the clip")
	ct.free()
	var rt := FeedViews.ReelTubeView.new(RandomNumberGenerator.new())
	var nx: String = rt._next[2][0]
	rt._play_next(2)
	check(rt._title.text == nx and rt._next.size() == 4, "clicking Up Next plays it and refills the queue")
	rt.free()
	var cg := FeedViews.CartGraveView.new(RandomNumberGenerator.new())
	var n0 := FeedViews.cart().size()
	var t0 := FeedViews.cart_total()
	cg._remove(FeedViews.cart()[0])
	check(FeedViews.cart().size() == n0 - 1 and FeedViews.cart_total() < t0, "remove takes a line out of the cart and lowers the total")
	cg.free()
	var owned0 := GameState.owned.size()
	GameState.buy("pile_gift", 10.0)
	var o: Dictionary = GameState.owned[-1]
	check(GameState.owned.size() == owned0 + 1 and o["uses"] == GameState.BUY_USES and GameState.clutter() >= 0, "a purchase starts with two uses of lift")
	var c0 := GameState.clutter()
	o["uses"] = 1
	var m2 := GameState.mood
	GameState.end_day_and_sleep()
	check(o["uses"] == 0 and GameState.clutter() == c0 + 1, "after its second use a purchase turns into clutter")
	GameState.day = day0
	GameState.start_day()
	b.fomo.disconnect(on_fomo)

	print("== ping")
	GameState.set_mood(85.0)
	main._force(G.PING)
	check(GameState.state == S.INTERRUPT_TRANSITION, "force ping enters INTERRUPT_TRANSITION")
	check(await wait_state(S.MINIGAME), "then MINIGAME")
	var ping: PingGame = main._window
	await wait(0.8)
	PingGame.ai_on = false
	var m0 := GameState.mood
	ping._choose("calm")
	await wait(3.5)
	check(GameState.mood > m0, "calm reply at tier 4 raises mood")
	check(ping.round_i == 1, "ping advanced to round 2")
	GameState.set_mood(15.0)
	ping._present_options()
	var texts := []
	for c in ping._composer.get_children():
		if c is Button and not c.is_queued_for_deletion():
			texts.append(c.text)
	check(texts.has(ping._round()["sharp"]) and not texts.has(ping._round()["calm"]), "tier 1: calm reply is gone, sharp remains")
	ping._on_ai_toggled(true)
	await wait(0.1)
	texts.clear()
	for c in ping._composer.get_children():
		if c is Button and not c.is_queued_for_deletion():
			texts.append(c.text)
	check(texts.size() == 1 and texts[0] == ping._round()["ai"], "AI toggle replaces options with the sanitised reply")
	var conflicts := int(GameState.run_stats["conflicts"])
	ping._choose("ai")
	await wait(3.5)
	check(int(GameState.run_stats["conflicts"]) == conflicts, "AI reply avoids conflict")
	ping.finish()
	check(await wait_state(S.DESKTOP_IDLE), "ping finished -> DESKTOP_IDLE")
	PingGame.ai_on = false

	print("== postbox")
	GameState.set_mood(15.0)
	GameState.next_day_debt = 0.0
	main._force(G.POSTBOX)
	check(await wait_state(S.MINIGAME), "postbox opens")
	var pb: PostboxGame = main._window
	for i in 6:
		pb._type_word()
	check(pb._mode == "erase", "tier 1: self-worth gate puts typing into erase mode")
	await wait(1.6)
	check(pb._typed == 0 and pb._attempts == 1, "draft deleted itself")
	check(pb._send.disabled, "send stays disabled for her own words")
	pb._on_ai()
	await wait(3.0)
	check(not pb._send.disabled, "AI draft can be sent")
	pb._on_send()
	check(GameState.next_day_debt > 0.0, "AI draft agreed to something (debt for tomorrow)")
	await wait(1.4)
	pb.finish()
	check(await wait_state(S.DESKTOP_IDLE), "postbox finished -> DESKTOP_IDLE")
	GameState.set_mood(85.0)
	main._force(G.POSTBOX)
	await wait_state(S.MINIGAME)
	pb = main._window
	for i in 80:
		pb._type_word()
	check(pb._mode == "own" and pb._complete and not pb._send.disabled, "tier 4: she writes her own reply and can send it")
	pb._on_drafts()
	check(GameState.pile[-1] == "pile_mail", "leave in drafts -> crumpled mail on the pile")
	check(await wait_state(S.DESKTOP_IDLE), "drafts -> DESKTOP_IDLE")

	print("== repack")
	GameState.set_mood(60.0)
	GameState.add_to_pile("pile_gift")
	GameState.add_to_pile("pile_book")
	main._force(G.REPACK)
	check(await wait_state(S.MINIGAME), "the evening room opens as the repack scene")
	var rp: RepackGame = main._window
	check(rp.tray.size() >= 2 and rp.tray[0]["sentimental"], "the tray offers a memory from the room and things from the heap")
	var heap0 := GameState.pile.size()
	var k := -1
	for i in rp.tray.size():
		if not rp.tray[i]["sentimental"]:
			k = i
	rp._pick(k)
	check(rp.place("door") and GameState.pile.size() == heap0 - 1, "out the door takes it off the heap")
	check(main.pile.items.size() == GameState.pile.size(), "the heap is redrawn without it")
	rp._pick(0)
	var m3 := GameState.mood
	check(rp.place("memory") and GameState.mood > m3, "a memory in the memory box lifts the mood")
	check(not rp.place("resell"), "nothing picked: a box does nothing")
	rp.finish()
	check(await wait_state(S.DESKTOP_IDLE), "repack finished -> DESKTOP_IDLE")

	print("== secondly")
	GameState.set_mood(60.0)
	GameState.listings.clear()
	GameState.list_item("pile_perfume", "perfume", 8)
	var lst: Dictionary = GameState.listings[0]
	var sg := SecondlyGame.new()
	sg.setup({"buyer": SecondlyGame.buyers()[0], "listing": lst})
	add_child(sg)
	check(await wait_until(func(): return not sg._busy and sg._composer.get_child_count() > 0, 3.0), "a buyer's message arrives with replies")
	var d0 := GameState.doubt
	sg.choose("fold")
	check(GameState.doubt == d0 + 1, "giving in to a buyer adds doubt")
	check(await wait_until(func(): return sg.round_i == 1 and not sg._busy and sg._composer.get_child_count() > 1, 4.0), "the buyer comes back with round two")
	var e0: int = GameState.stats.get("earned", 0)
	sg.choose("calm")
	check(await wait_until(func(): return sg.outcome == "sold", 3.0) and GameState.listings.is_empty() \
		and GameState.stats.get("earned", 0) == e0 + 8, "a calm reply sells at the full price")
	sg.queue_free()
	GameState.list_item("pile_book", "a book", 2)
	var sg2 := SecondlyGame.new()
	sg2.setup({"buyer": SecondlyGame.buyers()[1], "listing": GameState.listings[0]})
	add_child(sg2)
	await wait_until(func(): return not sg2._busy and sg2._composer.get_child_count() > 0, 3.0)
	var m4 := GameState.mood
	sg2.choose("block")
	check(sg2.outcome == "blocked" and GameState.listings.size() == 1 and GameState.mood > m4, "blocking a buyer is allowed: the listing stays")
	sg2.queue_free()
	GameState.listings.clear()

	print("== self-care")
	var br := BreakGame.new()
	add_child(br)
	var clk := GameState.clock_min
	var m5 := GameState.mood
	check(br.take("walk") and GameState.clock_min >= clk + 20.0 and GameState.mood > m5, "a walk costs 20 minutes and lifts her mood")
	check(not br.take("walk"), "one walk a day")
	check(br.take("water") and br.take("water") and br.take("water") and not br.take("water"), "water three times a day")
	check(br.take("call"), "she can call her mother")
	br.free()
	var hk := GameState.habits_kept()
	GameState.habits["walk"] = 1
	GameState.stats["care_walk"] = 1
	var dsave := GameState.day
	GameState.end_day_and_sleep()
	check(GameState.habits["walk"] == 2 and GameState.habits_kept() >= 1, "two days of walks make a habit")
	GameState.end_day_and_sleep()
	check(GameState.habits["walk"] == 0, "a day without breaks the streak")
	GameState.day = dsave
	GameState.start_day()

	print("== money")
	GameState.set_balance(300.0)
	var bal0 := GameState.balance
	check(GameState.buy("pile_gift", 20.0) and is_equal_approx(GameState.balance, bal0 - 20.0), "buying takes it off the balance")
	GameState.set_balance(GameState.OVERDRAFT_LIMIT + 5.0)
	var pm0 := GameState.pile.size()
	var md0 := GameState.mood
	check(not GameState.buy("pile_gift", 20.0) and GameState.pile.size() == pm0 and GameState.mood < md0, "past the overdraft the card is declined, and it stings")
	var dsv := GameState.day
	GameState.set_balance(-40.0)
	GameState.day = GameState.RENT_DAY - 1
	GameState.end_day_and_sleep()
	check(is_equal_approx(GameState.balance, -40.0 - GameState.RENT - GameState.OVERDRAFT_FEE), "rent day: rent, then the overdraft fee")
	GameState.money_news.clear()
	GameState.day = GameState.PAY_DAY - 1
	GameState.set_balance(100.0)
	GameState.end_day_and_sleep()
	check(is_equal_approx(GameState.balance, 100.0 + GameState.PAY) and GameState.money_news[0][0] == "pay", "payday")
	GameState.money_news.clear()
	GameState.day = dsv
	GameState.start_day()
	GameState.set_balance(500.0)

	print("== hobbies")
	GameState.hobby = {}
	GameState.hobbies_dropped.clear()
	GameState.hobby_cool = 0
	check(GameState.hobby_open_ids().size() == GameState.hobby_defs().size() and GameState.hobby_defs().size() >= 6, "every hobby a video could plant")
	check(GameState.start_hobby("reading") and not GameState.start_hobby("music"), "one hobby at a time")
	GameState.set_mood(50.0)
	GameState.set_balance(500.0)
	var pj := ProjectsGame.new()
	add_child(pj)
	var hm0 := GameState.mood
	var hclk := GameState.clock_min
	check(pj.session(false) != "" and GameState.mood > hm0 and GameState.clock_min >= hclk + 20.0, "a little: 20 minutes and a lift")
	check(pj.session(true) == "", "one session a day")
	GameState.hobby["done_day"] = 0
	var hm1 := GameState.mood
	check(pj.session(true) != "" and GameState.hobby_stage() == 1 and GameState.mood - hm1 >= GameState.HOBBY_DEEP_LIFT[0], "go deeper: a stage, a bigger lift")
	GameState.hobby["done_day"] = 0
	pj.session(true)
	GameState.hobby["done_day"] = 0
	check(GameState.hobby_stage() == 2 and GameState.hobby_needs_gear() and pj.session(true) == "", "the thin line needs the gear")
	var hp0 := GameState.pile.size()
	var hb0 := GameState.balance
	check(pj.gear() and GameState.pile.size() == hp0 + 1 and GameState.balance < hb0, "the gear costs money and lands on the heap")
	var dr0 := GameState.DRAIN_PER_HOBBY_STAGE * maxf(0.0, GameState.hobby_stage() - 2)
	pj.session(true)
	check(GameState.hobby_stage() == 3 and dr0 == 0.0, "past the line (stage 4 of 5)")
	var hdsave := GameState.day
	GameState.hobby_news.clear()
	GameState._hobby_night(0.1)
	check(GameState.hobby_stage() == 4 and GameState.hobby_news.size() == 1, "a night pulls her deeper on its own")
	GameState.hobby["done_day"] = 0
	var hm2 := GameState.mood
	pj.session(true)
	check(GameState.hobby.is_empty() and GameState.hobbies_dropped.has("reading") and GameState.mood < hm2, "deeper than the top: the crash")
	check(not GameState.start_hobby("reading") and GameState.hobby_open_ids().is_empty(), "nothing new the same day, and never that one again")
	pj.free()
	GameState.hobby_cool = 0
	GameState.start_hobby("music")
	GameState.hobby["small_days"] = 2
	GameState.hobby["done_day"] = GameState.day
	var hk0 := GameState.habits_kept()
	GameState.end_day_and_sleep()
	check(GameState.hobby.get("hers", false) and GameState.habits_kept() >= 1, "kept small three days: it's hers, and eases the drain")
	GameState.day = hdsave
	GameState.start_day()
	GameState.hobby = {}
	GameState.hobbies_dropped.clear()
	GameState.hobby_news.clear()

	print("== the fire and the grey days (M1-46)")
	GameState.reset_run()
	GameState.start_crush("Teo Marchetti", "there you go")
	GameState.crush["heat"] = 5
	check(GameState.fire_mult() < 1.0, "a kept fire eases the office")
	GameState.crush["heat"] = 9
	check(GameState.fire_mult() > 1.0, "too hot, it burns her")
	GameState.crush["heat"] = 5
	GameState._crush_night(0.1)
	check(GameState.gap == 1 and is_equal_approx(GameState.fire_mult(), GameState.GAP_DRAIN[0]) and GameState.crush_news.size() == 2, "reality: the first grey day, a heavier drain, and a line for it")
	var grey_inks := Tone.inks("2g")
	check(grey_inks[Tone.A] == Tone.SETS[2][Tone.S] and grey_inks[Tone.P] == Tone.SETS[2][Tone.P] and Tone.inks("2eg")[Tone.P] == Tone.EVENING_PAPER[2], "the room loses its accent, evening too")
	for i in 3:
		GameState._fire_night()
	check(GameState.gap == 0 and int(GameState.stats.get("thaws", 0)) == 1, "after three days the colour comes back by itself")
	GameState.start_crush("Ruth Adeyemi", "excellent")
	GameState._end_crush()
	var gm := GameState.mood
	GameState.start_crush("Mara Lind", "amazing")
	check(GameState.gap == 0 and GameState.mood >= minf(gm + 7.0, 100.0) - 0.01, "or a kind word brings it back at once")
	check(GameState.chain_line() == "it was Teo. then Ruth. then Mara.", "the chain: the names of the week")
	GameState._end_crush(true)
	check(GameState.gap == 3, "one that fades by itself leaves the lightest grey")
	GameState.gap = 0
	GameState.cold = 6
	var fc := GameState.fire_mult()
	GameState.habits["walk"] = 3
	check(fc > 1.0 and GameState.fire_mult() < fc, "nobody for days: colder, and a habit keeps some of it out")
	GameState.reset_run()
	GameState.crush_news.clear()

	print("== the office through her eyes (M1-47)")
	var thin := []
	for src in [["ping", PingGame.threads()], ["mail", PostboxGame.mails()]]:
		for x in src[1]:
			if x.get("arc", false):
				var e: Dictionary = GameState.eyes_data()[src[0]].get(x["id"], {})
				if e.get("who", {}).size() < 4 or not e.has("any") or (x.has("contact") and GameState.crush_data()["people"].has(x["contact"]) and not e["who"].has(x["contact"])):
					thin.append(x["id"])
	check(thin.is_empty(), "every story thread and mail: four people or more, whoever writes it, and anyone else %s" % [thin])
	check(GameState.eyes_line("ping", "weekends") == "", "nobody on her mind: the office is just the office")
	GameState.start_crush("Dana Okafor", "perfect")
	check(GameState.eyes_line("ping", "weekends").contains("Dana") and not GameState.eyes_line("mail", "synergo").contains("{"), "with someone, it's about them")
	var wk: Dictionary = PingGame.threads().filter(func(x): return x["id"] == "weekends")[0]
	var pgy := PingGame.new()
	PingGame.ai_on = false
	pgy.setup(wk)
	add_child(pgy)
	pgy.round_i = 1
	pgy._busy = false
	var ym := GameState.mood
	var yd := GameState.next_day_debt
	pgy._choose("fold")
	check(GameState.mood > ym and GameState.next_day_debt > yd and GameState.crush_heat() == 3, "a yes for the wrong reason: good now, owed tomorrow")
	pgy.free()
	var pby := PostboxGame.new()
	pby.setup(PostboxGame.mails().filter(func(x): return x["id"] == "saturday_kickoff")[0])
	add_child(pby)
	check(pby._thought != null and pby._yes != null, "the kick-off mail: her thought on the empty page, and the easy yes")
	pby._on_yes()
	check(pby._sent and GameState.crush_heat() == 4, "sent")
	pby.free()
	var hc := GameState.clock_min
	check(GameState.hunt(0.0)["hit"] and GameState.clock_min >= hc + 10.0 and GameState.crush_heat() == 5, "the long way round: there")
	check(not GameState.hunt(0.99)["hit"] and not GameState.hunt(0.99).is_empty() and GameState.hunt().is_empty(), "or not; three times a day at most")
	check(GameState.day_glimmer() != "", "a small thing arrives by itself")
	GameState.reset_run()
	GameState.start_crush("Jonas Beck", "thanks")
	GameState.day = 11
	check(not GameState.hunt(0.0)["hit"] and GameState.day_glimmer() == "", "Jonas has left; the chair hasn't")
	GameState.reset_run()

	print("== the audience (M1-45)")
	for who in GameState.crush_data()["people"]:
		GameState.crush = {}
		GameState.crushes_over.clear()
		GameState.start_crush(who, "perfect")
		var ids := GameState.hobby_seed_ids()
		check(ids.size() == 1 and GameState.hobby_mirrors(ids[0]) and GameState.hobby_seed_titles(ids[0]).size() >= 3
			and not GameState.hobby_seeded_line(ids[0]).contains("{"), "%s plants %s" % [who, ids[0]])
	GameState.crush = {}
	GameState.crushes_over.clear()
	GameState.start_crush("Teo Marchetti", "there you go")
	GameState.start_hobby("music")
	check(GameState.hobby["for"] == "Teo Marchetti", "picked up while a crush runs: it's for them")
	GameState.hobby["small_days"] = 2
	GameState.hobby["done_day"] = GameState.day
	GameState.crush["fed_day"] = GameState.day
	GameState.end_day_and_sleep()
	check(not GameState.hobby["hers"] and int(GameState.hobby["small_days"]) == 0, "for someone: it can't become hers")
	GameState.hobby["stage"] = 2
	GameState.hobby["gear"] = true
	GameState.set_mood(50.0)
	var aud_n := GameState.pile.size()
	GameState.hobby_session(true)
	check(GameState.pile.size() == aud_n + 1 and GameState.prop_state(int(GameState.pile_prop[-1])) == "waiting", "past the line it makes something to show them")
	var deep_uid := int(GameState.pile_prop[-1])
	GameState.hobby_news.clear()
	GameState._end_crush()
	check(GameState.hobby_was_for() == "Teo Marchetti" and GameState.hobby_news.size() == 1 and GameState.prop_state(deep_uid) == "gone", "they're over: the hobby lost its audience")
	GameState.hobby["stage"] = 1
	for i in 3:
		GameState.hobby["done_day"] = 0
		check(not GameState.hobby_session(false).contains("{"), "a little, day %d" % (i + 1))
		GameState.end_day_and_sleep()
	check(GameState.hobby["hers"] and GameState.hobby_was_for() == "" and GameState.prop_state(deep_uid) == "mine" and GameState.prop_tag_at(GameState.pile.size() - 1) == "", "kept small three days after: it's hers, and its things stop weighing")
	GameState.start_crush("Ruth Adeyemi", "perfect")
	check(GameState.hobby["for"] == "", "what's hers stays hers")
	GameState.crush = {}
	GameState.hobby = {}
	GameState.start_hobby("reading")
	GameState.hobby_news.clear()
	GameState.start_crush("Dana Okafor", "perfect")
	check(GameState.hobby["for"] == "Dana Okafor" and GameState.hobby_news.size() == 1, "a hobby she already had finds an audience")
	GameState._end_crush()
	GameState.start_crush("Mara Lind", "perfect")
	check(GameState.hobby["for"] == "Mara Lind" and GameState.hobby_was_for() == "" and not GameState.hobby_news[-1].contains("{"), "and then the next one")
	GameState._end_crush()
	GameState.end_day_and_sleep()
	check(not GameState.hobby.is_empty(), "one day alone: still there")
	GameState.end_day_and_sleep()
	check(GameState.hobby.is_empty() and GameState.hobbies_dropped.has("reading"), "two days alone: it was for them")
	GameState.crushes_over.clear()
	GameState.day = hdsave
	GameState.start_day()
	GameState.hobby_cool = 0
	GameState.hobbies_dropped.clear()
	GameState.hobby_news.clear()
	GameState.crush_news.clear()
	GameState.pile.clear()
	GameState.pile_prop.clear()
	GameState.props.clear()

	print("== crushes")
	GameState.crush = {}
	GameState.crushes_over.clear()
	check(GameState.kind_word("legend. sending you his notes now") == "legend" and GameState.kind_word("let's not do this in chat. 1:1 at 4?") == "", "kind words, whole words only")
	check(GameState.kind_word("thanks, you're the best") == "you're the best", "the longest kind word wins")
	check(GameState.notice_reply("#q3-rollout", "Sabine: thx") == "", "a channel isn't a person")
	seed(3)
	var seeded := false
	for i in 20:
		if GameState.notice_reply("Mara Lind", "amazing, thank you!!") == "seed":
			seeded = true
			break
	check(seeded, "a kind word from a person can stick")
	var cm0 := GameState.mood
	check(GameState.start_crush("Mara Lind", "amazing") and GameState.crush_heat() == 2 and GameState.mood > cm0, "read it again: it's a thing now")
	check(GameState.notice_reply("Jonas Beck", "thanks!!") == "", "one at a time")
	var cm1 := GameState.mood
	check(GameState.notice_reply("Mara Lind", "yay thank you!") == "fed" and GameState.crush_heat() == 3 and GameState.mood > cm1, "their kind word feeds it")
	var cm2 := GameState.mood
	check(GameState.notice_reply("Mara Lind", "ok! noted :)") == "cold" and GameState.mood < cm2, "anything else stings")
	var pg := PingGame.new()
	pg.setup(PingGame.threads()[3] if PingGame.threads().size() > 3 else PingGame.threads()[0])
	add_child(pg)
	check(pg.crush_moment("Mara Lind", "perfect, thank you!", Vector2(10, 10)) == "fed", "the moment shows in a window")
	pg.free()
	var cn := ConnectinnGame.new()
	add_child(cn)
	var lclk := GameState.clock_min
	var lh := GameState.crush_heat()
	check(cn.view_profile() != "" and GameState.clock_min >= lclk + 15.0 and GameState.crush_heat() == lh + 1, "private mode: 15 minutes, more heat")
	cn.free()
	var toxic_i := 0
	var fts: Array = GameState.crush_data()["forum"]["threads"]
	for i in fts.size():
		if fts[i]["replies"][0]["k"] == "toxic":
			toxic_i = i
			break
	GameState.forum_open(toxic_i)
	var dbt := GameState.doubt
	var rep := GameState.forum_read_more()
	check(rep.get("k", "") == "toxic" and GameState.doubt == dbt + 1, "a toxic board makes her doubt herself")
	for i in fts[toxic_i]["replies"].size() - 1:
		GameState.forum_read_more()
	check(GameState.forum_read_more().is_empty(), "the thread runs out; no answer")
	var sl := StayLate.new()
	add_child(sl)
	var deb := GameState.next_day_debt
	check(sl.choose(true) != "" and GameState.next_day_debt >= deb + 3.0, "staying late costs tomorrow")
	sl.free()
	var cdsave := GameState.day
	GameState.crush["heat"] = 6
	GameState._crush_night(0.1)
	check(GameState.crush.is_empty() and GameState.crushes_over.has("Mara Lind") and GameState.crush_news.size() == 2, "reality ends it; nothing happens")
	check(GameState.notice_reply("Mara Lind", "perfect, thank you!") == "", "and it doesn't come back")
	GameState.start_crush("Jonas Beck", "thanks")
	GameState.crush["heat"] = 1
	GameState.crush["fed_day"] = GameState.day - 3
	GameState._crush_night(0.9)
	check(GameState.crush.is_empty() and GameState.crush_news.size() == 4, "unfed, it fades")
	GameState.crush_news.clear()
	GameState.crushes_over.clear()
	GameState.day = cdsave

	print("== connectinn")
	var ops := ConnectinnGame.openings(GameState.day)
	check(ops.size() == 3 and ConnectinnGame.openings(GameState.day) == ops, "three openings a day, the same all day")
	var rg := ConnectinnGame.new()
	add_child(rg)
	GameState.set_mood(60.0)
	var napps := GameState.applications.size()
	var clk2 := GameState.clock_min
	check(rg.apply(ops[0], "own") and GameState.clock_min >= clk2 + 25.0, "her own words take 25 minutes")
	check(not rg.apply(ops[0], "easy"), "one application per opening")
	check(rg.apply(ops[1], "easy") and GameState.applications.size() == napps + 2, "easy apply is sent too")
	GameState.set_mood(8.0)
	check(not rg.apply(ops[2], "own"), "at the bottom her own words won't come")
	GameState.set_mood(60.0)
	var own_app: Dictionary = GameState.applications[napps]
	for a in GameState.applications:
		a["due"] = GameState.day
	GameState.resolve_jobs(GameState.APPLY_ODDS["own"] * 0.5)
	check(own_app["status"] == "interview" and GameState.applications[napps + 1]["status"] == "rejected", "own words get the interview, easy apply the no")
	check(GameState.job_news.size() >= 2, "answers wait as morning news")
	rg.start_interview(own_app)
	rg.answer(true)
	rg.answer(false)
	check(own_app["status"] == "waiting" and int(own_app["score"]) == 1, "interview: two questions, one in her own words")
	own_app["due"] = GameState.day
	GameState.resolve_jobs(GameState.OFFER_ODDS[1] * 0.5)
	check(own_app["status"] == "offer", "one honest answer: an offer is likely")
	rg.free()
	GameState.applications.clear()
	GameState.job_news.clear()

	print("== day end")
	GameState.set_mood(60.0)
	GameState.crushes_over.clear()
	GameState.start_crush("Hendrik Vos", "legend")
	GameState.crush["heat"] = 4
	GameState.clock_min = GameState.DAY_END_MIN
	check(await wait_state(S.MINIGAME) and main._window is StayLate, "18:00 with a crush running hot: they're still online")
	main._window.choose(false)
	main._window.finish()
	await wait(0.2)
	check(await wait_state(S.MINIGAME) and main._window is RepackGame, "then the room, either way")
	GameState.crush = {}
	main._window.finish()
	check(await wait_state(S.DAY_SUMMARY), "evening room -> DAY_SUMMARY")
	var summary: DaySummary = null
	for c in main.monitor.windows.get_children():
		if c is DaySummary:
			summary = c
	check(summary != null, "summary card shown")
	summary.log_off.emit()
	check(await wait_state(S.DESKTOP_IDLE) and GameState.day == 2, "log off -> day 2 on the desktop")

	print("== collapse")
	GameState.set_mood(0.0)
	check(await wait_state(S.COLLAPSE_ENDING), "mood 0 -> COLLAPSE_ENDING")
	await wait(3.6)
	var ending: CollapseEnding = null
	for c in main.get_children():
		if c is Control and c.get_child_count() > 0 and c.get_child(0) is CollapseEnding:
			ending = c.get_child(0)
	check(ending != null, "ending card shown")
	check(main._collapse_t > 0.99, "mood frame drowned in rot-black")
	var card := Rect2(Monitor.POS + Monitor.SCREEN.position + CollapseEnding.CARD.position, CollapseEnding.CARD.size)
	var hidden := 0
	for n in main.pile.stack + main.pile.items:
		if Rect2(n.global_position, n.size).intersects(card):
			hidden += 1
	check(hidden == 0, "toppled pile lands around the ending card, none under it (%d under)" % hidden)
	var shown := ""
	for l in ending.find_children("*", "Label", true, false):
		if (l as Label).text == str(main.pile.total()):
			shown = l.text
	check(shown != "", "ending counts everything on the pile (%d)" % main.pile.total())
	ending.restart.emit()
	check(await wait_state(S.DESKTOP_IDLE), "start over -> DESKTOP_IDLE")
	check(GameState.day == 1 and GameState.pile.is_empty() and main.pile.items.is_empty(), "run reset")

	await _agent()

	print("== new job")
	main._on_app("connectinn")
	check(await wait_state(S.MINIGAME) and main._window is ConnectinnGame, "the ladder in the dock opens Connectinn")
	var offer := GameState.apply_job(ConnectinnGame.openings(1)[0], "own")
	offer["status"] = "offer"
	main._window.accept(offer)
	check(await wait_state(S.NEW_JOB), "accepting an offer -> NEW_JOB")
	await wait(0.8)
	var nj: NewJobEnding = null
	for c in main.monitor.windows.get_children():
		if c is NewJobEnding:
			nj = c
	check(nj != null, "new job card shown")
	GameState.set_mood(0.0)
	await wait(0.3)
	check(GameState.state == S.NEW_JOB, "the new job ending doesn't collapse")
	nj.restart.emit()
	check(await wait_state(S.DESKTOP_IDLE) and GameState.applications.is_empty(), "start over from the new job")

	_text_vault()
	_stage()
	_reveal()
	await _meetings()
	await _daydreams()

	print("\n%d checks, %d failed" % [checks, failures.size()])
	for f in failures:
		print("  - ", f)
	get_tree().quit(1 if failures.size() > 0 else 0)


## Pixel lock (M1-10): source patterns that would put smooth / sub-pixel rendering on screen.
func _smooth_rendering() -> Array:
	var bad := []
	var rx := RegEx.create_from_string("anti_aliasing = true|TEXTURE_FILTER_LINEAR|GradientTexture|shadow_size|FONT_ANTIALIASING_(GRAY|LCD)|filter_linear|draw_(line|polyline|arc|circle)\\(.*true\\)\\s*$")
	for d in ["res://scripts", "res://scripts/ui", "res://scripts/minigames", "res://scripts/autoload", "res://shaders"]:
		for f in DirAccess.get_files_at(d):
			if not (f.ends_with(".gd") or f.ends_with(".gdshader")):
				continue
			var lines := FileAccess.get_file_as_string(d + "/" + f).split("\n")
			for i in lines.size():
				if lines[i].strip_edges().begins_with("#") or lines[i].strip_edges().begins_with("//"):
					continue
				if rx.search(lines[i]):
					bad.append("%s:%d" % [f, i + 1])
	return bad


## Characters used by game text that the bitmap fonts lack (they would render as hex boxes).
func _missing_glyphs() -> Array:
	var files: Array[String] = []
	for d in ["res://data", "res://scripts/ui", "res://scripts/minigames", "res://scripts"]:
		for f in DirAccess.get_files_at(d):
			if f.ends_with(".json") or f.ends_with(".gd"):
				files.append(d + "/" + f)
	var missing := {}
	for f in files:
		var txt := FileAccess.get_file_as_string(f)
		for i in txt.length():
			var c := txt.unicode_at(i)
			if c < 32 or c == 9:
				continue
			for font in [Assets.font_body, Assets.font_bold]:
				if not font.has_char(c):
					missing[String.chr(c)] = true
	return missing.keys()


## Drops 40 items on a fresh heap, paints every opaque pixel of the base, the stack and the
## items into one grid, and checks each item's lowest pixels sit on something within 2 px.
func _nothing_floats(run: int) -> bool:
	var p := Pile.new()
	p.size = Vector2(160, 334)
	add_child(p)
	var ids := ["pile_tab", "pile_mail", "pile_notif", "pile_shard", "pile_bag", "pile_plush", "pile_perfume", "pile_gift", "pile_book", "pile_decor"]
	var pick := RandomNumberGenerator.new()
	pick.seed = 77 + run
	for i in 40:
		p.add_item(ids[i % ids.size()] if run == 0 else ids[pick.randi() % ids.size()], false)
	var W := 160
	var H := 334
	var grid := PackedByteArray()
	grid.resize(W * H)
	var mask := func(n: Control) -> Array:   # [x, y] of every opaque pixel, in heap coords
		var out := []
		var img: Image = n.texture.get_image() if n is TextureRect else null
		if img != null and img.is_compressed():
			img.decompress()
		for y in int(n.size.y):
			for x in int(n.size.x):
				var sx: int = int(n.size.x) - 1 - x if (n is TextureRect and n.flip_h) else x
				if img == null or img.get_pixel(sx, y).a > 0.5:
					out.append(Vector2i(int(n.position.x) + x, int(n.position.y) + y))
		return out
	for px in mask.call(p._base):
		if px.y >= 0 and px.y < H:
			grid[px.y * W + px.x] = 1
	var ok := true
	for n in p._layer.get_children():
		var m: Array = mask.call(n)
		var low := {}
		for px in m:
			low[px.x] = maxi(low.get(px.x, -1), px.y)
		var held := 0
		for gx in low:
			var y: int = low[gx] + 1
			if gx < 0 or gx >= W:
				continue
			if y >= H or (y >= 0 and grid[y * W + gx] != 0):
				held += 1
		if n is TextureRect and held < 2:
			ok = false
			print("  run %d floating: %s at %s (%d columns touch)" % [run, n.texture.resource_path.get_file(), n.position, held])
		if n.position.y < 0:
			ok = false
			print("  above the screen: %s at %s" % [n, n.position])
		for px in m:
			if px.y >= 0 and px.y < H and px.x >= 0 and px.x < W:
				grid[px.y * W + px.x] = 1
	p.queue_free()
	return ok


## The text vault (M1-38): no repeats, a week with a story, a crush that escalates.
## The stage (M1-41): props on the heap remember who they were for.
func _stage() -> void:
	GameState.reset_run()
	GameState.set_balance(2000.0)
	GameState.buy("pile_gift", 10.0)
	check(GameState.props.is_empty() and GameState.prop_tag_at(0) == "", "no crush, no prop: just stuff")
	GameState.start_crush("Teo Marchetti", "there you go")
	GameState.buy("pile_gift", 24.99, GameState.BUY_LIFT, "cart_boxes")
	var uid := int(GameState.pile_prop[1])
	var p: Dictionary = GameState.props.get(uid, {})
	check(uid > 0 and p.get("for", "") == "Teo Marchetti" and p.get("name", "") == "the box for my boxes",
		"bought while a crush runs: a prop, with who it was for")
	check(String(p.get("promise", "")).contains("Teo") and not String(p.get("promise", "")).contains("{"), "its promise names them, filled in")
	check(GameState.prop_tag_at(1) == "on", "an accent tag while the show is on")
	for o in GameState.owned:
		o["uses"] = 0
	check(GameState.clutter() == 1, "a prop still waiting for its day isn't clutter")
	var m0 := GameState.mood
	GameState.crush_news.clear()
	GameState._props_morning(0.0)
	check(GameState.mood > m0 and GameState.crush_news.size() == 1 and not String(GameState.crush_news[0]).contains("{"),
		"mornings: a waiting prop lifts a little and has a thought")
	GameState._end_crush()
	check(GameState.prop_state(uid) == "gone" and GameState.prop_tag_at(1) == "off", "the crush ends: the prop is for someone gone")
	check(GameState.props_in("gone") == 1 and GameState.clutter() == 2, "and it weighs again")
	var card := GameState.prop_card(uid)
	var door := GameState.prop_backstage(uid, "door")
	check(card.contains("Teo") and door.contains("box for my boxes") and not door.contains("{"), "repack knows its story")
	GameState.take_from_pile("pile_gift")
	check(GameState.props.has(uid) and GameState.pile.size() == 1, "taking stuff off the heap leaves the prop")
	GameState.take_from_pile("pile_gift", uid)
	check(GameState.pile.is_empty() and GameState.pile_prop.is_empty() and GameState.props.is_empty(), "letting go of the prop takes it off")
	for t in ["on", "off"]:
		check(Assets.entries.has("prop_tag_" + t), "tag sprite prop_tag_%s in the manifest" % t)
	GameState.reset_run()


## The reveal (M1-42): a prop's day comes; nothing, a crumb or a blow.
func _reveal() -> void:
	GameState.reset_run()
	GameState.set_balance(2000.0)
	GameState.start_crush("Teo Marchetti", "there you go")
	GameState.crush["heat"] = 3
	GameState.buy("pile_perfume", 30.0)
	var u := int(GameState.pile_prop[0])
	var rd := int(GameState.props[u]["reveal_day"])
	check(rd >= GameState.day + GameState.REVEAL_DAYS[0] and rd <= GameState.day + GameState.REVEAL_DAYS[1], "a promise comes due a few days on")
	GameState._props_reveal(0.99)
	check(GameState.reveal_news.is_empty() and GameState.prop_state(u) == "waiting", "not before its day")
	GameState.day = rd
	var m0 := GameState.mood
	GameState._props_reveal(0.99)
	check(GameState.prop_state(u) == "shown" and GameState.mood < m0 and GameState.prop_tag_at(0) == "shown", "nothing: it had its day, it stings, its tag turns")
	var n: Dictionary = GameState.reveal_news[0] if not GameState.reveal_news.is_empty() else {}
	check(n.get("outcome", "") == "nothing" and not String(n.get("line", "{")).contains("{") and n.get("who", "") == "Teo", "the morning hears about it, from them")
	check(GameState.props_in("shown") == 1, "and it weighs")
	GameState.buy("pile_gift", 20.0, GameState.BUY_LIFT, "cart_boxes")
	var u2 := int(GameState.pile_prop[1])
	var h0 := GameState.crush_heat()
	m0 = GameState.mood
	check(GameState.reveal(u2, 0.0) == "crumb", "a low roll is a crumb")
	check(GameState.crush_heat() == h0 + 2 and GameState.mood > m0, "a crumb: a rush, and hotter")
	check(GameState.pile.size() == 3 and GameState.prop_state(int(GameState.pile_prop[2])) == "keepsake"
		and String(GameState.props[int(GameState.pile_prop[2])]["name"]).contains("Teo"), "it leaves a keepsake of them on the heap")
	for o in GameState.owned:
		o["uses"] = 0
	check(GameState.clutter() == 1, "luck isn't clutter; a show nobody saw is")
	GameState.buy("pile_bag", 20.0)
	var u3 := int(GameState.pile_prop[3])
	GameState.crush["heat"] = 8
	var odds := GameState.reveal_odds()
	check(odds["blow"] > GameState.REVEAL_BLOW, "hotter, the more there is to crack")
	var dbt := GameState.doubt
	check(GameState.reveal(u3, odds["crumb"] + 0.001) == "blow" and GameState.doubt == dbt + 1 and GameState.crush_heat() == 5, "a blow: doubt, and it cools")
	var counts := {}
	for k in ["nothing", "crumb", "blow"]:
		var pools: Dictionary = GameState.props_data()["reveal"][k]
		var ok := true
		for kind in ["pile_perfume", "pile_gift", "pile_decor", "pile_book", "pile_bag", "boxes", "reading", "style", "fitness", "music", "organizing", "trading"]:
			ok = ok and pools.has(kind)
		counts[k] = ok
	check(counts.values().all(func(v): return v), "every prop kind has its own reveals")
	for k in ["prop_tag_shown", "pile_lid", "pile_postit"]:
		check(Assets.entries.has(k) and Assets.entries.has(k + "_lg") or k == "prop_tag_shown" and Assets.entries.has(k), "sprite %s" % k)
	GameState.reset_run()


## Meetings (M1-43): one to three a day; drifting through the key slide costs her later.
func _meetings() -> void:
	GameState.reset_run()
	var counts_ok := true
	var arcs := {}
	for d in range(1, 15):
		GameState.day = d
		var ms := GameState.meetings_today()
		counts_ok = counts_ok and ms.size() >= 1 and ms.size() <= 3 and ms[0]["id"] == "standup"
		for m in ms:
			if m.get("arc", false):
				arcs[m["id"]] = true
				GameState.meeting_done(m, false)
		GameState.as_discussed.clear()
	check(counts_ok, "one to three meetings a day, stand-up first")
	check(arcs.size() >= 7, "the week's story meetings all come round (%d)" % arcs.size())
	GameState.reset_run()
	GameState.start_crush("Lotte Smit", "you're a star")
	var su := GameState.standup()
	check(su["cast"].has("Lotte Smit") and su["slides"].size() == 4 and String(su["discussed"]["line"]) != "", "the stand-up: their update, and an ask at the end")
	var ms1 := GameState.meetings_today()
	check(ms1.all(func(m): return (m["cast"] as Array).has("Lotte Smit")), "they're in every meeting")
	var mg := MeetingGame.new()
	mg.setup(ms1[0])
	add_child(mg)
	await get_tree().process_frame
	check(mg._mode_btns.has("watch"), "with them in it, she can watch their tile")
	mg.set_mode("drift")
	var m0 := GameState.mood
	var c0 := GameState.clock_min
	while not mg._over:
		mg._end_slide()
		mg._next_slide()
	check(mg.missed and GameState.mood > m0, "drifting through it: a lift, and she missed the ask")
	check(GameState.as_discussed.size() == 1 and GameState.clock_min > c0, "the clock moved on; something waits to land")
	var debt0 := GameState.next_day_debt
	var p0 := GameState.pile.size()
	var d := GameState.land_discussed()
	check(String(d.get("line", "")).begins_with("as discussed") and GameState.next_day_debt > debt0 and GameState.pile.size() == p0 + 1,
		"'as discussed': it costs tomorrow, and lands on the heap")
	mg.queue_free()
	var mg2 := MeetingGame.new()
	mg2.setup(GameState.standup())
	add_child(mg2)
	await get_tree().process_frame
	while not mg2._over:
		mg2._end_slide()
		mg2._next_slide()
	check(not mg2.missed and GameState.as_discussed.is_empty(), "listening, she catches it")
	mg2.queue_free()
	var line := GameState.meeting_drift_line()
	check(line != "" and not line.contains("{"), "her head has somewhere to go")
	var cue := GameState.meeting_cue_line("Hendrik Vos")
	check(cue != "" and not cue.contains("{"), "her name, coming back to her")
	var doubt0 := GameState.doubt
	for i in GameState.MEET_DOUBT_EVERY:
		GameState.as_discussed.append({"from": "Hendrik Vos", "line": "as discussed —", "debt": 1, "mood": 1})
		GameState.land_discussed()
	check(GameState.doubt > doubt0, "enough missed asks, and she starts to doubt herself")
	for k in ["meet_mute", "meet_chart_up", "meet_arrows"]:
		check(Assets.entries.has(k), "sprite %s" % k)
	GameState.reset_run()


## Daydreams (M1-44): eight, in order, one a meeting, and every word fits whoever is in it.
## The company phone (M3-04): folds over and back with her tabs, and nothing hangs out of any window.
func _phone() -> void:
	print("== phone")
	check(main.wants_phone(Vector2(1170, 1992)) and not main.wants_phone(Vector2(1024, 768)), "tall windows get the phone, the rest the monitor")
	var titles: Array = main.monitor.browser.tabs.map(func(t): return t.title)
	var front: String = main.monitor.browser.active.kind
	main._swap(true)
	await get_tree().process_frame
	var b: Browser = main.monitor.browser
	check(Monitor.phone and b.size == Vector2(280, 356) and b.tabs.map(func(t): return t.title) == titles and b.active.kind == front, "the phone keeps her tabs, the same one in front")
	check(main.pile.get_index() < main.monitor.get_index() and main.plant.get_index() < main.monitor.get_index() and main.monitor.get_index() < main.frame.get_index(), "the heap stands behind the phone, the mood frame over it")
	GameState.start_crush("Teo Marchetti", "there you go")
	GameState.start_hobby(GameState.hobby_open_ids()[0])
	GameState.add_to_pile("pile_book")
	GameState.list_item("pile_book", "a book", 2)
	var out := []
	var fit_w := func(w: Control, name: String):
		main.monitor.windows.add_child(w)
		for i in 3:
			await get_tree().process_frame
		_hangs_out(w, Rect2(w.global_position, Monitor.WIN.size), name, out)
		w.queue_free()
	var ping := PingGame.new()
	ping.setup(PingGame.threads()[0])
	await fit_w.call(ping, "ping")
	var mail := PostboxGame.new()
	mail.setup(PostboxGame.mails()[0])
	await fit_w.call(mail, "postbox")
	for bu in SecondlyGame.buyers():
		var sg := SecondlyGame.new()
		sg.setup({"buyer": bu, "listing": GameState.listings[0]})
		await fit_w.call(sg, "secondly")
	var meet := MeetingGame.new()
	meet.setup(GameState.standup())
	await fit_w.call(meet, "meeting")
	await fit_w.call(AgentGame.new(), "yesly, not hired")
	GameState.agent_hire()
	for c in [AgentGame, RepackGame, BreakGame, ProjectsGame, ConnectinnGame, StayLate]:
		await fit_w.call(c.new(), c.get_global_name())
	var tut := Tutorial.new()
	main.monitor.windows.add_child(tut)
	for p in 4:
		await get_tree().process_frame
		await get_tree().process_frame
		_hangs_out(tut, Rect2(tut.global_position, Monitor.WIN.size), "tutorial %d" % (p + 1), out)
		if p < 3:
			tut.next_page()
	tut.queue_free()
	var ds := DaySummary.new()
	ds.show_for(1, GameState.stats, 50.0, 3, 2, 1.0)
	await fit_w.call(ds, "summary")
	check(out.is_empty(), "nothing hangs out of a window on the phone: %s" % [out.slice(0, 8)])
	var long := []
	for d in GameState.dream_data().get("dreams", []):
		for s in [d.get("open", ""), d.get("turn", ""), d.get("end", "")] + (d["a"] + d["b"]).map(func(o): return o["out"]):
			if Monitor.wrap_count(GameState.fill(String(s)), 252.0) > 3:
				long.append(s)
		for o in d["a"] + d["b"]:
			if UI.text_width(String(o["t"])) > 84.0:
				long.append(o["t"])
	check(long.is_empty(), "daydreams fit three lines on the phone: %s" % [long.slice(0, 3)])
	main._swap(false)
	await get_tree().process_frame
	check(not Monitor.phone and main.monitor.browser.tabs.size() == titles.size() and main.pile.position == Vector2(480, 0), "and back to the monitor, heap and all")
	GameState.reset_run()
	GameState.set_mood(80.0)


## Yesly (M1-49): it is paid for, it says yes, it gets her jobs, and the free time ends in one of three ways.
func _agent() -> void:
	print("== the agent")
	main._start_run()
	await get_tree().process_frame
	GameState.debug_freeze_mood = true
	var d := GameState.agent_data()
	var money := GameState.balance
	check(GameState.agent_hire() and GameState.agent_on() and is_equal_approx(GameState.balance, money - float(d["price"])), "hiring Yesly costs its week")
	check(not GameState.agent_hire(), "it can't be hired twice")
	main._pending = {}
	main._raise_notification(G.PING)
	main._raise_notification(G.POSTBOX)
	main._raise_meeting({"title": "standup"})
	check(main._pending.is_empty() and int(GameState.agent["yes"]) == 3, "messages, mail and meetings never reach her")
	check(GameState.pile.count("pile_mail") == 1, "every third yes lands on the heap")
	check(GameState.agent_spend("live") == "", "nobody to look for without a crush")
	var before := GameState.clock_min
	var line := GameState.agent_spend("film")
	check(line == d["film"][0] and GameState.agent_followers() == int(d["followers"][0]) and GameState.clock_min > before, "filming is read in order, gathers people, takes time")
	GameState.agent_spend("things")
	GameState.agent_spend("film")
	check(GameState.agent_spend("film") == "", "three times a day, then that was the free time")
	GameState.applications.clear()
	GameState.applications.append({"job": {"title": "x", "company": "Test & Sons"}, "status": "offer", "due": 0, "style": "own", "score": 2, "day": 1})
	GameState.set_balance(5000.0)
	for i in 8:
		GameState.end_day_and_sleep()
	check(GameState.agent["companies"].has("Test & Sons") and GameState.agent["companies"].size() >= 3, "it takes her offers and finds more: %s" % [GameState.agent["companies"]])
	check(int(GameState.agent["bill"]) > GameState.day, "it renews itself")
	check(GameState.agent_ending() == "", "free time alone ends nothing")
	GameState.start_crush("Teo Marchetti", "there you go")
	var long := []
	for k in ["ping", "mail", "meet", "applied", "company", "things", "live", "film"]:
		for l in d[k]:
			if Monitor.wrap_count(GameState.fill(l), 248.0) > 3:
				long.append(l)
	check(long.is_empty(), "every line fits its box, also on the phone: %s" % [long])
	for how in ["things", "live", "film"]:
		GameState.agent["free"] = {"things": 0, "live": 0, "film": 0}
		GameState.agent["free"][how] = GameState.AGENT_END_AT
		check(GameState.agent_ending() == how, "nine times into '%s' is an ending" % how)
		var e := AgentEnding.new()
		e.show_for(how, 9, 40)
		main.monitor.windows.add_child(e)
		await get_tree().process_frame
		var out := []
		_hangs_out(e, Rect2(e.global_position, e.size), how, out)
		check(out.is_empty(), "the ending stays on the screen: %s" % [out])
		e.queue_free()
	GameState.agent_cancel()
	check(GameState.agent_on(), "the first cancel, it answers for her")
	GameState.agent_cancel()
	check(not GameState.agent_on() and GameState.agent_ending() == "", "the second one works")
	GameState.debug_freeze_mood = false
	main._start_run()
	await get_tree().process_frame


func _hangs_out(n: Node, box: Rect2, name: String, out: Array) -> void:
	for c in n.get_children():
		if c is ScrollContainer or (c is Control and (c.clip_contents or not c.visible)):
			continue
		if c is Label or c is Button:
			var r: Rect2 = c.get_global_rect()
			if c is Label and c.max_lines_visible > 0:
				r.size.y = minf(r.size.y, 15.0 * c.max_lines_visible)
			if c.text != "" and not box.grow(1.0).encloses(r):
				out.append("%s: %s %s" % [name, c.text.left(24), r.position - box.position + r.size])
		_hangs_out(c, box, name, out)


func _daydreams() -> void:
	GameState.reset_run()
	var ds := GameState.dreams()
	var bad := []
	for n in GameState.crush_data()["people"]:
		GameState.crush = {"name": n, "word": "great", "heat": 10}
		for q in ds:
			for k in ["open", "turn", "end", "back", "flat", "again"]:
				bad.append_array(_dream_fit(String(q[k]).replace("{ex}", "Annelies"), n, q["id"] + "." + k))
			for o in q["a"] + q["b"]:
				bad.append_array(_dream_fit(String(o["out"]), n, q["id"] + "." + o["t"]))
				if UI.text_width(GameState.fill(String(o["t"]))) > 82.0:
					bad.append("label " + o["t"])
		for l in GameState.dream_data()["not_yet"] + GameState.dream_data()["cut"]:
			bad.append_array(_dream_fit(String(l), n, "line"))
	check(ds.size() == 8 and bad.is_empty(), "every dream fits its box, for everyone %s" % str(bad.slice(0, 6)))
	var pics := true
	for id in ds.map(func(q): return q["id"]) + ["none"]:
		for l in ["b0", "b1", "f0", "f1"]:
			pics = pics and Assets.entries.has("dream_%s_%s" % [id, l])
	check(pics, "every dream has its picture")
	GameState.reset_run()
	check(GameState.dream_view()["beat"] == "none", "with nobody in it, her head just goes somewhere")
	GameState.start_crush("Teo Marchetti", "there you go")
	var v := GameState.dream_view()
	check(v["id"] == "coffee" and v["beat"] == "a" and v["options"].size() == 3, "the first dream is the kitchen")
	v = GameState.dream_choose(1)
	check(v["beat"] == "b" and GameState.dream_view()["text"] == v["text"], "left halfway, it's still there")
	check(GameState.dream_cut_line() != "", "and the call can end in the middle of it")
	v = GameState.dream_choose(2)
	var m0 := GameState.mood
	var h0 := GameState.crush_heat()
	v = GameState.dream_finish()
	check(v["beat"] == "back" and GameState.mood > m0 and GameState.crush_heat() == h0 + 2, "finished: a lift, and the bold one runs hotter")
	check(GameState.dream_view()["beat"] == "flat", "one new dream a meeting; the old one is flat")
	m0 = GameState.mood
	GameState.meeting_slide("drift")
	check(GameState.mood == m0, "and does nothing for her")
	check(GameState.fill("{k_coffee}") == "the oat milk", "what she kept comes back later")
	GameState.meeting_done({}, false)
	GameState.crush["heat"] = 1
	check(GameState.dream_view()["beat"] == "flat", "the next one waits until she's further in")
	GameState._end_crush()
	GameState.start_crush("Mara Lind", "perfect")
	check(String(GameState.dream_view()["text"]).contains("Teo"), "someone new, the same kitchen, the cups moved")
	GameState.crush["heat"] = 10
	for i in 8:
		GameState.dream_used = false
		GameState.dream_view()
		GameState.dream_choose(0)
		GameState.dream_choose(0)
		GameState.dream_finish()
	GameState.dream_used = false
	check(int(GameState.crush["dreams"]) == 8 and GameState.dream_view()["beat"] == "flat", "after the Tuesday there is only the Tuesday")
	GameState.crush = {}
	GameState.start_crush("Lotte Smit", "perfect")
	GameState.dream_used = false
	var mg := MeetingGame.new()
	mg.setup(GameState.standup())
	add_child(mg)
	await get_tree().process_frame
	mg.set_mode("drift")
	check(mg._dream.visible and mg._dream._row.get_child_count() == 3, "in the meeting: the picture and three ways on")
	mg.queue_free()
	GameState.reset_run()


func _dream_fit(s: String, who: String, key: String) -> Array:
	var t := GameState.fill(s)
	if t.contains("{") or Monitor.wrap_count(t, (Daydream.PIC.x - 16.0)) > 3:
		return ["%s/%s" % [key, who]]
	return []


func _text_vault() -> void:
	GameState.reset_run()
	var pool := ["a", "b", "c", "d", "e"]
	var got := {}
	for i in pool.size():
		got[GameState.pick("test.pool", pool)] = true
	check(got.size() == pool.size(), "a pool gives every line once before any comes back")
	var ts := PingGame.threads()
	var first := GameState.next_story("ping", ts)
	check(first.get("arc", false) and int(first.get("day", 1)) == 1, "day 1 opens with the story")
	var seen := {first["id"]: true}
	var early := true
	for i in 6:
		var t := GameState.next_story("ping", ts)
		seen[t["id"]] = true
		early = early and int(t.get("day", 1)) <= 1 and int(t.get("until", 99)) >= 1
	check(early, "nothing comes before its day")
	check(ts.size() >= 30 and PostboxGame.mails().size() >= 18, "the office has a week of things to say")
	GameState.day = 10
	var t10 := GameState.next_story("ping", ts)
	check(t10["id"] != "portal_password" and int(t10.get("day", 1)) <= 10, "old news stays old")
	GameState.day = 3
	GameState.start_crush("Teo Marchetti", "there you go")
	GameState.crush["heat"] = 6
	var m := GameState.crush_moment_line()
	var rung6: Array = GameState.crush_data()["moments"]["6"]
	var from6 := false
	for l in rung6:
		from6 = from6 or GameState.fill(l) == m
	# the ends of things (M2-04): every pool is there, and every evening line fits on its row
	var ends := true
	for k in ["day_end.worse", "day_end.same", "day_end.lighter", "collapse", "new_job", "heap"]:
		ends = ends and GameState.line_of(k) != ""
	for k in GameState._lines["day_end"]:
		for l in GameState._lines["day_end"][k]:
			ends = ends and UI.text_width(l, Assets.BODY_SIZE) <= 410
	check(ends, "the evening, the collapse, the new job and the heap all have something to say, and it fits")
	var early_read := false
	for r in GameState.crush_person()["readings"]:
		early_read = early_read or (r is Array and int(r[1]) > 0)
	check(early_read, "a reading of a post waits for the post")
	for n in GameState.crush_data()["people"]:
		var last := 0
		for q in GameState.crush_data()["people"][n]["posts"]:
			if int(q[2]) < last:
				check(false, "%s's posts are in order" % n)
			last = int(q[2])
	check(m != "" and not m.contains("{") and from6, "at heat 6 the thoughts come from the third rung, filled in")
	var posts := GameState.crush_posts(3)
	check(posts.size() == 3 and int(posts[0][2]) <= 3 and int(posts[0][2]) >= int(posts[1][2]), "their posts up to today, newest first")
	GameState.crush["heat"] = 2
	GameState.forum = {"thread": 0, "shown": 0, "read": []}
	var fi := GameState.forum_pick()
	check(int(GameState.crush_data()["forum"]["threads"][fi]["heat"]) <= 2, "the forum starts mild")
	GameState.crush["heat"] = 8
	check(int(GameState.crush_data()["forum"]["threads"][GameState.forum_pick()]["heat"]) == 8, "and gets darker with her")
	GameState.crush = {}
	GameState.start_hobby("trading")
	var bal := GameState.balance
	GameState.hobby_session(true)
	check(is_equal_approx(GameState.balance, bal + 12.0) and GameState.hobby_muse() != "", "trading: a small win first, and a thought about it at night")
	GameState.hobby = {}
	GameState.hobbies_dropped.append("trading")
	GameState.start_hobby("organizing")
	GameState.hobby["stage"] = 1
	var pile_n := GameState.pile.size()
	GameState.hobby_session(true)
	check(GameState.pile.size() == pile_n + 1, "organizing: the system needs boxes, and the boxes go on the heap")
	for t in ts:
		for r in t["rounds"]:
			for k in ["in", "calm", "fold", "sharp", "ai"]:
				if not r.has(k):
					check(false, "ping thread %s has %s" % [t["id"], k])
	GameState.reset_run()
