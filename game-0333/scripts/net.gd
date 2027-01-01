class_name Net
extends Node
## Playing together: one player opens a room on their own computer, friends join with a code.
## Positions go out 20 times a second, things you do go out once and reliably, voice as small packets.
const PORT := 33033
const ABC := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
var g
var online := false
var players := {}          # id -> {name, look}
var bodies := {}           # id -> Avatar
var my_name := ""
var erased := 0
var stare := 0.0
var code := ""
var home_code := ""
var status := ""
var tick := 0.0
var upnp_thread: Thread
var cap: AudioEffectCapture
var talk := false
var open_mic := false
var heard := 0             # voice samples received, for the test
signal changed

static func encode(ip: String, port: int) -> String:
	var v := 0
	for p in ip.split("."): v = (v << 8) | int(p)
	v = (v << 8) | ((port - PORT) & 255)
	var s := ""
	for i in 8:
		s = ABC[v & 31] + s
		v >>= 5
	return s.left(4) + "-" + s.right(4)

static func decode(c: String) -> Array:
	c = c.strip_edges().to_upper()
	if c.count(".") == 3: return [c.get_slice(":", 0), int(c.get_slice(":", 1)) if ":" in c else PORT]
	c = c.replace("-", "").replace(" ", "")
	if c.length() != 8: return []
	var v := 0
	for ch in c:
		var i := ABC.find(ch)
		if i < 0: return []
		v = (v << 5) | i
	var port := PORT + (v & 255)
	v >>= 8
	return ["%d.%d.%d.%d" % [(v >> 24) & 255, (v >> 16) & 255, (v >> 8) & 255, v & 255], port]

func _ready() -> void:
	multiplayer.peer_connected.connect(func(id): if online: hello.rpc_id(id, my_name, Profile.look(g)))
	multiplayer.peer_disconnected.connect(_left)
	multiplayer.connected_to_server.connect(func():
		status = "מחוברים! ממתינים שהמארח יתחיל"
		changed.emit())
	multiplayer.connection_failed.connect(func(): _fail("לא הצלחנו להתחבר. לבדוק את הקוד, ושהחדר עדיין פתוח"))
	multiplayer.server_disconnected.connect(func(): _fail("המארח יצא מהמשחק"))

func _fail(t: String) -> void:
	leave()
	status = t
	changed.emit()
	if g.state != "menu": g.to_menu()

func host(port := PORT, use_router := true) -> bool:
	leave()
	var p := ENetMultiplayerPeer.new()
	if p.create_server(port, 3) != OK:
		status = "לא הצלחנו לפתוח חדר. אולי כבר יש חדר פתוח במחשב הזה"
		changed.emit()
		return false
	multiplayer.multiplayer_peer = p
	online = true
	players = {1: {"name": my_name, "look": Profile.look(g)}}
	for a in IP.get_local_addresses():
		if a.begins_with("192.168.") or a.begins_with("10.") or (a.begins_with("172.") and int(a.get_slice(".", 1)) in range(16, 32)):
			home_code = encode(a, port)
			if a.begins_with("192.168."): break
	status = "פותחים דלת בנתב..." if use_router else ""
	if use_router:
		upnp_thread = Thread.new()
		upnp_thread.start(_router.bind(port))
	changed.emit()
	return true

## Asks the home router to let friends in. Many do; some do not, and then we say so.
func _router(port: int) -> void:
	var u := UPNP.new()
	var ip := ""
	if u.discover(2500, 2, "InternetGatewayDevice") == UPNP.UPNP_RESULT_SUCCESS and u.get_gateway() and u.get_gateway().is_valid_gateway():
		if u.add_port_mapping(port, port, "0333", "UDP", 0) == UPNP.UPNP_RESULT_SUCCESS: ip = u.query_external_address()
	_routed.call_deferred(ip, port)

