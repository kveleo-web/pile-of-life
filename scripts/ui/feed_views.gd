class_name FeedViews
## Content shown in the browser for each escapist tab. Built from sprites, palette rects and text.

static var W := 444.0   # Monitor.set_phone() changes both
static var H := 222.0

# Each clip is a room from a life the player never lived (clip_scene_N, M1-18), with a caption
# that sells it: wealth and order, all of it effortless.
const CLIPS := [
	[0, "sunday reset in the new place"], [0, "how I styled my living room (no budget)"],
	[1, "6am, corner office, oat flat white"], [1, "day in my life as a creative director"],
	[2, "home gym tour: finally finished"], [2, "my 5am routine (I love it here)"],
	[3, "restocking the pantry, so satisfying"], [3, "meal prep for the week, all organic"],
	[4, "closet reorganisation, colour-coded"], [4, "what I'd wear to a gallery opening"],
	[5, "my reading year: 112 books"], [5, "a slow evening in, no phone"],
	[6, "my 9-step evening wind-down"], [6, "sunday bath, sea view, no notifications"],
	[0, "nobody lives here and it shows"], [0, "I own nine things (tour)"],
	[1, "my desk has a view of my other desk"], [1, "what I say instead of 'sorry'"],
	[2, "training for nothing, looking great"], [2, "we moved the sofa out for the rack"],
	[3, "decanting everything. even the salt"], [3, "a fridge you could show your ex"],
	[4, "one coat, eleven winters, no notes"], [4, "getting dressed as if someone's there"],
	[5, "I read this in one bath"], [5, "books by colour, regrets by date"],
	[6, "the candle costs more than the bath"], [6, "washing the day off (it was a tuesday)"],
	[7, "I left. they still email me."], [7, "nothing on my calendar but weather"],
	[7, "quit corporate. this is a tuesday."], [7, "remote work from the terrace again"],
]
# ReelTube's own videos (M1-26): [title, the clip room it is filmed in]
const REEL_UP_NEXT := [
	["how I plan my week (realistic)", 1], ["why does everything feel harder lately", 5],
	["8 hours of brown noise", 0], ["cozy cleaning motivation", 0], ["I quit my job. 1 year later", 7],
	["desk setup tour 2026", 1], ["a calm morning routine (no 5am)", 3], ["what I eat in a week", 3],
	["closet clear-out, 40 pieces gone", 4], ["evening reset, candles on", 6],
	["I said no for 30 days", 1], ["rain on an office window, 10 hours", 1], ["a house with no notifications", 0],
	["I followed my own advice (it was bad)", 5], ["what's in my bag: another bag", 4],
	["folding for people who can't sleep", 4], ["the last video before I delete this", 6],
	["cleaning a stranger's kitchen", 3], ["how to leave a party in 4 seconds", 7], ["he restored a chair. I cried", 2],
]
const HOBBY_ROOM := {"reading": 5, "style": 4, "fitness": 3, "music": 1, "organizing": 2, "trading": 1}   # a seed video's room (M1-35)
const SCENTS := [
	["Fig Leaf No. 3", 89], ["Paper & Smoke", 124], ["Clean Linen", 62], ["Iris, Late", 140],
	["Second Skin", 98], ["Rainroom", 76], ["Orange Peel Tea", 54], ["Velvet Hours", 165],
	["Salt Hair", 71], ["Quiet Office", 49],
]
# CartGrave's flash-deal carousel (M1-22): [thumbnail, pitch, price, what lands on the heap]
# ScentVault's winter edition (M1-22b): sold as never coming back, on every feed at once, and
# back on day 5 under a new name, in a new bottle, with almost no reviews.
# [name, price, reviews, bottle] -> on return [name, bottle]
const EDITION := [
	["Hex & Honey", 118, 2341, 1, "Honey Hex", 3],
	["Frost Altar", 104, 1876, 4, "Thaw Altar", 0],
	["Coven Smoke", 132, 3102, 0, "Hearth Smoke", 2],
	["Plum Ritual", 96, 1408, 2, "Plum Rite", 4],
	["Midnight Moss", 89, 987, 3, "Dawn Moss", 1],
]
const EDITION_LAST_DAY := 3
const EDITION_RETURN_DAY := 5
const TREND := {
	"live": ["%s is THE scent of this winter", "buying %s before it's gone forever", "my witchy winter scent wardrobe ft. %s", "%s: the hype is real"],
	"gone": ["RIP %s. never forget", "I'd pay double for %s now", "still not over losing %s"],
	"return": ["%s vs the original: NOT the same", "they brought %s back but changed it??", "the original %s had 3000 reviews. just saying"],
}
const TREND_REEL := {
	"live": ["%s review: worth the hype? (limited)", "every brand has a witchy winter scent now"],
	"gone": ["%s is gone. what to buy instead", "the winter edition sold out in 3 days"],
	"return": ["%s 2.0 vs the original: honest comparison", "is it a dupe of itself?"],
}


## "live" on days 1-3, "gone" on day 4, "return" from day 5.
static func edition_phase() -> String:
	if GameState.day <= EDITION_LAST_DAY:
		return "live"
	return "gone" if GameState.day < EDITION_RETURN_DAY else "return"


## Workday minutes until the edition ends, as "2 d 06:12" or "06:12".
static func edition_countdown() -> String:
	var span := GameState.DAY_END_MIN - GameState.DAY_START_MIN
	var m := maxi(0, int(GameState.DAY_END_MIN - GameState.clock_min))
	var d := EDITION_LAST_DAY - GameState.day
	return ("%d d %02d:%02d" % [d, m / 60, m % 60]) if d > 0 else ("%02d:%02d" % [m / 60, m % 60])


## A random edition scent as the feeds talk about it: [caption, bottle]. The feeds keep
## the original's name and bottle, even after the shop has renamed it.
static func trend_clip(rng: RandomNumberGenerator, reel := false) -> Array:
	if rng.randf() < 0.4:
		var it: String = IT_LINES[rng.randi() % IT_LINES.size()]
		return [it % IT_NAME, "scent_it_bottle"]
	var ph := edition_phase()
	var e: Array = EDITION[rng.randi() % EDITION.size()]
	var lines: Array = (TREND_REEL if reel else TREND)[ph]
	var line: String = lines[rng.randi() % lines.size()]
	var nm: String = e[4] if (ph == "return" and reel and line.begins_with("%s 2.0")) else e[0]
	return [line % nm if line.contains("%s") else line, "scent_bottle_%d" % e[3]]


## Card i of ScentVault: 0-4 the edition row, 5-9 the wishlist. [name, price, reviews, bottle]
static func scent(i: int) -> Array:
	if i < 5:
		var e: Array = EDITION[i]
		if edition_phase() == "return":
			return [e[4], roundi(e[1] * 1.12), 3 + (i * 7) % 17, e[5]]
		return [e[0], e[1], e[2], e[3]]
	return [SCENTS[i - 5][0], SCENTS[i - 5][1], 0, -1]


