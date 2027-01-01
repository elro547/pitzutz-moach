class_name Player
extends CharacterBody3D
signal used(area: Area3D)
signal flashed
var boost := 1.0
var look := "m07"
signal step
signal torch_toggled(on: bool)

var cam: Camera3D
var hands: Hands
var light: SpotLight3D
var ray: RayCast3D
var pitch := 0.0
var frozen := true
var torch_on := true
var sens := 0.0021
var held: RigidBody3D
var carrying := false
var stride := 0.0
var eye := 1.62
var target: Area3D
var sway := Vector2.ZERO

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	floor_max_angle = deg_to_rad(50)
	floor_snap_length = 0.35
	var c := CollisionShape3D.new()
	var s := CapsuleShape3D.new()
	s.radius = 0.27
	s.height = 1.74
	c.shape = s
	c.position.y = 0.87
	add_child(c)
	cam = Camera3D.new()
	cam.position.y = eye
	cam.fov = 74
	cam.near = 0.03
	cam.far = 120
	add_child(cam)
	cam.current = true
	ray = RayCast3D.new()
	ray.target_position = Vector3(0, 0, -2.0)
	ray.collision_mask = 5
	ray.collide_with_areas = true
	ray.add_exception(self)
	cam.add_child(ray)
	light = SpotLight3D.new()
	light.spot_range = 17
	light.spot_angle = 31
	light.spot_attenuation = 0.9
	light.light_energy = 7.0
	light.light_color = Color(1, 0.93, 0.8)
	light.shadow_enabled = true
	light.light_volumetric_fog_energy = 0.7
	light.light_projector = _cookie()
	light.light_cull_mask = 0xFFFFFFFD
	add_child(light)
	# eyes that got used to the dark: just enough to see shapes
	var night := OmniLight3D.new()
	night.light_color = Color(0.5, 0.66, 0.9)
	night.light_energy = 0.07
	night.light_specular = 0.0
	night.omni_range = 7
	night.omni_attenuation = 0.6
	night.position = Vector3(0, 0.25, 0)
	night.light_volumetric_fog_energy = 0
	cam.add_child(night)
	hands = Hands.new()
	cam.add_child(hands)
	hands.setup(look)

## New arms when the player picks another character.
func wear(n: String) -> void:
	look = n
	var old := hands
	hands = Hands.new()
	cam.add_child(hands)
	hands.setup(n)
	hands.torch_on = torch_on
	old.queue_free()

## The uneven rings of a real torch lens.
func _cookie() -> ImageTexture:
	var im := Image.create(256, 256, true, Image.FORMAT_RGB8)
	for y in 256:
		for x in 256:
			var d := Vector2(x - 128, y - 128).length() / 128.0
			var v := smoothstep(1.0, 0.86, d) * (0.42 + 0.6 * exp(-d * d * 9.0) + 0.04 * sin(d * 22.0) + 0.04 * sin(atan2(y - 128.0, x - 128.0) * 5.0 + d * 9.0))
			im.set_pixel(x, y, Color(v, v * 0.985, v * 0.95))
	return ImageTexture.create_from_image(im)

func _unhandled_input(e: InputEvent) -> void:
	if frozen: return
	if e is InputEventJoypadButton and e.pressed: _unhandled_joy(e)
	if e is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-e.relative.x * sens)
		pitch = clampf(pitch - e.relative.y * sens, -1.45, 1.45)
		sway = (sway + e.relative * 0.0004).limit_length(0.05)
	if e is InputEventMouseButton and e.pressed:
		if held and e.button_index == MOUSE_BUTTON_LEFT: drop(9.0)
		elif held and e.button_index == MOUSE_BUTTON_RIGHT: drop(0.0)
		elif e.button_index == MOUSE_BUTTON_LEFT: use()
		elif e.button_index == MOUSE_BUTTON_RIGHT: flashed.emit()
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_E:
				if held: drop(0.0)
				else: use()
			KEY_F: set_torch(not torch_on)
			KEY_G: flashed.emit()
			KEY_1: hands.play("wave")
			KEY_2: hands.play("point")
			KEY_3: hands.play("thumb")
			KEY_4: hands.play("hush")

func set_torch(on: bool) -> void:
	torch_on = on
	light.visible = on
	hands.torch_on = on
	torch_toggled.emit(on)

func use() -> void:
	var c = pick()
	if c is Area3D:
		hands.reach = 1.0
		used.emit(c)
	elif c is RigidBody3D and c.is_in_group("prop"):
		hands.reach = 1.0
		held = c
		held.gravity_scale = 0
		held.linear_damp = 9
		held.angular_damp = 7

