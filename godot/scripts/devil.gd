class_name Devil
extends Node3D
## The Devil of the witchfinder's woodcut, in the round. The body is sculpted by tools/devil.py; here he gets his bones and his poses.
## Inside he is measured in cm, 230 to the tips of his horns, and faces +z; `tall` makes him as many metres high as the dream wants.

const FILE := "res://models/devil.bin"
const HIGH := 230.0
## hips: where the hips stand; lean, turn, roll: how the whole body is held; waist, chest, neck, head: each bent on the one below it
## (x nods forward, y turns to his left, z leans over); foot_l, foot_r: where the ankle is, and how far the heel is up; hand: where the
## wrist is; hang: how the hand itself is bent; plume: each piece of the ragged tail bent on the last.
const POSES := {
	cut = {hips = Vector3(0, 95, -20), lean = 2.0, waist = Vector3(4, 8, 0), chest = Vector3(4, 10, 0), neck = Vector3(-9, 4, 0), head = Vector3(3, 44, -4), jaw = Vector3(0, 0, 0),
		foot_l = [Vector3(13, 24, 25), -0.36, 0.34], foot_r = [Vector3(-14, 6, -39), 0.10, 0.0], hand_l = Vector3(26, 111, 66), hand_r = Vector3(-14, 134, 88), hang = Vector3(6, 0, 0), plume = [Vector3(), Vector3()]},
	stand = {hips = Vector3(2, 93, -16), waist = Vector3(4, 0, 0), chest = Vector3(6, 6, 0), neck = Vector3(4, 6, 0), head = Vector3(2, 14, 8),
		foot_l = [Vector3(20, 6, 6), 0.0], foot_r = [Vector3(-17, 18, -20), 0.5], hand_l = Vector3(27, 112, 66), hand_r = Vector3(-25, 121, 60), hang = Vector3(34, 0, 0), plume = [Vector3(), Vector3()]},
	walk = {hips = Vector3(0, 90, -12), lean = 5.0, turn = 6.0, waist = Vector3(5, -8, 0), chest = Vector3(6, -10, 0), neck = Vector3(-4, 8, 0), head = Vector3(-6, 6, 0),
		foot_l = [Vector3(16, 6, 34), -0.10], foot_r = [Vector3(-16, 16, -48), 0.62], hand_l = Vector3(36, 92, 40), hand_r = Vector3(-30, 112, 88), hang = Vector3(8, 0, 0), plume = [Vector3(6, -4, 0), Vector3(6, -6, 0)]},
	fours = {hips = Vector3(0, 86, -46), lean = 56.0, waist = Vector3(8, 0, 0), chest = Vector3(6, 0, 0), neck = Vector3(-34, 0, 0), head = Vector3(-30, 0, 0),
		foot_l = [Vector3(24, 6, -18), 0.1], foot_r = [Vector3(-24, 14, -92), 0.75], hand_l = Vector3(34, 20, 46), hand_r = Vector3(-30, 20, 92), hang = Vector3(40, 0, 0), plume = [Vector3(-10, 0, 0), Vector3(-10, 0, 0)]},
	rear = {hips = Vector3(4, 94, -14), lean = -6.0, turn = -14.0, roll = 5.0, waist = Vector3(-6, 8, 3), chest = Vector3(4, 12, 6), neck = Vector3(14, 4, 0), head = Vector3(4, 4, -10),
		foot_l = [Vector3(24, 6, 22), 0.0], foot_r = [Vector3(-21, 10, -38), 0.35], hand_l = Vector3(66, 198, 48), hand_r = Vector3(-42, 124, 84), hang = Vector3(20, 0, 0), plume = [Vector3(8, 0, 0), Vector3(10, 0, 0)]}}

