extends Node
## Takes one picture of every stage, without playing through.
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var g = load("res://main.tscn").instantiate()
	add_child(g)
	g.mouse = Vector2(640, 380)
	g.set_word.assign(["N", "E", "W", "E", "S"])
	g.copy.set_line("NEWES")
	g.wetness = 0.5
	await get_tree().create_timer(0.8).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/room.png" % out)
	for s in ["set", "lock", "wet", "ink", "lay", "pull", "read", "wash"]:
		if s == "ink":
			g.shop.forme.reparent(g.shop.coffin); g.shop.forme.rotation = Vector3.ZERO; g.shop.forme.position = Vector3(0, 5.4, 0) * 0.01
			for i in g.ink.size(): g.ink[i] = 1.0
			g.refresh_maps()
		if s == "pull": g.shop.open_tympan(0); g.shop.open_frisket(0)
		if s == "read":
			for i in g.pressure.size(): g.pressure[i] = 1.0
			g.refresh_maps(); g.shop.open_tympan(1); g.shop.open_frisket(1)
			g.sheet_m.set_shader_parameter("is_printed", 1.0); g.pull = 0.0; g.run = 70.0; g.seat_bar(); g.seat_carriage()
		g.go(s); g.set_view(s); g.place_camera(0.0, true)
		g.set_word.assign(["N", "E", "W", "E", "S"])
		if s == "read": g.sheet_off = Vector2.ZERO; g.enter_read()
		if s == "pull": g.run = 10.0; g.seat_carriage(); g.pull = 0.0; g.seat_bar()
		await get_tree().create_timer(0.7).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, s])
		if s == "read": g.after_read(true); await get_tree().create_timer(1.6).timeout
		if s == "read": get_viewport().get_texture().get_image().save_png("%s/wait.png" % out)
	get_tree().quit()
