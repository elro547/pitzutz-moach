extends Node
## Developer tool: pictures of the menu, subtitles and lock as the player sees them.
func snap(n: String, k := 14) -> void:
	for i in k: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s/u_%s.png" % [OS.get_cmdline_user_args()[0], n])
func _ready() -> void:
	var g = load("res://scripts/game.gd").new()
	add_child(g)
	await snap("menu", 6)
	g.menu.visible = false
	g.black.color.a = 0
	g.pl.frozen = false
	g.state = "call"
	g.busy = true
	g.pl.global_position = Vector3(-3.9, 6.02, -5.72)
	g.pl.rotation.y = PI / 2
	g.pl.pitch = -0.45
	g.say("call2")
	await snap("sub")
	g.sub.text = ""
	g.state = "search"
	g.pl.global_position = Vector3(-1.3, 6.02, -2.0)
	g.pl.rotation.y = 0.5
	g.pl.pitch = -0.02
	for r in ["living", "kitchen", "hall"]: g.w.set_room(r, false)
	g.dark = 1.0
	await snap("dark")
	g.pl.set_torch(true)
	await snap("torch")
	g.pl.global_position = Vector3(-3.45, 6.02, -5.5)
	g.pl.rotation.y = 0
	g._open_pad()
	g.typed = "27"
	g._pad_show()
	await snap("pad")
	g._close_pad()
	g.pl.global_position = Vector3(8.0, 0.02, 1.2)
	g.pl.rotation.y = 1.45
	g.pl.global_position = Vector3(-7.4, 0.02, 1.5)
	g.pl.rotation.y = -1.3
	g.pl.pitch = -0.04
	g.pl.set_torch(false)
	g.eran = Actor.make("res://assets/chars/m16.glb")
	g.add_child(g.eran)
	g.eran.global_position = Vector3(-5.2, 0, 1.0)
	g.eran.rotation.y = -PI / 2 + 0.2
	g.eran.play("shrug")
	g.say("eran2")
	g.show_hint("1  כן          2  לא", 99)
	g.hint.modulate.a = 0.9
	await snap("eran", 16)
	get_tree().quit()
