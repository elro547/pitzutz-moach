extends Node
## Developer tool: pictures of chapter two as the player sees it.
var g
func snap(n: String, k := 4) -> void:
	for i in k: await get_tree().process_frame
	var vp := get_viewport().get_viewport_rid()
	print(n, ": draws ", RenderingServer.viewport_get_render_info(vp, 0, 2), " tris k ", RenderingServer.viewport_get_render_info(vp, 0, 1) / 1000, "  shadow draws ", RenderingServer.viewport_get_render_info(vp, 1, 2), " tris k ", RenderingServer.viewport_get_render_info(vp, 1, 1) / 1000)
	get_viewport().get_texture().get_image().save_png("%s/k_%s.png" % [OS.get_cmdline_user_args()[0], n])
func put(p: Vector3, at: Vector3) -> void:
	g.pl.global_position = p
	var d := at - (p + Vector3.UP * 1.62)
	g.pl.rotation.y = atan2(-d.x, -d.z)
	g.pl.pitch = atan2(d.y, Vector2(d.x, d.z).length())
func _ready() -> void:
	g = load("res://scripts/game.gd").new()
	add_child(g)
	g.stay = true
	await get_tree().process_frame
	await snap("menu", 2)
	g._begin("market", 777)
	var m: Market = g.market
	m.trail.clear()
	g.sub.visible = false
	g.hint_t = 0
	m.phase = "hunt"
	m.set_meta("told", true)
	for gd in m.guards: gd.set_physics_process(false)
	m.guards[0].global_position = Vector3(-15, -0.1, 6.6)
	m.guards[0].rotation.y = 1.2
	m.guards[2].global_position = Vector3(-3.5, -0.1, 7.2)
	m.guards[2].rotation.y = -1.9
	for gd in m.guards: gd._lamp()
	g.black.color.a = 0
	g.eran.global_position = Vector3(-5.6, 0.0, 1.9)
	put(Vector3(-4.0, 0.05, 1.4), Vector3(-14.0, 1.2, 8.6))
	g.black.visible = false
	await snap("street", 6)
	put(Vector3(-5.2, -0.1, 7.0), Vector3(-3.5, 1.5, 7.2))
	m.guards[2].global_position = Vector3(-2.7, -0.1, 7.1)
	m.guards[2].rotation.y = -1.45
	m.guards[2].body.play("angry", "angry")
	await snap("guard")
	var h: Node3D = m.jars[3].holder
	m.guards[2].global_position = Vector3(20, -0.1, 7.2)
	put(Vector3(5.4, -0.1, 7.5), h.global_position + Vector3(0, 0.25, 0))
	await snap("jar")
	g.eran.global_position = Vector3(1.6, 0, 14.9)
	g.eran.rotation.y = -0.5
	m.phase = "done"
	g.state = "market"
	put(Vector3(1.9, 0.05, 13.9), Vector3(-0.7, 1.2, 17.3))
	await snap("shop")
	put(Vector3(4.7, -0.1, 7.3), Vector3(3.1, 1.35, 8.3))
	await snap("moti")
	get_tree().quit()
