extends Node
## Developer tool: switches suspects off one by one to see what makes shadows redraw every frame.
var vp: RID
func m(what: String) -> void:
	for i in 3: await get_tree().process_frame
	print(what, ": shadow draws ", RenderingServer.viewport_get_render_info(vp, 1, 2), " tris k ", RenderingServer.viewport_get_render_info(vp, 1, 1) / 1000, " gpu ", int(RenderingServer.viewport_get_measured_render_time_gpu(vp)))
func _ready() -> void:
	vp = get_viewport().get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	var g = load("res://scripts/game.gd").new()
	add_child(g)
	g.menu.visible = false
	g.black.color.a = 0
	g.pl.global_position = Vector3(-1.0, 6.02, -4.2)
	await m("start")
	g.process_mode = Node.PROCESS_MODE_DISABLED
	await m("game frozen")
	get_viewport().use_taa = false
	await m("no taa")
	for l in g.w.find_children("*", "Light3D", true, false): l.distance_fade_enabled = false
	await m("no fade")
	g.w.get_node("Rain").visible = false
	await m("no rain")
	for n in g.find_children("*", "GeometryInstance3D", true, false): n.visibility_range_end = 0
	await m("no ranges")
	for l in g.w.find_children("*", "Light3D", true, false): l.light_size = 0
	await m("light size 0")
	for n in g.find_children("*", "GeometryInstance3D", true, false):
		if n.material_override is ShaderMaterial: n.cast_shadow = 0
	await m("no shader overrides cast")
	for n in g.find_children("*", "MultiMeshInstance3D", true, false): n.visible = false
	await m("no multimesh")
	for n in g.find_children("*", "GeometryInstance3D", true, false): n.cast_shadow = 0
	await m("nothing casts")
	get_tree().quit()
