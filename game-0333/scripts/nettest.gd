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
	# the market, guarded by the host, seen by both
	g.stay = true
	g.event("begin", ["market", 1, 5]) if host else null
	say(await till(func(): return g.state == "market" and g.market.guards.size() == 3, 12), "the market opens for both")
	g.market.phase = "hunt"
	g.busy = false
	g.pl.global_position = Vector3(0.5 if host else 1.5, 0.05, 15.0)
	await w8(2.5)
	var gp: Vector3 = g.market.guards[0].global_position
	await w8(3.0)
	say(g.market.guards[0].global_position.distance_to(gp) > 0.2 or g.market.guards[1].global_position.distance_to(Vector3(20, -0.1, 6.7)) > 0.3, "guards walk on both computers")
	if not host: g.event("take", [g.market.right])
	say(await till(func(): return g.market.jars[g.market.right].taken, 6) and (g.market.mine >= 0) != host, "one takes the jar, the other sees it gone")
	await w8(1.0)
	# the hot phone
	if host: g.event("begin", ["hot", 1])
	say(await till(func(): return g.state == "hot" and g.hot.holder != 0, 10), "the phone rings in somebody's hand")
	var first: int = g.hot.holder
	await w8(1.5)
	g.pl.global_position = Vector3(-3.0, 6.05, -4.1)
	say(await till(func(): return g.hot.holder != first, 8), "touching passes it on")
	await w8(0.5)
	if host: g.hot.left = 0.01
	say(await till(func(): return g.hot.out.size() == 1, 8), "when it stops, one is forgotten")
	# chapter three: the host runs them, both see them and both can flash
	if host: g.event("begin", ["defend", 1])
	say(await till(func(): return g.state == "defend" and g.defense.phase == "wave", 30), "chapter three for both")
	say(await till(func(): return g.defense.shades.size() > 0, 10), "both see who is coming")
	if not host:
		var k: int = g.defense.shades.keys()[0]
		var at: Vector3 = g.defense.shades[k].node.global_position + Vector3(0, 1.2, 0)
		for i in 3:
			g.event("flash", [at + Vector3(0, 0, 3), Vector3(0, 0, -1), 0.8, 5.0])
			await w8(0.4)
	say(await till(func(): return g.defense.kills >= 1, 10), "the guest's flash counts for everyone")
	await w8(1.0 if host else 0.3)
	print("RESULT failures: ", bad)
	get_tree().quit(bad)
