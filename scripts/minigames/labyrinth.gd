class_name LabyrinthGame
extends Minigame
## Room chore. Top-down maze of her room, seeded per day. Chores begin at the right edge, the bin
## is top left. Trash is picked up by walking over it. Sentimental things ask what to do with
## them; at mood tier <= 1 binning is blocked and the thing goes onto the Pile of Life instead.
## Arrow keys / WASD, or click a tile to walk there.

const T := 12
const COLS := 35
const ROWS := 19
const ORIGIN := Vector2(10, 0)
const STEP_TIME := 0.085

var seed_value := 1
var grid: Array = []              # [y][x] bool walkable
var items: Dictionary = {}        # Vector2i -> {"kind": "trash"|"sentimental", "data":..., "node": TextureRect}
var player := Vector2i.ZERO
var bin_tile := Vector2i(1, 1)
var carried := 0
var trash_total := 0
var _path: Array[Vector2i] = []
var _move_t := 0.0
var _player_node: TextureRect
var _prompt: Control
var _status: Label
var _room: Dictionary = {}
var _tiles: Control


func setup(day: int) -> void:
	seed_value = day * 101 + 7


func _ready() -> void:
	build_frame("HOME · YOUR ROOM")
	var f := FileAccess.open("res://data/room_items.json", FileAccess.READ)
	if f:
		var d = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_room = d
	_generate()
	_tiles = Control.new()
	_tiles.position = ORIGIN
	_tiles.size = Vector2(COLS * T, ROWS * T)
	_tiles.draw.connect(_draw_tiles)
	_tiles.mouse_filter = Control.MOUSE_FILTER_STOP
	_tiles.gui_input.connect(_on_tiles_input)
	body.add_child(_tiles)
	for p in items:
		var it: Dictionary = items[p]
		var sid: String = "lab_trash" if it["kind"] == "trash" else it["data"]["sprite"]
		var n := UI.sprite(_tiles, sid, Vector2(p * T))
		var ts := n.texture.get_size()
		n.position = (Vector2(p * T) + (Vector2(T, T) - ts) / 2.0).floor()
		it["node"] = n
	UI.sprite(_tiles, "lab_bin", Vector2(bin_tile * T))
	_player_node = UI.sprite(_tiles, "lab_player", Vector2(player * T))
	_status = UI.text(body, "", Vector2(10, 229), "paper_lilac")
	UI.text(body, "chores begin here", Vector2(COLS * T - 76, 229), "mauve")
	_update_status()


# ---------------------------------------------------------------- generation
func _generate() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	grid.clear()
	for y in ROWS:
		var row := []
		row.resize(COLS)
		row.fill(false)
		grid.append(row)
	var cw := (COLS - 1) / 2
	var ch := (ROWS - 1) / 2
	var start_cell := Vector2i(cw - 1, ch / 2)
	var stack: Array[Vector2i] = [start_cell]
	var seen := {start_cell: true}
	_open(start_cell * 2 + Vector2i.ONE)
	var dirs := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
	while not stack.is_empty():
		var c: Vector2i = stack[-1]
		var options: Array[Vector2i] = []
		for d in dirs:
			var n: Vector2i = c + d
			if n.x >= 0 and n.y >= 0 and n.x < cw and n.y < ch and not seen.has(n):
				options.append(n)
		if options.is_empty():
			stack.pop_back()
			continue
		var n := options[rng.randi() % options.size()]
		seen[n] = true
		_open(c * 2 + Vector2i.ONE + (n - c))
		_open(n * 2 + Vector2i.ONE)
		stack.append(n)
	# a few loops so a wrong turn is not a full backtrack
	for i in 10:
		var x := rng.randi_range(1, COLS - 2)
		var y := rng.randi_range(1, ROWS - 2)
		if (x + y) % 2 == 1 and not grid[y][x]:
			if (grid[y][x - 1] and grid[y][x + 1]) or (grid[y - 1][x] and grid[y + 1][x]):
				_open(Vector2i(x, y))
	# entrance on the right edge, bin top left
	var entry := start_cell * 2 + Vector2i.ONE + Vector2i.RIGHT
	_open(entry)
	player = entry
	bin_tile = Vector2i(1, 1)
	# dead ends sorted by walking distance from the entrance
	var dist := _bfs_dist(player)
	var dead: Array[Vector2i] = []
	for cy in ch:
		for cx in cw:
			var t := Vector2i(cx * 2 + 1, cy * 2 + 1)
			if t == bin_tile or t == start_cell * 2 + Vector2i.ONE:
				continue
			var exits := 0
			for d in dirs:
				if _walkable(t + d):
					exits += 1
			if exits == 1:
				dead.append(t)
	dead.sort_custom(func(a, b): return dist.get(a, 0) < dist.get(b, 0))
	var sentimental: Array = _room.get("sentimental", [])
	for i in sentimental.size():
		if dead.is_empty():
			break
		var idx := clampi(int(float(i + 1) / (sentimental.size() + 1) * dead.size()), 0, dead.size() - 1)
		items[dead[idx]] = {"kind": "sentimental", "data": sentimental[i]}
		dead.remove_at(idx)
	var free_cells: Array[Vector2i] = []
	for p in dist:
		if p != player and p != bin_tile and not items.has(p) and (p.x % 2 == 1 and p.y % 2 == 1):
			free_cells.append(p)
	free_cells.sort()
	for i in int(_room.get("trash_count", 6)):
		if free_cells.is_empty():
			break
		var k := rng.randi() % free_cells.size()
		items[free_cells[k]] = {"kind": "trash"}
		free_cells.remove_at(k)
		trash_total += 1


func _open(p: Vector2i) -> void:
	grid[p.y][p.x] = true


