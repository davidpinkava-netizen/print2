class_name Plate
extends Node3D
## The two drawings: a grey one, larger than the screen, holding light (red) and contours (green),
## and the engraved one the player sees, which reads it.
const SUN := 3.0
var clock := 0.0
var dusk_was := -1.0
var wet := false:   # no sun on a day of rain
	set(v):
		if v != wet: wet = v; dusk_was = -1.0
static var over := 2.0    # how many times larger than the screen it is, up to Desk.most()
var lit_vp: SubViewport
var lit_cam: Camera3D
var cam: Camera3D
var flame: OmniLight3D; var env2: Environment
var motes: MeshInstance3D; var hour := -1.0
var hearth: OmniLight3D; var yonder: OmniLight3D; var burning := 1.0; var grey_day: OmniLight3D; var sunbeam: SpotLight3D; var pane: OmniLight3D

## How far the evening has come: 0 by day, 1 when one candle is the only light in the house.
func dusk(k: float) -> void:
	if k == dusk_was: return                   # touching a light's reach makes every shadow be drawn anew
	dusk_was = k
	grey_day.light_energy = 0.09 * (1.0 - k); sunbeam.light_energy = SUN * (1.0 - k) * (0.0 if wet else 1.0); pane.light_energy = 0.30 * (1.0 - k); lit_cam.environment.ambient_light_energy = lerpf(0.09, 0.012, k)
	env2.background_color = Hud.INK; Inks.give("evening", smoothstep(0.1, 1.0, k)); Inks.give("candles", 1.0 - smoothstep(0.2, 0.35, k))
	RenderingServer.global_shader_parameter_set("sun", 0.0 if wet else 1.0 - smoothstep(0.0, 0.7, k))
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
	cam = Camera3D.new(); cam.cull_mask = 2 | 16; cam.near = 0.05; cam.far = 12
	env2 = Environment.new()
	env2.background_mode = Environment.BG_COLOR
	env2.background_color = Hud.INK
	cam.environment = env2
	add_child(cam)
	veil = MeshInstance3D.new(); var vq := QuadMesh.new(); vq.size = Vector2(2, 2); veil.mesh = vq; veil.layers = 16; veil.extra_cull_margin = 16000; veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var vm := ShaderMaterial.new(); vm.shader = preload("res://shaders/air.gdshader"); vm.render_priority = 50; veil.material_override = vm; cam.add_child(veil); veil.position.z = -1; veil.visible = false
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
	light.shadow_enabled = true; light.shadow_bias = 0.03; light.shadow_blur = 2.5; light.light_cull_mask = 1
	add_child(light); flame = light
	var day := OmniLight3D.new()
	day.position = Vector3(0.4, 2.2, 1.4); day.omni_range = 8.0; day.light_energy = 0.09; day.light_cull_mask = 1
	add_child(day); grey_day = day
	var sun := SpotLight3D.new()
	sun.spot_range = 16.0; sun.spot_angle = 5.4; sun.spot_attenuation = 0.2
	sun.light_energy = SUN; sun.spot_angle_attenuation = 0.05; sun.shadow_enabled = true; sun.shadow_bias = 0.02; sun.shadow_blur = 3.0; sun.light_cull_mask = 1
	add_child(sun); sunbeam = sun; time_of_day(0.0); dust()
	# what comes through the paper window, on to the case
	pane = OmniLight3D.new(); pane.position = Vector3(1.38, 1.85, -1.0); pane.omni_range = 2.7; pane.light_energy = 0.22; pane.light_cull_mask = 1; add_child(pane)
	hearth = OmniLight3D.new(); hearth.position = Vector3(-4.50, 0.64, 0.43); hearth.omni_range = 3.8; hearth.omni_attenuation = 1.2; hearth.light_cull_mask = 1; add_child(hearth)
	yonder = OmniLight3D.new(); yonder.position = Vector3(-3.63, 1.52, 1.46); yonder.omni_range = 3.5; yonder.omni_attenuation = 0.9; yonder.light_cull_mask = 1; add_child(yonder)   # the day in the room behind
	return light

