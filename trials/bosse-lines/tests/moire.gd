extends Node3D
## The moire test: a plaster wall, a barrel and the plank floor.
## -- <move> <out folder> [frames=24] [step=1.0] [single|crossed] ; moves: side, push, orbit, low (near-grazing floor), still
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var move: String = a[0]; var out: String = a[1]
	var n := int(a[2]) if a.size() > 2 else 24
	var step := float(a[3]) if a.size() > 3 else 1.0
	DirAccess.make_dir_recursive_absolute(out)
	Wood.crossed = not (a.size() > 4 and a[4] == "single")
	var plate := Plate.new(); add_child(plate)
	plate.cam.make_current()
	plate.lights().position = Vector3(1.45, 1.5, 0.2)
	Shop.floor_boards(self, 580, 480, 54, 60)
	Wood.box(self, 580, 270, 4, Shop.plaster(), 54, 130, -150)
	Shop.cask(self, 0, 0, -60, 24, 66)
	for i in n:
		var s := i * step
		var eye := Vector3(70, 130, 150); var look := Vector3(10, 45, -70)
		match move:
			"side": eye.x -= s * 1.0; look.x -= s * 1.0                       # 1 cm a frame
			"push": eye = eye.lerp(look, s * 0.012)                            # about 3 cm a frame
			"orbit": eye = Vector3(0, 45, -60) + (eye - Vector3(0, 45, -60)).rotated(Vector3.UP, deg_to_rad(-0.75 * s)); look = Vector3(0, 45, -60)
			"low": eye = Vector3(60 - s, 22, 170); look = Vector3(0, 30, -60)
		plate.cam.fov = 50.0
		plate.cam.look_at_from_position(eye * Wood.CM, look * Wood.CM)
		plate.follow()
		for k in 2: await get_tree().process_frame
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/%03d.png" % [out, i])
		if move == "still": plate.lit_vp.get_texture().get_image().save_png(out + "/grey.png")
	get_tree().quit()
