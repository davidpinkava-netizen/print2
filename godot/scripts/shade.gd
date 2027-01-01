class_name Shade
extends SubViewport
## The shadow of one figure, made by itself so that it can be as black as is wanted whatever other light there is: the figure is looked at
## from where the light stands, and what hides the light is taken out of the grey drawing behind him (shade.gdshader), so that the graver
## cuts it as darkness like any other. Only what is on render layer 3 is seen here.
var eye := Camera3D.new(); var plate: Plate; var veil := MeshInstance3D.new(); var m := ShaderMaterial.new()
func _init() -> void:
	size = Vector2i(512, 512); transparent_bg = true; render_target_update_mode = SubViewport.UPDATE_ALWAYS; eye.cull_mask = 4; add_child(eye)
func _ready() -> void:
	m.shader = preload("res://shaders/shade.gdshader"); m.render_priority = 90; m.set_shader_parameter("him_", get_texture())
	var q := QuadMesh.new(); q.size = Vector2(2, 2); veil.mesh = q; veil.material_override = m; veil.layers = 1; veil.extra_cull_margin = 16000; veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	plate.lit_cam.add_child(veil); veil.position.z = -1; veil.visible = false
func _exit_tree() -> void: if is_instance_valid(veil): veil.queue_free()
## `him`: the middle of him; `light`: where it stands, or if `from_afar` the way towards it.
func fall(him: Vector3, light: Vector3, from_afar: bool, black: float) -> void:
	veil.visible = black > 0.01
	if not veil.visible: return
	var at := him + light.normalized() * 30.0 if from_afar else light; var far := at.distance_to(him)
	if from_afar: eye.projection = Camera3D.PROJECTION_ORTHOGONAL; eye.size = 3.4
	else: eye.projection = Camera3D.PROJECTION_PERSPECTIVE; eye.fov = clampf(rad_to_deg(2.0 * atan(1.5 / maxf(far, 0.4))), 20.0, 150.0)
	eye.near = 0.05; eye.far = far + 6.0; eye.transform = Transform3D(Basis.looking_at(him - at, Vector3.UP), at)
	m.set_shader_parameter("from_", eye.get_camera_projection() * Projection(eye.transform.affine_inverse())); m.set_shader_parameter("at_", at); m.set_shader_parameter("mid", him); m.set_shader_parameter("black", black)