## The hour, 0 in the morning to 1 late in the afternoon. The sun is high and cold at first and only grazes the bench; it
## crosses the floor, and at the end of the day lies low and warm on the press.
func time_of_day(h: float) -> void:
	if absf(h - hour) < 0.004: return     # every turn of the sun makes its shadows be drawn anew
	hour = h
	var b := Vector2(0.80, 0.20).lerp(Vector2(0.62, 0.38), h * 2.0) if h < 0.5 else Vector2(0.62, 0.38).lerp(Vector2(0.47, 0.47), h * 2.0 - 1.0)
	var way := Vector3(-1.0, -b.x, -b.y); var win := Vector3(3.40, 1.91, 1.72); sunbeam.look_at_from_position(win - way.normalized() * 7.4, win)   # through the window on the right
	Inks.give("beam", b); Inks.give("sunlit", lerpf(0.46, 0.92, h))

func dust() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 900:
		for c in [Vector3(-1, -1, 0), Vector3(1, -1, 0), Vector3(1, 1, 0), Vector3(-1, 1, 0)]: st.add_vertex(c)
		for q in [0, 1, 2, 0, 2, 3]: st.add_index(i * 4 + q)
	motes = MeshInstance3D.new(); motes.mesh = st.commit(); motes.layers = 2; motes.extra_cull_margin = 100.0; motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/motes.gdshader"); m.render_priority = 60; motes.material_override = m; add_child(motes)

## A candle has just been put out here.
func smoke(at: Vector3) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		for q in [[0, 0], [1, 0], [1, 1], [0, 0], [1, 1], [0, 1]]: st.set_uv(Vector2(q[0], (i + q[1]) / 24.0)); st.add_vertex(Vector3.ZERO)
	var o := MeshInstance3D.new(); o.mesh = st.commit(); o.layers = 2; o.extra_cull_margin = 100.0; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new(); m.shader = preload("res://shaders/smoke.gdshader"); m.set_shader_parameter("age", 0.0); o.material_override = m; add_child(o); o.position = at
	var tw := create_tween(); tw.tween_property(m, "shader_parameter/age", 1.0, 2.4); tw.tween_callback(o.queue_free)

## The engraver must know where the candle stands, to choose the dark side of each thing.
func _process(dt: float) -> void:
	clock += dt / maxf(Engine.time_scale, 0.01); Inks.give("breath", fmod(clock, 3000.0))
	wick = fmod(wick + dt / maxf(Engine.time_scale, 0.01) * 3.0 * Looks.last.get("flicker_fast", 0.5), 9000.0); Inks.give("wick", wick)   # it only ever runs on, so moving the slider makes no flame jump
	Inks.give("lean_a", Vector4(gutter(0.0), gutter(2.1), gutter(4.2), gutter(6.3))); Inks.give("lean_b", Vector2(gutter(8.4), gutter(31.0)))
	if veil.visible: veil.material_override.set_shader_parameter("drift", fmod(clock, 3000.0))
	var leap := 1.0 + gutter(31.0)
	if hearth: hearth.light_energy = lerpf(0.9, 1.2, clampf(dusk_was, 0.0, 1.0)) * burning * leap; yonder.light_energy = (0.18 if wet else 0.30) * (1.0 - clampf(dusk_was, 0.0, 1.0)); Inks.give("hearth", burning)
	if flame: RenderingServer.global_shader_parameter_set("lamp", flame.global_position)

