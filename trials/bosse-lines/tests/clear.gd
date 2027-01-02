extends Node
## Does anything poke through? Runs every edge of each moving part against the parts that stand still.
var g
func faces(root: Node, skip: Array) -> PackedVector3Array:
	var o := PackedVector3Array()
	for m in root.find_children("*", "MeshInstance3D", true, false):
		if m.layers != 2 or not m.mesh: continue
		var bad := false
		for s in skip: if s == m or s.is_ancestor_of(m): bad = true
		if bad: continue
		for v in m.mesh.get_faces(): o.append(m.global_transform * v)
	return o
func hit(what: String, a: PackedVector3Array, b: PackedVector3Array) -> void:
	var t := TriangleMesh.new(); t.create_from_faces(b); var n := 0; var where := AABB()
	for i in range(0, a.size(), 3):
		for k in 3:
			var h := t.intersect_segment(a[i + k], a[i + (k + 1) % 3])
			if h.size():
				if n == 0: where = AABB(h.position, Vector3.ZERO)
				where = where.expand(h.position); n += 1
	print(what, ": ", n, "" if n == 0 else "  from %s to %s" % [(where.position * 100).snappedf(0.1), (where.end * 100).snappedf(0.1)])
func _ready() -> void:
	g = load("res://main.tscn").instantiate(); add_child(g); g.set_process(false); await get_tree().process_frame
	var s = g.shop
	s.forme.reparent(s.coffin); s.forme.rotation = Vector3.ZERO; s.forme.position = Vector3(0, 5.4, 0) * 0.01
	var gir: Array = s.girths; var move: Array = [s.bar, s.platen, s.coffin, s.rounce, s.drum] + gir
	s.open_tympan(0); s.open_frisket(0)
	for p in [0.0, 0.3, 0.6, 1.0]:
		g.run = 10; g.pull = p; g.seat_bar(); g.seat_carriage()
		var still := faces(s.press, move)
		hit("pull %.1f bar / press" % p, faces(s.bar, []), still); hit("pull %.1f platen / press" % p, faces(s.platen, []), still); hit("pull %.1f platen / bed, tympan" % p, faces(s.platen, []), faces(s.coffin, []))
		hit("pull %.1f bar / bed" % p, faces(s.bar, []), faces(s.coffin, []))
	g.pull = 0; g.seat_bar()
	for r in [-14.0, 10.0, 40.0, 70.0]:
		g.run = r; g.seat_carriage()
		var still := faces(s.press, move)
		hit("run %d bed / press" % r, faces(s.coffin, []), still); hit("run %d rounce / press" % r, faces(s.rounce, []), still); hit("run %d rounce / bed" % r, faces(s.rounce, []), faces(s.coffin, []))
		hit("run %d bed / platen" % r, faces(s.coffin, []), faces(s.platen, []))
	for o in [0.0, 0.1, 0.5, 0.9, 1.0]:
		s.open_tympan(o); s.open_frisket(o)
		hit("tympan %.1f / bed" % o, faces(s.tympan, []), faces(s.coffin, [s.tympan])); hit("tympan %.1f / press" % o, faces(s.tympan, []), faces(s.press, [s.coffin]))
	get_tree().quit()
