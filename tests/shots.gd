extends Node
## Dev tool: run the real game in a window of a given size and save what it shows.
## STEPS="wait 3;shot a;start;mood 40;game 1;shot b" xvfb-run godot --path . --resolution 1920x950 res://tests/shots.tscn


func _ready() -> void:
	Tutorial.enabled = false
	var main: Control = load("res://scenes/main.tscn").instantiate()
	get_tree().root.add_child.call_deferred(main)
	await get_tree().create_timer(0.3).timeout
	seed(7)
	for step in OS.get_environment("STEPS").split(";"):
		var a := step.strip_edges().split(" ")
		match a[0]:
			"wait":
				await get_tree().create_timer(float(a[1])).timeout
			"start":
				main.title.start.emit(false)
				await get_tree().create_timer(2.0).timeout
			"drop":
				for i in int(a[1]):
					main.title.drop(randf() * main.view.x)
					await get_tree().create_timer(0.05).timeout
			"mood":
				GameState.set_mood(float(a[1]))
			"pile":
				for i in int(a[1]):
					GameState.add_to_pile(["pile_book", "pile_gift", "pile_bag", "pile_plush", "pile_perfume", "pile_mail"][i % 6])
			"clock":
				GameState.clock_min = float(a[1])
			"look":
				main.backdrop._look = int(a[1])
				main.backdrop._look_t = 99.0
				main.backdrop._train = -1.4
			"game":
				main._force(int(a[1]))
			"sizes":   # resize the running game many times; the scale on screen has to be the one _fit() chose
				var bad := 0
				for i in int(a[1]):
					var want := Vector2i(randi_range(640, 3400), randi_range(302, 1450))
					get_window().size = want
					for f in 4:
						await get_tree().process_frame
					var k: int = main.fit_scale(Vector2(get_window().size))
					var got: Vector2 = get_window().get_screen_transform().get_scale()
					if get_window().size != want or not got.is_equal_approx(Vector2(k, k)):
						bad += 1
						print("shot sizes: bad ", want, " ", get_window().size, " x", k, " got ", got)
				print("shot sizes: ", a[1], " tried, ", bad, " bad")
			"press":   # a method of the open window
				main._window.callv(a[1], Array(a.slice(2)).map(func(v): return v == "true" if v in ["true", "false"] else v))
			"agent":   # hired some days ago, with this much of each free time behind her
				GameState.start_crush("Teo Marchetti", "there you go")
				GameState.agent_hire()
				GameState.agent["since"] = GameState.day - 6
				GameState.agent["companies"] = ["Fenwick Rail", "Vantage Loop", "Bread, mostly"]
				GameState.agent["yes"] = 47
				GameState.agent["free"] = {"things": int(a[1]), "live": int(a[2]), "film": int(a[3])}
			"crush":   # by first name
				for n in GameState.crush_data()["people"]:
					if n.begins_with(a[1]):
						GameState.start_crush(n, "perfect")
			"story":   # story ping|mail id: open that thread or mail
				var pool: Array = PingGame.threads() if a[1] == "ping" else PostboxGame.mails()
				main._open_game(main.G.PING if a[1] == "ping" else main.G.POSTBOX, pool.filter(func(x): return x["id"] == a[2])[0])
			"uncrush":
				GameState._end_crush()
			"hobby":
				GameState.start_hobby(GameState.hobby_seed_ids()[0])
			"size":
				get_window().size = Vector2i(int(a[1]), int(a[2]))
				await get_tree().create_timer(0.5).timeout
			"tab":   # one tab of this kind in front
				main.monitor.browser.open_tab(a[1], true)
			"dream":   # a meeting she has drifted out of, with the dream ladder at step n
				GameState.start_crush("Teo Marchetti", "there you go")
				GameState.crush["heat"] = 10
				GameState.crush["dreams"] = int(a[1])
				main._open_game(GameState.Game.MEET, GameState.standup())
				await get_tree().create_timer(0.8).timeout
				main._window.set_mode("drift")
			"choose":
				main._window._dream.show_view(GameState.dream_choose(int(a[1])))
			"call":   # any method of the main scene
				main.callv(a[1], Array(a.slice(2)).map(func(x): return int(x) if x.is_valid_int() else x))
			"collapse":
				GameState.set_mood(0.0)
			"shot":
				await RenderingServer.frame_post_draw
				var img := get_viewport().get_texture().get_image()
				img.save_png(OS.get_environment("OUT") + "/" + a[1] + ".png")
				print("shot ", a[1], " ", img.get_size(), " window ", get_window().size)
	get_tree().quit()
