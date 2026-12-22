class_name Browser
extends Control
## Tab strip + address bar + content. Tabs open themselves over time; closing them is the
## small, available relief, unless mood is low: then the x resists and the shops guilt-trip.

signal tab_closed(kind: String)
signal fomo(kind: String, line: String)   # a shop wants you back (M1-22); main shows it as a toast
signal hint(line: String)                 # a plain explanation for the player (M1-23)

var _sticky_hints := 0

const KINDS := ["cliptok", "reeltube", "scentvault", "cartgrave"]
const TITLES := {
	"cliptok": ["ClipTok · For You", "ClipTok · day in my life", "ClipTok · @deskgirlie", "ClipTok · 5 signs you"],
	"reeltube": ["ReelTube · rain on a tent, 10 h", "ReelTube · how I plan my week", "ReelTube · why everything feels", "ReelTube · cozy reset"],
	"scentvault": ["ScentVault · wishlist (14)", "ScentVault · Fig Leaf No. 3", "ScentVault · discovery sets"],
	"cartgrave": ["CartGrave · cart (4)", "CartGrave · storage boxes", "CartGrave · deals for you"],
	"threadbare": ["Threadbare · what does it mean", "Threadbare · t/signs", "Threadbare · t/hardtruths"],
}
const ADDRESS := {
	"cliptok": "cliptok › for you", "reeltube": "reeltube › watch", "scentvault": "scentvault › wishlist",
	"cartgrave": "cartgrave › cart", "threadbare": "threadbare › t/readingintoit", "": "new tab",
}
const MAX_TABS := 16
static var STRIP_W := 436.0

var tabs: Array[BrowserTab] = []
var active: BrowserTab
var interactive := true
var rng := RandomNumberGenerator.new()

var _strip: Control
var _address: Label
var _content: Control
var _view: Control
var _guilt: Control


func _ready() -> void:
	rng.seed = 4471
	size = Monitor.WIN.size
	STRIP_W = size.x - 8.0
	# chrome: tab strip (16) on the darkest layer, toolbar (16) on the active-tab colour
	UI.rect(self, Vector2.ZERO, Vector2(size.x, 16), "void")
	UI.rect(self, Vector2(0, 15), Vector2(size.x, 1), "ink")   # the strip's floor; the active tab opens through it
	_strip = Control.new()
	_strip.position = Vector2(4, 2)
	_strip.size = Vector2(STRIP_W, 14)
	add_child(_strip)
	UI.rect(self, Vector2(0, 16), Vector2(size.x, 16), "dusk")
	UI.rect(self, Vector2(0, 31), Vector2(size.x, 1), "ink")
	UI.text(self, "‹  ›", Vector2(7, 16), "mauve")
	UI.plate(self, Vector2(30, 18), Vector2(size.x - 38, 11))
	_address = UI.text(self, "", Vector2(36, 16), "paper_lilac")
	_content = Control.new()
	_content.position = Vector2(0, 32)
	_content.size = Vector2(size.x, size.y - 32)
	_content.clip_contents = true
	add_child(_content)
	_show_view("")


func _process(delta: float) -> void:
	if interactive and GameState.state == GameState.State.DESKTOP_IDLE:
		tick_shops(delta)