# The it bottle (M1-22b): every house sells something that smells the same, but only this
# bottle is on the feeds. Owning a dupe does not count.
const IT_CARD := 9
const IT_NAME := "Second Skin"
const IT_REVIEWS := 38211
const IT_LINES := ["everyone has %s and I get why", "%s dupes ranked: none come close",
	"POV: someone asks what you're wearing (it's %s)", "the %s bottle on my shelf, finally"]
const DEALS := [
	["scent_bottle_3", "a %s dupe" % "Second Skin", 21.00, "pile_perfume", "dupe"],
	["cart_boxes", "a box for your boxes", 24.99, "pile_gift"],
	["cart_lamp", "a lamp for the other desk", 39.00, "pile_decor"],
	["cart_planner", "a planner for the planner", 14.50, "pile_book"],
	["cart_bedding", "a second set, same sage", 79.00, "pile_gift"],
	["cart_headphones", "the newer ones", 229.00, "pile_gift"],
	["cart_footrest", "one for the sofa too", 27.99, "pile_gift"],
	["cart_boxes", "a box, for the look of it", 19.99, "pile_gift"],
	["cart_lamp", "light, but expensive", 64.00, "pile_decor"],
	["cart_planner", "2028. be early for once", 17.50, "pile_book"],
	["cart_headphones", "silence, refurbished", 119.00, "pile_gift"],
]
const CART := [
	["storage boxes, set of 6", 1, 34.99], ["linen bedding, sage", 1, 89.00],
	["desk lamp, warm dim", 1, 45.98], ["ergonomic footrest", 1, 29.99],
	["noise-cancelling headphones", 1, 199.00], ["planner 2027, undated", 2, 18.50],
]


static func build(kind: String, rng: RandomNumberGenerator) -> Control:
	match kind:
		"cliptok":
			return ClipTokView.new(rng)
		"reeltube":
			return ReelTubeView.new(rng)
		"scentvault":
			return ScentVaultView.new(rng)
		"cartgrave":
			return CartGraveView.new(rng)
		"threadbare":
			return ThreadbareView.new()
	return EmptyView.new()


## The browser a view lives in (view -> content -> browser), or null in tests.
static func browser_of(view: Node) -> Browser:
	var n := view.get_parent()
	while n and not (n is Browser):
		n = n.get_parent()
	return n as Browser


## The cart persists across views and days (M1-23); removing a line is always one click.
static func cart() -> Array:
	if not GameState.shop.has("cart"):
		GameState.shop["cart"] = range(CART.size())
	return GameState.shop["cart"]


static func cart_total(n: int = -1) -> float:
	var t := 0.0
	var c := cart()
	for k in (c.size() if n < 0 else mini(n, c.size())):
		t += CART[c[k]][1] * CART[c[k]][2]
	return t


class EmptyView extends Control:
	func _init() -> void:
		size = Vector2(FeedViews.W, FeedViews.H)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI.plate(self, Vector2(FeedViews.W / 2.0 - 90, 92), Vector2(180, 14))
		UI.text(self, "search or type an address", Vector2(FeedViews.W / 2.0 - 85, 92), "mauve")
		UI.text(self, "no tabs open.", Vector2(FeedViews.W / 2.0 - 36, 116), "mauve")


class ThreadbareView extends Control:
	## Threadbare (M1-36): an invented forum where her question about one kind word gets every
	## answer but the one she wants. Boards on the left, a thread on the right; more replies cost
	## five minutes each. Some feed the crush, some cool it, some make her doubt herself.
	var _main: Control
	var _x := 112.0            # where the thread starts

	func _init() -> void:
		size = Vector2(FeedViews.W, FeedViews.H)
		UI.rect(self, Vector2.ZERO, size, "dusk")
		FeedViews.shop_sign(self, "THREADBARE", "everyone has an opinion")
		_x = 8.0 if Monitor.phone else 112.0
		_main = Control.new()
		_main.position = Vector2(0, 20)
		add_child(_main)
		GameState.forum_fresh()   # M1-38: a thread she hasn't read, as dark as her heat
		_draw()

	func _draw() -> void:
		for c in _main.get_children():
			c.free()
		var data: Dictionary = GameState.crush_data().get("forum", {})
		var boards: Array = data.get("boards", [])
		var threads: Array = data.get("threads", [])
		var cur: Dictionary = GameState.forum_thread()
		# boards
		if not Monitor.phone:
			UI.text(_main, "BOARDS", Vector2(8, 2), "mauve", 0, true)
		for i in boards.size():
			var b: Dictionary = boards[i]
			var on: bool = cur.get("board", "") == b["id"]
			var y := 16.0 + i * 16.0
			var bx := 6.0
			if Monitor.phone:   # two columns on top of the thread
				bx = 6.0 + (i % 2) * 134.0
				y = 1.0 + (i / 2) * 15.0
			if on:
				UI.rect(_main, Vector2(bx, y + 1), Vector2(132 if Monitor.phone else 92, 13), "ink")
			var btn := UI.text(_main, b["name"], Vector2(bx + 3, y), "dusk" if on else ("alert_red" if b["toxic"] else "ink"))
			btn.mouse_filter = Control.MOUSE_FILTER_STOP
			btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			var bid: String = b["id"]
			btn.gui_input.connect(func(e: InputEvent):
				if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
					var idx := GameState.forum_pick(bid)
					if idx < 0:
						return   # nothing there for her yet
					Sfx.play("click")
					GameState.forum_open(idx)
					_draw())
		var top := 4.0 + ceilf(boards.size() / 2.0) * 15.0 if Monitor.phone else 0.0
		if Monitor.phone:
			UI.rect(_main, Vector2(0, top - 1), Vector2(FeedViews.W, 1), "ink")
		else:
			UI.rect(_main, Vector2(104, 0), Vector2(1, FeedViews.H - 24), "ink")
		# the thread
		var word := String(GameState.crush.get("word", "great"))
		var title := UI.text(_main, GameState.fill(String(cur.get("title", ""))).replace("{word}", word).replace("{role}", "coworker"), Vector2(_x, top), "ink", FeedViews.W - _x - 8.0, false, true)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		var shown := int(GameState.forum["shown"])
		var reps: Array = cur.get("replies", [])
		UI.text(_main, "%d replies · %d read" % [reps.size() * 37 + 12, shown], Vector2(_x, top + 30), "mauve")
		var y := top + 46.0
		var n := 3 if Monitor.phone else 2          # lines a reply gets
		var rh := 45.0 + (n - 2) * 15.0
		if Monitor.phone and FeedViews.W < 300.0:
			y -= 2.0
		# the last three she read, two lines each (M1-38); older ones scroll away
		var first := maxi(0, mini(shown, reps.size()) - (2 if Monitor.phone else 3))
		if first > 0:
			UI.text(_main, "%d earlier" % first, Vector2(FeedViews.W - 64, top + 30), "mauve")
		for i in range(first, mini(shown, reps.size())):
			var rep: Dictionary = reps[i]
			var bad: bool = rep["k"] == "toxic"
			UI.plate(_main, Vector2(_x - 2, y), Vector2(FeedViews.W - _x - 6, rh))
			UI.rect(_main, Vector2(_x - 1, y + 1), Vector2(3, rh - 2), "alert_red" if bad else "ink")
			UI.text(_main, "%s · %d pts" % [rep["u"], 3 + (i * 17) % 41], Vector2(_x + 6, y), "mauve")
			var t := UI.text(_main, GameState.fill(String(rep["t"])), Vector2(_x + 6, y + 12), "ink", FeedViews.W - _x - 20)
			t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			t.max_lines_visible = n
			y += rh + 2.0
		if shown < reps.size():
			FeedViews.tag_button(_main, "more replies · 5 min", Vector2(_x, y + 2), func():
				GameState.forum_read_more()
				Sfx.play("pickup", 0.9)
				_draw())
		else:
			UI.text(_main, "thread locked. no answer.", Vector2(_x, y + 2), "mauve")


