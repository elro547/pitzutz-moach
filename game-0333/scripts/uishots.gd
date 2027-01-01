extends Node
## Developer tool: pictures of the screens a player sees.
var g
func snap(n: String, k := 5) -> void:
	for i in k: await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("%s/u_%s.png" % [OS.get_cmdline_user_args()[0], n])
func _ready() -> void:
	g = load("res://scripts/game.gd").new()
	add_child(g)
	g.stay = true
	await snap("menu")
	g._page("opt")
	await snap("opt", 3)
	g._page("file")
	await snap("file", 3)
	g._page("look")
	await snap("look", 4)
	g.net.my_name = "אלרואי"
	g.net.online = true
	g.net.players = {1: {"name": "אלרואי", "look": 0}, 2: {"name": "נועה", "look": 1}, 3: {"name": "דניאל", "look": 2}}
	g.net.code = Net.encode("85.64.12.200", 33033)
	g.net.home_code = Net.encode("192.168.1.7", 33033)
	g.net.status = "החדר פתוח. לשלוח לחברים את הקוד"
	g._page("net")
	await snap("net", 3)
	g.net.online = false
	g._enter()
	g.black.color.a = 0
	g.state = "search"
	g.gran = 2
	g.pl.frozen = false
	g.pl.global_position = Vector3(-4.3, 6.02, -3.6)
	g.pl.rotation.y = -1.0
	for d in [["m08", "דניאל", Vector3(-2.9, 6, -4.1), 1.9], ["f04", "נועה", Vector3(-2.3, 6, -1.35), 0.9]]:
		var a := Avatar.new()
		g.add_child(a)
		a.setup(d[0], d[1])
		a.target(d[2], d[3], 0, 1, "")
		a.global_position = d[2]
		a.rotation.y = d[3]
	await snap("friends", 5)
	g.danger.near = 0.9
	g.pl.set_torch(false)
	g.seen.clear()
	g.pl.global_position = Vector3(1.4, 6.02, -2.6)
	g.pl.rotation.y = 0.5
	g.w.set_room("kitchen", false)
	g.dark = 1.0
	for m in g.w.marks: m.set_meta("dark", 1.0)
	await snap("danger", 6)
	g.danger.near = 0
	g.state = "bedroom"
	g.words.open()
	g.words.pick.assign(g.words.groups[1][1])
	g.words.check()
	g.words.pick.clear()
	g.words._tap(g.words.tiles[1])
	g.words._tap(g.words.tiles[6])
	await snap("words", 4)
	get_tree().quit()
