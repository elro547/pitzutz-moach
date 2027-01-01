extends Node
## Developer tool: a line-up of characters in motion.
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var we := WorldEnvironment.new()
	we.environment = Environment.new()
	we.environment.background_mode = Environment.BG_COLOR
	we.environment.background_color = Color(0.25, 0.27, 0.3)
	we.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	we.environment.ambient_light_color = Color(0.7, 0.75, 0.8)
	add_child(we)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-35, 30, 0)
	add_child(l)
	var fs := Array(DirAccess.get_files_at("res://assets/cand")).filter(func(f): return f.ends_with(".glb"))
	for i in fs.size():
		var a := Actor.make("res://assets/cand/" + fs[i])
		a.position = Vector3((i % 7) * 1.0 - 3.0, 0, -int(i / 7) * 2.0 )
		a.position.y = int(i / 7) * 2.05
		add_child(a)
		if i % 3 == 1: a.play("shrug")
		var t := Label3D.new()
		t.text = fs[i]
		t.position = a.position + Vector3(0, 0.05, 0.5)
		t.pixel_size = 0.003
		add_child(t)
	var c := Camera3D.new()
	c.position = Vector3(0, 2.0, 7.2)
	c.fov = 42
	add_child(c)
	for i in 30: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out + "/cast.png")
	get_tree().quit()
