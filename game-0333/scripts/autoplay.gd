extends Node
## Plays the whole chapter by itself, on real physics and real key presses.
## godot --headless --fixed-fps 60 --path . -- --auto
var g
var fails := 0

func say(ok: bool, what: String) -> void:
	print(("PASS " if ok else "FAIL "), what)
	if not ok:
		fails += 1
		if "--stop" in OS.get_cmdline_user_args(): get_tree().quit(1)

func key(k: int, down := true) -> void:
	var e := InputEventKey.new()
	e.physical_keycode = k
	e.pressed = down
	Input.parse_input_event(e)

func tap(k: int) -> void:
	key(k)
	for i in 3: await get_tree().physics_frame
	key(k, false)
	for i in 3: await get_tree().physics_frame

func go(to: Vector3, limit := 14.0) -> bool:
	key(KEY_W)
	var t := 0.0
	while t < limit:
		var d: Vector3 = to - g.pl.global_position
		d.y = 0
		if d.length() < 0.22: break
		g.pl.rotation.y = atan2(-d.x, -d.z)
		await get_tree().physics_frame
		t += 1.0 / 60
	key(KEY_W, false)
	if t >= limit:
		var by := []
		for i in g.pl.get_slide_collision_count():
			var c = g.pl.get_slide_collision(i)
			by.append([c.get_collider().get_parent().name, c.get_collider().get_class(), c.get_position(), c.get_normal(), c.get_collider().get_meta("name", "")])
		var q := PhysicsShapeQueryParameters3D.new()
		var cs := CapsuleShape3D.new()
		cs.radius = 0.32
		cs.height = 1.7
		q.shape = cs
		q.exclude = [g.pl.get_rid()]
		q.collision_mask = 1
		for k in 3:
			q.transform = Transform3D(Basis(), g.pl.global_position + Vector3(0, 0.95, 0) + (to - g.pl.global_position).normalized() * 0.15 * k)
			for h in g.pl.get_world_3d().direct_space_state.intersect_shape(q): print("     near ", k, " ", h.collider.get_class(), " ", h.collider.get_parent().name, " ", h.collider.global_position, " rot ", h.collider.global_rotation_degrees, h.collider.get_meta("name", ""))
		print("   stuck at ", g.pl.global_position, " to ", to, " frozen ", g.pl.frozen, " pad ", g.pad.visible, " w ", Input.is_physical_key_pressed(KEY_W), " yaw ", g.pl.rotation.y, " vel ", g.pl.velocity, " by ", by)
	return t < limit

func look(at: Vector3) -> void:
	await get_tree().physics_frame
	var d: Vector3 = at - g.pl.cam.global_position
	g.pl.rotation.y = atan2(-d.x, -d.z)
	g.pl.pitch = atan2(d.y, Vector2(d.x, d.z).length())
	for i in 5: await get_tree().physics_frame

func use(at: Vector3, kind: String) -> bool:
	await look(at)
	var ok: bool = g.pl.target != null and g.pl.target.get_meta("kind") == kind
	if not ok: print("   aiming at ", g.pl.pick(), " wanted ", kind)
	await tap(KEY_E)
	return ok

func until(s: String, limit := 90.0) -> bool:
	var t := 0.0
	while g.state != s and t < limit:
		await get_tree().process_frame
		t += 1.0 / 60
	return g.state == s

