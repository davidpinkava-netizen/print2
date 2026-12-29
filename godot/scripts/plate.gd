class_name Plate
extends Node3D
## The two drawings: a grey one, larger than the screen, holding light (red) and contours (green),
## and the engraved one the player sees, which reads it.
static var over := 2.0    # how many times larger than the screen it is, up to Desk.most()
var lit_vp: SubViewport
var lit_cam: Camera3D
var cam: Camera3D
var flame: OmniLight3D
var grey_day: OmniLight3D; var sunbeam: SpotLight3D

## How far the evening has come: 0 by day, 1 when one candle is the only light in the house.
func dusk(k: float) -> void:
	grey_day.light_energy = 0.09 * (1.0 - k); sunbeam.light_energy = 1.6 * (1.0 - k); lit_cam.environment.ambient_light_energy = lerpf(0.09, 0.012, k)
	flame.omni_range = lerpf(7.0, 4.6, k); flame.omni_attenuation = lerpf(1.35, 1.7, k)

func _init() -> void:
	lit_vp = SubViewport.new()
	lit_vp.size = Vector2i(2560, 1440)
	lit_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	lit_vp.positional_shadow_atlas_size = Desk.shadows(); Desk.start()
	for i in 2: lit_vp.set_positional_shadow_atlas_quadrant_subdiv(i, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_1)   # finer shadows, so a cord casts a line, not beads
	add_child(lit_vp)
	Wood.lit = lit_vp.get_texture()
	lit_cam = Camera3D.new(); lit_cam.cull_mask = 1; lit_cam.near = 0.05; lit_cam.far = 12
	lit_vp.add_child(lit_cam)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color.BLACK
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.09
	lit_cam.environment = env
	cam = Camera3D.new(); cam.cull_mask = 2; cam.near = 0.05; cam.far = 12
	var env2 := Environment.new()
	env2.background_mode = Environment.BG_COLOR
	env2.background_color = Hud.INK
	cam.environment = env2
	add_child(cam)
	var edge := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2(2, 2)
	edge.mesh = q
	var em := ShaderMaterial.new(); em.shader = preload("res://shaders/edge.gdshader")
	em.render_priority = 100
	edge.material_override = em; edge.layers = 1; edge.extra_cull_margin = 16000
	edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lit_cam.add_child(edge); edge.position.z = -1

func _enter_tree() -> void: get_viewport().msaa_3d = Desk.rims()   # smooth rims

## The candle, the grey of the room, and first light through the leaded window. Returns the candle.
func lights() -> OmniLight3D:
	var light := OmniLight3D.new()
	light.omni_range = 7.0; light.light_energy = 1.0; light.omni_attenuation = 1.35
	light.shadow_enabled = true; light.shadow_bias = 0.03; light.light_cull_mask = 1
	add_child(light); flame = light
	var day := OmniLight3D.new()
	day.position = Vector3(0.4, 2.2, 1.4); day.omni_range = 8.0; day.light_energy = 0.09; day.light_cull_mask = 1
	add_child(day); grey_day = day
	var sun := SpotLight3D.new()
	sun.spot_range = 11.0; sun.spot_angle = 24.0; sun.spot_attenuation = 0.4
	sun.light_energy = 1.6; sun.spot_angle_attenuation = 0.2; sun.shadow_enabled = true; sun.shadow_bias = 0.02; sun.light_cull_mask = 1
	add_child(sun); sun.look_at_from_position(Vector3(-1.75, 3.35, -4.1), Vector3(0.9, 0.0, 1.2))
	sunbeam = sun
	return light

## The engraver must know where the candle stands, to choose the dark side of each thing.
func _process(_dt: float) -> void:
	if flame: RenderingServer.global_shader_parameter_set("lamp", flame.global_position)

## Call whenever the camera has moved.
func follow() -> void:
	var vs := get_window().size
	var k := minf(over, maxf(1.0, float(Desk.most()) / vs.y))
	var want := Vector2i(Vector2(vs) * k)
	if lit_vp.size != want: lit_vp.size = want
	lit_cam.global_transform = cam.global_transform
	lit_cam.fov = cam.fov