class ClipTokView extends Control:
	## Three columns of vertical clips filling the whole view, each drifting upward at its own
	## speed, so the feed never stops moving and there is no empty side.
	var _cols: Array = []          # per column: Array[Control]
	var _rng: RandomNumberGenerator
	var _feed: Control
	var _recent: Array[int] = []   # rooms of the last few cards, so neighbours differ
	const TOP := 16.0
	var GAP := 6.0
	var COL_W := 140.0           # 3 * 140 + 4 * 6 = 444; on the phone 2 * 134 + 3 * 4
	var _n := 3
	const CARD_H := 108.0
	const SPEED := [8.0, 11.0, 9.5]
	const COMMENTS := ["goals honestly", "how do you afford this", "the lighting!!", "me in my next life",
		"this is so calming", "what's the rug from?", "I need this flat", "be honest: is this real",
		"who's filming though", "where do you keep the mess", "I paused to count the plants", "she never blinks",
		"I've watched this 9 times", "is that a real window", "my room could never", "ok but are you happy"]
	var _player: Control

	## Open a clip big (M1-23): watching costs a few workday minutes and gives a small lift;
	## a clip with a product in it links straight to the shop.
	func _open(c: Control) -> void:
		var b := FeedViews.browser_of(self)
		if _player or (b and not b.interactive):
			return
		Sfx.play("click")
		var d: Dictionary = c.get_meta("clip")
		GameState.add_mood(0.4)
		GameState.spend_minutes(2.0)
		GameState.count("clips_watched")
		_player = Control.new()
		_player.position = Vector2(0, TOP)
		_player.size = Vector2(FeedViews.W, FeedViews.H - TOP)
		_player.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(_player)
		UI.rect(_player, Vector2.ZERO, _player.size, "ink")
		# the clip itself at 2x: room, person, the product held up to camera
		var room_h := 152.0
		var ph := Monitor.phone
		var rx := 0.0 if ph else 8.0
		var side := Vector2(8, 176) if ph else Vector2(298, 0)      # the talk goes under the clip on a phone
		if Assets.entries.has(d["scene"]):
			UI.sprite(_player, d["scene"], Vector2(rx, 22), 2)
		if Assets.entries.has(d["who"]):
			var f := UI.sprite(_player, d["who"], Vector2(rx + (d["fx"] - 14) * 2, 22 + room_h), 2)
			f.position.y -= f.size.y
			f.flip_h = c.get_meta("flip", false)
		if d["bottle"] != "":
			UI.sprite(_player, d["bottle"], Vector2(rx + 280 - 70, 22 + room_h - 90), 3)
		UI.rect(_player, Vector2(rx, 22 + room_h), Vector2(280, 2), "alert_red")
		# the side column: caption, likes, comments, and the way out (or into the shop)
		UI.button(_player, "‹ back", Vector2(8, 4), 48, func(): _close())
		var t := UI.text(_player, d["caption"], side + Vector2(0, 4), "dusk", 264.0 if ph else 140.0)
		t.max_lines_visible = 3
		var liked := [false]
		var like_l := UI.text(_player, d["likes"] + " likes", side + Vector2(0, 32 if ph else 50), "dusk")
		FeedViews.tag_button(_player, "like", side + Vector2(94, 32 if ph else 50), func():
			if not liked[0]:
				liked[0] = true
				like_l.text = "%s likes +1" % d["likes"]
				GameState.add_mood(0.2), 40)
		if not ph:
			UI.text(_player, "comments", Vector2(298, 70), "dusk")
		var c0 := _rng.randi() % COMMENTS.size()
		for k in 3:   # three different comments
			UI.plate(_player, side + Vector2(0, (50 if ph else 84) + k * 22), Vector2(262 if ph else 136, 18))
			UI.text(_player, COMMENTS[(c0 + k * 3) % COMMENTS.size()], side + Vector2(4, (51 if ph else 86) + k * 22), "ink", 254.0 if ph else 130.0)
		if d["bottle"] != "":
			FeedViews.tag_button(_player, "shop the bottle ›", Vector2(136, 6) if ph else Vector2(298, 156), func():
				var br := FeedViews.browser_of(self)
				if br:
					br.focus_kind("scentvault"), 136)
		UI.text(_player, "watching costs 2 min", side + (Vector2(0, 116) if ph else Vector2(0, 180)), "dusk")

	func _close() -> void:
		if _player:
			_player.queue_free()
			_player = null

	func _init(rng: RandomNumberGenerator) -> void:
		_rng = rng
		size = Vector2(FeedViews.W, FeedViews.H)
		clip_contents = true
		if Monitor.phone:
			GAP = 4.0
			COL_W = 134.0
			_n = 2
		UI.rect(self, Vector2.ZERO, size, "ink")
		_feed = Control.new()
		_feed.position = Vector2(0, TOP)
		_feed.size = Vector2(FeedViews.W, FeedViews.H - TOP)
		_feed.clip_contents = true
		add_child(_feed)
		for c in _n:
			_cols.append([])
			var y := -float(c) * 37.0
			while y < FeedViews.H:
				_add_card(c, y)
				y += CARD_H + GAP
		# header: two feed tabs, centred, the active one underlined
		UI.rect(self, Vector2.ZERO, Vector2(FeedViews.W, TOP), "ink")
		UI.rect(self, Vector2(0, TOP - 1), Vector2(FeedViews.W, 1), "dusk")
		UI.text(self, "following", Vector2(FeedViews.W / 2.0 - 56, 2), "sketch_ink_light")
		UI.text(self, "for you", Vector2(FeedViews.W / 2.0 + 12, 2), "dusk", 0.0, false, true)
		UI.rect(self, Vector2(FeedViews.W / 2.0 + 12, TOP - 2), Vector2(UI.text_width("for you", Assets.BODY_SIZE, true), 2), "dusk")

	func _add_card(col: int, y: float) -> void:
		var c := Control.new()
		c.position = Vector2(GAP + col * (COL_W + GAP), y)
		c.size = Vector2(COL_W, CARD_H)
		c.clip_contents = true
		var accents := ["screen_mid", "mood_5_red", "wood", "sketch_ink", "mauve_dark", "mood_3_amber", "perfume_pink"]
		var acc: String = accents[_rng.randi() % accents.size()]
		var thumb_h := CARD_H - 32.0
		var pick := _rng.randi() % CLIPS.size()
		while _recent.has(int(CLIPS[pick][0])):   # no room twice among the last few cards
			pick = (pick + 1 + _rng.randi() % 3) % CLIPS.size()
		var clip: Array = CLIPS[pick]
		var trend: Array = FeedViews.trend_clip(_rng) if _rng.randf() < 0.3 else []
		if not trend.is_empty():
			clip = [clip[0], trend[0]]
		_recent.append(int(clip[0]))
		if _recent.size() > 4:
			_recent.pop_front()
		var scene := "clip_scene_%d" % clip[0]
		if Assets.entries.has(scene):
			var room := TextureRect.new()
			room.texture = Assets.tex(scene)
			room.size = Vector2(COL_W, thumb_h)
			room.stretch_mode = TextureRect.STRETCH_KEEP
			room.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.add_child(room)
		else:
			UI.rect(c, Vector2.ZERO, Vector2(COL_W, thumb_h), acc)
		# a person talking to camera: an ink portrait (M2-03), flat blocks as the fallback
		var fx := float(_rng.randi_range(40, 84) if trend.is_empty() else _rng.randi_range(30, 48))  # leave room for the bottle
		var who := "clip_person_%s" % ["a", "b", "c", "d", "e", "f"][_rng.randi() % 6]
		if Assets.entries.has(who):
			var face := TextureRect.new()
			face.texture = Assets.tex(who)
			face.size = face.texture.get_size()
			face.position = Vector2(fx - 22, thumb_h - face.size.y)
			face.flip_h = _rng.randf() < 0.5 and who != "clip_person_b"
			c.set_meta("flip", face.flip_h)
			face.mouse_filter = Control.MOUSE_FILTER_IGNORE
			c.add_child(face)
		else:
			var shirts := ["lilac_light", "ink", "screen_dark", "amber_light", "sketch_ink_light"]
			var hair: String = ["wood", "void", "peach", "mood_7_rot"][_rng.randi() % 4]
			UI.rect(c, Vector2(fx - 2, thumb_h - 50), Vector2(20, 22), hair)            # hair
			UI.rect(c, Vector2(fx, thumb_h - 46), Vector2(16, 18), "skin_light")       # face
			UI.rect(c, Vector2(fx, thumb_h - 46), Vector2(16, 3), hair)                # fringe
			UI.rect(c, Vector2(fx + 4, thumb_h - 39), Vector2(2, 2), "ink")            # eyes
			UI.rect(c, Vector2(fx + 10, thumb_h - 39), Vector2(2, 2), "ink")
			UI.rect(c, Vector2(fx + 6, thumb_h - 33), Vector2(4, 1), "skin_mid")       # mouth
			UI.rect(c, Vector2(fx + 5, thumb_h - 28), Vector2(6, 4), "skin_mid")       # neck
			UI.rect(c, Vector2(fx - 12, thumb_h - 24), Vector2(40, 24), shirts[_rng.randi() % shirts.size()])
		if not trend.is_empty():
			# the product held up to camera: the edition's own bottle, the one the shop sells
			UI.sprite(c, trend[1], Vector2(COL_W - 40, thumb_h - 58), 2)
		# like count on an ink chip, so it reads over any room
		var likes := "%d.%dk" % [_rng.randi_range(1, 980), _rng.randi_range(0, 9)]
		var lw := UI.text_width(likes, Assets.BODY_SIZE) + 15
		UI.rect(c, Vector2(3, thumb_h - 15), Vector2(lw, 12), "ink")
		UI.rect(c, Vector2(6, thumb_h - 12), Vector2(5, 5), "alert_red")
		UI.text(c, likes, Vector2(13, thumb_h - 16), "dusk")
		UI.rect(c, Vector2(0, thumb_h), Vector2(COL_W, 32), "void")
		UI.rect(c, Vector2(0, thumb_h), Vector2(COL_W, 1), "ink")
		var cap := UI.text(c, clip[1], Vector2(3, thumb_h + 1), "lilac_light", COL_W - 6)
		cap.size = Vector2(COL_W - 6, 30)
		cap.max_lines_visible = 2
		cap.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		# a click opens the clip (M1-23)
		c.set_meta("clip", {"scene": scene, "who": who, "fx": fx, "caption": clip[1], "likes": likes,
			"bottle": trend[1] if not trend.is_empty() else ""})
		c.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		c.gui_input.connect(func(e: InputEvent):
			if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
				_open(c))
		_feed.add_child(c)
		_cols[col].append(c)

	func _process(delta: float) -> void:
		if _player:
			return               # the feed holds still while a clip is open
		for col in _n:
			var cards: Array = _cols[col]
			# whole-pixel positions: the feed moves on the grid like everything else
			for c in cards:
				var y0: float = c.get_meta("y0", c.position.y) - delta * SPEED[col]
				c.set_meta("y0", y0)
				c.position.y = floorf(y0)
			if cards[0].get_meta("y0", cards[0].position.y) < -CARD_H:
				var old: Control = cards.pop_front()
				old.queue_free()
				_add_card(col, cards[-1].get_meta("y0", cards[-1].position.y) + CARD_H + GAP)