## What can be altered in him: [page, name, words, least, most, as he was made]. The designer's own choice is kept in data/devil.json.
const DIALS := [
	["Head", "head", "Head", 0.6, 1.6, 1.0], ["Head", "muzzle", "Muzzle, length", 0.5, 1.7, 1.0], ["Head", "muzzle_fat", "Muzzle, thickness", 0.5, 1.6, 1.0], ["Head", "jaw", "Jaw", 0.4, 1.6, 1.0], ["Head", "gape", "Mouth open", -14.0, 40.0, 0.0],
	["Head", "ears", "Ears", 0.3, 1.8, 1.0], ["Head", "ears_out", "Ears stand out", -30.0, 70.0, 0.0], ["Head", "lock", "Forelock, height", 0.3, 2.0, 1.0], ["Head", "lock_fat", "Forelock, breadth", 0.4, 2.0, 1.0], ["Head", "horn", "Horns, length", 0.0, 2.2, 1.0], ["Head", "horn_fat", "Horns, thickness", 0.4, 2.2, 1.0], ["Head", "eyes", "Eyes, size", 0.4, 2.2, 1.0], ["Head", "eyes_lit", "Eyes, light", 0.0, 1.5, 1.0],
	["Body", "stoop", "Stoop", -30.0, 40.0, 0.0], ["Body", "neck", "Neck, length", 0.5, 2.0, 1.0], ["Body", "neck_fat", "Neck, thickness", 0.5, 1.6, 1.0], ["Body", "hump", "Hump", 0.6, 1.5, 1.0], ["Body", "chest", "Chest", 0.7, 1.4, 1.0], ["Body", "waist", "Waist", 0.5, 1.6, 1.0], ["Body", "hips", "Hips", 0.6, 1.5, 1.0], ["Body", "plume", "Ragged tail", 0.1, 2.0, 1.0],
	["Limbs", "arm", "Arms, length", 0.6, 1.5, 1.0], ["Limbs", "arm_fat", "Arms, thickness", 0.5, 1.6, 1.0], ["Limbs", "hand", "Hands", 0.5, 2.0, 1.0], ["Limbs", "haunch", "Haunches", 0.6, 1.5, 1.0], ["Limbs", "shank", "Shanks, length", 0.5, 1.6, 1.0], ["Limbs", "shank_fat", "Shanks, thickness", 0.4, 2.2, 1.0], ["Limbs", "foot", "Feet", 0.5, 2.0, 1.0],
	["Hide", "hair", "Hair, length", 0.0, 2.5, 1.0], ["Hide", "traced", "The cut's own lines", 0.0, 1.0, 1.0], ["Hide", "traced_fat", "The cut's lines, breadth", 0.0, 1.0, 0.35], ["Hide", "many", "Strokes, how many", 0.0, 1.0, 0.42], ["Hide", "broad", "Strokes, breadth", 0.1, 1.5, 0.45], ["Hide", "long", "Strokes, length", 0.2, 1.0, 0.85], ["Hide", "bend", "Strokes, across the lock", -1.0, 1.0, 0.35], ["Hide", "fine", "Fine hairs", 0.0, 1.0, 0.25], ["Hide", "scales", "Scales on the skin", 0.0, 1.0, 0.2], ["Hide", "black", "Blackness", 0.0, 1.0, 0.6],
	["Hide", "head_white", "White lines on the head", 0.0, 1.0, 0.0], ["Hide", "smear", "Ink, how far it smears", 0.0, 3.0, 1.0],
	["Walk", "stride", "Length of step", 0.5, 1.4, 1.0], ["Walk", "lift", "How high the feet go", 0.0, 2.0, 1.0], ["Walk", "sway", "From side to side", 0.0, 2.5, 1.0], ["Walk", "bob", "Up and down", 0.0, 2.5, 1.0], ["Walk", "thrust", "The head juts out", 0.0, 2.5, 1.0], ["Walk", "arms_up", "Arms raised", 0.0, 1.6, 1.0], ["Walk", "arms_out", "Arms, how far before him", 0.3, 1.3, 1.0], ["Walk", "arms_wide", "Arms, how far apart", 0.3, 2.5, 1.0], ["Walk", "hand_bend", "Hands, how bent", -40.0, 60.0, 0.0], ["Walk", "swipe", "He strikes at you", 0.0, 1.6, 1.0], ["Walk", "swing", "The arms go with the step", 0.0, 2.5, 1.0], ["Walk", "wag", "The tail swings", 0.0, 2.5, 1.0],
	["Pose", "nod", "Head up or down", -50.0, 50.0, 0.0], ["Pose", "look", "Head left or right", -90.0, 90.0, 0.0], ["Pose", "tilt", "Head on one side", -45.0, 45.0, 0.0]]
const INKED := ["traced", "traced_fat", "eyes_lit", "hair", "many", "broad", "long", "bend", "fine", "scales", "black", "head_white"]   # what the shader sees to
static func made() -> Dictionary:
	var o := {}; for q in DIALS: o[q[1]] = float(q[5])
	if FileAccess.file_exists("res://data/devil.json"):
		var d = JSON.parse_string(FileAccess.get_file_as_string("res://data/devil.json")); if d is Dictionary: for k in d: if o.has(k): o[k] = float(d[k])
	return o

