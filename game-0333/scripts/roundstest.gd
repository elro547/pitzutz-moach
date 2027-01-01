extends Node
## Checks the replay mode, the pursuer, the levels and saving.
var g
var bad := 0
func say(ok: bool, t: String) -> void:
	print("PASS " if ok else "FAIL ", t)
	bad += int(not ok)
func w8(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void:
	g = get_parent()
	await w8(0.5)
	g.stay = true
	# the menu without a mouse
	var key := func(act: String):
		for p in [true, false]:
			var e := InputEventAction.new()
			e.action = act
			e.pressed = p
			Input.parse_input_event(e)
		await w8(0.25)
	var first := get_viewport().gui_get_focus_owner()
	say(first is Button, "something is chosen when the menu opens")
	await key.call("ui_down")
	say(get_viewport().gui_get_focus_owner() != first, "arrows move between the cards")
	g._page("opt")
	await w8(0.2)
	await key.call("ui_cancel")
	say(g.page == "main", "cancel goes back")
	g._page("look")
	await w8(0.2)
	var tal: Button
	for b in g.menu.body.find_children("*", "Button", true, false): if b.text == "טל": tal = b
	var old: Hands = g.pl.hands
	tal.grab_focus()
	await key.call("ui_accept")
	say(g.pl.look == "n4" and g.pl.hands != old and g.pl.hands.sk != null, "another character, other hands")
	say(g.menu.actor != null, "and they stand in the street")
	g.save_value("profile", "look", 0)
	g._page("main")
	var xp := Profile.xp(g)
	var t: Dictionary = Profile.today(g)[0]
	g.save_value("tasks", "%d_%s" % [Market.today(), t.id], 0)
	Profile.track(g, t.id, t.need)
	say(Profile.today(g)[0].have == t.need and Profile.xp(g) == xp + t.reward, "a daily task pays")
	g.level = 1
	g.event("begin", ["rounds", 1])
	await w8(1.0)
	say(g.state == "rounds" and g.rounds.n == 1 and g.w.things.size() > 15, "round one, %d things to learn" % g.w.things.size())
	for r in 5:
		var gone: Array = g.rounds.gone.duplicate()
		g.rounds.left = 0.01
		await w8(0.3)
		say(g.rounds.phase == "black" and gone.all(func(i): return not g.w.things[i].node.visible), "round %d: %d erased" % [r + 1, gone.size()])
		await w8(3.5)
		say(g.rounds.phase == "search" and g.w.room_on["living"], "lights are back")
		if r == 0:
			var other := 0
			while other in gone: other += 1
			g.rounds.press(other)
			say(g.rounds.hearts == 2, "a wrong guess costs a heart")
		for i in gone: g.rounds.press(i)
		await w8(0.2)
		if r < 4:
			say(g.rounds.phase == "won", "all gaps found")
			await w8(3.4)
			say(g.rounds.n == r + 2 and gone.all(func(i): return i in g.rounds.gone or g.w.things[i].node.visible), "things return, next round")
	say(g.rounds.phase == "over" and g.load_value("feats", "back", false), "five rounds won")
	await w8(7.0)
	# the one who erases
	g.state = "search"
	g.gran = 2
	g.pl.frozen = false
	g.pl.global_position = Vector3(1.4, 6.05, -2.6)
	for r in ["living", "kitchen", "hall"]: g.w.set_room(r, false)
	g.pl.set_torch(false)
	await w8(16.0)
	say(g.danger.near > 0.25, "in the dark he comes closer")
	g.pl.set_torch(true)
	await w8(3.0)
	say(g.danger.near < 0.05, "light sends him away")
	g.pl.set_torch(false)
	g.dark = 1.0
	g.danger.near = 0.98
	await w8(4.5)
	say(g.danger.catches == 1 and g.w.room_on["living"] and not g.pl.frozen, "he catches you: back in the living room")
	g.level = 0
	g.danger.near = 0
	g.w.set_room("living", false)
	g.pl.set_torch(false)
	await w8(3.0)
	say(g.danger.near == 0, "calm level has no danger")
	g.level = 2
	g.battery = 0.01
	g.pl.set_torch(true)
	await w8(1.5)
	say(not g.pl.torch_on, "brave: the torch runs out")
	g.state = "bedroom"
	g.checkpoint()
	say(g.load_value("story", "state", "") == "bedroom", "progress is saved")
	g.words_done = false
	print("RESULT failures: ", bad)
	get_tree().quit(bad)