class ReelTubeView extends Control:
	## A long-form video site (M1-26): the player shows one of the clip rooms at 2x with someone
	## talking to camera; Up Next thumbnails are 1x crops of the same rooms, so every frame is drawn
	## art, never a placeholder block.
	var _rng: RandomNumberGenerator
	var _progress := 0.0
	var _length := 1200.0          # seconds of video, for the time readout
	var _screen: Control
	var _room: TextureRect
	var _who: TextureRect
	var _bottle: TextureRect
	var _rain: Rain
	var _paused: Control
	var _bar: ColorRect
	var _knob: Control
	var _time: Label
	var _title: Label
	var _views: Label
	var _now: Array = []
	var _next: Array = []          # [title, bottle, room, person, x] per Up Next slot
	var _next_labels: Array[Label] = []
	var _next_thumbs: Array[Control] = []
	var PLAYER := Rect2(8, 7, 280, 152)
	var QX := 298.0
	var _qy := 0.0             # Up Next sits under the video on a phone
	const TW := 48.0
	const TH := 27.0
	const PEOPLE := ["a", "b", "c", "d", "e", "f"]

	class Rain extends Control:
		var drops: Array[Vector2] = []
		func _draw() -> void:
			var c := Assets.col("dusk")
			for p in drops:
				draw_rect(Rect2(p.floor(), Vector2(1, 4)), c)

	func _init(rng: RandomNumberGenerator) -> void:
		_rng = rng
		size = Vector2(FeedViews.W, FeedViews.H)
		clip_contents = true
		if Monitor.phone:
			PLAYER.position = Vector2(0, 1)
			QX = 8.0
			_qy = 192.0
		UI.rect(self, Vector2.ZERO, size, "screen_deep")
		# the player: an ink-framed window onto someone else's room
		UI.rect(self, PLAYER.position - Vector2.ONE, PLAYER.size + Vector2(2, 2), "ink")
		_screen = Control.new()
		_screen.position = PLAYER.position
		_screen.size = PLAYER.size
		_screen.clip_contents = true
		_screen.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		add_child(_screen)
		UI.rect(_screen, Vector2.ZERO, PLAYER.size, "screen_dark")   # fallback if a room is missing
		_room = UI.sprite(_screen, "clip_scene_0", Vector2.ZERO, 2)
		_who = UI.sprite(_screen, "clip_person_a", Vector2.ZERO, 2)
		_bottle = UI.sprite(_screen, "scent_it_bottle", Vector2(PLAYER.size.x - 66, PLAYER.size.y - 90), 3)
		_rain = Rain.new()
		_rain.size = PLAYER.size
		_rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_screen.add_child(_rain)
		for i in 60:
			_rain.drops.append(Vector2(rng.randf_range(0, PLAYER.size.x), rng.randf_range(0, PLAYER.size.y)))
		_paused = Control.new()
		_paused.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_screen.add_child(_paused)
		UI.rect(_paused, Vector2(6, 6), Vector2(54, 15), "ink")
		UI.rect(_paused, Vector2(10, 9), Vector2(3, 9), "dusk")
		UI.rect(_paused, Vector2(15, 9), Vector2(3, 9), "dusk")
		UI.text(_paused, "paused", Vector2(21, 6), "dusk")
		_paused.visible = false
		# clicking the player pauses it (M1-23)
		_screen.gui_input.connect(func(e: InputEvent):
			if _clicked(e):
				Sfx.play("click")
				_paused.visible = not _paused.visible)
		# scrubber: an ink track, the watched part in accent, a square knob
		var sy := PLAYER.end.y + 4
		UI.rect(self, Vector2(PLAYER.position.x, sy + 1), Vector2(PLAYER.size.x, 1), "ink")
		_bar = UI.rect(self, Vector2(PLAYER.position.x, sy), Vector2(0, 3), "alert_red")
		_knob = Control.new()
		add_child(_knob)
		UI.rect(_knob, Vector2.ZERO, Vector2(5, 5), "ink")
		UI.rect(_knob, Vector2(1, 1), Vector2(3, 3), "alert_red")
		_knob.position.y = sy - 1
		_title = UI.text(self, "", Vector2(8, sy + 6), "white", PLAYER.size.x - (16.0 if Monitor.phone else 0.0), false, true)
		_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_title.max_lines_visible = 1
		_views = UI.text(self, "", Vector2(8, sy + 20), "mauve")
		_time = UI.text(self, "", Vector2(8, sy + 20), "mauve", PLAYER.size.x - (16.0 if Monitor.phone else 0.0))
		_time.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		# Up Next: four rows, each a cropped frame of its room and a two-line title
		UI.text(self, "UP NEXT", Vector2(QX, 4 + _qy), "paper_lilac", 0, true)
		UI.rect(self, Vector2(QX, 17 + _qy), Vector2(FeedViews.W - QX - 6, 1), "ink")
		for i in 4:
			var row := Control.new()
			row.position = Vector2(QX, 23 + _qy + i * (36 if Monitor.phone else 42))
			row.size = Vector2(FeedViews.W - QX - 6, 36)
			row.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			add_child(row)
			UI.rect(row, Vector2.ZERO, Vector2(TW + 2, TH + 2), "ink")
			var th := Control.new()
			th.position = Vector2.ONE
			th.size = Vector2(TW, TH)
			th.clip_contents = true
			th.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(th)
			_next_thumbs.append(th)
			var l := UI.text(row, "", Vector2(TW + 6, -2), "lilac_light", row.size.x - TW - 6)
			l.size.y = 30
			l.max_lines_visible = 2
			l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			_next_labels.append(l)
			row.visible = i < 3 or not Monitor.phone
			var k := i
			row.gui_input.connect(func(e: InputEvent):
				if _clicked(e):
					_play_next(k))
		var ay := 4.0 + _qy if Monitor.phone else 196.0
		UI.text(self, "autoplay on", Vector2(FeedViews.W - 100 if Monitor.phone else QX, ay), "mauve")
		UI.rect(self, Vector2(FeedViews.W - 26, ay + 3), Vector2(18, 9), "ink")
		UI.rect(self, Vector2(FeedViews.W - 17, ay + 4), Vector2(8, 7), "alert_red")
		_play(_pick(rng.randf() < 0.45))
		for i in 4:
			_next.append(_pick(i == 1))
		_progress = rng.randf_range(0.05, 0.6)
		_show_next()

	func _clicked(e: InputEvent) -> bool:
		var b := FeedViews.browser_of(self)
		return e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT \
			and (b == null or b.interactive)

	## A video: its own title and room, or a trend video with the bottle held up to camera.
	func _pick(trend: bool) -> Array:
		var who: String = "clip_person_" + PEOPLE[_rng.randi() % PEOPLE.size()]
		if trend:
			var t := FeedViews.trend_clip(_rng, true)
			return [t[0], t[1], _rng.randi() % 8, who, _rng.randi_range(14, 34)]
		var taken: Array = [_now[0] if not _now.is_empty() else ""]
		for v in _next:
			taken.append(v[0])
		# a video that plants a hobby (M1-35), while she has none: watching it is enough
		# (M1-45) while a crush runs, it's their thing, and the feed is keener
		var open := GameState.hobby_seed_ids()
		if not open.is_empty() and _rng.randf() < (0.3 if GameState.crush.is_empty() else 0.5):
			var id: String = open[_rng.randi() % open.size()]
			var seeds: Array = GameState.hobby_seed_titles(id)
			var title: String = seeds[_rng.randi() % seeds.size()]
			if not taken.has(title):
				return [title, "", HOBBY_ROOM.get(id, 1), who, _rng.randi_range(30, 74), id]
		var k := _rng.randi() % REEL_UP_NEXT.size()
		while taken.has(REEL_UP_NEXT[k][0]):        # the queue never shows the same video twice
			k = (k + 1) % REEL_UP_NEXT.size()
		return [REEL_UP_NEXT[k][0], "", REEL_UP_NEXT[k][1], who, _rng.randi_range(30, 74)]

	func _play(v: Array) -> void:
		_now = v
		_title.text = v[0]
		_views.text = "%dk views · %d days ago" % [_rng.randi_range(12, 900), _rng.randi_range(2, 60)]
		var room := "clip_scene_%d" % v[2]
		_room.visible = Assets.entries.has(room)
		if _room.visible:
			_room.texture = Assets.tex(room)
		_who.visible = Assets.entries.has(v[3])
		if _who.visible:
			_who.texture = Assets.tex(v[3])
			_who.position = Vector2(v[4], 76 - 72) * 2
		_bottle.visible = v[1] != ""
		if v[1] != "":
			_bottle.texture = Assets.tex(v[1] + "_x3" if Assets.entries.has(v[1] + "_x3") else v[1])
		_rain.visible = String(v[0]).contains("noise")
		_length = _rng.randi_range(8, 40) * 60.0
		_progress = 0.0
		_paused.visible = false

	## Play an Up Next video (M1-23): it costs workday minutes, and the queue refills itself.
	func _play_next(k: int) -> void:
		Sfx.play("click")
		GameState.count("clips_watched")
		GameState.spend_minutes(4.0)
		GameState.add_mood(0.3)
		var v: Array = _next[k]
		_next.remove_at(k)
		_play(v)
		if v.size() > 5:
			GameState.start_hobby(v[5])
		_next.append(_pick(_rng.randf() < 0.4))
		_show_next()

	## Each thumbnail is a 1x crop of the video's room around the person's face.
	func _show_next() -> void:
		for i in 4:
			var v: Array = _next[i]
			_next_labels[i].text = v[0]
			var th := _next_thumbs[i]
			for c in th.get_children():
				c.free()
			UI.rect(th, Vector2.ZERO, th.size, "screen_dark")
			var cx := clampf(v[4] - 2, 0, 140 - TW)
			var room := "clip_scene_%d" % v[2]
			if Assets.entries.has(room):
				UI.sprite(th, room, Vector2(-cx, -29))
			if Assets.entries.has(v[3]):
				UI.sprite(th, v[3], Vector2(v[4] - cx, 76 - 72 - 29))
			if v[1] != "":
				UI.sprite(th, v[1], Vector2(TW - 18, 1))

	func _process(delta: float) -> void:
		if _paused.visible:
			return
		_progress += delta / 90.0
		if _progress >= 1.0:
			_play_next(0)            # autoplay: the next one starts by itself
		var w := floorf(PLAYER.size.x * _progress)
		_bar.size.x = w
		_knob.position.x = PLAYER.position.x + clampf(w - 2, 0, PLAYER.size.x - 5)
		var s := int(_length * _progress)
		_time.text = "%d:%02d / %d:%02d" % [s / 60, s % 60, int(_length) / 60, int(_length) % 60]
		if _rain.visible:
			for i in _rain.drops.size():
				_rain.drops[i].y += delta * 70.0
				if _rain.drops[i].y > PLAYER.size.y:
					_rain.drops[i] = Vector2(_rng.randf_range(0, PLAYER.size.x), -4)
			_rain.queue_redraw()


