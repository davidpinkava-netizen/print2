extends Node
## Counts triangles and times the building of the press.
func _ready() -> void:
	var g = load("res://main.tscn").instantiate(); add_child(g)
	for r in [["press, table", g.shop.press], ["balls", g.shop.balls], ["whole shop", g.shop]]:
		var n := 0; var c := 0
		for m in r[1].find_children("*", "MeshInstance3D", true, false):
			if m.layers == 2 and m.mesh: n += m.mesh.get_faces().size() / 3; c += 1
		print(r[0], ": triangles ", n, ", meshes ", c)
	var t := Time.get_ticks_msec(); g.shop.make_press(); print("building the press takes ms ", Time.get_ticks_msec() - t)
	get_tree().quit()
