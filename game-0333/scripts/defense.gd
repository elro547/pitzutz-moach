class_name Defense
extends Node3D
## Chapter three: they come to take Eran back. "Dodgeball against zombies" from Pitzutz Moach, grown up:
## waves, a random upgrade between them and a boss. The flash burns them, and so does whatever you throw.
var g
var w: World
var phase := ""            # intro, wave, break, over
var wave := 0
var memory := 100.0
var shades := {}           # id -> {node, body, kind, hp, stun, lit, mat, hurt, to, yaw}
var queue: Array = []
var next_id := 1
var spawn_t := 0.0
var break_t := 0.0
var net_t := 0.0
var built := false
var props: Array = []
var home := {}
var moti: Actor
var moti_t := 0.0
var offers: Array = []
var kills := 0
var endless := false
var boss_t := 0.0
# what the upgrades change
var flash_wide := 0.82
var flash_time := 2.6
var flash_damage := 1.0
var throw_damage := 2.0
var charge := 1.0
var glow: OmniLight3D
const ERAN_AT := Vector3(2.2, 0.0, 12.3)
const HP := {"walk": 2.0, "run": 1.0, "big": 6.0, "boss": 22.0}
const SPEED := {"walk": 1.15, "run": 2.5, "big": 0.75, "boss": 0.6}
const DRAIN := {"walk": 2.2, "run": 1.6, "big": 5.0, "boss": 9.0}
const UPGRADES := {"wide": ["פלאש רחב", "תופס גם את מי שבצד"], "fast": ["טעינה מהירה", "הפלאש חוזר מהר יותר"], "hot": ["פלאש חזק", "נזק כפול"], "arm": ["זריקה של זומבים", "חפצים פוגעים חזק יותר"], "legs": ["רגליים קלות", "הולכים ורצים מהר יותר"], "food": ["שניצל של סבתא", "ערן נזכר: \u200e+30 לזיכרון"]}

func build() -> void:
	built = true
	w = g.w
	var wood := w.mat("dark_wood", 1.0, Color(0.5, 0.4, 0.3), 0.7)
	for x in [-0.4, 4.4]:
		var t := w.box(Vector3(x - 0.55, 0.0, 11.5), Vector3(x + 0.55, 0.72, 12.2), wood, true, self)
		if Lit.ready(): t.material_override = Lit.of(t.material_override)
		var i := 0
		for d in [["pot_enamel_01", 0.9], ["rubber_duck_toy", 0.3], ["food_pomegranate_01", 0.25], ["wine_bottles_01", 0.8], ["food_apple_01", 0.2], ["alarm_clock_01", 0.3]]:
			_ammo(d[0], d[1], Vector3(x - 0.38 + (i % 3) * 0.38, 0.72, 11.65 + int(i / 3) * 0.34))
			i += 1
	for d in [["football", Vector3(0.9, 0, 11.4)], ["vintage_suitcase", Vector3(3.5, 0, 11.4)], ["cardboard_box_01", Vector3(-1.4, 0, 11.8)], ["plastic_monobloc_chair_01", Vector3(5.6, 0, 11.6)]]: _ammo(d[0], 1.2, d[1])
	glow = OmniLight3D.new()
	glow.light_color = Color(0.9, 0.95, 1)
	glow.omni_range = 13
	glow.light_energy = 0
	glow.shadow_enabled = false
	add_child(glow)
	var key := OmniLight3D.new()
	key.light_color = Color(1, 0.75, 0.5)
	key.light_energy = 1.6
	key.omni_range = 5
	key.position = ERAN_AT + Vector3(0, 2.4, -0.4)
	add_child(key)

func _ammo(n: String, mass: float, at: Vector3) -> void:
	var p := w.prop(n, at, mass)
	if Lit.ready(): for m in p.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	p.body_entered.connect(g._bump.bind(p))
	props.append(p)
	home[p] = p.transform

