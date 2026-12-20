class_name FeedViews
## Content shown in the browser for each escapist tab. Built from sprites, palette rects and text.

const W := 444.0
const H := 233.0

const CLIP_CAPTIONS := [
	"POV: it's sunday 23:40 and you remember monday",
	"day in my life (corporate edition)",
	"5 signs you're not lazy, just tired",
	"organizing my fridge for 40 minutes",
	"he said 'you seem stressed' so I",
	"what I eat in a day when I forget to eat",
	"rating office snacks 1-10",
	"this sound but it's my inbox",
	"quiet quitting? I'm loud staying",
	"tiny apartment reset, no talking",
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
	var _cards: Array[Control] = []
	var _rng: RandomNumberGenerator
	var _phone: Control
	var _scroll := 0.0
	const CARD_H := 74.0

	func _init(rng: RandomNumberGenerator) -> void:
		_rng = rng
		size = Vector2(W, H)
		clip_contents = true
		UI.rect(self, Vector2.ZERO, size, "ink")
		UI.text(self, "following", Vector2(120, 8), "mauve")
		UI.text(self, "for you", Vector2(282, 8), "white")
		_phone = Control.new()
		_phone.position = Vector2(170, 0)
		_phone.size = Vector2(104, H)
		_phone.clip_contents = true
		add_child(_phone)
		for i in 5:
			_add_card(i * CARD_H)

	func _add_card(y: float) -> void:
		var c := Control.new()
		c.position = Vector2(0, y)
		c.size = Vector2(104, CARD_H - 2)
		c.clip_contents = true
		var accents := ["screen_mid", "mood_5_bruise", "wood", "sketch_ink", "mauve_dark", "mood_3_dull_amber"]
		UI.rect(c, Vector2.ZERO, c.size, accents[_rng.randi() % accents.size()])
		UI.rect(c, Vector2(0, c.size.y - 30), Vector2(104, 30), "void")
		UI.text(c, CLIP_CAPTIONS[_rng.randi() % CLIP_CAPTIONS.size()], Vector2(3, c.size.y - 30), "lilac_light", 98)
		var views := UI.text(c, "%d.%dk" % [_rng.randi_range(1, 980), _rng.randi_range(0, 9)], Vector2(3, 2), "white")
		views.size.x = 97.0
		views.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_phone.add_child(c)
		_cards.append(c)

	func _process(delta: float) -> void:
		for c in _cards:
			c.position.y -= delta * 9.0
		if _cards[0].position.y < -CARD_H:
			var c: Control = _cards.pop_front()
			c.queue_free()
			_add_card(_cards[-1].position.y + CARD_H)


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
			UI.rect(self, Vector2(308, y), Vector2(44, 25), ["screen_mid", "mood_2_bruise_lilac", "sketch_ink", "wood"][i])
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
		UI.rect(self, Vector2(330, 34), Vector2(106, 60), "lilac_light")
		UI.text(self, "free shipping from €%d" % (ceili(total / 100.0) * 100 + 50), Vector2(334, 38), "dusk", 98)
		UI.text(self, "2 items almost sold out", Vector2(334, 64), "alert_red", 98)
