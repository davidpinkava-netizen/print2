extends Node
## Plays the whole workshop with a real mouse: every stage, start to finish.
## xvfb-run godot --path . --resolution 1280x720 res://tests/play.tscn -- <folder for pictures>

var g
var out := ""
var fails := 0
var n := 0

func ok(c: bool, what: String) -> void:
	print("  ok   " if c else "  FAIL ", what)
	if not c: fails += 1

func wait(t: float) -> void: await get_tree().create_timer(t).timeout
func frames(k: int) -> void:
	for i in k: await get_tree().process_frame

func shot(nm: String) -> void:
	if out == "": return
	await RenderingServer.frame_post_draw
	n += 1
	get_viewport().get_texture().get_image().save_png("%s/%02d-%s.png" % [out, n, nm])

func move(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p; e.global_position = p; e.relative = p - g.mouse
	get_viewport().push_input(e, true)
func button(down: bool, which := MOUSE_BUTTON_LEFT) -> void:
	var e := InputEventMouseButton.new()
	e.position = g.mouse; e.global_position = g.mouse; e.button_index = which; e.pressed = down
	get_viewport().push_input(e, true)
func click(p: Vector2, which := MOUSE_BUTTON_LEFT) -> void:
	move(p); await frames(1); button(true, which); await frames(1); button(false, which)
func px(cm: Vector3) -> Vector2: return g.cam.unproject_position(cm * 0.01)
func act(t: String) -> void:
	for b in g.hud.buttons.get_children():
		if not b.is_queued_for_deletion() and b.text.begins_with(t):
			var p: Vector2 = b.global_position + b.size / 2
			var m := InputEventMouseMotion.new(); m.position = p; m.global_position = p
			get_viewport().push_input(m, true); await frames(1)
			for d in [true, false]:
				var e := InputEventMouseButton.new(); e.position = p; e.global_position = p; e.button_index = MOUSE_BUTTON_LEFT; e.pressed = d
				get_viewport().push_input(e, true); await frames(1)
			return
	ok(false, "button there: " + t)

func pick(ch: String) -> void:
	var c = g.shop.case_cell(g.shop.CASE.find(ch)) + Vector3(0, 3.5, 0)
	await click(px(g.shop.case_g.to_global(c * 0.01) * 100))
	await wait(0.35)

func beat_all(rounds: int) -> void:
	for r in rounds:
		for z in [54.0, 62.0, 70.0, 78.0, 86.0]:
			move(px(Vector3(-78, 81, 72))); await wait(0.15); button(true); await wait(0.6); button(false); await rub()
			for x in [-13.0, -5.0, 5.0, 13.0]:
				move(px(Vector3(x, 79, z))); await wait(0.2); button(true); await wait(0.22); button(false)

func crank_to(z: float) -> void:
	var c: Vector2 = px(g.crank_at())
	move(c + Vector2(50, 0)); await frames(1); button(true)
	var a := 0.0
	for i in 900:
		var dirn := signf(g.run - z)
		if absf(g.run - z) < 0.5: break
		a += dirn * minf(0.25, absf(g.run - z) / 9.5)
		move(c + Vector2(50, 0).rotated(a)); await frames(1)
	button(false); await frames(2)

## Hand on the bar, then round its own swing until the press answers.
func pull_to(f: float) -> void:
	move(px(g.handle_at())); await frames(1); button(true)
	var y: float = g.handle_at().y
	for i in 200:
		if g.force() >= f or (f > 9 and i > 90): break
		var a := deg_to_rad(lerpf(g.REST, g.OVER, minf(i / 80.0, 1.0)))
		move(px(Vector3(sin(a) * 72, y, cos(a) * 72))); await frames(1)
	if out != "" and g.pulls == 0: await shot("bite")
	button(false); await wait(0.9)

func rub() -> void:
	button(true)
	for i in 24:
		move(px(Vector3(-40 + (i % 2) * 6, 79, 70))); await wait(0.07)
	button(false)

func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size(): out = a[0]
	var part := a[1] if a.size() > 1 else "all"
	n = {"all": 0, "one": 0, "two": 20, "press": 30, "three": 40}[part]
	Plate.over = 0.5; get_viewport().scaling_3d_scale = 0.4   # drawn small: this checks the playing, tests/look.gd the pictures
	g = load("res://main.tscn").instantiate()
	if g.get_script() == null or not (g.get_script() as Script).can_instantiate():
		print("  FAIL the game itself does not load"); print("PLAYED: nothing"); get_tree().quit(1); return
	add_child(g)
	if part in ["all", "one"]: await one()
	if part in ["all", "two"]: await two(part == "two")
	if part in ["all", "press"]: await press(part == "press")
	if part in ["all", "three"]: await three(part == "three")
	print("PLAYED: ", "all well" if fails == 0 else "%d failures" % fails)
	get_tree().quit(1 if fails else 0)

## Puts the shop as it would be, so that a part can be played by itself.
func ready_at(stage: String) -> void:
	await wait(3.0)
	g.set_word.assign(["N", "E", "W", "E", "S"]); g.copy.set_line("NEWES")
	g.shop.forme.reparent(g.shop.coffin); g.shop.forme.rotation = Vector3.ZERO; g.shop.forme.position = Vector3(0, 5.4, 0) * 0.01
	g.go(stage); await wait(2.4)

func one() -> void:
	await wait(1.0)
	await shot("room")
	await wait(3.2)
	await shot("set")
	for ch in "NEWX": await pick(ch)
	ok("".join(g.set_word) == "NEWX", "letters go into the stick: " + "".join(g.set_word))
	if g.set_nodes.size() == 4: await click(px(g.at(g.set_nodes[3]) + Vector3(0, 3, 0)))
	await wait(0.2)
	ok(g.set_word.size() == 3, "a letter can be thrown back")
	for ch in "ES": await pick(ch)
	ok("".join(g.set_word) == "NEWES", "the word is set")
	await shot("stick")
	await act("Slide it"); await wait(1.5)
	ok(g.stage == "lock", "on to locking up")
	await shot("lock")
	for i in 4:
		await click(px(g.at(g.shop.quoins[i]))); await wait(0.3)
	await act("Lift"); await wait(2.2)
	ok(g.stage == "lock" and g.hud.say.text.contains("drop out"), "a loose forme is refused, and says why")
	for r in 2:
		for i in 4:
			await click(px(g.at(g.shop.quoins[i]))); await wait(0.3)
	ok(g.tight == [3, 3, 3, 3], "the wedges are tight: " + str(g.tight))
	await act("Lift"); await wait(6.2)
	ok(g.stage == "wet", "the forme goes to the press")
	await shot("wet")
	move(px(Vector3(-200, 86, 170))); button(true)
	for i in 60:
		move(px(Vector3(-200 + i * 1.15, 86, 170))); await wait(0.025)
	await shot("dip")
	for i in 60:
		move(px(Vector3(-131 + i * 1.2, 86, 170))); await wait(0.02)
	await wait(0.4); button(false); await wait(0.6)
	ok(g.wetness > 0.1, "the paper is wet: %.2f" % g.wetness)
	await act("Morning"); await wait(2.4)
	ok(g.stage == "ink", "on to the press")

func two(alone: bool) -> void:
	if alone: await ready_at("ink")
	g.wetness = 0.5
	await shot("ink-dry")
	await beat_all(1)
	await shot("ink-beaten")
	var lo := 9.0; var hi := 0.0; var sum := 0.0
	for v in g.ink:
		lo = minf(lo, v); hi = maxf(hi, v); sum += v
	print("  ink lowest %.2f mean %.2f most %.2f" % [lo, sum / g.ink.size(), hi])
	ok(lo > 0.4, "the beating reaches every corner")
	g.go("ink")   # the press is a part of its own
	await wait(0.2)

func press(alone: bool) -> void:
	if alone:
		g.wetness = 0.5; await ready_at("ink")
		for i in g.ink.size(): g.ink[i] = 1.0
		g.refresh_maps()
	await act("Lay"); await wait(1.6)
	move(px(g.shop.tympan.to_global(Vector3(0, 0, -33) * 0.01) * 100)); await frames(3)
	await shot("lay")
	ok(g.sheet_off.length() < 1.6, "the paper can be lined up: %.1f" % g.sheet_off.length())
	button(true); button(false); await wait(0.2); await act("Fold"); await wait(0.9); await shot("fold"); await wait(2.4)
	ok(g.stage == "pull", "folded down")
	await shot("pull")
	var c1: Vector2 = px(g.crank_at()); var h1: Vector2 = px(g.handle_at())
	ok(c1.y > 60 and c1.y < 590 and h1.y > 60 and h1.y < 590, "the crank and the bar are both in sight: %s %s" % [c1, h1])
	await pull_to(99.0)
	ok(g.pulls == 0 and g.covered() == 0.0 and g.hud.say.text.contains("nothing"), "a pull on nothing does not count, and says why")
	await crank_to(10.0)
	ok(absf(g.run - 10) < 1.0, "the crank brings it to the first mark: %.1f" % g.run)
	await shot("mark")
	await pull_to(1.0)
	await crank_to(-10.0); await pull_to(1.0)
	ok(g.pulls == 2, "two pulls")
	await crank_to(70.0)
	await act("Lift the paper"); await wait(2.6); await shot("peel"); await wait(3.6)
	await shot("read")
	for l in g.read_sheet(): print("  sheet: ", l)
	ok(g.hud.read_panel.visible, "the sheet is read")
	ok(g.read_sheet()[0][0].begins_with("Black, sharp"), "good work gives a clean sheet")

func three(alone: bool) -> void:
	if alone:
		g.wetness = 0.5; await ready_at("lay")
		for i in g.ink.size(): g.ink[i] = 1.0; g.pressure[i] = 1.0
		g.refresh_maps(); g.go("read"); await wait(1.5)
	await act("Hang"); await wait(1.8)
	ok(g.hung == 1, "one sheet on the line")
	await shot("hung")
	await act("Break up"); await wait(2.4)
	await shot("wash")
	button(true)
	for r in 4:
		for x in range(-16, 17, 4):
			for z in [-14, -2, 10, 18]:
				move(px(Vector3(110 + x, 69, 238 + z))); await wait(0.07)
	button(false)
	ok(g.busy, "the forme washes clean"); await wait(0.6); await shot("washed")
	await act("Put the letters"); await wait(2.2)
	for ch in ["S", "E", "V", "E", "N"]:
		await pick(ch)
	ok(g.foul.has("V") and g.foul["V"] == ["W"], "a letter put in the wrong box stays there")
	await shot("back")
	await act("Set the next"); await wait(1.2)
	await pick("V")
	ok(g.set_word == ["W"], "and comes up when you reach for it")
