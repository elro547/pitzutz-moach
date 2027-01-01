extends Node
## Developer tool: poses the family photograph that hangs in the hall.
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.62, 0.66, 0.66)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.75, 0.78, 0.85)
	e.ambient_light_energy = 0.6
	e.ssao_enabled = true
	we.environment = e
	add_child(we)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-38, 35, 0)
	l.light_energy = 1.3
	l.shadow_enabled = true
	add_child(l)
	var g := Actor.make("res://assets/tmpc/h1.glb")
	g.position = Vector3(-0.2, 0, 0)
	g.rotation.y = 0.15
	add_child(g)
	var k := Actor.make("res://assets/chars/m16.glb")
	k.scale = Vector3.ONE * 0.66
	k.position = Vector3(0.24, 0, 0.16)
	k.rotation.y = -0.15
	add_child(k)
	var a := Actor.make("res://assets/chars/m16.glb")
	a.position = Vector3(0.36, 0, -0.42)
	a.visible = false
	add_child(a)
	var c := Camera3D.new()
	c.position = Vector3(0.05, 1.28, 2.5)
	c.fov = 30
	add_child(c)
	for i in 12:
		await get_tree().process_frame
		k.sk.set_bone_pose_scale(k.map["Bip01_Head"], Vector3.ONE * 1.3)
	get_viewport().get_texture().get_image().save_png(out + "/photo_a.png")
	a.visible = true
	g.visible = false
	k.visible = false
	e.background_color = Color.BLACK
	for i in 8: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out + "/photo_b.png")
	get_tree().quit()
