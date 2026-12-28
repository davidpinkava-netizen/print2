extends Node
## The bars, cards and the sheet in the hand use the room's own ink and paper, and nothing else.
func _ready() -> void:
	var g = load("res://main.tscn").instantiate(); add_child(g)
	var m: ShaderMaterial = Wood.mat({})
	var ink = RenderingServer.shader_get_parameter_default(m.shader.get_rid(), "ink")
	var bad := 0
	for s in ["card", "sheet2d"]:
		var sh: Shader = load("res://shaders/%s.gdshader" % s)
		var a = RenderingServer.shader_get_parameter_default(sh.get_rid(), "inkc")
		var b = RenderingServer.shader_get_parameter_default(sh.get_rid(), "paperc")
		for c in [[a, ink], [a, g.hud.INK], [b, g.hud.PAPER]]:
			var x := Vector3(c[0].x, c[0].y, c[0].z) if c[0] is Vector3 else Vector3(c[0].r, c[0].g, c[0].b)
			var y := Vector3(c[1].x, c[1].y, c[1].z) if c[1] is Vector3 else Vector3(c[1].r, c[1].g, c[1].b)
			var ok := x.distance_to(y) < 0.01
			if not ok: bad += 1
			print("  ok   " if ok else "FAIL ", s, " ", x, " ", y)
	for p in [g.hud.copy_card, g.hud.read_panel]:
		var ok: bool = p.material is ShaderMaterial and p.material.get_shader_parameter("paper_tex") != null
		if not ok: bad += 1
		print("  ok   a card is real paper" if ok else "FAIL a card is flat")
	print("COLOURS: all well" if bad == 0 else "COLOURS: %d wrong" % bad)
	get_tree().quit(bad)
