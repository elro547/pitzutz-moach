extends Node
## Developer tool: pictures of the first-person hands in each pose.
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var w := World.new()
	add_child(w)
	for r in ["living", "kitchen", "hall"]: w.set_room(r, true)
	w.get_node("Env").environment.sdfgi_enabled = false
	w.get_node("Env").environment.ambient_light_energy = 3.0
	w.get_node("Env").environment.volumetric_fog_enabled = false
	var p := Player.new()
	add_child(p)
	p.global_position = Vector3(-3.2, 6.02, -4.0)
	p.rotation.y = 0.5
	for g in ["idle", "wave", "point", "thumb", "hush", "hold", "reach"]:
		p.hands.gesture = ""
		p.hands.holding = g == "hold"
		for i in 60: p.hands._process(0.016)
		if g in ["wave", "point", "thumb", "hush"]:
			p.hands.play(g)
			for i in 40: p.hands._process(0.016)
		if g == "reach":
			p.hands.reach = 1.0
			for i in 14: p.hands._process(0.016)
		p.hands.set_process(false)
		for i in 5: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/h_%s.png" % [out, g])
	get_tree().quit()