func _ready() -> void:
	g = get_parent()
	await get_tree().create_timer(1.0).timeout
	g._go()
	say(await until("ringing", 25), "the phone rings")
	var F := 6.0
	say(await go(Vector3(-1.9, F, -4.6)) and await go(Vector3(-1.9, F, -5.75)) and await go(Vector3(-4.3, F, -5.75)), "walk from the living room to the phone")
	say(await use(g.w.phone.global_position + Vector3(0, 0.05, 0), "phone"), "aim at the phone")
	say(await until("search", 60), "the call ends")
	# noise wakes the neighbour
	var ball: RigidBody3D
	for p in get_tree().get_nodes_in_group("prop"): if p.get_meta("name") == "vintage_suitcase": ball = p
	await go(Vector3(1.6, F, -5.75))
	await look(ball.global_position)
	await tap(KEY_E)
	print("   aim ", g.pl.pick(), " held ", g.pl.held, " ball at ", ball.global_position, " me ", g.pl.global_position)
	say(g.pl.held != null, "pick up the suitcase")
	await look(Vector3(-2, F + 1.2, -5.7))
	await get_tree().create_timer(0.6).timeout
	g.pl.drop(9.0)
	await get_tree().create_timer(4.0).timeout
	print("   suitcase at ", ball.global_position, " hit ", ball.get_meta("hit", 0), " ms ", Time.get_ticks_msec())
	say(g.noise > 0, "throwing it annoys the neighbour")
	var plate: RigidBody3D
	for p in get_tree().get_nodes_in_group("prop"): if p.get_meta("name") == "plate": plate = p
	var count := get_tree().get_nodes_in_group("prop").size()
	plate.global_position = Vector3(1.5, F + 1.8, -5.7)
	plate.linear_velocity = Vector3(0, -6, 0)
	await get_tree().create_timer(1.5).timeout
	say(get_tree().get_nodes_in_group("prop").size() == count - 1, "a dropped plate breaks")
	g.w.detail.push_lamp(Vector3.RIGHT, 2.0)
	await get_tree().create_timer(0.4).timeout
	say(g.w.detail.lamp_ang.length() > 0.1, "the lamp swings")
	# lights out, one switch at a time
	await go(Vector3(2.35, F, -5.75))
	say(await use(Vector3(2.88, F + 1.2, -5.13), "switch"), "hall switch")
	await go(Vector3(-1.9, F, -5.7)); await go(Vector3(-1.9, F, -4.5)); await go(Vector3(-1.3, F, -4.3))
	say(await use(Vector3(-1.0, F + 1.2, -4.92), "switch"), "living room switch")
	await go(Vector3(-0.75, F, -3.9)) ; await go(Vector3(-0.45, F, -3.7)); await go(Vector3(0.5, F, -3.1)); await go(Vector3(0.75, F, -3.45))
	say(await use(Vector3(0.09, F + 1.2, -3.65), "switch"), "kitchen switch")
	await get_tree().create_timer(3.5).timeout
	print("   rooms ", g.w.room_on, " torch ", g.pl.torch_on, " here ", g._room_at(g.pl.global_position), " dark ", g.dark)
	say(g.dark > 0.95, "it is dark")
	await look(Vector3(0.5, F + 1.72, -4.93))
	await get_tree().create_timer(0.3).timeout
	say(g.seen.has("mark2"), "a trace shows in the kitchen")
	await go(Vector3(0.5, F, -3.0)); await go(Vector3(-0.45, F, -3.6)); await go(Vector3(-1.9, F, -4.0)); await look(Vector3(-3.0, F + 1.45, -4.93))
	await get_tree().create_timer(0.3).timeout
	say(g.seen.has("mark1"), "a trace shows in the living room")
	await go(Vector3(-1.9, F, -4.6)); await go(Vector3(-1.9, F, -5.4)); await look(Vector3(-1.9, F + 1.35, -6.33))
	await get_tree().create_timer(0.4).timeout
	say(g.seen.has("mark3"), "a trace shows in the hall")
	await get_tree().create_timer(7.5).timeout
	say(g.gran == 1 and g.ringer.playing, "the phone rings again")
	await go(Vector3(-4.3, F, -5.75))
	say(await use(g.w.phone.global_position + Vector3(0, 0.05, 0), "phone"), "answer the grandmother")
	while g.busy: await get_tree().process_frame
	await go(Vector3(-2.3, F, -5.5))
	await look(Vector3(-2.5, F + 1.6, -6.33))
	await get_tree().create_timer(0.5).timeout
	say(g.seen.has("heights"), "Eran's height keeps going in the dark")
	say(await use(Vector3(-2.5, F + 1.5, -6.33), "look") and "23" in g.hint.text, "and says 23")
	say(g.ghost != null, "someone stands there in the dark")
	await tap(KEY_F)
	await get_tree().create_timer(0.8).timeout
	say(g.ghost == null, "the torch makes them vanish")
	# the lock
	say(await go(Vector3(-3.45, F, -5.65)), "to the locked door")
	say(await use(Vector3(-3.45, F + 1.1, -6.4), "door"), "aim at the locked door")
	for k in [KEY_1, KEY_1, KEY_1, KEY_1]: await tap(k)
	await get_tree().create_timer(0.8).timeout
	say(g.state == "search" and g.pad.visible, "a wrong code keeps it shut")
	for k in [KEY_2, KEY_7, KEY_1, KEY_1]: await tap(k)
	say(await until("bedroom", 3), "2711 opens it")
	await get_tree().create_timer(2.0).timeout
	say(await go(Vector3(-3.45, F, -7.2)) and await go(Vector3(-2.7, F, -8.5)), "walk into the room")
	say(await use(g.w.tape.global_position + Vector3(0, 0.05, 0), "tape") and g.state == "bedroom" and not g.busy, "the tape has no batteries yet")
	say(await go(Vector3(-3.75, F, -8.7)), "to the notebook")
	say(await use(g.w.notebook.global_position + Vector3(0, 0.03, 0), "notebook") and g.words.visible, "open the notebook")
	g.words.pick.assign([g.words.groups[0][1][0], g.words.groups[0][1][1], g.words.groups[0][1][2], g.words.groups[1][1][0]])
	g.words.check()
	say(g.words.tries == 3 and "שלוש" in g.words.info.text, "three of four is told")
	for q in g.words.groups:
		g.words.pick.assign(q[1])
		g.words.check()
	await get_tree().create_timer(1.6).timeout
	say(g.words_done and not g.words.visible and not g.pl.frozen, "all words joined, batteries found")
	await go(Vector3(-2.7, F, -8.5))
	say(await use(g.w.tape.global_position + Vector3(0, 0.05, 0), "tape"), "aim at the tape player")
	say(await until("leave", 90), "the tape ends and the door opens")
	await get_tree().create_timer(1.6).timeout
	say(await go(Vector3(-3.45, F, -7.2)) and await go(Vector3(-3.45, F, -5.75)) and await go(Vector3(2.2, F, -5.72)) and await go(Vector3(3.9, F, -5.72)), "leave the flat")
	say(await go(Vector3(5.2, F, -5.2)) and await go(Vector3(5.2, F, -0.9)) and await go(Vector3(3.8, F, -0.9)) and await go(Vector3(3.8, F, -5.4)), "down one floor")
	print("   height ", g.pl.global_position.y)
	say(absf(g.pl.global_position.y - 3.0) < 0.2, "on the neighbour's landing")
	say(await use(Vector3(3.05, 4.1, -5.7), "door"), "knock on the neighbour")
	await get_tree().create_timer(16.0).timeout
	say(g.moti_said, "the neighbour answers")
	say(await go(Vector3(5.2, F, -5.2)) and await go(Vector3(5.2, F, -0.9)) and await go(Vector3(3.8, F, -0.9)) and await go(Vector3(3.8, F, -5.4)), "down to the ground floor")
	await go(Vector3(5.0, 0, -5.85))
	say(absf(g.pl.global_position.y) < 0.2, "on the ground floor")
	say(await use(Vector3(6.0, 1.1, -5.85), "door"), "open the street door")
	await get_tree().create_timer(1.6).timeout
	say(await go(Vector3(7.6, 0, -5.4)) and await go(Vector3(7.9, 0, -3.6)) and await go(Vector3(8.6, 0, 0.8)) and await go(Vector3(4.4, 0, 1.3)) and await go(Vector3(-7.4, 0, 1.5)), "through the alley and up the street")
	say(g.payring.playing, "the payphone rings")
	say(await use(g.w.payphone.global_position + Vector3(0, 0.35, 0), "payphone"), "aim at the payphone")
	var t := 0.0
	while not g.choosing and t < 60:
		await get_tree().process_frame
		t += 1.0 / 60
	say(g.choosing and g.eran != null, "Eran is there, and asks")
	await tap(KEY_2)
	say(g.choice == "n", "answering him")
	say(await until("over", 60), "the chapter ends")
	print("RESULT failures: ", fails)
	get_tree().quit(1 if fails else 0)
