class_name Pace
extends CanvasLayer
## Keeps the picture moving. It is watched how long each picture takes, and if they come too slowly for some seconds on end, the hidden
## fineness is lowered by a step: how much larger than the screen the grey drawing is, how smooth the rims, how many threads the blur is
## woven of. It never goes up again while the game runs, so nothing wavers. F3 tells what it is doing, and which card draws.
const STEPS := [   # the grey drawing, times the screen; the rims; the threads of the blur; the layers of the moon's shadow
	[2.0, Viewport.MSAA_4X, 36, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS], [1.6, Viewport.MSAA_4X, 26, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS],
	[1.3, Viewport.MSAA_2X, 20, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS], [1.0, Viewport.MSAA_2X, 14, DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS]]
const SLOW := 1.0 / 46.0; const LOOK := 1.5
static var step := 0
var plate: Plate; var on := true; var sum := 0.0; var n := 0; var late := 0; var wait := 4.0; var fps := 0.0; var worst := 0.0; var told := Label.new()
func _init(p: Plate) -> void:
	plate = p; layer = 90; process_mode = Node.PROCESS_MODE_ALWAYS; on = OS.get_cmdline_user_args().is_empty(); step = 0   # a test or a picture is always drawn at its finest
	told.position = Vector2(12, 8); told.visible = false; told.add_theme_color_override("font_outline_color", Color.BLACK); told.add_theme_constant_override("outline_size", 6); add_child(told)
func _process(dt: float) -> void:
	dt /= maxf(Engine.time_scale, 0.01)
	if dt > 0.25: return   # something was made ready, or the window was away: that says nothing of the pace
	sum += dt; n += 1; worst = maxf(worst, dt)
	if sum < LOOK: return
	watch(sum / n); sum = 0.0; n = 0; worst = 0.0
## One look at the pace: `each` is how long a picture took on the whole.
func watch(each: float) -> void:
	fps = 1.0 / each; wait -= LOOK
	if on and wait <= 0.0:
		late = late + 1 if each > SLOW else 0
		if late >= 2 and step < STEPS.size() - 1: late = 0; wait = 2.0; set_step(step + 1)
	if told.visible: told.text = "%d pictures a second, the slowest %d ms · fineness %d of %d · window %s, grey %s\n%s" % [roundi(fps), roundi(worst * 1000.0), STEPS.size() - step, STEPS.size(), get_window().size, plate.lit_vp.size, RenderingServer.get_video_adapter_name()]
func set_step(k: int) -> void:
	step = k; Plate.over = STEPS[k][0]; get_window().msaa_3d = STEPS[k][1]; plate.veil.material_override.set_shader_parameter("threads", STEPS[k][2]); plate.follow()
static func moon() -> int: return STEPS[step][3]
func _unhandled_key_input(e: InputEvent) -> void:
	if e.pressed and not e.is_echo() and e.keycode == KEY_F3: told.visible = not told.visible; told.text = "…"; get_viewport().set_input_as_handled()