var wick := 0.0; var veil: MeshInstance3D; var closing := 0.0; var last_light := Vector3.ZERO   # how far the dark has come in on the candle just put out
## How far a flame leans from its mean, about -0.1 to 0.1 of its light. A flame is never regular: it leans
## and recovers slowly, trembles now and then, and no two do so together.
func gutter(n: float) -> float: return Looks.last.get("flicker", 1.0) * (0.13 * lean(wick, n) + 0.07 * lean(wick * 2.7, n + 5.0) + 0.05 * lean(wick * 7.3, n + 9.0) * smoothstep(0.0, 0.3, lean(wick * 0.6, n + 13.0)))
static func lean(t: float, n: float) -> float:
	var i := floorf(t); var f := t - i; f = f * f * (3.0 - 2.0 * f); var h := func(k: float) -> float: return fposmod(sin(k * 12.9898 + n * 78.233) * 43758.5453, 1.0)
	return lerpf(h.call(i), h.call(i + 1.0), f) - 0.5

## What hangs in the air: things out of focus, and the ray of the sun.
func air(blur: float, at: Vector3, ray: bool) -> void:
	veil.visible = blur > 0.005 or ray or closing > 0.0
	if not veil.visible: return
	var m: ShaderMaterial = veil.material_override; m.set_shader_parameter("closing", closing); m.set_shader_parameter("last_light", last_light); m.set_shader_parameter("dof", blur); m.set_shader_parameter("held", maxf(0.2, -(cam.global_transform.affine_inverse() * at).z))

## The eye moves and the picture smears along its path, as on a film whose shutter is open for `open` seconds. dt 0: it stands. A leap from one place to another is not smeared.
var eye_was := Transform3D.IDENTITY; var held_still := false   # the suite has stopped the dream: the last smear stays to be looked at
func sweep(dt: float, much: float, open := 0.045) -> void:
	if held_still and much > 0.0: veil.material_override.set_shader_parameter("stir", much); return
	var m: ShaderMaterial = veil.material_override; var now := cam.global_transform; var leap := eye_was.origin.distance_to(now.origin) > 2.5
	if dt <= 0.0 or leap or much <= 0.0: m.set_shader_parameter("stir", 0.0)
	else: m.set_shader_parameter("was", Projection(now.interpolate_with(eye_was, minf(open / dt, 2.0)).affine_inverse() * now)); m.set_shader_parameter("stir", much)
	eye_was = now

## Call whenever the camera has moved.
func follow() -> void:
	var vs := get_window().size
	var k := minf(over, maxf(1.0, float(Desk.most()) / vs.y))
	var want := Vector2i(Vector2(vs) * k)
	if lit_vp.size != want: lit_vp.size = want
	lit_cam.global_transform = cam.global_transform
	lit_cam.fov = cam.fov

## Every way of drawing is shown once, too small to see, while the game is still coming up:
## a card makes its programs ready at first sight, and that is better done now than when the type falls.
func get_ready(flat: CanvasLayer) -> void:
	var things := []
	for n in ["air", "wood", "sheet", "forme", "letter", "sort", "carved", "block", "smoke", "wood_ash", "ink", "water", "pane", "fire", "flame", "shaken", "softshade", "night", "devil", "smear", "devil_grey", "devil_flat", "shade"]:
		var grey_: bool = n in ["devil_grey", "shade"]
		var m := Wood.mat({shader = load("res://shaders/%s.gdshader" % n)})
		for with_colour in [false, true]:
			var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for v in [Vector3.ZERO, Vector3(0.0002, 0, 0), Vector3(0, 0.0002, 0)]:
				if with_colour: st.set_color(Color.WHITE); st.set_uv2(Vector2.ZERO)
				st.set_normal(Vector3.BACK); st.set_uv(Vector2.ZERO); st.add_vertex(v)
			var o := MeshInstance3D.new(); o.mesh = st.commit(); o.material_override = m; o.layers = 1 if grey_ else 2; o.extra_cull_margin = 2.0; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			(lit_cam if grey_ else cam).add_child(o); o.position = Vector3(0, 0, -1); things.append(o)
	for n in ["sheet2d", "card", "piece", "face", "trail", "threshold", "drops", "snuffed"]:
		var r := ColorRect.new(); r.size = Vector2.ONE; r.show_behind_parent = true; r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % n); r.material = m; flat.add_child(r); flat.move_child(r, 0); things.append(r)
	for i in 4: await get_tree().process_frame
	for o in things: o.queue_free()
