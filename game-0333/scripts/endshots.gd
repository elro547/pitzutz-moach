extends Node
## Developer tool: pictures from the real ending and of something breaking.
func snap(n: String) -> void: get_viewport().get_texture().get_image().save_png("%s/e_%s.png" % [OS.get_cmdline_user_args()[0], n])
func _ready() -> void:
	var g = load("res://scripts/game.gd").new()
	add_child(g)
	g.menu.visible = false
	g.black.color.a = 0
	g.pl.frozen = false
	g.state = "street"
	g.pl.global_position = Vector3(-8.0, 0.05, 1.5)
	g.pl.rotation.y = -0.25
	g._ending()
	var t := 0
	while g.eran == null and t < 400:
		await get_tree().process_frame
		t += 1
	var d: Vector3 = g.eran.global_position - g.pl.global_position
	g.pl.rotation.y = atan2(-d.x, -d.z)
	for i in 14: await get_tree().process_frame
	snap("eran")
	g.pl.global_position = Vector3(-3.3, 6.02, -3.9)
	g.pl.rotation.y = -0.75
	g.pl.pitch = -0.35
	for p in get_tree().get_nodes_in_group("prop"):
		if p.get_meta("name") in ["plate", "ceramic_vase_02"]: g.w.detail.shatter.call_deferred(p)
	g.w.detail.push_lamp(Vector3(1, 0, 0.5), 2.4)
	for i in 10: await get_tree().process_frame
	snap("break")
	get_tree().quit()
