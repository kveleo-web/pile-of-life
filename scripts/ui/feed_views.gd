class_name FeedViews
## Content shown in the browser for each escapist tab. Built from sprites, palette rects and text.

const W := 444.0
const H := 222.0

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
	[7, "quit corporate. this is a tuesday."], [7, "remote work from the terrace again"],
]
const REEL_UP_NEXT := [
	"how I plan my week (realistic)", "why does everything feel harder lately",
	"8 hours of brown noise", "cozy cleaning motivation", "I quit my job. 1 year later",
	"desk setup tour 2026", "a calm morning routine (no 5am)",
]
const SCENTS := [
	["Fig Leaf No. 3", 89], ["Paper & Smoke", 124], ["Clean Linen", 62], ["Iris, Late", 140],
	["Second Skin", 98], ["Rainroom", 76], ["Orange Peel Tea", 54], ["Velvet Hours", 165],
	["Salt Hair", 71], ["Quiet Office", 49],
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
	return EmptyView.new()


static func cart_total(n: int) -> float:
	var t := 0.0
	for i in mini(n, CART.size()):
		t += CART[i][1] * CART[i][2]
	return t


class EmptyView extends Control:
	func _init() -> void:
		size = Vector2(W, H)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI.plate(self, Vector2(132, 92), Vector2(180, 14))
		UI.text(self, "search or type an address", Vector2(137, 94), "mauve")
		UI.text(self, "no tabs open.", Vector2(186, 116), "mauve")


class ClipTokView extends Control:
	## Three columns of vertical clips filling the whole view, each drifting upward at its own
	## speed, so the feed never stops moving and there is no empty side.
	var _cols: Array = []          # per column: Array[Control]
	var _rng: RandomNumberGenerator
	var _feed: Control
	var _recent: Array[int] = []   # rooms of the last few cards, so neighbours differ
	const TOP := 16.0
	const GAP := 6.0
	const COL_W := 140.0           # 3 * 140 + 4 * 6 = 444
	const CARD_H := 108.0
	const SPEED := [8.0, 11.0, 9.5]

	func _init(rng: RandomNumberGenerator) -> void:
		_rng = rng
		size = Vector2(W, H)
		clip_contents = true
		UI.rect(self, Vector2.ZERO, size, "ink")
		_feed = Control.new()
		_feed.position = Vector2(0, TOP)
		_feed.size = Vector2(W, H - TOP)
		_feed.clip_contents = true
		add_child(_feed)
		for c in 3:
			_cols.append([])
			var y := -float(c) * 37.0
			while y < H:
				_add_card(c, y)
				y += CARD_H + GAP
		# header: two feed tabs, centred, the active one underlined
		UI.rect(self, Vector2.ZERO, Vector2(W, TOP), "ink")
		UI.rect(self, Vector2(0, TOP - 1), Vector2(W, 1), "dusk")
		UI.text(self, "following", Vector2(166, 2), "mauve")
		UI.text(self, "for you", Vector2(234, 2), "white", 0.0, false, true)
		UI.rect(self, Vector2(234, TOP - 2), Vector2(UI.text_width("for you", Assets.BODY_SIZE, true), 2), "white")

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
		# a person talking to camera: a Pixelwright portrait (M1-14), flat blocks as the fallback
		var fx := float(_rng.randi_range(40, 84))
		var who := "clip_person_%s" % ["a", "b", "c", "d", "e", "f"][_rng.randi() % 6]
		if Assets.entries.has(who):
			var face := TextureRect.new()
			face.texture = Assets.tex(who)
			face.size = face.texture.get_size()
			face.position = Vector2(fx - 14, thumb_h - face.size.y)
			face.flip_h = _rng.randf() < 0.5 and who != "clip_person_b"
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
		UI.rect(c, Vector2(3, thumb_h - 13), Vector2(6, 6), "alert_red")     # like count
		UI.text(c, "%d.%dk" % [_rng.randi_range(1, 980), _rng.randi_range(0, 9)], Vector2(11, thumb_h - 16), "white")
		UI.rect(c, Vector2(0, thumb_h), Vector2(COL_W, 32), "void")
		var cap := UI.text(c, clip[1], Vector2(3, thumb_h + 1), "lilac_light", COL_W - 6)
		cap.size = Vector2(COL_W - 6, 30)
		cap.max_lines_visible = 2
		cap.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		_feed.add_child(c)
		_cols[col].append(c)

	func _process(delta: float) -> void:
		for col in 3:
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
	var _rng: RandomNumberGenerator
	var _rain: Array[Vector2] = []
	var _progress := 0.0
	var _bar: ColorRect
	const PLAYER := Rect2(8, 6, 290, 163)

	func _init(rng: RandomNumberGenerator) -> void:
		_rng = rng
		size = Vector2(W, H)
		clip_contents = true
		UI.rect(self, Vector2.ZERO, size, "screen_deep")
		_progress = rng.randf_range(0.05, 0.6)
		for i in 70:
			_rain.append(Vector2(rng.randf_range(0, PLAYER.size.x), rng.randf_range(0, PLAYER.size.y)))
		UI.rect(self, Vector2(8, 171), Vector2(290, 2), "dusk")
		_bar = UI.rect(self, Vector2(8, 171), Vector2(290 * _progress, 2), "alert_red")
		UI.text(self, REEL_UP_NEXT[rng.randi() % REEL_UP_NEXT.size()], Vector2(8, 177), "white", 290)
		UI.text(self, "%d views · %d days ago" % [rng.randi_range(12, 900) * 1000, rng.randi_range(2, 60)], Vector2(8, 189), "mauve")
		UI.text(self, "UP NEXT", Vector2(308, 6), "paper_lilac", 0, true)
		for i in 4:
			var y := 20 + i * 44
			UI.rect(self, Vector2(308, y), Vector2(44, 25), ["screen_mid", "mood_2_yellow", "sketch_ink", "wood"][i])
			UI.text(self, REEL_UP_NEXT[(i * 3 + rng.randi()) % REEL_UP_NEXT.size()], Vector2(356, y - 1), "lilac_light", 84)
		UI.text(self, "autoplay on", Vector2(308, 200), "mauve")

	func _process(delta: float) -> void:
		_progress = fmod(_progress + delta / 600.0, 1.0)
		_bar.size.x = 290 * _progress
		for i in _rain.size():
			_rain[i].y += delta * 60.0
			if _rain[i].y > PLAYER.size.y:
				_rain[i] = Vector2(_rng.randf_range(0, PLAYER.size.x), -4)
		queue_redraw()

	func _draw() -> void:
		draw_rect(PLAYER, Assets.col("screen_dark"))
		draw_rect(Rect2(PLAYER.position + Vector2(0, 120), Vector2(PLAYER.size.x, 43)), Assets.col("screen_deep"))
		var c := Assets.col("screen_mid")
		for p in _rain:
			var a := PLAYER.position + p.floor()
			draw_rect(Rect2(a, Vector2(1, 3)), c)


## Shop sign (M1-21): an ink band with the name in paper and a checker awning edge under it.
static func shop_sign(parent: Control, name: String, right: String) -> void:
	UI.rect(parent, Vector2.ZERO, Vector2(W, 16), "ink")
	UI.text(parent, name, Vector2(8, 2), "dusk", 0, true, true)
	UI.text(parent, right, Vector2(W - 8 - UI.text_width(right), 2), "dusk")
	UI.dither(parent, Vector2(0, 16), Vector2(W, 3), true)


class ScentVaultView extends Control:
	func _init(rng: RandomNumberGenerator) -> void:
		size = Vector2(W, H)
		UI.rect(self, Vector2.ZERO, size, "dusk")
		FeedViews.shop_sign(self, "SCENTVAULT", "wishlist (14)")
		# the tally under the sign: saving is the hobby, buying never happens
		UI.text(self, "14 saved · 0 bought · 3 price drops this week", Vector2(8, 20), "ink")
		var shape := rng.randi() % 5
		for i in 10:
			var p := Vector2(8 + (i % 5) * 87, 34 + (i / 5) * 94)
			UI.plate(self, p, Vector2(82, 91))
			# the bottle stands in a dotted display niche on an ink shelf; text stays on paper
			UI.dither(self, p + Vector2(4, 4), Vector2(74, 54)).color = Assets.raw("mauve")  # ink dots on paper
			UI.sprite(self, "scent_bottle_%d" % ((shape + i * 2 + i / 5) % 5), p + Vector2(10, 2), 2)
			UI.rect(self, p + Vector2(4, 57), Vector2(74, 2), "ink")
			UI.text(self, SCENTS[i][0], p + Vector2(4, 61), "ink", 74)
			# the price hangs on the shelf as an accent tag, so two-line names keep their room
			var price := "€%d" % SCENTS[i][1]
			var pw := UI.text_width(price, Assets.BODY_SIZE, true) + 6
			UI.rect(self, p + Vector2(77 - pw, 45), Vector2(pw, 12), "alert_red")
			UI.text(self, price, p + Vector2(80 - pw, 45), "dusk", 0, false, true)
			if i == 0:
				var tag := "back in stock"
				UI.rect(self, p + Vector2(3, 76), Vector2(UI.text_width(tag) + 6, 13), "alert_red")
				UI.text(self, tag, p + Vector2(6, 76), "dusk")


class CartGraveView extends Control:
	const THUMBS := ["cart_boxes", "cart_bedding", "cart_lamp", "cart_footrest", "cart_headphones", "cart_planner"]

	func _init(rng: RandomNumberGenerator) -> void:
		size = Vector2(W, H)
		UI.rect(self, Vector2.ZERO, size, "dusk")
		var n := 4 + rng.randi() % 3
		FeedViews.shop_sign(self, "CARTGRAVE", "your cart (%d)" % n)
		# the cart as a checklist: every box ticked, nothing ever ordered
		UI.plate(self, Vector2(8, 24), Vector2(312, n * 27 + 22))
		for i in n:
			var y := 28 + i * 27
			UI.rect(self, Vector2(14, y + 8), Vector2(9, 9), "ink")
			UI.rect(self, Vector2(15, y + 9), Vector2(7, 7), "dusk")
			UI.rect(self, Vector2(16, y + 10), Vector2(5, 5), "alert_red")
			UI.sprite(self, THUMBS[i], Vector2(28, y + 1))
			UI.text(self, CART[i][0], Vector2(58, y + 7), "ink")
			UI.text(self, "x%d" % CART[i][1], Vector2(226, y + 7), "ink")
			var price := "€%.2f" % (CART[i][1] * CART[i][2])
			UI.text(self, price, Vector2(312 - UI.text_width(price), y + 7), "ink")
			UI.dither(self, Vector2(12, y + 26), Vector2(304, 1), true)
		var total := FeedViews.cart_total(n)
		var tline := "total  €%.2f" % total
		var ty := 28 + n * 27
		UI.text(self, tline, Vector2(312 - UI.text_width(tline, Assets.BODY_SIZE, true), ty + 3), "ink", 0, false, true)
		# shipping: a progress bar that never quite fills
		var goal := ceili(total / 100.0) * 100 + 50
		UI.plate(self, Vector2(330, 24), Vector2(104, 62))
		UI.text(self, "free shipping", Vector2(335, 27), "ink", 0, false, true)
		UI.text(self, "from €%d" % goal, Vector2(335, 40), "ink")
		UI.rect(self, Vector2(335, 55), Vector2(94, 9), "ink")
		UI.dither(self, Vector2(336, 56), Vector2(92, 7), true)
		UI.rect(self, Vector2(336, 56), Vector2(floorf(92.0 * total / goal), 7), "alert_red")
		UI.text(self, "€%.2f to go" % (goal - total), Vector2(335, 66), "alert_red")
		# urgency: an accent alert box
		UI.plate(self, Vector2(330, 94), Vector2(104, 50))
		UI.rect(self, Vector2(331, 95), Vector2(102, 13), "alert_red")
		UI.text(self, "! LOW STOCK", Vector2(335, 96), "dusk", 0, false, true)
		UI.text(self, "2 items almost sold out", Vector2(335, 109), "ink", 94)
		# the recommendation: more storage, for the storage
		UI.plate(self, Vector2(330, 152), Vector2(104, 62))
		UI.text(self, "also bought", Vector2(335, 155), "ink", 0, false, true)
		UI.dither(self, Vector2(334, 168), Vector2(96, 1), true)
		UI.sprite(self, "cart_boxes", Vector2(334, 172))
		UI.text(self, "a box for your boxes", Vector2(361, 171), "ink", 70)
		UI.text(self, "€24.99", Vector2(361, 197), "alert_red", 0, false, true)