## The shops keep running while their tabs are open, looked at or not (M1-22).
func tick_shops(delta: float) -> void:
	var sh := GameState.shop
	var looking := active.kind if active and is_instance_valid(active) else ""
	if has_kind("cartgrave"):
		sh["deal_left"] -= delta
		if sh["deal_left"] <= 10.0 and not sh["warned"] and looking != "cartgrave":
			sh["warned"] = true
			fomo.emit("cartgrave", "your deal ends in 10 seconds.")
		if sh["deal_left"] <= 0.0:
			GameState.count("deals_missed")
			GameState.add_mood(-1.0)
			FeedViews.next_deal()
			fomo.emit("cartgrave", "you missed it. a new deal just started.")
		if looking == "cartgrave" and sh["stock"] > 0:
			sh["stock_in"] -= delta
			if sh["stock_in"] <= 0.0:
				sh["stock"] -= 1
				sh["stock_in"] = rng.randf_range(6.0, 13.0)
				sh["v"] += 1
				if sh["stock"] == 0:
					GameState.add_mood(-1.0)
	# the feeds keep showing the bottle you do not have
	if not sh.get("has_it", false) and (looking == "cliptok" or looking == "reeltube"):
		sh["it_in"] -= delta
		if sh["it_in"] <= 0.0:
			sh["it_in"] = rng.randf_range(60.0, 90.0)
			fomo.emit("scentvault", "everyone on your feed wears %s." % FeedViews.IT_NAME)
	if has_kind("scentvault"):
		var drops: Dictionary = sh["drops"]
		for i in drops.keys():
			drops[i] -= delta
			if drops[i] <= 0.0:
				drops.erase(i)
				GameState.count("deals_missed")
				GameState.add_mood(-0.5)
				sh["v"] += 1
		sh["drop_in"] -= delta
		if sh["drop_in"] <= 0.0:
			sh["drop_in"] = rng.randf_range(25.0, 35.0)
			var free: Array = []
			for i in range(5, FeedViews.IT_CARD):   # the it bottle is never on sale
				if not drops.has(i) and not sh["bought"].has(i):
					free.append(i)
			if not free.is_empty():
				var i: int = free[rng.randi() % free.size()]
				drops[i] = GameState.DROP_SECONDS
				sh["drops_seen"] = sh.get("drops_seen", 0) + 1
				sh["v"] += 1
				if looking != "scentvault":
					fomo.emit("scentvault", "%s is 20%% off. for now." % FeedViews.scent(i)[0])


func has_kind(kind: String) -> bool:
	for t in tabs:
		if t.kind == kind:
			return true
	return false


## A shop toast was pressed: bring its tab to the front.
func focus_kind(kind: String) -> void:
	for t in tabs:
		if t.kind == kind:
			_on_activate(t)
			return
	open_tab(kind)     # no tab for it yet: the toast opens one


func open_tab(kind: String = "", focus: bool = true, title: String = "") -> void:
	if tabs.size() >= MAX_TABS:
		return
	if kind == "":
		kind = KINDS[rng.randi() % KINDS.size()]
	var t := BrowserTab.new()
	var titles: Array = TITLES[kind]
	t.setup(kind, title if title != "" else titles[rng.randi() % titles.size()])
	t.activate.connect(_on_activate)
	t.close_requested.connect(_on_close_requested)
	_strip.add_child(t)
	tabs.append(t)
	_layout_tabs()
	Sfx.play("tab_open", rng.randf_range(0.95, 1.05))
	if focus or active == null:
		_set_active(t)


func _layout_tabs() -> void:
	if tabs.is_empty():
		return
	var w := clampf(floor(STRIP_W / tabs.size()), 12.0, 96.0)
	for i in tabs.size():
		tabs[i].position = Vector2(i * w, 0)
		tabs[i].set_width(w + 1)


func _set_active(t: BrowserTab) -> void:
	if active and is_instance_valid(active):
		active.set_active(false)
	active = t
	if t:
		t.set_active(true)
		_strip.move_child(t, -1)
		_show_view(t.kind)
	else:
		_show_view("")


func _show_view(kind: String) -> void:
	if _view:
		_view.queue_free()
	_view = FeedViews.build(kind, rng)
	_content.add_child(_view)
	_address.text = ADDRESS.get(kind, "")
	if kind == "threadbare":   # the board she's actually on (M1-38)
		_address.text = "threadbare › t/" + String(GameState.forum_thread().get("board", "readingintoit"))
	if _guilt:
		_content.move_child(_guilt, -1)


func _on_activate(t: BrowserTab) -> void:
	if not interactive:
		return
	Sfx.play("click")
	_set_active(t)


func _on_close_requested(t: BrowserTab) -> void:
	if not interactive or _guilt:
		return
	var tier := GameState.tier
	if t.sticky_left < 0:
		t.sticky_left = rng.randi_range(2, 3) if tier <= 1 else 0
	if t.sticky_left > 0:
		t.sticky_left -= 1
		Sfx.play("sticky", rng.randf_range(0.9, 1.1))
		if _sticky_hints < 2:
			_sticky_hints += 1
			hint.emit("low mood: tabs resist. keep clicking the x, it will close.")
		t.nudge_close()
		return
	if tier <= 2 and not t.guilt_passed and (t.kind == "cartgrave" or t.kind == "scentvault"):
		_show_guilt(t)
		return
	close_tab(t)


