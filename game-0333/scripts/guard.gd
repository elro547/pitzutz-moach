class_name Guard
extends CharacterBody3D
## A man in a suit with no face. He sees only what is lit, hears what falls, and hates light in his eyes.
var g
var market
var id := 0
var body: Actor
var lamp: SpotLight3D
var route: Array[Vector3] = []
var at := 0
var mode := "walk"          # walk, stand, check, chase, blind
var left := 0.0
var sus := 0.0              # how sure he is that somebody is there
var who := 0                # player he is after
var last := Vector3.ZERO
var immune := 0.0
var net_to := Vector3.ZERO
var net_yaw := 0.0
var stuck := 0.0
var glare := 0.0
const SURE := [2.4, 1.2, 0.75]
const RUN := [2.9, 3.35, 3.8]

func setup(game, mk, n: int, path: Array[Vector3]) -> void:
	g = game
	market = mk
	id = n
	route = path
	collision_layer = 0
	collision_mask = 1
	floor_snap_length = 0.35
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.28
	s.height = 1.75
	c.shape = s
	c.position.y = 0.88
	add_child(c)
	body = Actor.make("res://assets/chars/h12.glb")
	add_child(body)
	_no_face()
	lamp = SpotLight3D.new()
	lamp.spot_range = 13
	lamp.spot_angle = 30
	lamp.spot_attenuation = 0.8
	lamp.light_energy = 7.0
	lamp.light_color = Color(0.85, 0.93, 1)
	lamp.light_volumetric_fog_energy = 2.4
	lamp.position = Vector3(0.22, 1.35, 0.3)
	lamp.rotation = Vector3(-0.1, PI, 0)
	add_child(lamp)
	global_position = path[0]
	net_to = path[0]

func _no_face() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.72, 0.64, 0.58)
	skin.roughness = 0.5
	var bare := StandardMaterial3D.new()        # no hair at all: nothing to remember him by
	bare.albedo_color = Color(0, 0, 0, 0)
	bare.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(i)
			if m and ("head" in m.resource_name or "opacity" in m.resource_name): mi.set_surface_override_material(i, skin if "head" in m.resource_name else bare)
		if Lit.ready(): Optimize.convert_node(mi)

func hear(p: Vector3) -> void:
	if mode in ["chase", "blind"]: return
	mode = "check"
	last = p
	left = 9.0
	if randf() < 0.6: g.say("m_guard1", global_position + Vector3.UP * 1.6, "Room")

func stun() -> void:
	if immune > 0: return
	mode = "blind"
	left = 5.0
	immune = 16.0
	sus = 0
	body.play("angry", "angry")
	g.snd("sting", global_position, -10, 1.5)

func _walk(to: Vector3, sp: float, dt: float) -> bool:
	var d := to - global_position
	d.y = 0
	if d.length() < 0.5: return true
	var dir := d.normalized()
	if stuck > 0.5: dir = dir.rotated(Vector3.UP, 1.25 * (1 if id % 2 else -1))      # step around what is in the way
	velocity.x = dir.x * sp
	velocity.z = dir.z * sp
	rotation.y = lerp_angle(rotation.y, atan2(dir.x, dir.z), 1.0 - exp(-dt * 6.0))
	return false

func _sees(p: Vector3, torch: bool, low: bool) -> float:
	var eye := global_position + Vector3.UP * 1.6
	var to := p + Vector3.UP * (0.7 if low else 1.3) - eye
	var d := to.length()
	if d < 1.5: return 1.0
	var facing := Vector3(to.x, 0, to.z).normalized().dot(global_basis.z)
	if facing < 0.82: return 0.0
	var reach := 12.5 if torch or market.lit(p) else 6.0
	if low: reach *= 0.6
	if d > reach: return 0.0
	var q := PhysicsRayQueryParameters3D.create(eye, eye + to, 1)
	if not get_world_3d().direct_space_state.intersect_ray(q).is_empty(): return 0.0
	return clampf(1.35 - d / reach, 0.3, 1.0)

func _physics_process(dt: float) -> void:
	if g == null or g.paused: return
	var flat := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	if not g.master():
		var b := global_position
		global_position = global_position.lerp(net_to, 1.0 - exp(-dt * 10.0))
		rotation.y = lerp_angle(rotation.y, net_yaw, 1.0 - exp(-dt * 10.0))
		if mode != "blind": body.stride(b.distance_to(global_position) / dt)
		_lamp()
		return
	immune -= dt
	left -= dt
	velocity.x = 0
	velocity.z = 0
	velocity.y = -0.5 if is_on_floor() else velocity.y - 9.8 * dt
	# who is in sight?
	var best := 0.0
	if mode != "blind" and market.phase in ["hunt", "home"]:
		for p in market.people():
			if p.safe: continue
			var s := _sees(p.pos, p.torch, p.low)
			if s > best:
				best = s
				who = p.id
				last = p.pos
	if best > 0: sus = minf(1.3, sus + dt * best / SURE[g.level])
	else: sus = maxf(0, sus - dt * 0.35)
	if sus >= 1.0 and mode != "chase":
		mode = "chase"
		g.event("alert", [id])
	match mode:
		"walk":
			if sus > 0.35: mode = "stand"; left = 1.5
			elif _walk(route[at], 1.25, dt):
				at = (at + 1) % route.size()
				mode = "stand"
				left = randf_range(1.5, 3.5)
				body.play("look")
		"stand":
			if sus > 0.35:
				var to := last - global_position
				rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), 1.0 - exp(-dt * 4.0))
			else: rotation.y += sin(Time.get_ticks_msec() * 0.0013 + id) * dt * 0.7
			if left < 0: mode = "walk"
		"check":
			if _walk(last, 1.9, dt) or left < 0:
				mode = "stand"
				left = 3.5
				body.play("look")
		"chase":
			_walk(last, RUN[g.level], dt)
			if best > 0: left = 4.0
			for p in market.people():
				if not p.safe and p.pos.distance_to(global_position) < 1.15 and absf(p.pos.y - global_position.y) < 1.5:
					g.event("caught", [p.id])
					_calm()
			if left < 0:
				_calm()
				g.say("m_guard2", global_position + Vector3.UP * 1.6, "Room")
		"blind":
			if left < 0: _calm()
	move_and_slide()
	stuck = stuck + dt if Vector2(velocity.x, velocity.z).length() > 0.5 and flat < 0.35 else maxf(0, stuck - dt * 0.5)
	if stuck > 1.6 and mode == "walk":
		at = (at + 1) % route.size()
		stuck = 0
	if mode != "blind": body.stride(flat)
	_lamp()

func _calm() -> void:
	mode = "stand"
	left = 2.0
	sus = 0
	if body.clip == "angry": body.play("idle_m")

func _lamp() -> void:
	var d: float = g.pl.global_position.distance_to(global_position)
	lamp.visible = d < 40 and mode != "blind"
	lamp.shadow_enabled = d < 13 and g.quality > 0 and market.nearest == id
	lamp.light_color = Color(1, 0.35, 0.25) if mode == "chase" else (Color(1, 0.82, 0.5) if sus > 0.35 else Color(0.85, 0.93, 1))
