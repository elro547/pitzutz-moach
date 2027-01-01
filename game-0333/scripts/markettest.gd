extends "res://scripts/autoplay.gd"
## Plays chapter two: the shop, the guards, the wrong jar, the right jar.
func w8(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void:
	g = get_parent()
	g.stay = true
	await w8(0.5)
	g.event("begin", ["market", 1, 777])
	await w8(2.0)
	var m: Market = g.market
	say(g.state == "market" and m.jars.size() == 8 and m.clues.size() == 3, "the market is open")
	var full := 0
	for i in 8:
		var all := true
		for p in m.jars[i].pics: all = all and p in m.jars[m.right].pics
		full += int(all)
	say(full == 1, "exactly one jar fits all three clues")
	for sd in 400:
		m._deal(sd)
		var n := 0
		for i in 8:
			var all := true
			for p in m.jars[i].pics: all = all and p in m.jars[m.right].pics
			n += int(all)
		if n != 1: say(false, "night %d has %d answers" % [sd, n])
	m._deal(777)
	say(true, "400 random nights all have one answer")
	for gd in m.guards: gd.set_physics_process(false)
	# on foot: across the road, over the curb, through the door
	say(await go(Vector3(-6.6, 0, 3.0)) and await go(Vector3(-1.5, 0, 7.0), 8) and await go(Vector3(2.2, 0, 11.6), 8), "cross the road and step up the curb")
	say(g.pl.global_position.y > -0.03, "on the pavement")
	say(await use(Vector3(2.2, 1.1, 13.3), "door"), "open the shop")
	await w8(1.6)
	say(await go(Vector3(2.2, 0, 14.4), 6) and await go(Vector3(0.2, 0, 15.2), 6), "walk in")
	say(g.eran.global_position.distance_to(g.pl.global_position) < 4.5, "Eran kept up")
	say(await use(Vector3(-0.35, 1.3, 16.9), "mazal"), "speak to Mazal")
	while g.busy: await get_tree().process_frame
	say(m.phase == "hunt", "she tells what she remembers")
	# a guard: unlit and low is safe, lit is not
	var gd: Guard = m.guards[2]
	gd.global_position = Vector3(-2, -0.1, 6.7)
	gd.rotation.y = -PI / 2
	g.pl.set_torch(false)
	g.pl.global_position = Vector3(-10.5, -0.1, 6.7)
	say(gd._sees(g.pl.global_position, false, false) == 0.0 or m.lit(g.pl.global_position), "dark and far: not seen")
	say(gd._sees(g.pl.global_position, true, false) > 0.0, "with a torch on: seen")
	gd.rotation.y = PI / 2
	say(gd._sees(g.pl.global_position, true, false) == 0.0, "behind his back: not seen")
	# blind him
	gd.rotation.y = -PI / 2
	g.pl.global_position = Vector3(-7.5, -0.1, 6.7)
	await look(gd.global_position + Vector3.UP * 1.5)
	g.pl.set_torch(true)
	await w8(1.0)
	say(gd.mode == "blind", "a torch in the face stops him")
	gd.mode = "walk"
	gd.immune = 0
	g.pl.set_torch(false)
	# seeds
	g.pl.global_position = Vector3(-2, 0.05, 12)
	await look(Vector3(-9, 0.5, 6))
	await tap(KEY_Q)
	await w8(1.0)
	say(m.seeds == 5 and gd.mode == "check", "seeds draw him away")
	# the wrong jar
	var wrong := (m.right + 1) % 8
	var h: Node3D = m.jars[wrong].holder
	g.pl.global_position = h.global_position + h.global_basis.z * 1.15 + Vector3(0, -0.9, 0)
	await w8(0.3)
	say(await use(h.global_position + Vector3.UP * 0.2, "jar") and m.mine == wrong, "take a jar")
	m.talk()
	await w8(4.0)
	while g.busy: await get_tree().process_frame
	say(m.mine == -1 and not m.jars[wrong].taken and m.phase == "hunt", "the wrong memory goes back")
	# caught with the right one
	g.event("take", [m.right])
	say(m.phase == "home" and m.mine == m.right, "the right memory")
	for x in m.guards: x.set_physics_process(true)
	g.pl.global_position = gd.global_position + Vector3(2.4, 0.1, 0)
	gd.look_at(g.pl.global_position, Vector3.UP, true)
	g.pl.set_torch(true)
	var t := 0.0
	gd.immune = 99
	while m.fell == 0 and t < 12:
		await w8(0.1)
		t += 0.1
	say(m.fell == 1, "he sees, chases and catches (%.1f s)" % t)
	await w8(2.5)
	say(m._inside(g.pl.global_position) and m.mine == -1 and not g.pl.frozen, "back in the shop, memory lost")
	for x in m.guards: x.set_physics_process(false)
	g.event("take", [m.right])
	g.pl.global_position = Vector3(0.2, 0.05, 15.2)
	say(await use(Vector3(-0.35, 1.3, 16.9), "mazal"), "give it to her")
	say(await until("over", 60), "she remembers him")
	say(g.load_value("feats", "market", false), "chapter two is done")
	print("RESULT failures: ", fails)
	get_tree().quit(1 if fails else 0)