## Shop sign (M1-21): an ink band with the name in paper and a checker awning edge under it.
static func shop_sign(parent: Control, name: String, right: String) -> Label:
	UI.rect(parent, Vector2.ZERO, Vector2(FeedViews.W, 16), "ink")
	UI.text(parent, name, Vector2(8, 2), "dusk", 0, true, true)
	var r := UI.text(parent, right, Vector2(FeedViews.W - 8 - UI.text_width(right), 2), "dusk")
	UI.dither(parent, Vector2(0, 16), Vector2(FeedViews.W, 3), true)
	return r


## A clickable accent tag (M1-22): paper text on the accent, ink when hovered.
static func tag_button(parent: Control, s: String, pos: Vector2, cb: Callable, width: float = 0.0) -> Button:
	var b := Button.new()
	b.theme = Assets.theme
	b.text = s
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for st in ["normal", "pressed", "focus"]:
		var sb := UI.flat("alert_red", 3)
		sb.set_corner_radius_all(0)
		b.add_theme_stylebox_override(st, sb)
	var hv := UI.flat("ink", 3)
	hv.set_corner_radius_all(0)
	b.add_theme_stylebox_override("hover", hv)
	for c in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(c, Assets.col("dusk"))
	b.pressed.connect(func():
		Sfx.play("pickup")
		cb.call())
	parent.add_child(b)
	var w := width if width > 0.0 else UI.text_width(s) + 8
	b.custom_minimum_size = Vector2(w, 12)
	b.position = pos
	b.size = Vector2(w, 12)
	return b