static var skin_mesh: ArrayMesh; static var bones := []   # [name, parent, joint]
var bone := {}
var skel: Skeleton3D
var mat: ShaderMaterial
var grey: ShaderMaterial; var flat: ShaderMaterial
var shape := made():
	set(v): shape = v; if skel: ink(); pose(posed)
var posed := {}
var lies := {}             # which way each bone lies, y along it
var tall := 2.3:
	set(v): tall = v; scale = Vector3.ONE * v / HIGH

static func load_body() -> void:
	if skin_mesh: return
	var f := FileAccess.open(FILE, FileAccess.READ); f.get_32(); var head := f.get_32(); var all := f.get_32(); var raw := f.get_buffer(f.get_length() - 12).decompress(all, FileAccess.COMPRESSION_GZIP)
	var hd: Dictionary = JSON.parse_string(raw.slice(0, head).get_string_from_utf8()); var o := [head]; var cut := func(n_: int) -> PackedByteArray: o[0] += n_; return raw.slice(o[0] - n_, o[0])
	for b in hd.bones: bones.append([b[0], int(b[1]), Vector3(b[2][0], b[2][1], b[2][2])])
	var n := int(hd.verts); var a := []; a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = (cut.call(n * 12) as PackedByteArray).to_vector3_array(); a[Mesh.ARRAY_NORMAL] = (cut.call(n * 12) as PackedByteArray).to_vector3_array(); a[Mesh.ARRAY_TEX_UV] = (cut.call(n * 8) as PackedByteArray).to_vector2_array()
	a[Mesh.ARRAY_COLOR] = (cut.call(n * 16) as PackedByteArray).to_color_array(); a[Mesh.ARRAY_BONES] = (cut.call(n * 16) as PackedByteArray).to_int32_array(); a[Mesh.ARRAY_WEIGHTS] = (cut.call(n * 16) as PackedByteArray).to_float32_array(); a[Mesh.ARRAY_TANGENT] = (cut.call(n * 16) as PackedByteArray).to_float32_array(); a[Mesh.ARRAY_TEX_UV2] = (cut.call(n * 8) as PackedByteArray).to_vector2_array(); a[Mesh.ARRAY_INDEX] = (cut.call(int(hd.tris) * 12) as PackedByteArray).to_int32_array()
	var of_head := []; for b in bones: of_head.append(1.0 if b[0] in ["head", "snout", "jaw", "crest", "horns", "earL", "earR", "eyeL", "eyeR"] else 0.0)
	var c: PackedColorArray = a[Mesh.ARRAY_COLOR]; var bi: PackedInt32Array = a[Mesh.ARRAY_BONES]; var bw: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
	for i in n: c[i].a = minf(of_head[bi[i * 4]] * bw[i * 4] + of_head[bi[i * 4 + 1]] * bw[i * 4 + 1] + of_head[bi[i * 4 + 2]] * bw[i * 4 + 2] + of_head[bi[i * 4 + 3]] * bw[i * 4 + 3], 1.0)   # how much of the head a corner is
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_CUSTOM0] = (cut.call(n * 12) as PackedByteArray).to_float32_array()   # where on the woodcut each corner lies, and how far that is to be trusted
	skin_mesh = ArrayMesh.new(); skin_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)

