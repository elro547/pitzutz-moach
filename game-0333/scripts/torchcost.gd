extends Node
## Developer tool: what the shadows cost in a fight, with and without the torch.
var g
var vp: RID
func m(t: String) -> void:
	for i in 4: await get_tree().process_frame
	print("M ", t, " [enabled ", g.pl.light.shadow_enabled, " visible ", g.pl.light.visible, " pos ", g.pl.global_position, "]: shadow draws ", RenderingServer.viewport_get_render_info(vp, 1, 2), " tris k ", RenderingServer.viewport_get_render_info(vp, 1, 1) / 1000)
func _ready() -> void:
	vp = get_viewport().get_viewport_rid()
	g = load("res://scripts/game.gd").new()
	add_child(g)
	g.stay = true
	await get_tree().process_frame
	g._begin("defend", 1)
	g.black.visible = false
	g.pl.global_position = Vector3(2.4, 0.05, 11.2)
	g.pl.rotation.y = 0.06
	for i in 5: g.defense._spawn("walk", 100 + i, Vector3(i * 2 - 2, -0.14, 6))
	for i in 12: await get_tree().physics_frame
	await m("torch on")
	g.pl.set_torch(false)
	await m("torch off")
	g.pl.set_torch(true)
	g.pl.light.shadow_enabled = false
	await m("torch without shadow")
	g.pl.set_torch(false)
	await m("off again")
	g.pl.set_torch(true)
	for i in 6: await get_tree().process_frame
	await m("on again, game decides")
	get_tree().quit()
