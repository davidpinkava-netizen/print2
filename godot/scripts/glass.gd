class_name Glass
extends Node3D
## A looking glass for the forme. What it shows is the forme drawn a second time from nearer by, only while the glass is out.

const R := 8.0                 # cm across from the middle to the rim
const HELD := 100.0            # cm above the floor
var lit_vp: SubViewport; var lit_cam: Camera3D; var vp: SubViewport; var cam: Camera3D
var rim: Node3D; var lens: TextureRect
var near := 2.5                # how many times larger
var mats := {}

func _init() -> void:
	lit_vp = SubViewport.new(); lit_vp.positional_shadow_atlas_size = 2048; add_child(lit_vp); lit_cam = Camera3D.new(); lit_cam.cull_mask = 1; lit_vp.add_child(lit_cam)
	vp = SubViewport.new(); vp.msaa_3d = Desk.rims(); add_child(vp); cam = Camera3D.new(); cam.cull_mask = 4; vp.add_child(cam)
	for c in [lit_cam, cam]: c.near = 0.05; c.far = 12
	rim = Node3D.new(); add_child(rim); var brass := Wood.mat({tone = 1.3, ang = 0.4, lo = 0.05, side = 0.7}); var horn := Wood.mat({wood = true, tone = 0.45, lo = 0.35})
	Wood.lathe(rim, [Vector2(R, -0.5), Vector2(R + 0.7, -0.5), Vector2(R + 1.0, 0), Vector2(R + 0.7, 0.5), Vector2(R, 0.5), Vector2(R, -0.5)], brass, 0, 0, 0, 72)
	var arm := Wood.group(rim); arm.rotation.y = -PI / 4
	var h := Wood.lathe(arm, [Vector2(0.01, 0), Vector2(0.7, 0.1), Vector2(0.75, 1.2), Vector2(0.45, 1.6), Vector2(0.55, 2.2), Vector2(0.95, 5.0), Vector2(0.9, 8.0), Vector2(0.6, 9.2), Vector2(0.01, 9.6)], horn, 0, 0, 0, 24); h.rotation.z = -PI / 2; h.position.x = (R + 0.8) * 0.01
	for m in rim.find_children("*", "MeshInstance3D", true, false): if m.layers == 1: m.layers = 8   # the glass does not see its own rim
	put_away()

func borrow(p: Plate) -> void: p.lit_cam.cull_mask = 1 | 8; lit_cam.environment = p.lit_cam.environment; cam.environment = p.cam.environment
func put_away() -> void:
	rim.visible = false; for v in [lit_vp, vp]: v.render_target_update_mode = SubViewport.UPDATE_DISABLED
	if is_instance_valid(lens): lens.visible = false

## Everything the glass is to show gets a third copy, engraved by the glass's own light picture.
func dress(root: Node) -> void:
	for m in root.find_children("*", "MeshInstance3D", true, false) + ([root] if root is MeshInstance3D else []):
		if m.layers != 2 or m.has_meta("seen"): continue
		m.set_meta("seen", true); var c := MeshInstance3D.new(); c.mesh = m.mesh; c.layers = 4; c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var k: Material = m.material_override
		if not mats.has(k): mats[k] = k.duplicate(); mats[k].set_shader_parameter("lit_tex", lit_vp.get_texture())
		c.material_override = mats[k]; m.add_child(c)
	if mats.size() > 200: mats.clear()

## The glass is held where the mouse is. to: the layer its picture is drawn on, over the boxes.
func hold(mouse: Vector2, eye: Camera3D, to: Control) -> void:
	var from := eye.project_ray_origin(mouse); var way := eye.project_ray_normal(mouse); if way.y > -0.1: put_away(); return
	var c := from + way * ((HELD * 0.01 - from.y) / way.y); var on := from + way * ((0.823 - from.y) / way.y); var up := -way
	var right := Vector3.RIGHT.slide(up).normalized(); rim.global_transform = Transform3D(Basis(right, up, right.cross(up)), c); rim.visible = true
	var r := eye.unproject_position(c + right * R * 0.01).distance_to(mouse); var high := eye.get_viewport().get_visible_rect().size.y
	if not is_instance_valid(lens):
		lens = TextureRect.new(); lens.mouse_filter = Control.MOUSE_FILTER_IGNORE; lens.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; lens.texture = vp.get_texture(); to.add_child(lens)
		var m := ShaderMaterial.new(); m.shader = preload("res://shaders/lens.gdshader"); lens.material = m
	var z := to.get_global_transform_with_canvas().get_scale().x; lens.visible = true; lens.size = Vector2.ONE * 2 * (r + 1) / z; lens.global_position = mouse / z - lens.size / 2
	var dots := clampi(int(2 * r * eye.get_window().size.y / high), 64, 900); var want := Vector2i(dots, dots)
	if vp.size != want: vp.size = want; lit_vp.size = want * 2
	for v in [lit_vp, vp]: v.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for k in [lit_cam, cam]: k.look_at_from_position(eye.global_position, on, eye.global_basis.y); k.fov = rad_to_deg(2 * atan(tan(deg_to_rad(eye.fov / 2)) * 2 * r / high / near))