class ScentVaultView extends Control:
	var _tags: Array[Control] = []
	var _sign_right: Label
	var _banner: Label
	var _seen_v := -1
	var _phase := ""

	func _init(rng: RandomNumberGenerator) -> void:
		size = Vector2(FeedViews.W, FeedViews.H)
		_phase = FeedViews.edition_phase()
		UI.rect(self, Vector2.ZERO, size, "dusk")
		_sign_right = FeedViews.shop_sign(self, "SCENTVAULT", "")
		# the edition banner: accent while it lasts, ink once it is gone, accent again when it "returns"
		UI.rect(self, Vector2(8, 20), Vector2(FeedViews.W - 16, 12), "ink" if _phase == "gone" else "alert_red")
		_banner = UI.text(self, "", Vector2(12, 20), "dusk", 0, false, true)
		var shape := rng.randi() % 5
		# the shelves scroll on a phone: three to a row
		var per := 3 if Monitor.phone else 5
		var shelf: Control = self
		if Monitor.phone:
			var roll := ScrollContainer.new()
			roll.position = Vector2(0, 34)
			roll.size = Vector2(FeedViews.W, FeedViews.H - 34)
			roll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			roll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
			add_child(roll)
			shelf = Control.new()
			shelf.custom_minimum_size = Vector2(FeedViews.W, ceilf(10.0 / per) * 93 + 4)
			roll.add_child(shelf)
		for i in 10:
			var sc := FeedViews.scent(i)
			var p := Vector2(8 + (i % per) * (91 if Monitor.phone else 87), (2 if Monitor.phone else 36) + (i / per) * 93)
			UI.plate(shelf, p, Vector2(82, 89))
			# the bottle stands in a dotted display niche on an ink shelf; text stays on paper
			UI.dither(shelf, p + Vector2(4, 4), Vector2(74, 54)).color = Assets.raw("mauve")  # ink dots on paper
			var bottle: int = sc[3] if sc[3] >= 0 else (shape + i * 2 + i / 5) % 5
			UI.sprite(shelf, "scent_it_bottle" if i == IT_CARD else "scent_bottle_%d" % bottle, p + Vector2(10, 2), 2)
			UI.rect(shelf, p + Vector2(4, 57), Vector2(74, 2), "ink")
			var nm := UI.text(shelf, sc[0], p + Vector2(3, 60), "ink")
			nm.clip_text = true
			nm.size.x = 78.0
			if i < 5:
				# reviews: thousands for the original, a handful for the comeback
				UI.text(shelf, "%d reviews" % sc[2], p + Vector2(4, 74), "alert_red" if _phase != "return" else "ink")
			if i == IT_CARD:
				UI.text(shelf, "%d reviews" % IT_REVIEWS, p + Vector2(4, 74), "alert_red")
			if i == 5:
				var tag := "back in stock"
				UI.rect(shelf, p + Vector2(3, 74), Vector2(UI.text_width(tag) + 6, 13), "alert_red")
				UI.text(shelf, tag, p + Vector2(6, 74), "dusk")
			var holder := Control.new()
			holder.position = p
			holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shelf.add_child(holder)
			_tags.append(holder)

	func _process(_d: float) -> void:
		var sh := GameState.shop
		var drops: Dictionary = sh.get("drops", {})
		if sh.get("v", 0) != _seen_v:
			_seen_v = sh.get("v", 0)
			_rebuild(drops)
		for i in drops:
			var l: Label = _tags[i].get_node_or_null("left")
			if l:
				l.text = "%d s" % ceili(drops[i])
		var r := "%d bought · wishlist (14)" % (sh.get("bought", {}).size() + sh.get("edition_bought", {}).size())
		_sign_right.text = r
		_sign_right.position.x = FeedViews.W - 8 - UI.text_width(r)
		match _phase:
			"live":
				_banner.text = ("" if Monitor.phone else "WINTER EDITION · ") + "never coming back · ends in " + FeedViews.edition_countdown()
			"gone":
				_banner.text = "THE WINTER EDITION IS GONE. FOREVER."
			_:
				_banner.text = "SPRING RITUALS · back again" if Monitor.phone else "NEW · SPRING RITUALS · back by popular demand"

	func _rebuild(drops: Dictionary) -> void:
		var sh := GameState.shop
		var bought: Dictionary = sh.get("bought", {})
		var ed: Dictionary = sh.get("edition_bought", {})
		for h in _tags:
			for c in h.get_children():
				c.queue_free()
		for i in _tags.size():
			var h := _tags[i]
			var price: int = FeedViews.scent(i)[1]
			if bought.has(i) or (i < 5 and ed.has(i)):
				var bw := UI.text_width("in your bag") + 6
				UI.rect(h, Vector2(77 - bw, 45), Vector2(bw, 12), "ink")
				UI.text(h, "in your bag", Vector2(80 - bw, 45), "dusk")
			elif i < 5 and _phase == "gone":
				var gw := UI.text_width("gone") + 6
				UI.rect(h, Vector2(77 - gw, 45), Vector2(gw, 12), "ink")
				UI.text(h, "gone", Vector2(80 - gw, 45), "dusk")
			elif i < 5:
				# the edition is always one click away
				var s := "€%d" % price
				FeedViews.tag_button(h, s, Vector2(77 - UI.text_width(s) - 8, 45), func(): _buy(i, price))
			elif i == IT_CARD:
				# the it bottle: never on sale, always one click away
				var s := "€%d" % price
				FeedViews.tag_button(h, s, Vector2(77 - UI.text_width(s) - 8, 45), func(): _buy(i, price))
			elif drops.has(i):
				# a price drop: the tag becomes a button, with its own clock above it
				var now := roundi(price * 0.8)
				var s := "-20%% €%d" % now
				var w := UI.text_width(s) + 8
				FeedViews.tag_button(h, s, Vector2(77 - w, 45), func(): _buy(i, now))
				UI.rect(h, Vector2(77 - 26, 31), Vector2(26, 12), "dusk")
				var l := UI.text(h, "", Vector2(77 - 24, 31), "alert_red")
				l.name = "left"
			else:
				var s := "€%d" % price
				var pw := UI.text_width(s, Assets.BODY_SIZE, true) + 6
				UI.rect(h, Vector2(77 - pw, 45), Vector2(pw, 12), "alert_red")
				UI.text(h, s, Vector2(80 - pw, 45), "dusk", 0, false, true)

	func _buy(i: int, price: int) -> void:
		if not GameState.can_afford(price):
			FeedViews.declined(self)
			return
		var sh := GameState.shop
		sh["drops"].erase(i)
		if i < 5:
			sh["edition_bought"][i] = true
		else:
			sh["bought"][i] = true
		if i == IT_CARD and not sh.get("has_it", false):
			sh["has_it"] = true                   # finally: the bottle from the feed
			GameState.buy("pile_perfume", price, GameState.BUY_LIFT * 2.0)
		else:
			GameState.buy("pile_perfume", price)


