extends Node
## Portraits of the press and the things on it.
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var g = load("res://main.tscn").instantiate()
	add_child(g)
	await get_tree().create_timer(0.6).timeout
	g.stage = "still"
	var n := 0
	for v in [[Vector3(170, 150, 215), Vector3(0, 108, 5), 50.0], [Vector3(80, 175, 90), Vector3(0, 122, 0), 50.0], [Vector3(150, 60, 110), Vector3(10, 50, 0), 50.0], [Vector3(-70, 170, 110), Vector3(0, 140, 0), 55.0]]:
		g.cam.position = v[0] * 0.01; g.cam.look_at(v[1] * 0.01); g.cam.fov = v[2]
		g.set_process(false)
		g.lit_cam.global_transform = g.cam.global_transform; g.lit_cam.fov = v[2]
		g.light.position = Vector3(60, 165, 120) * 0.01; g.light.light_energy = 1.15
		for i in 4: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/press%d.png" % [out, n]); n += 1
	get_tree().quit()
