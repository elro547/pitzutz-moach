class_name Hot
extends Node
## The hot phone: "hot bomb" from Pitzutz Moach. It rings in someone's hand. Touch a friend to pass it on.
## Whoever holds it when it stops ringing is forgotten. The last one remembered wins.
var g
var holder := 0
var left := 0.0
var out := {}
var cool := 0.0
var phone: Node3D
var bell: AudioStreamPlayer3D

func begin() -> void:
	g.state = "hot"
	phone = g.w._phone(Vector3.ZERO, 0)
	for a in phone.find_children("*", "Area3D", true, false): a.queue_free()
	phone.scale = Vector3.ONE * 0.8
	bell = g._loop3("ring", Vector3.ZERO, 0, 7)
	bell.play()
	for r in ["living", "kitchen", "hall", "bedroom"]: g.w.set_room(r, true)
	if g.master(): _deal()

func alive() -> Array: return g.net.players.keys().filter(func(i): return not out.has(i))

func _deal() -> void:
	left = randf_range(16, 32)
	g.event("hot", [alive().pick_random()])

func give(to: int) -> void:
	holder = to
	cool = 1.1
	g.snd("pickup", _at(to), 0, 1.2)
	if to == g.net.me(): g.show_hint("הטלפון אצלך! לגעת במישהו!", 3)

func _at(id: int) -> Vector3:
	return g.pl.global_position if id == g.net.me() else (g.net.bodies[id].global_position if g.net.bodies.has(id) else Vector3.ZERO)

func boom(id: int) -> void:
	out[id] = true
	holder = 0
	g.snd("sting", _at(id), 2)
	g.show_hint("%s... מי זה?" % g.net.players.get(id, {"name": "?"}).name if id != g.net.me() else "שכחו אותך. אפשר להמשיך להסתובב ולהציק", 4)
	if g.net.bodies.has(id): g.net.bodies[id].erase(true)
	await g.wait(3.5)
	if alive().size() <= 1:
		var nm: String = g.net.players[alive()[0]].name if alive().size() == 1 else "אף אחד"
		g.show_hint("כולם זוכרים רק את %s" % nm, 7)
		g.snd("good", g.pl.global_position, 2)
		if alive().size() == 1 and alive()[0] == g.net.me(): g.achieve("hot")
		await g.wait(7.0)
		g.to_menu()
	elif g.master(): _deal()

func _process(dt: float) -> void:
	if g == null or g.state != "hot": return
	cool -= dt
	bell.stream_paused = holder == 0
	phone.visible = holder != 0
	if holder == 0: return
	if holder == g.net.me():
		phone.global_transform = g.pl.cam.global_transform * Transform3D(Basis(Vector3.UP, 0.2), Vector3(-0.16, -0.32, -0.5))
		phone.scale = Vector3.ONE * 0.8
		if cool < 0:
			for id in alive():
				if id != holder and _at(id).distance_to(g.pl.global_position) < 1.25:
					cool = 1.0
					g.event("hot", [id])
					break
	elif g.net.bodies.has(holder): phone.global_position = _at(holder) + Vector3(0, 1.15, 0) + g.net.bodies[holder].global_basis * Vector3(0, 0, -0.35)
	bell.global_position = phone.global_position
	if g.master():
		left -= dt
		bell.pitch_scale = 1.0
		if left <= 0:
			left = 999
			g.event("boom", [holder])

func text() -> String:
	var t := "הטלפון החם. נשארו %d" % alive().size()
	if holder == g.net.me(): t += "\n[color=#ff9a80]הוא אצלך! לגעת במישהו אחר[/color]"
	elif holder != 0: t += "\nאצל %s. לברוח!" % g.net.players.get(holder, {"name": ""}).name
	return t