func _routed(ip: String, port: int) -> void:
	if upnp_thread: upnp_thread.wait_to_finish()
	upnp_thread = null
	if not online: return
	# addresses like 100.64.x.x belong to the internet company, not to this house
	var shared := ip.begins_with("100.") and int(ip.get_slice(".", 1)) in range(64, 128)
	if ip != "" and not shared and not ip.begins_with("10.") and not ip.begins_with("192.168."):
		code = encode(ip, port)
		status = "החדר פתוח. לשלוח לחברים את הקוד"
	else: status = "הנתב לא מאפשר כניסה מבחוץ. אפשר לשחק באותו בית, או עם Radmin VPN בחינם"
	changed.emit()

func join(c: String) -> void:
	leave()
	var a := decode(c)
	if a.is_empty():
		status = "הקוד לא תקין. הוא נראה כך: ABCD-EFGH"
		changed.emit()
		return
	var p := ENetMultiplayerPeer.new()
	if p.create_client(a[0], a[1]) != OK:
		_fail("לא הצלחנו להתחבר")
		return
	multiplayer.multiplayer_peer = p
	online = true
	status = "מתחברים..."
	changed.emit()

func leave() -> void:
	if online and multiplayer.multiplayer_peer: multiplayer.multiplayer_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	online = false
	erased = 0
	code = ""
	home_code = ""
	for b in bodies.values(): b.queue_free()
	bodies.clear()
	players.clear()

func me() -> int: return multiplayer.get_unique_id() if online else 1

@rpc("any_peer", "reliable")
func hello(nm: String, look: int) -> void:
	var id := multiplayer.get_remote_sender_id()
	if multiplayer.is_server():
		if g.state != "menu":
			multiplayer.multiplayer_peer.disconnect_peer(id)
			return
		players[id] = {"name": nm.left(14), "look": clampi(look, 0, Profile.LOOKS.size() - 1)}
		roster.rpc(players)
		roster(players)

@rpc("authority", "reliable")
func roster(p: Dictionary) -> void:
	players = p
	for id in players:
		if id != me() and not bodies.has(id):
			var b := Avatar.new()
			g.add_child(b)
			b.setup(Profile.LOOKS[int(players[id].look) % Profile.LOOKS.size()][0], players[id].name)
			bodies[id] = b
	for id in bodies.keys():
		if not players.has(id):
			bodies[id].queue_free()
			bodies.erase(id)
	changed.emit()

func _left(id: int) -> void:
	if not players.has(id): return
	var nm: String = players[id].name
	players.erase(id)
	roster(players)
	if g.state != "menu": g.show_hint("%s יצא מהמשחק" % nm, 4)
	if erased == id: g._on_event("found", [id])

## Anything a player does that everybody must see.
func send(what: String, args: Array) -> void: _event.rpc(what, args)

@rpc("any_peer", "call_local", "reliable")
func _event(what: String, args: Array) -> void:
	var from := multiplayer.get_remote_sender_id()
	if what in ["begin", "round", "erase", "caught", "alert", "boom", "wave", "fade", "rest", "dazed", "broom", "dend"] and from != 1: return
	g._on_event(what, args)

@rpc("any_peer", "unreliable_ordered")
func _at(p: Vector3, yaw: float, pitch: float, flags: int, gest: String) -> void:
	var b = bodies.get(multiplayer.get_remote_sender_id())
	if b: b.target(p, yaw, pitch, flags, gest)

@rpc("any_peer", "unreliable_ordered", "call_remote", 1)
func _prop(i: int, t: Transform3D, v: Vector3) -> void:
	var l: Array = g.props
	if i < 0 or i >= l.size() or not is_instance_valid(l[i]): return
	var p: RigidBody3D = l[i]
	p.global_transform = p.global_transform.interpolate_with(t, 0.6)
	p.linear_velocity = v
	p.set_meta("theirs", Engine.get_physics_frames())