func _walkable(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < COLS and p.y < ROWS and grid[p.y][p.x]


func _bfs_dist(from: Vector2i) -> Dictionary:
	var dist := {from: 0}
	var q: Array[Vector2i] = [from]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if _walkable(n) and not dist.has(n):
				dist[n] = dist[c] + 1
				q.append(n)
	return dist


func _path_to(goal: Vector2i) -> Array[Vector2i]:
	var prev := {player: player}
	var q: Array[Vector2i] = [player]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if c == goal:
			break
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if _walkable(n) and not prev.has(n):
				prev[n] = c
				q.append(n)
	var out: Array[Vector2i] = []
	if not prev.has(goal):
		return out
	var c := goal
	while c != player:
		out.push_front(c)
		c = prev[c]
	return out


# ---------------------------------------------------------------- drawing
func _draw_tiles() -> void:
	var floor_t := Assets.tex("lab_floor")
	var wall_t := Assets.tex("lab_wall")
	for y in ROWS:
		for x in COLS:
			_tiles.draw_texture(floor_t if grid[y][x] else wall_t, Vector2(x * T, y * T))


# ---------------------------------------------------------------- movement
func _on_tiles_input(e: InputEvent) -> void:
	if _prompt or _done:
		return
	if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var t := Vector2i(((e as InputEventMouseButton).position / T).floor())
		if _walkable(t):
			_path = _path_to(t)


func _process(delta: float) -> void:
	if _prompt or _done:
		return
	_move_t -= delta
	if _move_t > 0.0:
		return
	var d := Vector2i.ZERO
	if Input.is_action_pressed("ui_left") or Input.is_physical_key_pressed(KEY_A):
		d = Vector2i.LEFT
	elif Input.is_action_pressed("ui_right") or Input.is_physical_key_pressed(KEY_D):
		d = Vector2i.RIGHT
	elif Input.is_action_pressed("ui_up") or Input.is_physical_key_pressed(KEY_W):
		d = Vector2i.UP
	elif Input.is_action_pressed("ui_down") or Input.is_physical_key_pressed(KEY_S):
		d = Vector2i.DOWN
	var target := player
	if d != Vector2i.ZERO:
		_path.clear()
		target = player + d
	elif not _path.is_empty():
		target = _path.pop_front()
	if target != player and _walkable(target):
		player = target
		_move_t = STEP_TIME
		create_tween().tween_property(_player_node, "position", Vector2(player * T), STEP_TIME * 0.9)
		_arrive()


func _arrive() -> void:
	if player == bin_tile:
		_path.clear()
		_bin_prompt()
		return
	if not items.has(player):
		return
	var it: Dictionary = items[player]
	if it["kind"] == "trash":
		carried += 1
		Sfx.play("pickup")
		it["node"].queue_free()
		items.erase(player)
		_update_status()
	else:
		_path.clear()
		_item_prompt(player, it)


func _update_status() -> void:
	_status.text = "trash picked up %d/%d · the bin is top left" % [carried, trash_total]


# ---------------------------------------------------------------- prompts
func _panel(h: float) -> Control:
	_prompt = Control.new()
	_prompt.position = Vector2(80, 228 - h)
	_prompt.size = Vector2(280, h)
	_prompt.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := Assets.nine_rect("ui_window")
	bg.size = _prompt.size
	_prompt.add_child(bg)
	body.add_child(_prompt)
	return _prompt


func _close_prompt() -> void:
	if _prompt:
		_prompt.queue_free()
		_prompt = null
	_move_t = 0.2


func _item_prompt(at: Vector2i, it: Dictionary) -> void:
	var p := _panel(64)
	var data: Dictionary = it["data"]
	UI.sprite(p, data["sprite"], Vector2(8, 8))
	UI.text(p, data["text"], Vector2(30, 5), "lilac_light", 242)
	if tier() <= 1:
		var lines: Array = _room.get("blocked_lines", ["Not today."])
		UI.text(p, lines[randi() % lines.size()], Vector2(30, 31), "mauve")
		var b := UI.button(p, "bin it", Vector2(8, 44), 70, func(): pass)
		b.disabled = true
		UI.button(p, "put it down somewhere", Vector2(84, 44), 140, func(): _resolve(at, it, "pile"))
	else:
		UI.button(p, "keep it", Vector2(8, 44), 70, func(): _resolve(at, it, "keep"))
		UI.button(p, "bin it", Vector2(84, 44), 70, func(): _resolve(at, it, "bin"))


func _resolve(at: Vector2i, it: Dictionary, how: String) -> void:
	var data: Dictionary = it["data"]
	match how:
		"keep":
			GameState.add_mood(1.0)
			GameState.count("items_kept")
		"bin":
			GameState.add_mood(3.0)
			GameState.count("items_binned")
			Sfx.play("bin")
		"pile":
			GameState.add_mood(-2.0)
			GameState.count("items_piled")
			GameState.add_to_pile(data["sprite"])
	it["node"].queue_free()
	items.erase(at)
	_close_prompt()


func _bin_prompt() -> void:
	var p := _panel(52)
	UI.text(p, str(_room.get("bin_prompt", "did you trash anything?")), Vector2(8, 5), "white")
	var line := "nothing." if carried == 0 else "%d bits of trash. it's something." % carried
	if carried == trash_total and trash_total > 0:
		line = "all of it. the floor is visible again."
	UI.text(p, line, Vector2(8, 17), "paper_lilac", 264)
	UI.button(p, "done for today", Vector2(8, 32), 96, _finish_room)
	UI.button(p, "keep cleaning", Vector2(110, 32), 92, _close_prompt)


func _finish_room() -> void:
	if carried > 0:
		Sfx.play("bin")
		GameState.add_mood(carried * 1.0)
		GameState.count("items_binned", carried)
	carried = 0
	_close_prompt()
	finish()
