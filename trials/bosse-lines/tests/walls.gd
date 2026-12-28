extends Node
## Looks at the plaster walls from several places in the line trial. -- <out folder>
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var t = load("res://trial.tscn").instantiate(); add_child(t); t.set_process(false); t.back.hide()
	var i := 0
	for v in [[Vector3(120, 165, 215), Vector3(10, 95, 0)], [Vector3(200, 150, 60), Vector3(-120, 120, -150)], [Vector3(40, 150, 240), Vector3(-200, 130, -40)]]:
		t.plate.cam.look_at_from_position(v[0] * Wood.CM, v[1] * Wood.CM); t.plate.follow()
		for k in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%d.png" % [out, i]); i += 1
	get_tree().quit()