func begin() -> void:
	w = g.w
	if not built: build()
	g.state = "defend"
	phase = "intro"
	wave = 0
	memory = 100.0
	var i: int = maxi(0, g.net.players.keys().find(g.net.me())) if g.net.online else 0
	g.pl.global_position = Vector3(1.0 + i * 0.9, 0.05, 10.6)
	g.pl.rotation.y = 0.0
	g.pl.pitch = -0.05
	g.pl.set_torch(true)
	g.eran = Actor.make("res://assets/chars/m16.glb")
	add_child(g.eran)
	if Lit.ready(): for m in g.eran.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	g.eran.global_position = ERAN_AT
	g.eran.rotation.y = PI
	g.pl.frozen = false
	g.create_tween().tween_property(g.black, "color:a", 0.0, 2.5)
	g.show_hint("פרק שלישי: באים לקחת אותו\nקליק ימני: פלאש  ·  קליק שמאלי: להרים ולזרוק", 7)
	await g.wait(1.5)
	await g.say("d_eran1", ERAN_AT + Vector3(0, 1.6, 0), "Room")
	await g.wait(0.4)
	await g.say("d_eran2", ERAN_AT + Vector3(0, 1.6, 0), "Room")
	if g.master(): g.event("wave", [1])

func start_wave(n: int) -> void:
	wave = n
	phase = "wave"
	offers = []
	g.hint_t = 0
	g.snd("chime", ERAN_AT + Vector3(0, 2, 0), 3)
	g.show_hint("גל %d" % n + ("  ·  הלילה הארוך" if endless else "  מתוך 5"), 3)
	if n == 3 and moti == null: _moti_arrives()
	if not g.master(): return
	var many: float = 1.0 + 0.45 * (maxi(1, g.net.players.size()) - 1)
	var soft: float = [0.65, 1.0, 1.35][g.level]
	queue = []
	var plan := {"walk": 3 + n, "run": maxi(0, n - 1), "big": maxi(0, n - 2)}
	for k in plan: for i in ceili(plan[k] * many * soft): queue.append(k)
	queue.shuffle()
	if n % 5 == 0: queue.push_front("boss")
	spawn_t = 1.0

func _spawn(kind: String, id: int, at: Vector3) -> Dictionary:
	var n := Node3D.new()
	add_child(n)
	n.global_position = at
	var body := Actor.make("res://assets/chars/h12.glb")
	n.add_child(body)
	var mat := ShaderMaterial.new()
	mat.shader = load("res://scripts/shade.gdshader")
	for m in body.find_children("*", "MeshInstance3D", true, false):
		m.material_override = mat
		m.layers = 4
	n.scale = Vector3.ONE * {"walk": 1.0, "run": 0.92, "big": 1.28, "boss": 1.6}[kind]
	var hp: float = HP[kind] * (1.0 + 0.5 * maxi(0, g.net.players.size() - 1) if kind == "boss" else 1.0)
	var d := {"node": n, "body": body, "mat": mat, "kind": kind, "hp": hp, "stun": 0.0, "lit": false, "hurt": 0.0, "to": at, "yaw": 0.0}
	shades[id] = d
	g.snd("sting", at, -14 if kind != "boss" else 2, 1.7 if kind != "boss" else 0.7)
	return d

func _edge() -> Vector3:
	var side := -1.0 if randf() < 0.5 else 1.0
	return Vector3(2.2 + side * randf_range(14, 22), -0.14, randf_range(3.6, 9.8))

# ------------------------------------------------------------------ fighting
## Right click: a burst of light from the eyes outwards.
func flash() -> void:
	if g.state != "defend" or charge < 1.0 or g.pl.frozen: return
	charge = 0.0
	g.pl.hands.play("point")
	var c: Camera3D = g.pl.cam
	g.event("flash", [c.global_position, -c.global_basis.z, flash_wide, flash_damage])

func on_flash(at: Vector3, dir: Vector3, wide: float, damage: float) -> void:
	glow.global_position = at + dir * 0.6
	glow.light_energy = 7.0
	g.snd("switch", at, 8, 0.45)
	g.snd("shatter0", at, -12, 1.7)
	if not g.master(): return
	for id in shades.keys():
		var s: Dictionary = shades[id]
		var to: Vector3 = s.node.global_position + Vector3(0, 1.2, 0) - at
		if to.length() < 11.0 and (to.normalized().dot(dir) > wide or to.length() < 2.2):
			_damage(id, damage, 1.4 if s.kind != "boss" else 0.5)

