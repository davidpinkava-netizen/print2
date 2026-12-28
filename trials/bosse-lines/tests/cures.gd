extends Node
## One wall under each cure of the line trial. -- <out folder>
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var t = load("res://trial.tscn").instantiate(); add_child(t); t.set_process(false); t.back.hide()
	t.plate.cam.look_at_from_position(Vector3(120, 165, 215) * Wood.CM, Vector3(-60, 120, -60) * Wood.CM); t.plate.follow()
	for i in 5:
		t.cured(i)
		for k in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%d.png" % [out, i])
	get_tree().quit()