## The bones hang on nothing: each is told where it is, how it is turned and how much it is stretched, so that a long arm does not make a long hand.
func _init() -> void:
	load_body(); skel = Skeleton3D.new(); add_child(skel); var skin := Skin.new()
	for i in bones.size(): bone[bones[i][0]] = i
	var along := {neck = "head", armL = "foreL", armR = "foreR", foreL = "handL", foreR = "handR", thighL = "shinL", thighR = "shinR", shinL = "shankL", shinR = "shankR", shankL = "footL", shankR = "footR"}
	for i in bones.size():
		var k: String = bones[i][0]; var d: Vector3 = joint(along[k]) - joint(k) if along.has(k) else Vector3(0, -0.45, 0.89) if k == "snout" else Vector3(0, -0.67, 0.74) if k == "jaw" else Vector3.UP
		lies[k] = Joiner.facing(d); skel.add_bone(k); skel.set_bone_rest(i, Transform3D(lies[k], joint(k))); skin.add_bind(i, Transform3D(lies[k], joint(k)).affine_inverse())
	mat = ShaderMaterial.new(); mat.shader = preload("res://shaders/devil.gdshader"); mat.set_shader_parameter("lit_tex", Wood.lit); mat.set_shader_parameter("lines_tex", preload("res://art/dream/devil_lines.png")); mat.set_shader_parameter("paper_tex", preload("res://art/paper.png"))
	grey = ShaderMaterial.new(); grey.shader = preload("res://shaders/devil_grey.gdshader")
	for k in 2:
		var m := MeshInstance3D.new(); m.mesh = skin_mesh; m.skin = skin; skel.add_child(m); m.skeleton = NodePath(".."); m.custom_aabb = AABB(Vector3(-200, -30, -250), Vector3(400, 380, 500))
		m.material_override = mat if k == 0 else grey; m.layers = 2 if k == 0 else 1; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if k == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	flat = ShaderMaterial.new(); flat.shader = preload("res://shaders/devil_flat.gdshader"); var o := MeshInstance3D.new(); o.mesh = skin_mesh; o.skin = skin; skel.add_child(o); o.skeleton = NodePath(".."); o.custom_aabb = AABB(Vector3(-200, -30, -250), Vector3(400, 380, 500)); o.material_override = flat; o.layers = 4; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # his mere outline, for shade.gd
	for k in 3:   # three fainter prints of him, each a little later than the last
		var z := Skeleton3D.new(); add_child(z); for i in bones.size(): z.add_bone(bones[i][0]); z.set_bone_rest(i, skel.get_bone_rest(i))
		var m := MeshInstance3D.new(); m.mesh = skin_mesh; m.skin = skin; z.add_child(m); m.skeleton = NodePath(".."); m.custom_aabb = AABB(Vector3(-200, -30, -250), Vector3(400, 380, 500)); m.layers = 2; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var w := ShaderMaterial.new(); w.shader = preload("res://shaders/smear.gdshader"); w.set_shader_parameter("much", 0.56 - 0.09 * k); w.set_shader_parameter("turn_", k * 7.0); m.material_override = w; z.visible = false; smears.append([z, w])
	tall = tall; ink(); pose(POSES.stand)

## The wet ink that drags after him: `fast` is how fast he comes on, in metres a second. Standing still he is clean.
var smears := []; var gone_by := []; var gone_t := 0.0
func smear(dt: float, fast: float) -> void:
	gone_t += dt; var now := []
	for i in bones.size(): now.append([skel.get_bone_pose_position(i), skel.get_bone_pose_rotation(i), skel.get_bone_pose_scale(i)])
	gone_by.push_front([gone_t, now]); while gone_by.size() > 2 and gone_t - gone_by[-1][0] > 0.6: gone_by.pop_back()
	var much: float = shape.get("smear", 1.0) * smoothstep(0.3, 2.5, fast)
	for k in 3:
		var z: Skeleton3D = smears[k][0]; z.visible = much > 0.03
		if not z.visible: continue
		var late := 0.042 * (k + 1) * much; var a: Array = gone_by[-1]; var b: Array = gone_by[-1]
		for j in gone_by.size() - 1: if gone_t - gone_by[j + 1][0] >= late: a = gone_by[j]; b = gone_by[j + 1]; break
		var f := clampf(inverse_lerp(a[0], b[0], gone_t - late), 0.0, 1.0) if a[0] != b[0] else 0.0
		for i in bones.size(): z.set_bone_pose_position(i, (a[1][i][0] as Vector3).lerp(b[1][i][0], f)); z.set_bone_pose_rotation(i, (a[1][i][1] as Quaternion).slerp(b[1][i][1], f)); z.set_bone_pose_scale(i, a[1][i][2])
		z.position.z = -fast * late / tall * HIGH * 0.5

func ink() -> void:
	for k in INKED: mat.set_shader_parameter(k + "_", shape[k])
	grey.set_shader_parameter("hair_", shape.hair); flat.set_shader_parameter("hair_", shape.hair)
	for q in smears: q[1].set_shader_parameter("hair_", shape.hair)

