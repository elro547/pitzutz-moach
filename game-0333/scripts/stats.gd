extends Node
## Developer tool: counts what the graphics card is asked to do from typical places.
func _ready() -> void:
	var g = load("res://scripts/game.gd").new()
	add_child(g)
	g.menu.visible = false
	g.black.color.a = 0
	g.pl.cam.current = true
	for i in 3: await get_tree().process_frame
	var all: Array = g.w.find_children("*", "VisualInstance3D", true, false)
	var c := {}
	for n in all: c[n.get_class()] = c.get(n.get_class(), 0) + 1
	print("NODES ", c)
	var boxes := 0
	for n in all: if n is MeshInstance3D and n.mesh is BoxMesh: boxes += 1
	print("boxes ", boxes)
	var sh := 0
	for n in all: if n is Light3D and n.shadow_enabled: sh += 1
	print("shadow lights ", sh)
	var vp := get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	for i in 90: await get_tree().physics_frame
	for v in [["living", Vector3(-1.0, 6.02, -4.2), 0.7], ["hall", Vector3(2.0, 6.02, -5.7), 1.57], ["street", Vector3(8.0, 0.02, 1.2), 1.45]]:
		g.pl.global_position = v[1]
		g.pl.rotation.y = v[2]
		var ts := []
		for i in (7 if DisplayServer.get_name() != "headless" else 2):
			var t0 := Time.get_ticks_msec()
			await get_tree().process_frame
			ts.append(Time.get_ticks_msec() - t0)
		print("  frame times ", ts)
		var s := "%s:" % v[0]
		for t in [["visible", 0], ["shadow", 1]]:
			s += "  %s objects %d draws %d tris %dk" % [t[0], RenderingServer.viewport_get_render_info(vp, t[1], 0), RenderingServer.viewport_get_render_info(vp, t[1], 2), RenderingServer.viewport_get_render_info(vp, t[1], 1) / 1000]
		print(s, "  gpu ms ", int(RenderingServer.viewport_get_measured_render_time_gpu(vp)), " cpu ", snappedf(RenderingServer.viewport_get_measured_render_time_cpu(vp), 0.1))
	get_tree().quit()
