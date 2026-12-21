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
		UI.rect(self, Vector2(132, 92), Vector2(180, 14), "screen_dark")
		UI.text(self, "search or type an address", Vector2(137, 94), "screen_light")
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


class ScentVaultView extends Control:
	func _init(rng: RandomNumberGenerator) -> void:
		size = Vector2(W, H)
		UI.rect(self, Vector2.ZERO, size, "lilac_light")
		UI.text(self, "SCENTVAULT", Vector2(8, 5), "dusk", 0, true)
		UI.text(self, "wishlist (14)", Vector2(370, 4), "mauve_dark")
		for i in 10:
			var col := i % 5
			var row := i / 5
			var p := Vector2(8 + col * 87, 20 + row * 104)
			UI.rect(self, p, Vector2(82, 98), "white")
			UI.sprite(self, "pile_perfume", p + Vector2(31, 14), 2)
			UI.text(self, SCENTS[i][0], p + Vector2(4, 64), "dusk", 76)
			UI.text(self, "€%d" % SCENTS[i][1], p + Vector2(4, 84), "mauve_dark")
			if i == 0:
				UI.text(self, "back in stock", p + Vector2(4, 2), "alert_red")


class CartGraveView extends Control:
	func _init(rng: RandomNumberGenerator) -> void:
		size = Vector2(W, H)
		UI.rect(self, Vector2.ZERO, size, "white")
		UI.text(self, "CARTGRAVE", Vector2(8, 5), "ink", 0, true)
		UI.text(self, "your cart", Vector2(8, 20), "dusk")
		var n := 4 + rng.randi() % 3
		for i in n:
			var y := 34 + i * 20
			UI.rect(self, Vector2(8, y), Vector2(16, 16), ["mauve", "leaf", "amber_light", "screen_mid", "ink", "peach"][i % 6])
			UI.text(self, CART[i][0], Vector2(30, y + 3), "ink")
			UI.text(self, "x%d" % CART[i][1], Vector2(230, y + 3), "mauve_dark")
			UI.text(self, "€%.2f" % (CART[i][1] * CART[i][2]), Vector2(270, y + 3), "ink")
		var total := FeedViews.cart_total(n)
		UI.rect(self, Vector2(8, 34 + n * 20), Vector2(310, 1), "paper_lilac")
		UI.text(self, "total  €%.2f" % total, Vector2(214, 38 + n * 20), "ink")
		UI.rect(self, Vector2(330, 34), Vector2(106, 70), "lilac_light")
		UI.text(self, "free shipping from €%d" % (ceili(total / 100.0) * 100 + 50), Vector2(334, 38), "dusk", 98)
		UI.rect(self, Vector2(334, 68), Vector2(98, 1), "paper_lilac")
		UI.text(self, "2 items almost sold out", Vector2(334, 72), "alert_red", 98)