## How much a bone is stretched: across, along, across.
func stretch(k: String) -> Vector3:
	var s := shape; var b := k.trim_suffix("L").trim_suffix("R"); var h: float = s.head
	match b:
		"head": return Vector3.ONE * h
		"snout": return Vector3(s.muzzle_fat, s.muzzle, s.muzzle_fat) * h
		"jaw": return Vector3.ONE * h * s.jaw
		"ear": return Vector3.ONE * h * s.ears
		"eye": return Vector3.ONE * h * s.eyes
		"crest": return Vector3(s.lock_fat, s.lock, s.lock_fat) * h
		"horns": return Vector3(s.horn_fat, s.horn, s.horn_fat) * h
		"neck": return Vector3(s.neck_fat, s.neck, s.neck_fat)
		"chest": return Vector3.ONE * s.chest
		"hump": return Vector3.ONE * s.chest * s.hump
		"waist": return Vector3(s.waist, 1.0, s.waist)
		"pelvis": return Vector3(s.hips, 1.0, s.hips)
		"plume1", "plume2": return Vector3.ONE * s.plume
		"arm", "fore": return Vector3(s.arm_fat, s.arm, s.arm_fat)
		"hand": return Vector3.ONE * s.hand
		"thigh": return Vector3(s.haunch, 1.0, s.haunch)
		"shin": return Vector3(sqrt(s.haunch), 1.0, sqrt(s.haunch))
		"shank": return Vector3(s.shank_fat, s.shank, s.shank_fat)
		"foot": return Vector3.ONE * s.foot
	return Vector3.ONE
## From one joint to the next, on a bone that has been stretched.
func reach(from: String, to: String) -> Vector3: var a: Basis = lies[from]; return a * ((a.inverse() * (joint(to) - joint(from))) * stretch(from))

func joint(k: String) -> Vector3: return bones[bone[k]][2]
static func bend(v: Vector3) -> Basis: return Basis.from_euler(v * PI / 180.0)
## A bone that lay along `was`, its knee towards `knee0`, now lies along `now` with its knee towards `knee`.
static func swung(was: Vector3, knee0: Vector3, now: Vector3, knee: Vector3) -> Basis:
	var fr := func(d: Vector3, k: Vector3) -> Basis: d = d.normalized(); var x := d.cross(k).normalized(); return Basis(x, d, x.cross(d))
	return fr.call(now, knee) * (fr.call(was, knee0) as Basis).inverse()

## A foot of which only the place and the heel are told: how its toes then point.
static func whole(f: Array) -> Array: return f if f.size() > 2 else [f[0], f[1], maxf(f[1], 0.0) * 0.8 + minf(f[1], 0.0) * 1.6]

## Between two poses: 0 is the first, 1 the second.
static func between(a: Dictionary, b: Dictionary, k: float) -> Dictionary:
	var o := {}
	for key in b.keys() + a.keys():
		var none = Vector3.ZERO if (a if a.has(key) else b)[key] is Vector3 else 0.0   # what one of them does not say is at rest
		var p = a.get(key, a.hang if key.begins_with("hang") else none); var q = b.get(key, b.hang if key.begins_with("hang") else none)
		if p is Array:
			if key.begins_with("foot"): p = whole(p); q = whole(q)
			var l := []; for i in p.size(): l.append(lerp(p[i], q[i], k))
			o[key] = l
		else: o[key] = lerp(p, q, k)
	return o

## The same pose seen in a glass.
static func other(p: Dictionary) -> Dictionary:
	var o := p.duplicate(true); var t := Vector3(1, -1, -1); var h := Vector3(-1, 1, 1)
	for k in ["waist", "chest", "neck", "head"]: o[k] = p[k] * t
	for k in ["turn", "roll"]: o[k] = -p.get(k, 0.0)
	o.hips = p.hips * h; o.foot_l = [p.foot_r[0] * h, p.foot_r[1]]; o.foot_r = [p.foot_l[0] * h, p.foot_l[1]]; o.hand_l = p.hand_r * h; o.hand_r = p.hand_l * h; o.plume = p.plume.map(func(v): return v * t)
	return o

## Walking, on the legs of a wading bird: `k` counts double steps, the left foot comes down at 0 and the right at a half. `haste` is 0 at a
## walk and 1 at a run; `s` is his shape, whose page "Walk" says how far, how high and how loosely he goes.
static func reach_of(haste: float, s: Dictionary) -> float: return lerpf(40.0, 54.0, haste) * s.get("stride", 1.0)   # how far before and behind him a foot is on the ground
static func rests(haste: float) -> float: return lerpf(0.62, 0.40, haste)                                              # for how much of the double step it is there
static func stride(high: float, haste := 0.0, s := {}) -> float: return 2.0 * reach_of(haste, s) / rests(haste) * high / HIGH   # metres to a double step
## A value that goes from one [time, value] to the next, gently.
static func through(keys: Array, t: float) -> float:
	for i in keys.size() - 1: if t <= keys[i + 1][0]: return lerpf(keys[i][1], keys[i + 1][1], smoothstep(keys[i][0], keys[i + 1][0], t))
	return keys[-1][1]