func close_tab(t: BrowserTab, reward: bool = true) -> void:
	var i := tabs.find(t)
	if i < 0:
		return
	tabs.remove_at(i)
	var spot := _strip.position + t.position + Vector2(t.size.x / 2.0, 7)
	var was_active := t == active
	t.queue_free()
	_layout_tabs()
	if was_active:
		active = null
		_set_active(tabs[mini(i, tabs.size() - 1)] if not tabs.is_empty() else null)
	if reward:
		Sfx.play("tab_close")
		Juice.win(self, spot, "closed")
		GameState.add_mood(GameState.TAB_CLOSE_LIFT[GameState.tier])
		GameState.count("tabs_closed")
		GameState.add_to_pile("pile_tab")
	tab_closed.emit(t.kind)


func _show_guilt(t: BrowserTab) -> void:
	_set_active(t)
	_guilt = Control.new()
	_guilt.size = _content.size
	UI.rect(_guilt, Vector2.ZERO, _guilt.size, "void").modulate.a = 0.6
	var gx := floorf((_guilt.size.x - 220.0) / 2.0)
	var panel := Assets.nine_rect("ui_window")
	panel.position = Vector2(gx, 62)
	panel.size = Vector2(220, 100)
	_guilt.add_child(panel)
	# an alert box: pinstripe title bar with the shop's name on a paper cut-out
	var bar := Assets.nine_rect("ui_titlebar")
	bar.position = Vector2(gx + 1, 63)
	bar.size = Vector2(216, 14)
	_guilt.add_child(bar)
	var shop := "CartGrave" if t.kind == "cartgrave" else "ScentVault"
	var sw := ceilf(Assets.font_label.get_string_size(shop.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, Assets.LABEL_SIZE).x)
	var sx := floorf(gx + (218.0 - sw) / 2.0)
	UI.rect(_guilt, Vector2(sx - 5, 64), Vector2(sw + 10, 12), "void")
	UI.text(_guilt, shop, Vector2(sx, 65), "lilac_light", 0, true)
	var line1: String
	var line2: String
	if t.kind == "cartgrave":
		line1 = "Leave your cart?"
		var left: int = GameState.shop.get("stock", 0)
		line2 = "%d items · €%.2f\n%s Your deal ends in %d s." % [FeedViews.cart().size(), FeedViews.cart_total(),
			"Only %d left of the storage boxes." % left if left > 0 else "The storage boxes just sold out.",
			ceili(GameState.shop.get("deal_left", 0.0))]
	else:
		line1 = "Leave your wishlist?"
		line2 = "14 scents saved.\nFig Leaf No. 3 is back in stock, for now."
		if FeedViews.edition_phase() == "live":
			line1 = "Leave the winter edition?"
			line2 = "It is never coming back.\nEnds in %s." % FeedViews.edition_countdown()
	UI.text(_guilt, line1, Vector2(gx + 10, 82), "white")
	UI.text(_guilt, line2, Vector2(gx + 10, 96), "paper_lilac", 200)
	UI.button(_guilt, "keep browsing", Vector2(gx + 10, 140), 96, func(): _dismiss_guilt(t, false))
	UI.button(_guilt, "leave anyway", Vector2(gx + 112, 140), 96, func(): _dismiss_guilt(t, true))
	_content.add_child(_guilt)


func _dismiss_guilt(t: BrowserTab, close: bool) -> void:
	if _guilt:
		_guilt.queue_free()
		_guilt = null
	if close and is_instance_valid(t):
		t.guilt_passed = true
		close_tab(t)
	else:
		GameState.add_mood(-1.0)


func set_interactive(b: bool) -> void:
	interactive = b
	if not b and _guilt:
		_dismiss_guilt(null, false)


func clear() -> void:
	for t in tabs.duplicate():
		close_tab(t, false)
