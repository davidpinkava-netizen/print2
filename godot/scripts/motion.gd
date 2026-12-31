class_name Motion
## How things move when a hand moves them: taken up before they are carried, trailing a little on the way, set down last of all;
## and how a sheet of paper gives in the air.
const CM := 0.01

static func smooth(v: float) -> float: v = clampf(v, 0.0, 1.0); return v * v * v * (v * (v * 6.0 - 15.0) + 10.0)

## From where it is to `to` (cm, in its parent), up by `high` on the way and turned to `turn`. It lags behind the hand and then swings through.
static func carry(n: Node3D, to: Vector3, turn: Quaternion, high: float, t: float, lean := 0.10) -> Tween:
	var a := n.position; var b := to * CM; var qa := n.quaternion; var flat := (b - a) * Vector3(1, 0, 1)
	var ax := Vector3.UP.cross(flat.normalized()) if flat.length() > 0.02 else Vector3.RIGHT; var tw := n.create_tween()
	tw.tween_method(func(v: float):
		var go := smooth((v - 0.06) / 0.88); var up := smoothstep(0.0, 0.42, v) - smoothstep(0.56, 1.0, v)
		n.position = a.lerp(b, go) + Vector3(0, up * high * CM, 0)
		n.quaternion = Quaternion(ax, -lean * sin(TAU * v) * sin(PI * v)) * qa.slerp(turn, smooth(v / 0.9)), 0.0, 1.0, t)
	return tw

## The shape of a sheet of paper, w by d cm: `droop` its two ends hanging from the hands, `curl` its foot lifted, `wave` the air
## running under it. It gives only to the side it is seen from, never into what lies behind it. All in cm; all 0 is flat. The drawing and the light have to see the same sheet.
const NX := 6; const NZ := 14
static func bend(n: MeshInstance3D, w: float, d: float, droop := 0.0, curl := 0.0, wave := 0.0, phase := 0.0) -> void:
	var pts := PackedVector3Array(); var uvs := PackedVector2Array(); var nors := PackedVector3Array(); var ids := PackedInt32Array()
	var high := func(x: float, u: float) -> float: return (droop * (1.0 - u * u) + curl * pow(maxf(0.0, u + 0.2) / 1.2, 2.0) * (1.0 + 0.25 * x) + wave * (1.0 + sin(u * 3.4 + phase + 0.5 * x)) * (0.35 + 0.65 * u * u)) * CM
	for j in NZ + 1:
		for i in NX + 1:
			var x := 2.0 * i / NX - 1.0; var u := 2.0 * j / NZ - 1.0; var y: float = high.call(x, u)
			pts.append(Vector3(x * w / 2 * CM, y, u * d / 2 * CM)); uvs.append(Vector2((x + 1) / 2, (u + 1) / 2))
			nors.append(Vector3(0, 1, -(high.call(x, u + 0.02) - high.call(x, u - 0.02)) / (0.02 * d * CM)).normalized())
			if i < NX and j < NZ: var k := j * (NX + 1) + i; ids.append_array([k, k + 1, k + NX + 1, k + 1, k + NX + 2, k + NX + 1])
	var arr := []; arr.resize(Mesh.ARRAY_MAX); arr[Mesh.ARRAY_VERTEX] = pts; arr[Mesh.ARRAY_NORMAL] = nors; arr[Mesh.ARRAY_TEX_UV] = uvs; arr[Mesh.ARRAY_INDEX] = ids
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	n.mesh = m; for c in n.get_children(): if c is MeshInstance3D: c.mesh = m

## A sheet taken up by one end and carried from a to wherever `goal` says, round by `via`, bending as it goes. `seen` is told how far it has come.
static func leaf(n: MeshInstance3D, size: Vector2, a: Transform3D, goal: Callable, via: Vector3, t: float, turned := 0.92, seen := Callable()) -> Tween:
	var qa := a.basis.get_rotation_quaternion(); n.global_transform = a; var tw := n.create_tween()
	tw.tween_method(func(v: float):
		var b: Transform3D = goal.call(); var e := smooth(v * 0.94 + 0.06 * v * v); var q := qa.slerp(b.basis.get_rotation_quaternion(), smooth((v - 0.05) / (turned - 0.05)))
		n.global_transform = Transform3D(Basis(q), a.origin.lerp(via, e).lerp(via.lerp(b.origin, e), e))
		var air := sin(PI * clampf(v / turned, 0.0, 1.0)); bend(n, size.x, size.y, 3.6 * air * air, 7.0 * smoothstep(0.0, 0.16, v) * (1.0 - smoothstep(0.16, 0.62 * turned, v)), 1.7 * air, v * 11.0)
		if seen.is_valid(): seen.call(v), 0.0, 1.0, t)
	return tw

## What is carried throws no hard shadow, only a soft one that follows it.
static func lift_shadow(n: Node3D, size: Vector2) -> Callable:
	var had := []
	for g in n.find_children("*", "GeometryInstance3D", true, false): if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF: had.append([g, g.cast_shadow]); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var s := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(4, 3, 4); s.mesh = bm; s.layers = 1; s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; s.top_level = true
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/softshade.gdshader"); m.render_priority = 10; m.set_shader_parameter("half_", size / 2 * CM); s.material_override = m; n.add_child(s)
	var follow := func(much: float):
		if not is_instance_valid(s): return
		if much < 0.0:
			s.queue_free()
			for h in had: if is_instance_valid(h[0]): h[0].cast_shadow = h[1]
			return
		s.global_position = n.global_position; m.set_shader_parameter("mid", n.global_position); m.set_shader_parameter("much", much)
	follow.call(0.0); return follow
