extends Node
## Lets a tester play from outside: reads mouse commands from <dir>/cmd, writes pictures to <dir>.
## The game stands still between commands. See tests/drive.sh.
var g
var dir := ""
var at := Vector2(640, 360)
var down := false
var shots := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	dir = OS.get_cmdline_user_args()[0]
	g = load("res://main.tscn").instantiate()
	g.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(g)
	await get_tree().create_timer(1.5).timeout
	while true:
		get_tree().paused = true
		Engine.max_fps = 4
		RenderingServer.render_loop_enabled = false
		while not FileAccess.file_exists(dir + "/cmd"): await get_tree().process_frame
		var lines := FileAccess.get_file_as_string(dir + "/cmd").split("\n", false)
		DirAccess.remove_absolute(dir + "/cmd")
		Engine.max_fps = 30
		RenderingServer.render_loop_enabled = true
		get_tree().paused = false
		var log := ""
		for l in lines: log += await run(l.strip_edges()) 
		var f := FileAccess.open(dir + "/out.tmp", FileAccess.WRITE); f.store_string(log + "ready\n"); f.close()
		DirAccess.rename_absolute(dir + "/out.tmp", dir + "/out")

func wait(t: float) -> void: await get_tree().create_timer(t).timeout

func move(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p; e.global_position = p; e.relative = p - at
	if down: e.button_mask = MOUSE_BUTTON_MASK_LEFT
	at = p
	get_viewport().push_input(e, true)
func press(d: bool, which := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = at; e.global_position = at; e.button_index = which; e.pressed = d
	if which == MOUSE_BUTTON_LEFT: down = d
	get_viewport().push_input(e, true)
func glide(p: Vector2, t: float) -> void:
	var a := at
	var gone := 0.0
	while gone < t:
		await get_tree().process_frame
		gone += get_process_delta_time()
		move(a.lerp(p, minf(gone / t, 1.0)))
	move(p)
func shot(nm: String) -> String:
	await RenderingServer.frame_post_draw
	shots += 1
	var p := "%s/%03d%s.png" % [dir, shots, "-" + nm if nm else ""]
	get_viewport().get_texture().get_image().save_png(p)
	return "picture " + p + "\n"

func run(l: String) -> String:
	var a := l.split(" ", false)
	if a.is_empty(): return ""
	var n := []
	for x in a: n.append(x.to_float())
	match a[0]:
		"click", "rclick":
			var b := MOUSE_BUTTON_LEFT if a[0] == "click" else MOUSE_BUTTON_RIGHT
			move(Vector2(n[1], n[2])); await get_tree().process_frame
			press(true, b); await get_tree().process_frame; press(false, b); await wait(0.1)
		"move": await glide(Vector2(n[1], n[2]), n[3] if n.size() > 3 else 0.15)
		"down": press(true); await get_tree().process_frame
		"up": press(false); await get_tree().process_frame
		"circle": # circle cx cy radius turns seconds
			var c := Vector2(n[1], n[2]); var s := (at - c).angle(); var gone := 0.0
			while gone < n[5]:
				await get_tree().process_frame
				gone += get_process_delta_time()
				move(c + Vector2(n[3], 0).rotated(s + TAU * n[4] * minf(gone / n[5], 1.0)))
		"wait": await wait(n[1])
		"shot": return await shot(a[1] if a.size() > 1 else "")
		"film": # film name frames every_seconds: runs beside the commands that follow
			film(a[1], int(n[2]), n[3])
		"state": return "stage %s run %.1f pull %.2f force %.2f wetness %.2f ball_ink %.2f fps %d\n" % [g.stage, g.run, g.pull, g.force(), g.wetness, g.ball_ink, Engine.get_frames_per_second()]
		"goto": g.go(a[1])
		"quit": get_tree().quit()
		_: return "unknown: " + l + "\n"
	return ""

func film(nm: String, count: int, every: float) -> void:
	for i in count:
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("%s/film-%s-%02d.png" % [dir, nm, i])
		await wait(every)