## What the eyes rest on. Things to use win over the wall right around them.
func pick():
	var sp := get_world_3d().direct_space_state
	var a := cam.global_position
	var b := a - cam.global_basis.z * 2.1
	var q := PhysicsRayQueryParameters3D.create(a, b, 9, [get_rid()])
	var solid := sp.intersect_ray(q)
	var reach_to: float = a.distance_to(solid.position) if solid else 2.1
	if solid and solid.collider.is_in_group("prop"): return solid.collider
	q.collision_mask = 4
	q.collide_with_areas = true
	q.collide_with_bodies = false
	q.hit_from_inside = true
	var hit := sp.intersect_ray(q)
	if hit and a.distance_to(hit.position) < reach_to + 0.3: return hit.collider
	return solid.collider if solid else null

## A game controller: sticks to walk and look, A to use, triggers to throw and flash.
func _pad_input(dt: float) -> void:
	var r := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	if r.length() > 0.18 and not frozen:
		var k := r * r.length() * dt * sens * 1300.0
		rotate_y(-k.x)
		pitch = clampf(pitch - k.y, -1.45, 1.45)

func _unhandled_joy(e: InputEventJoypadButton) -> void:
	match e.button_index:
		JOY_BUTTON_A:
			if held: drop(0.0)
			else: use()
		JOY_BUTTON_X: set_torch(not torch_on)
		JOY_BUTTON_RIGHT_SHOULDER:
			if held: drop(9.0)
			else: flashed.emit()
		JOY_BUTTON_Y: hands.play("wave")

func drop(force: float) -> void:
	if held == null: return
	held.gravity_scale = 1
	held.linear_damp = 0
	held.angular_damp = 0
	held.set_meta("thrown", Time.get_ticks_msec())
	held.apply_central_impulse(-cam.global_basis.z * force * minf(held.mass, 1.2) + Vector3.UP * force * 0.12 * held.mass)
	held = null

func _physics_process(dt: float) -> void:
	var v := Vector2.ZERO
	if not frozen:
		v.x = float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A))
		v.y = float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	var crouch := not frozen and Input.is_physical_key_pressed(KEY_CTRL)
	var sp := 1.3 if crouch else (4.1 if Input.is_physical_key_pressed(KEY_SHIFT) else 2.3)
	var stick := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y))
	if not frozen and stick.length() > 0.22: v = stick
	if Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_STICK) and not crouch: sp = 4.1
	var d := (transform.basis * Vector3(v.x, 0, v.y)).normalized() * sp * boost
	velocity.x = move_toward(velocity.x, d.x, dt * 14)
	velocity.z = move_toward(velocity.z, d.z, dt * 14)
	velocity.y = velocity.y - 9.8 * dt if not is_on_floor() else (3.1 if not frozen and Input.is_physical_key_pressed(KEY_SPACE) else -0.5)
	if velocity.y > 0: floor_snap_length = 0.0
	move_and_slide()
	if is_on_floor(): floor_snap_length = 0.35
	# loose things never block the way: feet nudge them aside
	for p in get_tree().get_nodes_in_group("prop"):
		if p == held: continue
		var o: Vector3 = p.global_position - global_position
		if o.y > -0.2 and o.y < 1.0:
			o.y = 0
			if o.length() < 0.42 and velocity.length() > 0.4: p.apply_central_impulse((o.normalized() * 1.3 + Vector3.UP * 0.15) * p.mass * dt * 14)
	var g := Vector2(get_real_velocity().x, get_real_velocity().z).length()
	hands.speed = g if is_on_floor() else 0.0
	stride += g * dt
	if stride > (0.72 if g < 3 else 1.05):
		stride = 0
		step.emit()
	eye = lerpf(eye, 1.05 if crouch else 1.62, dt * 9)
	var ph := stride / 0.72 * PI
	cam.position = Vector3(0, eye + sin(ph) * 0.018 * minf(g / 2.3, 1.2), 0)
	cam.rotation = Vector3(pitch, 0, -v.x * 0.006)
	if held:
		var want := cam.global_position - cam.global_basis.z * 0.95 - cam.global_basis.y * 0.12
		held.linear_velocity = (want - held.global_position) * 13
		if held.global_position.distance_to(want) > 1.6: drop(0.0)
	hands.holding = held != null or carrying

func _process(dt: float) -> void:
	_pad_input(dt)
	sway = sway.lerp(Vector2.ZERO, 1 - exp(-dt * 9))
	hands.position = Vector3(-sway.x, sway.y, 0)
	hands.rotation = Vector3(sway.y * 0.8, -sway.x * 0.8, 0)
	# the beam trails slightly behind the eyes
	var src := cam.global_transform * Vector3(0.17, -0.17, -0.45)
	light.global_position = src
	var aim := (cam.global_transform * Vector3(0, 0, -7)) - src
	var q := Basis.looking_at(aim.normalized(), Vector3.UP if absf(aim.normalized().y) < 0.98 else Vector3.RIGHT).get_rotation_quaternion()
	light.global_basis = Basis(light.global_basis.get_rotation_quaternion().slerp(q, 1 - exp(-dt * 13)))
	target = null
	if not frozen:
		var c = pick()
		if c is Area3D: target = c
