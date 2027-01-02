extends Node3D
## Pictures of the Devil's shape alone, in plain clay. Arguments: folder, then name:pose,turn(degrees),pitch,height seen(cm),middle y,middle z
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); var d := Devil.new(); add_child(d); d.tall = 230.0
	if a.size() > 1 and a[1] == "bones":   # how he stands in the cut, for tools/devil.py, which lays the cut's own white lines on him
		var o := {}; for q in Devil.DIALS: o[q[1]] = float(q[5])
		d.shape = o; d.pose(Devil.POSES.cut); var out := {}
		for i in d.skel.get_bone_count(): var t := d.skel.get_bone_global_pose(i) * d.skel.get_bone_rest(i).affine_inverse(); out[d.skel.get_bone_name(i)] = [t.basis.x.x, t.basis.y.x, t.basis.z.x, t.origin.x, t.basis.x.y, t.basis.y.y, t.basis.z.y, t.origin.y, t.basis.x.z, t.basis.y.z, t.basis.z.z, t.origin.z]
		var f := FileAccess.open(a[0] + "/devil_cut.json", FileAccess.WRITE); f.store_string(JSON.stringify(out)); f.close(); get_tree().quit(); return
	for m: MeshInstance3D in d.skel.get_children():
		if m.layers == 1: m.visible = false; continue
		var s := StandardMaterial3D.new(); s.albedo_color = Color(0.75, 0.72, 0.66); s.vertex_color_use_as_albedo = false; s.cull_mode = BaseMaterial3D.CULL_DISABLED; m.material_override = s; m.layers = 3
	var e := WorldEnvironment.new(); e.environment = Environment.new(); e.environment.background_mode = Environment.BG_COLOR; e.environment.background_color = Color.WHITE; e.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.environment.ambient_light_color = Color(0.35, 0.36, 0.42); add_child(e)
	var c := Camera3D.new(); c.projection = Camera3D.PROJECTION_ORTHOGONAL; c.near = 1.0; c.far = 2000.0; add_child(c); var l := DirectionalLight3D.new(); l.light_energy = 1.0; add_child(l)
	for w in a.slice(1):
		var q: PackedStringArray = w.get_slice(":", 1).split(","); d.pose(Devil.step(float(q[0].substr(2)), 1.0 if q[0].begins_with("ru") else 0.0, d.shape) if q[0].substr(0, 2) in ["go", "ru"] else Devil.POSES[q[0]]); var b := Basis(Vector3.UP, deg_to_rad(float(q[1]))) * Basis(Vector3.RIGHT, deg_to_rad(float(q[2])))
		var mid := Vector3(0, float(q[4]), float(q[5])); c.size = float(q[3]); c.global_transform = Transform3D(b, mid + b.z * 600.0); l.global_transform = Transform3D(b * Basis.from_euler(Vector3(-0.7, -0.6, 0)), Vector3.ZERO)
		for i in 3: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a[0], w.get_slice(":", 0)])
	get_tree().quit()