static func step(k: float, haste := 0.0, s := {}) -> Dictionary:
	var far := reach_of(haste, s); var rest := rests(haste); var lift: float = lerpf(16.0, 20.0, haste) * s.get("lift", 1.0); var p := {}
	for i in 2:
		var x := 1.0 if i == 0 else -1.0; var t := fposmod(k + 0.5 * i, 1.0); var z: float; var up: float; var toes: float; var y := 6.0
		if t < rest:   # on the ground it goes back evenly; the heel comes up last, over the toes
			var u := t / rest; z = lerpf(far, -far, u); toes = through([[0.0, -0.14], [0.14, 0.0], [0.70, 0.0], [1.0, 0.70]], u); up = lerpf(-0.30, 0.42, u) + 0.25 * smoothstep(0.7, 1.0, u)
		else:          # lifted with hanging toes, held a moment in the air, reached out, and set down
			var u := (t - rest) / (1.0 - rest); z = through([[0.0, -far], [0.80, far + 5.0], [1.0, far]], u); toes = through([[0.0, 0.70], [0.25, 0.85], [0.60, 0.30], [0.86, -0.20], [1.0, -0.14]], u); up = through([[0.0, 0.67], [0.34, 0.95], [0.78, -0.36], [1.0, -0.30]], u)
			y += lift * smoothstep(0.0, 0.42, u) * (1.0 - smoothstep(0.60, 1.0, u)); x *= 1.0 + 0.30 * sin(u * PI)
		var toe: float = 27.0 * s.get("foot", 1.0); y += toe * sin(maxf(toes, 0.0)); z += toe * (1.0 - cos(toes)) * 0.6 if toes > 0.0 else 0.0
		p["foot_l" if i == 0 else "foot_r"] = [Vector3(16.0 * x, y, z - 8.0), up, toes]
	# The body is one stiff mass. It drops onto the foot that comes down, stays there a moment, is heaved up over it, and waits: no part of it swings on a wave of its own.
	var half := fposmod(k * 2.0, 1.0); var on := sin((k - rest * 0.5 + 0.25) * TAU) * 2.4; on /= sqrt(1.0 + on * on) * 0.923; var ahead := cos(k * TAU)   # on: 1 when he stands on the left, -1 on the right
	var hit := lerpf(through([[0.0, 0.0], [0.10, 1.0], [0.26, 0.85], [0.58, 0.0], [1.0, 0.0]], half), through([[0.0, 0.2], [0.18, 1.0], [0.55, 0.0], [0.80, -0.2], [1.0, 0.2]], half), haste)
	var up_ := lerpf(through([[0.0, 0.0], [0.30, 0.0], [0.64, 1.0], [0.86, 1.0], [1.0, 0.0]], half), through([[0.0, 0.2], [0.18, 0.0], [0.62, 1.0], [0.80, 1.0], [1.0, 0.2]], half), haste)
	var sway: float = s.get("sway", 1.0); var bob: float = s.get("bob", 1.0); var arms: float = s.get("swing", 1.0); var q := fposmod(k * 2.0 - 0.06, 1.0)
	var jut: float = through([[0.0, -1.0], [0.18, 1.0], [0.34, 1.0], [1.0, -1.0]], q) * s.get("thrust", 1.0) * lerpf(1.0, 0.5, haste)   # a hen's head: thrust forward, then it stays where it is while the body goes on
	p.hips = Vector3(on * 4.0 * sway * lerpf(1.0, 0.5, haste), lerpf(91.0, 88.0, haste) + bob * (up_ * lerpf(2.0, 4.0, haste) - hit * lerpf(4.0, 6.0, haste)), -10.0 + hit * 1.5)
	p.lean = lerpf(6.0, 20.0, haste) + hit * 3.0 * bob; p.turn = -ahead * lerpf(5.0, 8.0, haste); p.roll = on * 2.6 * sway
	# the arms are held up before him, claws open; every step one of them is drawn back and strikes across, right and left by turns, and lands with the foot
	var blow: float = s.get("swipe", 1.0); var raised: float = s.get("arms_up", 1.0); var twist := 0.0; var reach_ := {}
	for i in 2:
		var x := 1.0 if i == 0 else -1.0; var v := fposmod(k + (0.5 if i == 0 else 0.0) + 0.02, 1.0)   # the left strikes at a half, as the right foot falls
		var back_ := through([[0.0, 0.0], [0.14, 0.0], [0.30, -0.35], [0.62, 1.0], [0.80, 1.0], [0.96, 0.0], [1.0, 0.0]], v)   # drawn back
		var hit_ := through([[0.0, 1.0], [0.10, 1.0], [0.42, 0.0], [0.80, 0.0], [0.97, 1.0], [1.0, 1.0]], v)                      # and struck
		back_ *= blow; hit_ *= blow; twist += x * (back_ * 9.0 - hit_ * 9.0)
		var held: Vector3 = POSES.cut.hand_l if i == 0 else POSES.cut.hand_r + Vector3(-7.0, 0, 0)   # held as in the print: one claw low before him, the other higher and farther
		var rest_ := Vector3(held.x * s.get("arms_wide", 1.0), held.y + 34.0 * (raised - 1.0), held.z * s.get("arms_out", 1.0)) + Vector3(0, 0, -x * ahead * 9.0 * arms)
		reach_[x] = rest_ + Vector3(x * (38.0 * back_ - 34.0 * hit_), 14.0 * back_ - 30.0 * hit_, -22.0 * back_ + 14.0 * hit_) + Vector3(p.hips.x, p.hips.y - 91.0, 12.0 * haste)
		p["hang_l" if i == 0 else "hang_r"] = Vector3(s.get("hand_bend", 0.0) + lerpf(12.0, 0.0, raised) - 26.0 * back_ + 34.0 * hit_, 0, 0)
	p.hand_l = reach_[1.0]; p.hand_r = reach_[-1.0]; p.hang = Vector3.ZERO
	p.waist = Vector3(4.0, ahead * 3.0 + twist * 0.4, -on * 1.2 * sway); p.chest = Vector3(5.0 + hit * 1.5 * bob, ahead * 3.0 + twist * 0.6, -on * 1.2 * sway)
	p.neck = Vector3(-3.0 - 12.0 * haste + jut * 8.0, (-ahead - twist) * 0.6, 0); p.head = Vector3(-2.0 - 10.0 * haste - jut * 6.5 - hit * 3.0 * bob, (-ahead - twist) * 0.4, 0)   # his face stays on you
	var wag: float = s.get("wag", 1.0); p.plume = [Vector3(-hit * 5.0, -ahead * 4.0, 0) * wag, Vector3(-hit * 7.0, -cos(k * TAU - 0.7) * 5.0, 0) * wag]
	return p