class CartGraveView extends Control:
	const THUMBS := ["cart_boxes", "cart_bedding", "cart_lamp", "cart_footrest", "cart_headphones", "cart_planner"]
	var _rng: RandomNumberGenerator
	var _clock: Label
	var _stock: Label
	var _deal: Control
	var _seen_v := -1
	var _viewers := 14
	var _viewers_in := 0.0
	var _list: Control
	var _sign_right: Label
	# three boxes beside the cart; under it on a phone
	var _ship := Vector2(8, 212) if Monitor.phone else Vector2(330, 24)
	var _low := Vector2(8, 276) if Monitor.phone else Vector2(330, 94)
	var _flash := Vector2(136, 212) if Monitor.phone else Vector2(330, 152)
	var _cw := 264.0 if Monitor.phone else 312.0

	## The cart as a checklist, rebuilt whenever it changes. Each line has a plain "remove".
	func _build_cart() -> void:
		for c in _list.get_children():
			c.queue_free()
		var cart := FeedViews.cart()
		var n := cart.size()
		# shipping: a progress bar that never quite fills, whatever is in the cart
		var total := FeedViews.cart_total()
		var goal := ceili(total / 100.0) * 100 + 50
		UI.plate(_list, _ship, Vector2(104, 62))
		UI.text(_list, "free shipping", _ship + Vector2(5, 3), "ink", 0, false, true)
		UI.text(_list, "from €%d" % goal, _ship + Vector2(5, 16), "ink")
		UI.rect(_list, _ship + Vector2(5, 31), Vector2(94, 9), "ink")
		UI.dither(_list, _ship + Vector2(6, 32), Vector2(92, 7), true)
		UI.rect(_list, _ship + Vector2(6, 32), Vector2(floorf(92.0 * total / goal), 7), "alert_red")
		UI.text(_list, "€%.2f to go" % (goal - total), _ship + Vector2(5, 42), "alert_red")
		var r := "your cart (%d)" % n
		_sign_right.text = r
		_sign_right.position.x = FeedViews.W - 8 - UI.text_width(r)
		UI.plate(_list, Vector2(8, 24), Vector2(_cw, maxi(n, 1) * 27 + 22))
		if n == 0:
			UI.text(_list, "your cart is empty.", Vector2(16, 32), "ink", 0, false, true)
			UI.text(_list, "9 items saved for later.", Vector2(16, 46), "ink")
			return
		for k in n:
			var i: int = cart[k]
			var y := 28 + k * 27
			UI.rect(_list, Vector2(14, y + 8), Vector2(9, 9), "ink")
			UI.rect(_list, Vector2(15, y + 9), Vector2(7, 7), "dusk")
			UI.rect(_list, Vector2(16, y + 10), Vector2(5, 5), "alert_red")
			UI.sprite(_list, THUMBS[i], Vector2(28, y + 1))
			var nm := UI.text(_list, CART[i][0], Vector2(58, y + 7), "ink")
			if Monitor.phone:
				nm.clip_text = true
				nm.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				nm.size.x = 110.0
			else:
				UI.text(_list, "x%d" % CART[i][1], Vector2(208, y + 7), "ink")
			var price := "€%.2f" % (CART[i][1] * CART[i][2])
			UI.text(_list, price, Vector2(_cw - 46 - UI.text_width(price), y + 7), "ink")
			UI.button(_list, "remove", Vector2(_cw - 42, y + 6), 44, func(): _remove(i))
			UI.dither(_list, Vector2(12, y + 26), Vector2(_cw - 8, 1), true)
		var tline := "total  €%.2f" % FeedViews.cart_total()
		UI.text(_list, tline, Vector2(_cw - UI.text_width(tline, Assets.BODY_SIZE, true), 28 + n * 27 + 3), "ink", 0, false, true)

	## Taking something out is a small relief, and the shop answers with "saved for later".
	func _remove(i: int) -> void:
		FeedViews.cart().erase(i)
		GameState.add_mood(1.0)
		Juice.win(self, Vector2(_cw - 20, 34), "removed")
		GameState.count("cart_removed")
		GameState.shop["v"] = GameState.shop.get("v", 0) + 1

	func _init(rng: RandomNumberGenerator) -> void:
		_rng = rng
		size = Vector2(FeedViews.W, FeedViews.H)
		UI.rect(self, Vector2.ZERO, size, "dusk")
		_sign_right = FeedViews.shop_sign(self, "CARTGRAVE", "")
		_list = Control.new()
		_list.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_list)
		# urgency: live stock, and strangers looking at the same thing
		UI.plate(self, _low, Vector2(104, 50))
		UI.rect(self, _low + Vector2(1, 1), Vector2(102, 13), "alert_red")
		UI.text(self, "! LOW STOCK", _low + Vector2(5, 0), "dusk", 0, false, true)
		_stock = UI.text(self, "", _low + Vector2(5, 15), "ink", 94)
		# the flash deal: a clock, one thing, one button; a new one the moment this one ends
		UI.plate(self, _flash, Vector2(104, 64))
		UI.rect(self, _flash + Vector2(1, 1), Vector2(102, 13), "ink")
		UI.text(self, "DEAL", _flash + Vector2(5, 0), "dusk", 0, false, true)
		_clock = UI.text(self, "", _flash + Vector2(65, 0), "dusk", 0, false, true)
		_deal = Control.new()
		_deal.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_deal)

	func _process(delta: float) -> void:
		var sh := GameState.shop
		var left := maxf(0.0, sh.get("deal_left", 0.0))
		_clock.text = "0:%02d" % ceili(left)
		_clock.modulate.a = 1.0 if left > 10.0 or fmod(left, 0.5) > 0.25 else 0.0
		_viewers_in -= delta
		if _viewers_in <= 0.0:
			_viewers_in = _rng.randf_range(1.2, 2.6)
			_viewers = clampi(_viewers + _rng.randi_range(-2, 3), 6, 41)
		var stock: int = sh.get("stock", 0)
		_stock.text = (("only %d left\n%d viewing" if Monitor.phone else "only %d left\n%d people viewing") % [stock, _viewers]) if stock > 0 \
			else "sold out.\n2 similar saved."
		if sh.get("v", 0) != _seen_v:
			_seen_v = sh.get("v", 0)
			_build_deal(sh.get("deal", 0))
			_build_cart()

	func _build_deal(k: int) -> void:
		for c in _deal.get_children():
			c.queue_free()
		var d: Array = DEALS[k % DEALS.size()]
		UI.sprite(_deal, d[0], _flash + Vector2(4, 17))
		UI.text(_deal, d[1], _flash + Vector2(31, 16), "ink", 70)
		UI.text(_deal, "€%.2f" % d[2], _flash + Vector2(5, 46), "alert_red", 0, false, true)
		FeedViews.tag_button(_deal, "buy now", _flash + Vector2(60, 47), func(): FeedViews.buy_deal(self), 40)


## Buy the current CartGrave deal; the next one starts at once (M1-22).
static func buy_deal(from: Control = null) -> void:
	var d: Array = DEALS[GameState.shop.get("deal", 0) % DEALS.size()]
	if not GameState.can_afford(d[2]):
		declined(from)
		return
	# a dupe smells the same and does almost nothing: it is not the bottle from the feed
	GameState.buy(d[3], d[2], 1.0 if d.size() > 4 else GameState.BUY_LIFT, d[0])
	next_deal()


## The card is declined (M1-33): it stings, and the shop keeps smiling.
static func declined(at: Control) -> void:
	GameState.pay(INF)
	Sfx.play("erase")
	if at:
		var l := UI.text(at, "card declined", Vector2(at.size.x / 2.0 - 30.0, at.size.y / 2.0), "alert_red", 0, false, true)
		l.z_index = 5
		var tw := l.create_tween()
		tw.tween_interval(1.6)
		tw.tween_callback(l.queue_free)


static func next_deal() -> void:
	var sh := GameState.shop
	sh["deal"] = sh.get("deal", 0) + 1
	sh["deal_left"] = GameState.DEAL_SECONDS
	sh["warned"] = false
	sh["v"] = sh.get("v", 0) + 1
