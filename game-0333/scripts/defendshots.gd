extends Node
## Developer tool: pictures of chapter three, and one short performance report.
var g
func snap(n: String, k := 3) -> void:
	for i in k: await get_tree().process_frame
	var vp := get_viewport().get_viewport_rid()
	print(n, ": draws ", RenderingServer.viewport_get_render_info(vp, 0, 2), " shadow ", RenderingServer.viewport_get_render_info(vp, 1, 2))
	get_viewport().get_texture().get_image().save_png("%s/d_%s.png" % [OS.get_cmdline_user_args()[0], n])
func _ready() -> void:
	g = load("res://scripts/game.gd").new()
	add_child(g)
	g.stay = true
	await get_tree().process_frame
	g._begin("defend", 1)
	var d: Defense = g.defense
	d.phase = "wave"
	d.wave = 3
	d.memory = 72
	d.kills = 14
	g.hint_t = 0
	g.black.visible = false
	var i := 0
	for e in [["walk", Vector3(0.6, -0.14, 6.4)], ["big", Vector3(3.6, -0.14, 5.2)], ["run", Vector3(5.6, -0.14, 7.6)], ["walk", Vector3(-1.8, -0.14, 5.6)]]:
		var s := d._spawn(e[0], 100 + i, e[1])
		s.node.rotation.y = 0.1 * i - 0.15
		i += 1
	g.pl.global_position = Vector3(2.4, 0.05, 11.2)
	g.pl.rotation.y = 0.06
	g.pl.pitch = -0.03
	await snap("horde", 4)
	d.on_flash(g.pl.cam.global_position, -g.pl.cam.global_basis.z, 0.8, 0.5)
	d.glow.light_energy = 5.0
	await snap("flash", 1)
	d.rest(3)
	g.pl.rotation.y = PI
	g.pl.pitch = -0.12
	await snap("upgrade", 5)
	var b := Bench.new()
	b.g = g
	b.secs = 2.0
	add_child(b)
	await b.run()
	await snap("menu", 2)
	get_tree().quit()