func _damage(id: int, n: float, stun: float) -> void:
	if not shades.has(id): return
	var s: Dictionary = shades[id]
	s.hp -= n
	s.hurt = 1.0
	s.stun = maxf(s.stun, stun)
	if s.hp <= 0: g.event("fade", [id])
	elif s.kind == "boss" and randf() < 0.3: s.node.global_position += Vector3(randf_range(-4, 4), 0, randf_range(-2, 1))

func fade(id: int) -> void:
	if not shades.has(id): return
	var s: Dictionary = shades[id]
	shades.erase(id)
	kills += 1
	Profile.track(g, "kill")
	Profile.add_xp(g, 30 if s.kind == "boss" else 2)
	g.snd("thud%d" % (randi() % 4), s.node.global_position + Vector3.UP, 0, 0.6)
	g.snd("good", s.node.global_position + Vector3.UP, -14, 1.9)
	var n: Node3D = s.node
	var tw := create_tween().set_parallel()
	tw.tween_property(n, "scale", Vector3(0.05, n.scale.y * 1.7, 0.05), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(n.queue_free)
	if s.kind == "boss":
		g.achieve("boss")
		g.say("d_eran4", ERAN_AT + Vector3(0, 1.6, 0), "Room")

func pick(i: int) -> void:
	if phase != "break" or i >= offers.size(): return
	var id: String = offers[i]
	offers = []
	g.hint_t = 0
	g.snd("good", g.pl.global_position + Vector3.UP, -6)
	match id:
		"wide": flash_wide = maxf(0.45, flash_wide - 0.17)
		"fast": flash_time *= 0.7
		"hot": flash_damage += 1.0
		"arm": throw_damage += 2.0
		"legs": g.pl.boost *= 1.15
		"food": g.event("food", [])
	g.show_hint(UPGRADES[id][0], 2.5)

func food() -> void:
	memory = minf(100.0, memory + 30.0)
	g.say("d_gran2", ERAN_AT + Vector3(0, 1.6, 1.0), "Room")

func _moti_arrives() -> void:
	moti = Actor.make("res://assets/chars/h0.glb")
	add_child(moti)
	if Lit.ready(): for m in moti.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	moti.global_position = Vector3(6.8, 0.0, 11.4)
	moti.rotation.y = -2.0
	var br := w.model("plastic_broom", Vector3.ZERO, 0, 1, false, moti)
	br.position = Vector3(0.38, 0.7, 0.15)
	br.rotation_degrees.z = -35
	if Lit.ready(): for m in br.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	moti_t = 9.0
	await g.wait(2.5)
	g.say("d_moti1", moti.global_position + Vector3(0, 1.7, 0), "Room")

func _end(won: bool) -> void:
	if won:
		g.achieve("defend")
		g.show_hint("ערן נזכר בהכול.\nמכאן זה ״הלילה הארוך״: כמה גלים תחזיקו? (Esc לתפריט)", 9)
		endless = true
		memory = 100.0
		await g.say("d_gran1", ERAN_AT + Vector3(0, 1.6, 1.0), "Room")
		return
	phase = "over"
	g.state = "over"
	g.pl.frozen = true
	g.create_tween().tween_property(g.black, "color:a", 1.0, 2.0)
	g.show_hint(("החזקתם עד גל %d. שיא: %d" % [wave, g.load_value("defend", "best", 0)]) if endless else "ערן נשכח. שוב.\nהגעתם לגל %d" % wave, 9999)
	await g.wait(6.0)
	g.to_menu()

# ------------------------------------------------------------------ the night
func people() -> Array:
	var a := [{"pos": g.pl.global_position, "eye": g.pl.cam.global_position, "dir": -g.pl.cam.global_basis.z, "torch": g.pl.torch_on, "id": g.net.me()}]
	for id in g.net.bodies:
		var b: Avatar = g.net.bodies[id]
		a.append({"pos": b.to, "eye": b.to + Vector3.UP * 1.6, "dir": -b.global_basis.z, "torch": bool(b.flags & 1), "id": id})
	return a

func _process(dt: float) -> void:
	if g == null or g.state != "defend" or g.paused: return
	charge = minf(1.0, charge + dt / flash_time)
	glow.light_energy = move_toward(glow.light_energy, 0.0, dt * 22.0)
	g.eran.look_at_pos = g.pl.cam.global_position
	for s in shades.values():
		s.hurt = move_toward(s.hurt, 0.0, dt * 3.0)
		s.mat.set_shader_parameter("hurt", s.hurt * 0.6)
	if moti: moti_t -= dt
	if g.master(): _run(dt)
	else: for s in shades.values():
		var b: Vector3 = s.node.global_position
		s.node.global_position = b.lerp(s.to, 1.0 - exp(-dt * 10.0))
		s.node.rotation.y = lerp_angle(s.node.rotation.y, s.yaw, 1.0 - exp(-dt * 8.0))
		s.body.stride(b.distance_to(s.node.global_position) / maxf(dt, 0.001) / s.node.scale.x)
	if g.net.online and g.master():
		net_t -= dt
		if net_t < 0:
			net_t = 0.1
			var a := []
			for id in shades: a.append([id, shades[id].kind, shades[id].node.global_position, shades[id].node.rotation.y])
			g.net.send_shades.rpc(a, memory)

func sync(a: Array, mem: float) -> void:
	memory = mem
	for e in a:
		if not shades.has(e[0]): _spawn(e[1], e[0], e[2])
		shades[e[0]].to = e[2]
		shades[e[0]].yaw = e[3]

func _run(dt: float) -> void:
	if phase == "break":
		break_t -= dt
		if break_t < 0: g.event("wave", [wave + 1])
		return
	if phase != "wave": return
	spawn_t -= dt
	if spawn_t < 0 and not queue.is_empty() and shades.size() < 11:
		var k: String = queue.pop_front()
		_spawn(k, next_id, _edge())
		next_id += 1
		spawn_t = randf_range(0.8, 2.2) * [1.3, 1.0, 0.75][g.level]
		if k == "boss":
			g.say("d_boss1", ERAN_AT + Vector3(0, 2, -6), "Room")
			g.say("d_eran3", ERAN_AT + Vector3(0, 1.6, 0), "Room")
	var ppl := people()
	# thrown things hurt
	for p in props:
		if not is_instance_valid(p): continue
		var v := maxf(p.linear_velocity.length(), maxf(p.get_meta("v0", 0.0), p.get_meta("v1", 0.0)))
		if v < 3.0 or p == g.pl.held: continue
		for id in shades.keys():
			var n: Node3D = shades[id].node
			var c := n.global_position + Vector3(0, 1.1 * n.scale.y, 0)
			if Vector2(p.global_position.x - c.x, p.global_position.z - c.z).length() < 0.55 * n.scale.x and absf(p.global_position.y - c.y) < 1.1 * n.scale.y:
				_damage(id, throw_damage, 1.0)
				p.linear_velocity = -p.linear_velocity * 0.2 + Vector3.UP * 2.0
				break
		if p.global_position.y < -3: p.transform = home[p]
	for id in shades.keys():
		var s: Dictionary = shades[id]
		var n: Node3D = s.node
		s.stun = maxf(0.0, s.stun - dt)
		var slow := 1.0
		for p in ppl:
			var to: Vector3 = n.global_position + Vector3(0, 1.2, 0) - p.eye
			if p.torch and to.length() < 14.0 and to.normalized().dot(p.dir) > 0.93: slow = 0.55
		var goal := ERAN_AT
		var d := goal - n.global_position
		d.y = 0
		var move := Vector3.ZERO
		if s.stun <= 0:
			if d.length() > 1.15 * n.scale.x:
				var side := Vector3(-d.z, 0, d.x).normalized() * sin(Time.get_ticks_msec() * 0.001 + id * 2.1) * (0.8 if s.kind == "run" else 0.25)
				move = (d.normalized() + side).normalized() * SPEED[s.kind] * slow * [0.85, 1.0, 1.15][g.level]
			else:
				memory -= DRAIN[s.kind] * [0.6, 1.0, 1.4][g.level] * dt
		for o in shades.values():
			var away: Vector3 = n.global_position - o.node.global_position
			if o.node != n and away.length() < 0.8 and away.length() > 0.01: move += away.normalized() * 0.5
		n.global_position += move * dt
		n.global_position.y = 0.0 if n.global_position.z > 10.2 or n.global_position.z < 3.2 else -0.14
		if move.length() > 0.05: n.rotation.y = lerp_angle(n.rotation.y, atan2(move.x, move.z), 1.0 - exp(-dt * 6.0))
		s.body.stride(move.length() / n.scale.x)
		# walking into one of them costs you your thoughts for a moment
		if s.stun <= 0:
			for p in ppl:
				if Vector2(p.pos.x - n.global_position.x, p.pos.z - n.global_position.z).length() < 0.75 * n.scale.x:
					s.stun = 2.5
					g.event("dazed", [p.id])
	if moti and moti_t < 0:
		moti_t = 17.0
		g.event("broom", [])
	if shades.has(next_id - 1) or not shades.is_empty():
		boss_t -= dt
		for s in shades.values():
			if s.kind == "boss" and boss_t < 0:
				boss_t = 11.0
				for i in 2: queue.push_front("run")
	if memory <= 0:
		memory = 0
		g.event("dend", [])
		return
	if queue.is_empty() and shades.is_empty():
		phase = "break"
		break_t = 12.0
		g.event("rest", [wave])

func rest(n: int) -> void:
	phase = "break"
	var pool := UPGRADES.keys()
	pool.shuffle()
	offers = pool.slice(0, 3)
	g.snd("good", ERAN_AT + Vector3(0, 2, 0), 0)
	var best: int = g.load_value("defend", "best", 0)
	if n > best: g.save_value("defend", "best", n)
	Profile.track(g, "wave")
	Profile.add_xp(g, 20)
	var t := "הגל נגמר. לבחור:"
	for i in 3: t += "\n%d  %s: %s" % [i + 1, UPGRADES[offers[i]][0], UPGRADES[offers[i]][1]]
	g.show_hint(t, 11)
	for p in props:
		if is_instance_valid(p) and p != g.pl.held and p.global_position.distance_to(ERAN_AT) > 4.0:
			p.linear_velocity = Vector3.ZERO
			p.angular_velocity = Vector3.ZERO
			p.transform = home[p]
	if n == 5 and not endless: _end(true)

func dazed(id: int) -> void:
	if id != g.net.me(): return
	charge = 0.0
	g.pl.drop(0.0)
	g.snd("sting", g.pl.global_position, 0)
	g.danger.daze = 1.0
	g.show_hint("...מה עשיתם פה?", 2)

func broom() -> void:
	if moti == null: return
	moti.play("angry", "idle_m")
	g.snd("broom", moti.global_position, 8, 1.1)
	for s in shades.values():
		s.stun = maxf(s.stun, 3.5)
		s.hurt = 0.7

func lose() -> void:
	if phase != "over": _end(false)

func text() -> String:
	var bar := int(round(memory * 0.14))
	var t := "%s\n[font_size=30]הזיכרון של ערן  %d%%[/font_size]\n[color=%s]%s[/color]" % [("הלילה הארוך · גל %d" % wave) if endless else ("גל %d מתוך 5" % maxi(1, wave)), int(memory), "#7fffd0" if memory > 35 else "#ff8a70", "■".repeat(bar) + "□".repeat(14 - bar)]
	t += "\n[font_size=28]%s   ·   נמחקו %d[/font_size]" % ["[color=#ffffff]פלאש מוכן[/color]" if charge >= 1.0 else "[color=#8a8578]פלאש נטען %d%%[/color]" % int(charge * 100), kills]
	return t
