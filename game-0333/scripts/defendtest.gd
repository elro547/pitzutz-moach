extends "res://scripts/autoplay.gd"
## Plays chapter three: flash, throw, waves, upgrades, boss, winning and losing.
func w8(s: float) -> void: await get_tree().create_timer(s).timeout
func till(f: Callable, s := 20.0) -> bool:
	while s > 0 and not f.call():
		await w8(0.1)
		s -= 0.1
	return f.call()
func _ready() -> void:
	g = get_parent()
	g.stay = true
	await w8(0.5)
	g.level = 1
	g.event("begin", ["defend", 1])
	var d: Defense = g.defense
	say(await till(func(): return d.phase == "wave", 20), "the first wave comes")
	say(d.wave == 1 and d.queue.size() > 2, "with %d of them" % d.queue.size())
	say(await till(func(): return d.shades.size() > 0, 8), "one appears")
	var id: int = d.shades.keys()[0]
	var s: Dictionary = d.shades[id]
	var z0: float = s.node.global_position.distance_to(Defense.ERAN_AT)
	await w8(2.0)
	say(s.node.global_position.distance_to(Defense.ERAN_AT) < z0 - 1.0, "it walks towards Eran")
	# flash it with a real right click
	s.node.global_position = g.pl.global_position + Vector3(0, -0.1, -5)
	s.stun = 5.0
	await look(s.node.global_position + Vector3.UP * 1.2)
	d.charge = 1.0
	var hp: float = s.hp
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_RIGHT
	e.pressed = true
	g.pl._unhandled_input(e)
	await w8(0.2)
	say(s.hp == hp - 1.0 and d.charge < 0.5, "the flash hurts and has to recharge")
	# throw a real object at it
	var pot: RigidBody3D = d.props[0]
	pot.global_position = s.node.global_position + Vector3(0, 1.1, 1.2)
	pot.linear_velocity = Vector3(0, 1, -9)
	say(await till(func(): return not d.shades.has(id), 2), "a thrown pot finishes it")
	say(d.kills == 1, "counted")
	var wipe := func():
		d.queue.clear()
		for k in d.shades.keys(): g.event("fade", [k])
	for n in range(1, 5):
		wipe.call()
		say(await till(func(): return d.phase == "break", 5), "wave %d cleared" % n)
		var before := [d.flash_wide, d.flash_time, d.flash_damage, d.throw_damage, g.pl.boost]
		var what: String = d.offers[0]
		await tap(KEY_1)
		say(d.offers.is_empty() and (what == "food" or before != [d.flash_wide, d.flash_time, d.flash_damage, d.throw_damage, g.pl.boost]), "upgrade taken: %s" % what)
		d.break_t = 0.1
		say(await till(func(): return d.wave == n + 1 and d.phase == "wave", 4), "wave %d starts" % (n + 1))
		if n + 1 == 3: say(d.moti != null, "Moti comes down with the broom")
	say(await till(func(): return d.shades.values().any(func(x): return x.kind == "boss"), 10), "the boss is here")
	d.moti_t = 0.0
	await w8(0.3)
	say(d.shades.values().all(func(x): return x.stun > 2.0), "the broom stops them all")
	wipe.call()
	say(await till(func(): return d.endless, 6), "five waves won, the long night begins")
	say(g.load_value("feats", "defend", false) and g.load_value("feats", "boss", false), "remembered forever")
	d.break_t = 0.1
	say(await till(func(): return d.wave == 6, 5), "wave six")
	d.queue.clear()
	var x := d._spawn("walk", 900, Defense.ERAN_AT + Vector3(0.6, -0.1, -0.6))
	var m: float = d.memory
	g.pl.global_position = Vector3(8, 0.05, 2)
	await w8(2.0)
	say(d.memory < m - 2.0, "next to him, they make him forgotten")
	d.memory = 0.5
	say(await till(func(): return g.state == "over", 5), "and then it is lost")
	# the performance report
	var b := Bench.new()
	b.g = g
	b.secs = 0.5
	add_child(b)
	await b.run()
	say(g.report.split("\n").size() == 8 and "average" in g.report and g.menu.visible, "the performance report is written")
	print(g.report)
	print("RESULT failures: ", fails)
	get_tree().quit(1 if fails else 0)