## Standing: he only breathes, and tilts his head at you, like a hen.
static func still(t: float) -> Dictionary:
	var p: Dictionary = POSES.stand.duplicate(true); var b := sin(t * 1.3); p.chest += Vector3(b * 1.2, 0, 0); p.neck -= Vector3(b * 0.8, 0, 0)
	p.head += Vector3(0, 0, 9.0 * (smoothstep(-0.12, 0.12, sin(t * 0.55)) * 2.0 - 1.0)); return p

func pose(p: Dictionary) -> void:
	posed = p; p = p.duplicate(true); var sh := shape
	p.hips += Vector3(0, 38.0 * (sh.shank - 1.0), 0); p.waist += Vector3(sh.stoop * 0.4, 0, 0); p.chest += Vector3(sh.stoop * 0.6, 0, 0); p.neck -= Vector3(sh.stoop * 0.5, 0, 0); p.head += Vector3(sh.nod - sh.stoop * 0.3, sh.look, sh.tilt)
	p.jaw = p.get("jaw", Vector3.ZERO) + Vector3(sh.gape, 0, 0); p.earL = Vector3(0, 0, sh.ears_out); p.earR = Vector3(0, 0, -sh.ears_out)
	var g := {}; var at := {}   # how each bone is turned, and where its joint is
	g.pelvis = bend(Vector3(p.get("lean", 0.0), p.get("turn", 0.0), p.get("roll", 0.0))); at.pelvis = p.hips
	for q in [["waist", "pelvis"], ["chest", "waist"], ["hump", "chest"], ["neck", "chest"], ["head", "neck"], ["snout", "head"], ["jaw", "head"], ["crest", "head"], ["horns", "head"], ["eyeL", "head"], ["eyeR", "head"], ["earL", "head"], ["earR", "head"]]:
		at[q[0]] = at[q[1]] + g[q[1]] * reach(q[1], q[0]); g[q[0]] = g[q[1]] * bend(p.get(q[0], Vector3.ZERO))
	var last := "pelvis"
	for i in 2: var k := "plume%d" % (i + 1); at[k] = at[last] + g[last] * reach(last, k); g[k] = g[last] * bend(p.plume[i]); last = k
	for s in ["L", "R"]:
		var x := 1.0 if s == "L" else -1.0; var low: String = s.to_lower()
		# the leg: the foot is where it is, the heel above it, and the knee goes where it must
		var hip: Vector3 = at.pelvis + g.pelvis * reach("pelvis", "thigh" + s); var foot: Vector3 = p["foot_" + low][0] + Vector3(0, 6.0 * (sh.foot - 1.0), 0); var up: float = p["foot_" + low][1]
		var sk := -reach("shank" + s, "foot" + s); var hock := foot + Basis(Vector3.RIGHT, up) * sk
		var fwd := Vector3(x * 0.45, 0, 1); var knee := elbow(hip, hock, joint("thigh" + s).distance_to(joint("shin" + s)), joint("shin" + s).distance_to(joint("shank" + s)), fwd)
		var k0 := Vector3(0, 0, 1); var pin := (hock - hip).cross(fwd)   # the pin of the hinge: both bones turn on it, however high the knee is lifted
		at["thigh" + s] = hip; g["thigh" + s] = swung(joint("shin" + s) - joint("thigh" + s), k0, knee[0] - hip, pin.cross(knee[0] - hip))
		at["shin" + s] = knee[0]; g["shin" + s] = swung(joint("shank" + s) - joint("shin" + s), k0, knee[1] - knee[0], pin.cross(knee[1] - knee[0]))
		at["shank" + s] = knee[1]; g["shank" + s] = swung(-sk, k0, foot - knee[1], Vector3(0, 0, 1))
		at["foot" + s] = foot; g["foot" + s] = Basis(Vector3.UP, x * 0.18) * Basis(Vector3.RIGHT, whole(p["foot_" + low])[2])
		# the arm the same, the elbow out and back
		var top: Vector3 = at.chest + g.chest * reach("chest", "arm" + s); var out: Vector3 = g.chest * (p.get("elbow_" + low, Vector3(x * 0.5, -1.0, -0.35)) as Vector3)
		var e0 := Vector3(x * 0.75, -0.6, -0.4); var el := elbow(top, p["hand_" + low], reach("arm" + s, "fore" + s).length(), reach("fore" + s, "hand" + s).length(), out)
		var pin2: Vector3 = (el[1] - top).cross(out); at["arm" + s] = top; g["arm" + s] = swung(joint("fore" + s) - joint("arm" + s), e0, el[0] - top, pin2.cross(el[0] - top))
		at["fore" + s] = el[0]; g["fore" + s] = swung(joint("hand" + s) - joint("fore" + s), e0, el[1] - el[0], pin2.cross(el[1] - el[0]))
		at["hand" + s] = el[1]; g["hand" + s] = (g["fore" + s] as Basis) * bend(p.get("hang_" + low, p.hang) * Vector3(1, x, x))
		if p.has("lie_" + low): g["hand" + s] = Basis((g["hand" + s] as Basis).orthonormalized().get_rotation_quaternion().slerp((p["lie_" + low][0] as Basis).get_rotation_quaternion(), p["lie_" + low][1]))   # laid on something: the hand keeps its own way, whatever the arm does
	for i in bones.size():
		var k: String = bones[i][0]; skel.set_bone_pose_position(i, at[k]); skel.set_bone_pose_rotation(i, ((g[k] as Basis).orthonormalized() * (lies[k] as Basis)).get_rotation_quaternion()); skel.set_bone_pose_scale(i, stretch(k))

## Where the joint between two bones lies, and how far they reach: [the joint, the far end].
static func elbow(a: Vector3, b: Vector3, l1: float, l2: float, way: Vector3) -> Array:
	var d := b - a; var r := clampf(d.length(), absf(l1 - l2) + 1.0, l1 + l2 - 0.5); var n := d.normalized(); b = a + n * r
	var x := (l1 * l1 - l2 * l2 + r * r) / (2.0 * r); var side := (way - n * way.dot(n)).normalized()
	return [a + n * x + side * sqrt(maxf(l1 * l1 - x * x, 0.0)), b]
