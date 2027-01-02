extends Node
## Portraits of the press and the ink table: resting, with the tympan open, at the pull.
## godot --path . res://tests/joiner.tscn -- <folder> [names, by commas]
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var only := a[1].split(",") if a.size() > 1 else PackedStringArray()
	var g = load("res://main.tscn").instantiate(); add_child(g)
	await get_tree().create_timer(0.5).timeout
	g.stage = "still"; g.set_process(false); g.hud.visible = false
	print("joiner triangles ", Joiner.tris)
	g.shop.forme.reparent(g.shop.coffin); g.shop.forme.rotation = Vector3.ZERO; g.shop.forme.position = Vector3(0, 5.4, 0) * 0.01
	var pose := func(run: float, pull: float, open: float) -> void:
		g.run = run; g.pull = pull; g.seat_bar(); g.seat_carriage(); g.shop.open_tympan(open); g.shop.open_frisket(open)
	for v in [["whole", Vector3(175, 150, 235), Vector3(-5, 108, 15), 50.0, 70.0, 0.0, 1.0], ["pull", Vector3(100, 165, 130), Vector3(-8, 112, 5), 50.0, 10.0, 1.0, 0.0],
			["back", Vector3(-150, 140, -120), Vector3(0, 95, 10), 55.0, 10.0, 0.0, 0.0], ["head", Vector3(70, 175, 95), Vector3(0, 150, 0), 48.0, 10.0, 0.0, 0.0],
			["hose", Vector3(38, 118, 62), Vector3(0, 106, 0), 45.0, 10.0, 0.8, 0.0], ["bed", Vector3(75, 125, 165), Vector3(0, 82, 72), 50.0, 70.0, 0.0, 1.0],
			["half", Vector3(120, 95, 120), Vector3(5, 90, 70), 45.0, 70.0, 0.0, 0.5], ["low", Vector3(120, 45, 160), Vector3(0, 45, 40), 50.0, 10.0, 0.0, 0.0],
			["balls", Vector3(-45, 112, 112), Vector3(-78, 86, 72), 42.0, 10.0, 0.0, 0.0], ["table", Vector3(-30, 105, 165), Vector3(-80, 52, 72), 48.0, 10.0, 0.0, 0.0],
			["far", Vector3(260, 150, 270), Vector3(-10, 105, 20), 45.0, 10.0, 0.0, 0.0]]:
		if only.size() and not v[0] in only: continue
		pose.call(v[4], v[5], v[6])
		g.cam.position = v[1] * 0.01; g.cam.look_at(v[2] * 0.01); g.cam.fov = v[3]; g.cam.get_parent().follow()
		g.light.position = Vector3(70, 175, 130) * 0.01; g.light.light_energy = 1.15
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a[0], v[0]])
	get_tree().quit()