@rpc("authority", "unreliable_ordered", "call_remote", 3)
func send_guards(a: Array, clock: float) -> void:
	var l: Array = g.market.guards
	g.market.clock = clock
	for i in mini(a.size(), l.size()):
		l[i].net_to = a[i][0]
		l[i].net_yaw = a[i][1]
		if a[i][2] == "blind" and l[i].mode != "blind": l[i].body.play("angry", "angry")
		elif l[i].mode == "blind" and a[i][2] != "blind": l[i].body.play("idle_m")
		l[i].mode = a[i][2]
		l[i].sus = a[i][3]

@rpc("authority", "unreliable_ordered", "call_remote", 3)
func send_shades(a: Array, mem: float) -> void:
	if g.state == "defend": g.defense.sync(a, mem)

@rpc("any_peer", "unreliable", "call_remote", 2)
func _voice(d: PackedByteArray) -> void:
	var id := multiplayer.get_remote_sender_id()
	heard += d.size()
	var b = bodies.get(id)
	if b and erased != id and erased != me(): b.hear(d)

func _process(dt: float) -> void:
	if not online or g.state == "menu": return
	tick -= dt
	if tick <= 0:
		tick = 0.05
		var p = g.pl
		_at.rpc(p.global_position, p.rotation.y, p.pitch, int(p.torch_on) | int(p.eye < 1.3) << 1, p.hands.gesture)
		for i in g.props.size():
			var r = g.props[i]
			if is_instance_valid(r) and (r == p.held or (Time.get_ticks_msec() - int(r.get_meta("thrown", -9999)) < 2500)): _prop.rpc(i, r.global_transform, r.linear_velocity)
	_mic()
	# someone was erased: only eyes that look for them in the dark bring them back
	if erased != 0 and erased != me() and bodies.has(erased):
		var b: Node3D = bodies[erased]
		var to: Vector3 = b.global_position + Vector3.UP * 1.2 - g.pl.cam.global_position
		var see: bool = g.dark > 0.8 and to.length() < 7.0 and to.normalized().dot(-g.pl.cam.global_basis.z) > 0.9
		b.ghostly(g.dark if to.length() < 7.0 else 0.0)
		stare = stare + dt if see else maxf(0, stare - dt)
		if stare > 2.2:
			stare = 0
			g.event("found", [erased])

# ------------------------------------------------------------------ voice
func mic_on() -> void:
	if cap or DisplayServer.get_name() == "headless": return
	var i := AudioServer.get_bus_index("Mic")
	if i < 0:
		AudioServer.add_bus()
		i = AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, "Mic")
		AudioServer.set_bus_mute(i, true)
		AudioServer.add_bus_effect(i, AudioEffectCapture.new())
	cap = AudioServer.get_bus_effect(i, 0)
	var m := AudioStreamPlayer.new()
	m.stream = AudioStreamMicrophone.new()
	m.bus = "Mic"
	add_child(m)
	m.play()

static func pack(x: PackedVector2Array, rate: float) -> PackedByteArray:
	# 16 kHz, 8 bits, louder steps for quiet sounds (mu-law)
	var step := rate / 16000.0
	var out := PackedByteArray()
	out.resize(int(x.size() / step))
	for i in out.size():
		var v: Vector2 = x[int(i * step)]
		var s := clampf((v.x + v.y) * 0.5, -1, 1)
		out[i] = int((signf(s) * log(1.0 + 255.0 * absf(s)) / log(256.0) * 0.5 + 0.5) * 255.0)
	return out

static func unpack(d: PackedByteArray) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(d.size())
	for i in d.size():
		var y := d[i] / 255.0 * 2.0 - 1.0
		var s := signf(y) * (pow(256.0, absf(y)) - 1.0) / 255.0
		out[i] = Vector2(s, s)
	return out

func _mic() -> void:
	if cap == null: return
	var n := cap.get_frames_available()
	if not (talk or open_mic) or g.paused:
		cap.clear_buffer()
		return
	while n >= 1024:
		var d := pack(cap.get_buffer(1024), AudioServer.get_mix_rate())
		n -= 1024
		_voice.rpc(d)
