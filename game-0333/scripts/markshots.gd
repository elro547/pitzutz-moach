extends Node
## Test on real pixels: each trace must be visible from where a player would stand,
## with only that one room's lamp switched off.
func _ready() -> void:
	var g = load("res://scripts/game.gd").new()
	add_child(g)
	g.menu.visible = false
	g.black.color.a = 0
	g.pl.frozen = false
	g.state = "search"
	g.gran = 2
	g.w.get_node("Env").environment.sdfgi_enabled = false
	g.w.get_node("Env").environment.volumetric_fog_enabled = false
	var bad := 0
	for c in [["mark1", "living", Vector3(-2.6, 6.02, -1.3)], ["mark2", "kitchen", Vector3(1.4, 6.02, -2.6)], ["mark3", "hall", Vector3(0.6, 6.02, -5.6)], ["mark4", "store", Vector3(0.9, 6.02, -7.6)]]:
		for r in ["living", "kitchen", "hall", "bedroom"]: g.w.set_room(r, r != c[1])
		var m: Node3D
		for k in g.w.marks: if k.get_meta("id") == c[0]: m = k
		g.pl.global_position = c[2]
		var d: Vector3 = m.global_position - (c[2] + Vector3(0, 1.62, 0))
		g.pl.rotation.y = atan2(-d.x, -d.z)
		g.pl.pitch = atan2(d.y, Vector2(d.x, d.z).length())
		for i in 30: g._process(0.1)
		for i in 5: await get_tree().process_frame
		var im := get_viewport().get_texture().get_image()
		var n := 0
		for y in range(0, im.get_height(), 2):
			for x in range(0, im.get_width(), 2):
				var p := im.get_pixel(x, y)
				if p.g > 0.45 and p.g > p.r * 1.25 and x < im.get_width() * 0.62: n += 1
		print("PASS " if n > 60 else "FAIL ", c[0], " seen ", g.seen.has(c[0]), " glowing pixels ", n)
		bad += int(n <= 60)
		im.save_png("%s/m_%s.png" % [OS.get_cmdline_user_args()[0], c[0]])
	print("RESULT ", bad)
	get_tree().quit()
