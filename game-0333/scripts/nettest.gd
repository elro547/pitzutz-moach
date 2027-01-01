extends Node
## Two real copies of the game talk over the network. Started twice by tools/net_test.sh.
var g
var bad := 0
func say(ok: bool, t: String) -> void:
	print("PASS " if ok else "FAIL ", t)
	bad += int(not ok)
func w8(s: float) -> void: await get_tree().create_timer(s).timeout
func till(f: Callable, s := 25.0) -> bool:
	while s > 0 and not f.call():
		await w8(0.1)
		s -= 0.1
	return f.call()
func _ready() -> void:
	g = get_parent()
	var host := "--host" in OS.get_cmdline_user_args()
	for a in [["85.64.12.200", 33033], ["192.168.1.7", 33040]]: say(Net.decode(Net.encode(a[0], a[1])) == a, "code %s holds its address" % Net.encode(a[0], a[1]))
	g.net.my_name = "מארח" if host else "אורחת"
	await w8(0.3)
	if host: say(g.net.host(33044, false), "room opens")
	else:
		await w8(1.5)
		g.net.join("127.0.0.1:33044")
	say(await till(func(): return g.net.players.size() == 2), "both in the room")
	if host:
		await w8(1.0)
		g.net.send("begin", ["story", 0])
	say(await till(func(): return g.state != "menu"), "the game starts for both")
	await w8(1.0)
	g.state = "search"
	g.gran = 2
	g.busy = false
	g.pl.frozen = false
	var other: Node3D = g.net.bodies.values()[0]
	g.pl.global_position = Vector3(-4.0 if host else -2.0, 6.05, -4.0)
	say(await till(func(): return absf(other.global_position.x - (-2.0 if host else -4.0)) < 0.3), "each sees the other move")
	var sw: Area3D
	for a in g.w.uses.values(): if a.get_meta("kind") == "switch" and a.get_meta("data") == "kitchen": sw = a
	if host:
		await w8(0.5)
		g._used(sw)
	say(await till(func(): return not g.w.room_on["kitchen"]), "a switch works for both")
	var d := Net.pack(PackedVector2Array(range(1024).map(func(i): return Vector2.ONE * sin(i * 0.1) * 0.5)), 48000)
	var back := Net.unpack(d)
	say(absf(back[10].x - sin(3.0) * 0.5) < 0.03, "voice survives packing")
	for i in 20:
		g.net._voice.rpc(d)
		await w8(0.05)
	say(await till(func(): return g.net.heard > 2000, 5), "voice arrives")
	if host: g.event("code")
	say(await till(func(): return g.state == "bedroom", 8), "the door opens for both")
	g.state = "leave"
	var guest: int = g.net.players.keys().filter(func(k): return k != 1)[0]
	await w8(1.0)
	if host: g.event("erase", [guest])
	say(await till(func(): return g.net.erased == guest, 6), "one player is erased")
	await w8(0.5)
	if host:
		say(not other.visible, "the host no longer sees them")
		for r in ["living", "kitchen", "hall"]: g.w.set_room(r, false)
		g.pl.set_torch(false)
		await w8(3.5)
		var to: Vector3 = other.global_position + Vector3.UP * 1.2 - g.pl.cam.global_position
		g.pl.rotation.y = atan2(-to.x, -to.z)
		g.pl.pitch = atan2(to.y, Vector2(to.x, to.z).length())
	say(await till(func(): return g.net.erased == 0, 25), "looking for them in the dark brings them back")
	say(await till(func(): return g.w.entry_door.get_meta("open"), 5), "and the way out opens")
	await w8(1.0 if host else 0.3)
	print("RESULT failures: ", bad)
	get_tree().quit(bad)
