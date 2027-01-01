class_name Detail
extends Node3D
## Everything that makes the place lived in: handwriting, damage, moving parts, the street's life.
const F := World.F
var w: World
var dark_mats: Array[ShaderMaterial] = []
var lamp_pivot: Node3D
var lamp_vel := Vector2.ZERO
var lamp_ang := Vector2.ZERO
var laundry: Array[Node3D] = []

func setup(world: World) -> void:
	w = world
	_papers()
	_damage()
	_heights()
	_lamp()
	_fourth_plate()
	_fridge()
	_books()
	_notebook()
	_breakables()
	_moving_parts()
	_shops()
	_street_life()
	_thread()

# ------------------------------------------------------------------ pictures on things
func quad(tex: String, pos: Vector3, yaw: float, size: Vector2, rough := 0.85, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/decals/%s.png" % tex)
	m.roughness = rough
	if tex.begins_with("poster"): m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees.y = yaw
	parent.add_child(mi)
	return mi

func decal(tex: String, pos: Vector3, yaw: float, size: Vector2, flat := false, a := 1.0) -> void:
	var d := Decal.new()
	d.texture_albedo = load("res://assets/decals/%s.png" % tex)
	d.size = Vector3(size.x, 0.12, size.y)
	d.basis = Basis(Vector3.UP, deg_to_rad(yaw)) * (Basis() if flat else Basis(Vector3.RIGHT, PI / 2))
	d.position = pos
	d.modulate = Color(1, 1, 1, a)
	d.distance_fade_enabled = true
	d.distance_fade_begin = 22
	add_child(d)

func look(pos: Vector3, size: Vector3, id: String) -> void:
	var n := Node3D.new()
	n.position = pos
	add_child(n)
	w.interact(n, size, "look", id)

func glow_mark(pic: String, pos: Vector3, yaw: float, size: Vector2) -> void:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/erased.gdshader")
	m.set_shader_parameter("pic", load("res://assets/marks/%s.png" % pic))
	m.set_shader_parameter("dark", 0.0)
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees.y = yaw
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.set_meta("id", pic)
	add_child(mi)
	w.marks.append(mi)

func _papers() -> void:
	quad("calendar", Vector3(0.07, F + 1.55, -4.62), 90, Vector2(0.38, 0.51))
	glow_mark("calendar", Vector3(0.076, F + 1.55, -4.62), 90, Vector2(0.38, 0.51))
	look(Vector3(0.1, F + 1.55, -4.62), Vector3(0.1, 0.45, 0.35), "calendar")
	quad("note", Vector3(-5.2, F + 1.24, -6.335), 0, Vector2(0.3, 0.21))
	look(Vector3(-5.2, F + 1.24, -6.3), Vector3(0.25, 0.2, 0.12), "note")
	quad("photo", Vector3(-4.8, F + 1.6, -6.318), 0, Vector2(0.5, 0.315), 0.75)
	glow_mark("photo", Vector3(-4.8, F + 1.6, -6.312), 0, Vector2(0.5, 0.315))
	look(Vector3(-4.8, F + 1.6, -6.3), Vector3(0.6, 0.42, 0.1), "photo")
	quad("sea", Vector3(-5.868, F + 1.62, -2.1), 90, Vector2(0.44, 0.66), 0.75)
	look(Vector3(-5.86, F + 1.62, -2.1), Vector3(0.1, 0.7, 0.5), "frame")
	look(Vector3(1.9, F + 0.4, -9.35), Vector3(1.2, 0.8, 0.6), "boxes")
	look(Vector3(-5.2, F + 0.5, -8.7), Vector3(0.9, 0.5, 1.9), "bed")

func _heights() -> void:
	# pencil marks of a boy; the rest of his life only shows in the dark
	decal("heights", Vector3(-2.5, F + 1.0, -6.34), 0, Vector2(0.5, 2.0))
	glow_mark("heights", Vector3(-2.5, F + 1.0, -6.333), 0, Vector2(0.5, 2.0))
	look(Vector3(-2.5, F + 1.2, -6.3), Vector3(0.5, 1.5, 0.1), "heights")

func _damage() -> void:
	for d in [
		["leak0", Vector3(-5.9, F + 2.1, -4.0), 90, Vector2(0.9, 1.5)], ["leak1", Vector3(2.9, F + 2.1, -3.9), -90, Vector2(1.0, 1.4)],
		["leak2", Vector3(-3.0, F + 2.2, -9.9), 0, Vector2(1.3, 1.3)], ["crack0", Vector3(-3.05, F + 2.1, -0.23), 180, Vector2(1.1, 1.1)],
		["crack1", Vector3(1.9, F + 2.0, -5.06), 180, Vector2(0.9, 0.9)], ["grime0", Vector3(-1.05, F + 1.15, -4.94), 0, Vector2(0.55, 0.55)],
		["grime1", Vector3(2.9, F + 1.2, -5.05), -90, Vector2(0.5, 0.6)], ["grime0", Vector3(2.9, F + 1.35, -1.8), -90, Vector2(1.1, 0.9)],
		["leak1", Vector3(5.9, 7.9, -3.0), -90, Vector2(1.4, 2.0)], ["leak0", Vector3(5.9, 4.6, -5.5), -90, Vector2(1.2, 2.4)], ["leak2", Vector3(3.1, 1.9, -2.5), 90, Vector2(1.2, 2.2)],
		["crack0", Vector3(4.6, 7.6, -7.3), 0, Vector2(1.6, 1.6)], ["crack1", Vector3(5.9, 1.4, -4.2), -90, Vector2(1.5, 1.5)],
		["leak0", Vector3(7.6, 2.4, 0), 0, Vector2(1, 1)], ["leak2", Vector3(6.12, 3.2, -2.4), 90, Vector2(1.8, 3.6)], ["leak1", Vector3(6.12, 2.8, -9.4), 90, Vector2(1.6, 3.4)],
		["leak0", Vector3(-3.0, 2.3, 0.02), 0, Vector2(1.6, 2.6)], ["leak2", Vector3(3.3, 5.0, 0.02), 0, Vector2(1.5, 3.0)], ["leak1", Vector3(-9.6, 2.2, 0.02), 0, Vector2(1.6, 3)],
	]: decal(d[0], d[1], d[2], d[3])
	for c in [[-3, F + 2.84, -3.9, 1.6], [1.4, F + 2.84, -1.2, 1.3], [-4.4, F + 2.84, -5.7, 1.2], [-4.2, F + 2.84, -8.4, 1.9]]:
		decal("grime%d" % (int(c[3] * 10) % 2), Vector3(c[0], c[1], c[2]), c[0] * 60, Vector2(c[3], c[3]), true, 0.8)
	for c in [[7.6, -2.0], [8.9, -6.5], [2.2, 1.9], [-5.2, 1.0], [-12, 2.0], [9.0, 11.4], [-3.5, 12.2], [0.5, 4.2]]:
		decal("leaves", Vector3(c[0], 0.0, c[1]), c[0] * 70, Vector2(1.7, 1.7), true)

# ------------------------------------------------------------------ physics toys
func _lamp() -> void:
	# the living-room lamp hangs on a real pendulum and carries its lights with it
	lamp_pivot = Node3D.new()
	lamp_pivot.position = Vector3(-3.0, F + World.H, -2.6)
	lamp_pivot.add_to_group("moving")
	add_child(lamp_pivot)
	for c in w.get_children():
		if c is Node3D and c != self and absf(c.position.x + 3.0) < 0.05 and absf(c.position.z + 2.6) < 0.05 and c.position.y > F + 1.7 and c.position.y < F + World.H + 0.05:
			c.reparent(lamp_pivot)
	w.interact(lamp_pivot, Vector3(0.5, 0.6, 0.5), "lamp", null, Vector3(0, -0.85, 0))

func push_lamp(dir: Vector3, k := 1.0) -> void:
	lamp_vel += Vector2(dir.z, -dir.x) * k

func _physics_process(dt: float) -> void:
	# remember how fast things flew just before they hit
	for p in get_tree().get_nodes_in_group("prop"):
		p.set_meta("v1", p.get_meta("v0", 0.0))
		p.set_meta("v0", p.linear_velocity.length())
	if lamp_pivot:
		for p in get_tree().get_nodes_in_group("prop"):
			if p.linear_velocity.length() > 1.0 and p.global_position.distance_to(lamp_pivot.global_position + Vector3(0, -0.85, 0)) < 0.42 and lamp_vel.length() < 1.5: push_lamp(p.linear_velocity * 0.45)
		lamp_vel += (-lamp_ang * 11.5 - lamp_vel * 0.32) * dt
		lamp_ang = (lamp_ang + lamp_vel * dt).limit_length(0.95)
		# a lamp at rest must be truly still: every move makes all shadows around it redraw
		if lamp_ang.length() + lamp_vel.length() < 0.004:
			lamp_ang = Vector2.ZERO
			lamp_vel = Vector2.ZERO
		var r := Vector3(lamp_ang.x, 0, lamp_ang.y)
		if not r.is_equal_approx(lamp_pivot.rotation): lamp_pivot.rotation = r
	for i in laundry.size():
		var t := Time.get_ticks_msec() * 0.001
		laundry[i].rotation.x = sin(t * 1.1 + i * 1.7) * 0.07 + sin(t * 2.7 + i) * 0.03

func plate_mesh(parent: Node3D, m: Material) -> MeshInstance3D:
	return w._lathe(parent, [[0.0, 0.0], [0.0, 0.055], [0.004, 0.062], [0.017, 0.118], [0.02, 0.12], [0.02, 0.117], [0.008, 0.064], [0.005, 0.0]], m, Vector3.ONE)

func _ceramic(c: Color) -> StandardMaterial3D:
	var m := w.flat_mat(c, 0.12)
	m.clearcoat_enabled = true
	m.clearcoat = 0.6
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func body(pos: Vector3, size: Vector3, mass: float, nm: String, breaks := true) -> RigidBody3D:
	var rb := RigidBody3D.new()
	rb.mass = mass
	rb.position = pos
	rb.collision_layer = 8
	rb.collision_mask = 9
	rb.contact_monitor = true
	rb.max_contacts_reported = 2
	rb.continuous_cd = true
	rb.add_to_group("prop")
	rb.set_meta("name", nm)
	if breaks: rb.set_meta("breaks", size)
	var c := CollisionShape3D.new()
	var s := CylinderShape3D.new()
	s.radius = size.x / 2
	s.height = size.y
	c.shape = s
	rb.add_child(c)
	w.add_child(rb)
	w.props.append(rb)
	return rb

func _breakables() -> void:
	for c in [[-2.3, -2.35], [-2.3, -3.05], [-1.8, -2.35]]:
		var rb := body(Vector3(c[0], F + 0.655, c[1]), Vector3(0.24, 0.022, 0.24), 0.35, "plate")
		plate_mesh(rb, _ceramic(Color(0.86, 0.84, 0.78))).position.y = -0.01
	for i in 3:
		var x := 0.95 + i * 0.12
		var rb := body(Vector3(x, F + 1.03, -0.62 + (i % 2) * 0.1), Vector3(0.07, 0.25, 0.07), 0.5, "bottle")
		var g := StandardMaterial3D.new()
		g.albedo_color = [Color(0.05, 0.16, 0.06, 0.72), Color(0.22, 0.1, 0.02, 0.74), Color(0.5, 0.6, 0.6, 0.35)][i]
		g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		g.roughness = 0.05
		g.metallic_specular = 0.9
		g.cull_mode = BaseMaterial3D.CULL_DISABLED
		w._lathe(rb, [[-0.125, 0.0], [-0.125, 0.033], [-0.12, 0.036], [0.03, 0.036], [0.065, 0.016], [0.12, 0.014], [0.125, 0.016], [0.125, 0.0]], g, Vector3.ONE)
		rb.set_meta("shard", g)
	for p in get_tree().get_nodes_in_group("prop"):
		if p.get_meta("name") in ["ceramic_vase_02"]: p.set_meta("breaks", Vector3(0.22, 0.31, 0.22))

## Replaces a thing with curved pieces of itself that fly on from where it was.
func shatter(rb: RigidBody3D) -> void:
	var size: Vector3 = rb.get_meta("breaks")
	var m: Material = rb.get_meta("shard", _ceramic(Color(0.84, 0.82, 0.76)))
	var flat := size.y < 0.05
	var rows := 1 if flat else 3
	var cols := 8 if flat else 6
	var xf := rb.global_transform
	for r in rows:
		for k in cols:
			var a0 := TAU * (k + randf_range(-0.2, 0.2)) / cols
			var a1 := TAU * (k + 1 + randf_range(-0.2, 0.2)) / cols
			var st := SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var pts := PackedVector3Array()
			for i in 4:
				var a := lerpf(a0, a1, i / 3.0)
				if flat:
					pts.append(Vector3(cos(a), 0, sin(a)) * size.x / 2 * randf_range(0.9, 1.0))
					pts.append(Vector3(cos(a), 0, sin(a)) * size.x / 2 * randf_range(0.0, 0.25))
				else:
					for e in 2: pts.append(Vector3(cos(a) * size.x / 2, size.y * ((r + e) / 3.0 - 0.5) + randf_range(-0.015, 0.015), sin(a) * size.x / 2))
			var mid := Vector3.ZERO
			for p in pts: mid += p / pts.size()
			for p in pts: st.add_vertex(p - mid)
			for i in 3:
				for q in [i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 2, i * 2 + 1, i * 2 + 3]: st.add_index(q)
			st.generate_normals()
			var s := RigidBody3D.new()
			s.collision_layer = 16
			s.collision_mask = 1
			s.mass = 0.04
			s.angular_damp = 1.5
			var mi := MeshInstance3D.new()
			mi.mesh = st.commit()
			mi.material_override = m
			s.add_child(mi)
			var c := CollisionShape3D.new()
			var b := BoxShape3D.new()
			b.size = Vector3(0.03, 0.008, 0.03)
			c.shape = b
			s.add_child(c)
			w.add_child(s)
			s.global_transform = xf * Transform3D(Basis(), mid)
			s.linear_velocity = rb.linear_velocity * 0.25 + (xf.basis * mid).normalized() * randf_range(0.5, 1.6) + Vector3.UP * randf_range(0.4, 1.6)
			s.angular_velocity = Vector3(randf_range(-9, 9), randf_range(-9, 9), randf_range(-9, 9))
	rb.remove_from_group("prop")
	rb.queue_free()

## Doors and drawers that came as separate parts of a scan can be opened.
func _moving_parts() -> void:
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		var n := String(mi.name)
		if not (n.begins_with("painted_wooden_cabinet_d") or n.begins_with("painted_wooden_nightstand_drawer") or n.begins_with("vintage_cabinet_01_door")): continue
		var bb: AABB = mi.get_aabb()
		var drawer := "drawer" in n
		mi.set_meta("drawer", drawer)
		mi.set_meta("sign", 1.0 if bb.get_center().x < 0 else -1.0)
		mi.set_meta("rest", mi.position)
		mi.set_meta("open", false)
		w.interact(mi, Vector3(bb.size.x, bb.size.y, 0.14), "part", null, Vector3(bb.get_center().x, bb.get_center().y, bb.end.z - 0.02))

func toggle_part(mi: Node3D) -> void:
	var o: bool = not mi.get_meta("open")
	mi.set_meta("open", o)
	var tw := create_tween().set_trans(Tween.TRANS_BACK if o else Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if mi.get_meta("drawer"): tw.tween_property(mi, "position", mi.get_meta("rest") + Vector3(0, 0, 0.27 if o else 0.0), 0.45)
	else: tw.tween_property(mi, "rotation:y", mi.get_meta("sign") * 1.75 if o else 0.0, 0.7)

# ------------------------------------------------------------------ the person who is missing
func _fourth_plate() -> void:
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/ghost.gdshader")
	m.set_shader_parameter("dark", 0.0)
	dark_mats.append(m)
	var n := Node3D.new()
	n.position = Vector3(-1.8, F + 0.645, -3.05)
	add_child(n)
	plate_mesh(n, m)
	for i in 9:
		var b := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.018, 0.012, 0.018)
		b.mesh = bm
		b.material_override = m
		b.position = Vector3((i % 3 - 1) * 0.026, 0.016, (i / 3 - 1) * 0.026)
		b.rotation.y = i * 1.3
		n.add_child(b)

func _fridge() -> void:
	var white := w.flat_mat(Color(0.78, 0.77, 0.7), 0.28)
	white.clearcoat_enabled = true
	var x := 2.25
	var z := -4.55
	var inner := w.flat_mat(Color(0.7, 0.72, 0.7), 0.5)
	for b in [[Vector3(x, F, z - 0.35), Vector3(x + 0.64, F + 0.08, z + 0.35)], [Vector3(x + 0.6, F, z - 0.35), Vector3(x + 0.64, F + 1.6, z + 0.35)], [Vector3(x, F + 1.56, z - 0.35), Vector3(x + 0.64, F + 1.6, z + 0.35)], [Vector3(x, F, z - 0.35), Vector3(x + 0.64, F + 1.6, z - 0.31)], [Vector3(x, F, z + 0.31), Vector3(x + 0.64, F + 1.6, z + 0.35)]]: w.box(b[0], b[1], white)
	for y in [0.4, 0.75, 1.1, 1.35]: w.box(Vector3(x + 0.05, F + y, z - 0.31), Vector3(x + 0.6, F + y + 0.01, z + 0.31), inner, false)
	w.box(Vector3(x + 0.57, F + 0.08, z - 0.31), Vector3(x + 0.6, F + 1.56, z + 0.31), inner, false)
	var d := Node3D.new()
	d.position = Vector3(x, F, z - 0.35)
	d.rotation_degrees.y = -90
	w.add_child(d)
	w.box(Vector3(0, 0.05, 0), Vector3(0.7, 1.6, 0.055), white, false, d)
	w.box(Vector3(0.62, 0.95, 0.055), Vector3(0.645, 1.25, 0.09), w.flat_mat(Color(0.6, 0.6, 0.6), 0.25, 1), false, d)
	quad("drawing", Vector3(0.32, 1.28, 0.058), 0, Vector2(0.44, 0.32), 0.85, d)
	d.set_meta("open", false)
	d.set_meta("yaw", -90.0)
	w.interact(d, Vector3(0.7, 1.55, 0.14), "fridge", null, Vector3(0.35, 0.82, 0.05))
	var l := OmniLight3D.new()
	l.position = Vector3(x + 0.3, F + 1.48, z)
	l.light_color = Color(0.85, 0.95, 1)
	l.light_energy = 0.0
	l.omni_range = 2.6
	l.shadow_enabled = true
	l.set_meta("fridge", true)
	w.add_child(l)
	d.set_meta("light", l)
	var pl := Node3D.new()
	pl.position = Vector3(x + 0.3, F + 1.115, z)
	w.add_child(pl)
	plate_mesh(pl, _ceramic(Color(0.86, 0.84, 0.78)))
	for i in 12:
		var a := i * 2.4
		var b := w.box(Vector3(-0.014, 0.008, -0.014), Vector3(0.014, 0.022, 0.014), w.flat_mat(Color(0.5, 0.29, 0.1), 0.85), false, pl)
		b.position += Vector3(cos(a), 0, sin(a)) * (0.018 + 0.0045 * i)
		b.rotation.y = a
	for i in 4:
		var j := Node3D.new()
		j.position = Vector3(x + 0.2 + (i % 2) * 0.18, F + 0.76, z - 0.2 + i * 0.12)
		w.add_child(j)
		w._lathe(j, [[0, 0.0], [0, 0.036], [0.11, 0.036], [0.13, 0.028], [0.15, 0.03], [0.15, 0.0]], _ceramic([Color(0.5, 0.08, 0.06), Color(0.75, 0.55, 0.12), Color(0.2, 0.3, 0.12), Color(0.8, 0.78, 0.7)][i]), Vector3.ONE)

func _notebook() -> void:
	# Eran's notebook, on the bedside table
	var n := Node3D.new()
	n.position = Vector3(-4.22, F + 0.625, -9.42)
	n.rotation_degrees.y = 20
	w.add_child(n)
	w.box(Vector3(-0.08, 0, -0.11), Vector3(0.08, 0.022, 0.11), w.flat_mat(Color(0.3, 0.05, 0.05), 0.6), false, n)
	w.box(Vector3(-0.075, 0.004, -0.105), Vector3(0.083, 0.018, 0.105), w.flat_mat(Color(0.8, 0.77, 0.68), 0.9), false, n)
	w.notebook = n
	w.interact(n, Vector3(0.34, 0.24, 0.36), "notebook")

func _books() -> void:
	var r := RandomNumberGenerator.new()
	r.seed = 12
	var cols := [Color(0.32, 0.08, 0.06), Color(0.08, 0.14, 0.26), Color(0.1, 0.2, 0.12), Color(0.42, 0.32, 0.14), Color(0.16, 0.13, 0.12), Color(0.5, 0.46, 0.38), Color(0.24, 0.1, 0.2)]
	# the tall shelf in the locked room: it faces -X
	for y in [0.115, 0.395, 0.675, 0.965, 1.285, 1.665]:
		var z := -8.18
		while z < -7.05:
			var t := r.randf_range(0.018, 0.048)
			var h := r.randf_range(0.17, 0.25)
			if r.randf() < 0.09: z += r.randf_range(0.05, 0.2)
			elif z + t < -7.03:
				var m := w.flat_mat(cols[r.randi() % cols.size()] * r.randf_range(0.7, 1.25), r.randf_range(0.5, 0.85))
				var b := w.box(Vector3(-0.07, 0, 0), Vector3(0.07, h, t - 0.002), m, false)
				b.position += Vector3(-2.03, F + y, z)
				if r.randf() < 0.08: b.rotation.x = 0.16
				if r.randf() < 0.5: w.box(Vector3(-2.1025, F + y + h * 0.72, z + 0.003), Vector3(-2.1005, F + y + h * 0.8, z + t - 0.005), w.flat_mat(Color(0.6, 0.48, 0.22), 0.4, 0.6), false)
				z += t
			z += 0.001

# ------------------------------------------------------------------ outside
func tube(pts: PackedVector3Array, rad: float, m: Material) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 5
	for i in pts.size():
		var d := (pts[mini(i + 1, pts.size() - 1)] - pts[maxi(i - 1, 0)]).normalized()
		var s := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized()
		var u := s.cross(d)
		for k in n:
			var a := TAU * k / n
			st.set_normal(s * cos(a) + u * sin(a))
			st.add_vertex(pts[i] + (s * cos(a) + u * sin(a)) * rad)
	for i in pts.size() - 1:
		for k in n:
			var a := i * n + k
			var b := i * n + (k + 1) % n
			for q in [a, b, a + n, b, b + n, a + n]: st.add_index(q)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	add_child(mi)

func cable(a: Vector3, b: Vector3, sag: float, rad := 0.012, m: Material = null) -> void:
	var p := PackedVector3Array()
	for i in 19: p.append(a.lerp(b, i / 18.0) - Vector3(0, sag * sin(PI * i / 18.0), 0))
	tube(p, rad, m if m else w.flat_mat(Color(0.02, 0.02, 0.02), 0.6))

func neon(pos: Vector3, yaw: float, size: Vector2, c: Color) -> void:
	var mi := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_texture = load("res://assets/decals/neon.png")
	m.albedo_color = c * 3.0
	mi.material_override = m
	mi.position = pos
	mi.rotation_degrees.y = yaw
	add_child(mi)
	var l := OmniLight3D.new()
	l.position = pos + Vector3(0, -0.2, 0.7).rotated(Vector3.UP, deg_to_rad(yaw))
	l.light_color = c
	l.light_energy = 2.2
	l.omni_range = 7
	l.set_meta("e", 2.2)
	l.light_volumetric_fog_energy = 2.0
	add_child(l)
	w.flicker.append(l)

func _shops() -> void:
	# Mazal's nut shop, across the street
	var s := w.mat("concrete_wall_004", 2.0, Color(0.5, 0.48, 0.44), 0.8)
	w.wall(Vector3(-2.7, 0, 13.3), Vector3(3.3, 0, 13.3), 3.25, 0.4, s, [[1.64, 2.76, 0.0, 2.42]])
	_shop_inside()
	w.box(Vector3(-2.8, 2.52, 12.86), Vector3(3.4, 3.2, 13.1), w.painted("rusty_painted_metal", 2.0, Color(0.14, 0.06, 0.05), 0.5))
	neon(Vector3(0.3, 2.86, 12.84), 180, Vector2(3.0, 0.64), Color(1.0, 0.22, 0.12))
	for x in [-1.55, 0.6]:
		var n := w._load("rollershutter_window_01" if x != 2.2 else "rollershutter_door")
		n.position = Vector3(x, 0.5 if x != 2.2 else 0.05, 13.12)
		n.rotation_degrees.y = 180
		add_child(n)
	quad("poster1", Vector3(-2.35, 1.5, 13.09), 180, Vector2(0.5, 0.67))
	look(Vector3(-2.35, 1.5, 13.0), Vector3(0.4, 0.5, 0.2), "poster1")
	for p in [["poster3", Vector3(7.0, 1.5, 0.03), 0], ["poster2", Vector3(-6.9, 1.55, 0.03), 0], ["poster1", Vector3(9.47, 1.6, -4.4), -90], ["poster3", Vector3(5.89, 1.5, -2.1), -90]]:
		quad(p[0], p[1], p[2], Vector2(0.5, 0.67))
	look(Vector3(-6.9, 1.55, 0.1), Vector3(0.4, 0.5, 0.2), "poster2")
	look(Vector3(5.85, 1.5, -2.1), Vector3(0.2, 0.5, 0.4), "poster3")
	quad("sign", Vector3(5.1, 2.75, 0.06), 0, Vector2(0.8, 0.26), 0.35)
	w.model("plastic_crate_01", Vector3(2.9, 0, 12.6), 15)
	w.model("plastic_crate_01", Vector3(2.92, 0.26, 12.62), 40)
	w.model("plastic_monobloc_chair_01", Vector3(-2.1, 0, 12.3), 170)
	w.model("security_camera_01", Vector3(3.1, 3.3, 12.95), 200, 1, false)

var shop_door: Node3D
var shop_light: OmniLight3D
func _shop_inside() -> void:
	# sacks of seeds, scales, jars up to the ceiling: forty years in one room
	var wall_m := w.mat("worn_plaster_wall", 2.4, Color(0.74, 0.66, 0.5))
	var tile := w.mat("marble_mosaic_tiles", 1.4, Color(0.8, 0.74, 0.66), 0.5)
	var wood := w.mat("dark_wood", 1.0, Color(0.6, 0.48, 0.36), 0.7)
	w.box(Vector3(-2.7, -0.2, 13.1), Vector3(3.3, 0.006, 18.3), tile)
	w.box(Vector3(-2.7, 3.15, 13.5), Vector3(3.3, 3.3, 18.3), w.mat("white_plaster_02", 3.0, Color(0.62, 0.56, 0.45)))
	w.wall(Vector3(-2.7, 0, 13.5), Vector3(-2.7, 0, 18.3), 3.2, 0.12, wall_m)
	w.wall(Vector3(3.28, 0, 13.5), Vector3(3.28, 0, 18.3), 3.2, 0.12, wall_m)
	w.wall(Vector3(-2.7, 0, 18.26), Vector3(3.3, 0, 18.26), 3.2, 0.12, wall_m)
	shop_door = w.door("shop", Vector3(1.66, 0, 13.3), 0, 1.08, 2.38, w.painted("rusty_painted_metal", 1.6, Color(0.2, 0.05, 0.04), 0.5))
	# the counter and what stands on it
	w.box(Vector3(-2.0, 0, 15.9), Vector3(1.3, 0.96, 16.45), wood)
	w.box(Vector3(-2.06, 0.96, 15.84), Vector3(1.36, 1.0, 16.5), w.mat("marble_tiles", 1.2, Color(0.8, 0.76, 0.7), 0.4))
	w.model("vintage_grandfather_clock_01", Vector3(2.85, 0, 17.9), -135)
	w.model("plastic_monobloc_chair_01", Vector3(-2.1, 0, 14.3), 130)
	w.model("wooden_bookshelf_worn", Vector3(2.96, 0, 15.1), -90)
	var brass := w.flat_mat(Color(0.62, 0.47, 0.22), 0.3, 1.0)
	w.box(Vector3(0.52, 1.0, 16.05), Vector3(0.78, 1.05, 16.25), brass, false)
	w.box(Vector3(0.64, 1.05, 16.14), Vector3(0.66, 1.4, 16.16), brass, false)
	w.box(Vector3(0.42, 1.38, 16.14), Vector3(0.88, 1.395, 16.16), brass, false)
	for x in [0.42, 0.88]:
		var pan := Node3D.new()
		pan.position = Vector3(x, 1.18, 16.15)
		w.add_child(pan)
		w._lathe(pan, [[0.0, 0.0], [0.0, 0.05], [0.03, 0.09], [0.03, 0.085], [0.006, 0.0]], brass, Vector3.ONE)
	# jars on shelves behind her
	var r := RandomNumberGenerator.new()
	r.seed = 5
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.7, 0.8, 0.78, 0.2)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.06
	glass.metallic_specular = 0.9
	var nuts := [Color(0.45, 0.28, 0.12), Color(0.7, 0.58, 0.38), Color(0.12, 0.1, 0.09), Color(0.34, 0.4, 0.14), Color(0.55, 0.16, 0.08), Color(0.62, 0.42, 0.2)]
	for y in [1.15, 1.62, 2.09, 2.56]:
		w.box(Vector3(-2.55, y - 0.03, 17.86), Vector3(2.2, y, 18.18), wood, false)
		var x := -2.35
		while x < 2.05:
			if r.randf() < 0.88:
				var j := Node3D.new()
				j.position = Vector3(x, y, 18.02)
				w.add_child(j)
				var fill := r.randf_range(0.08, 0.24)
				w._lathe(j, [[0.005, 0.0], [0.005, 0.082], [fill, 0.082], [fill + 0.012, 0.0]], w.flat_mat(nuts[r.randi() % 6] * r.randf_range(0.8, 1.15), 0.85), Vector3.ONE)
				w._lathe(j, [[0.0, 0.0], [0.0, 0.088], [0.27, 0.088], [0.3, 0.065], [0.31, 0.065]], glass, Vector3.ONE)
				w._lathe(j, [[0.305, 0.0], [0.305, 0.07], [0.335, 0.07], [0.34, 0.0]], w.flat_mat(Color(0.5, 0.08, 0.06) if r.randf() < 0.4 else Color(0.4, 0.38, 0.33), 0.4, 0.6), Vector3.ONE)
			x += 0.235
	# open sacks on the floor
	for c in [[-2.2, 15.1, 0], [-1.55, 15.35, 1], [-0.9, 15.3, 4], [2.3, 16.6, 5], [2.35, 17.3, 3]]:
		var s := Node3D.new()
		s.position = Vector3(c[0], 0, c[1])
		w.add_child(s)
		w._lathe(s, [[0.0, 0.0], [0.0, 0.2], [0.12, 0.27], [0.4, 0.25], [0.5, 0.29], [0.53, 0.27], [0.5, 0.23]], w.mat("rough_linen", 0.5, Color(0.66, 0.55, 0.38)), Vector3.ONE)
		w._lathe(s, [[0.44, 0.245], [0.49, 0.16], [0.52, 0.0]], w.flat_mat(nuts[c[2]], 0.9), Vector3.ONE)
	for x in [-1.2, 1.2]:
		w.bulb("shop", Vector3(x, 2.35, 15.2), 0.05)
		w.box(Vector3(x - 0.005, 2.4, 15.195), Vector3(x + 0.005, 3.15, 15.205), w.flat_mat(Color(0.05, 0.05, 0.05)), false)
	shop_light = w.lamp("shop", Vector3(0, 2.25, 15.2), Color(1, 0.7, 0.4), 2.2, 7.0)

func _street_life() -> void:
	for c in [[Vector3(-6, 7.9, 0.1), Vector3(-9, 7.2, 13.2), 1.1], [Vector3(-5.7, 7.9, 0.1), Vector3(-8.5, 7.4, 13.2), 1.4], [Vector3(6, 8.6, 0.1), Vector3(9, 8.0, 13.2), 1.0], [Vector3(-3, 6.2, 13.2), Vector3(9, 6.0, 13.2), 0.35], [Vector3(6.1, 5.6, -4), Vector3(9.4, 5.9, -5), 0.25], [Vector3(-21, 8, 0.1), Vector3(-17, 7.6, 13.2), 1.2], [Vector3(22, 7.9, 0.1), Vector3(18, 7.8, 13.2), 1.2]]: cable(c[0], c[1], c[2])
	# drain pipes down the fronts
	var pipe := w.painted("rusty_painted_metal", 1.0, Color(0.3, 0.29, 0.26), 0.5)
	for x in [-5.95, -21.0, 24.6]:
		tube(PackedVector3Array([Vector3(x, 11, 0.12), Vector3(x, 5, 0.12), Vector3(x, 0.3, 0.12), Vector3(x, 0.16, 0.28)]), 0.05, pipe)
		for y in [1.5, 4.5, 7.5]: tube(PackedVector3Array([Vector3(x, y, 0.12), Vector3(x, y + 0.07, 0.12)]), 0.066, pipe)
	# laundry over the alley
	cable(Vector3(6.1, 4.6, -3.2), Vector3(9.4, 4.7, -3.2), 0.12, 0.004)
	var cloth := [Color(0.5, 0.48, 0.44), Color(0.16, 0.22, 0.34), Color(0.42, 0.12, 0.1), Color(0.55, 0.52, 0.42)]
	for i in 4:
		var n := Node3D.new()
		n.position = Vector3(6.6 + i * 0.72, 4.53, -3.2)
		n.add_to_group("moving")
		add_child(n)
		var before := w.get_child_count()
		w._drape(Vector3(-0.27, -0.75 - 0.12 * (i % 3), 0), Vector3(0.27, 0, 0))
		var d := w.get_child(before)
		d.reparent(n, false)
		var m: StandardMaterial3D = d.material_override.duplicate()
		m.albedo_color = cloth[i]
		d.material_override = m
		d.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		laundry.append(n)
	# solar boilers on the lower roofs
	for p in [[-9.0, 9.2, -2.5], [-15.0, 9.2, -3.0], [0.5, 9.2, 15.5], [5.2, 9.2, 16.0], [31.0, 9.2, -2.5]]: _boiler(Vector3(p[0], p[1], p[2]), 0.0 if p[2] < 0 else PI)
	# the bench of the woman with the red thread
	for part in [["seat", 0.0], ["seat_back", 0.0], ["crossbar", 0.0]]: pass
	var wood := w.mat("dark_wood", 1.0, Color(0.55, 0.5, 0.42), 0.7)
	var iron := w.flat_mat(Color(0.05, 0.06, 0.06), 0.4, 0.8)
	for i in 4: w.box(Vector3(-5.9, 0.44, 11.75 + i * 0.11), Vector3(-4.3, 0.475, 11.84 + i * 0.11), wood, i == 1)
	for i in 3: w.box(Vector3(-5.9, 0.6 + i * 0.12, 12.19 + i * 0.03), Vector3(-4.3, 0.69 + i * 0.12, 12.22 + i * 0.03), wood, false)
	for x in [-5.75, -4.45]:
		w.box(Vector3(x - 0.03, 0, 11.76), Vector3(x + 0.03, 0.44, 11.81), iron, false)
		w.box(Vector3(x - 0.03, 0, 12.12), Vector3(x + 0.03, 0.95, 12.18), iron, false)
		w.box(Vector3(x - 0.03, 0.4, 11.76), Vector3(x + 0.03, 0.44, 12.18), iron, false)
	look(Vector3(-5.1, 0.55, 11.95), Vector3(1.6, 0.6, 0.6), "bench")

func _boiler(p: Vector3, yaw: float) -> void:
	var n := Node3D.new()
	n.position = p
	n.rotation.y = yaw
	add_child(n)
	var c := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.28
	cm.height = 1.5
	c.mesh = cm
	c.material_override = w.flat_mat(Color(0.75, 0.75, 0.72), 0.4)
	c.rotation.z = PI / 2
	c.position = Vector3(0, 1.45, -0.7)
	n.add_child(c)
	var g := w.box(Vector3(-0.95, -0.03, -0.95), Vector3(0.95, 0.03, 0.95), w.flat_mat(Color(0.02, 0.03, 0.06), 0.08), false, n)
	g.position = Vector3(0, 0.75, 0.2)
	g.rotation.x = 0.75
	for x in [-0.7, 0.7]: w.box(Vector3(x - 0.02, 0, -0.72), Vector3(x + 0.02, 1.25, -0.68), w.flat_mat(Color(0.3, 0.3, 0.3), 0.5, 0.7), false, n)

func _thread() -> void:
	# one red thread, from the bench, along the pavement, into the building
	var m := w.flat_mat(Color(0.62, 0.02, 0.02), 0.8)
	m.emission_enabled = true
	m.emission = Color(0.5, 0.01, 0.01)
	m.emission_energy_multiplier = 0.9
	var key := [Vector3(-5.1, 0.5, 11.9), Vector3(-5.2, 0.47, 11.72), Vector3(-5.3, 0.02, 11.5), Vector3(-5.8, 0.02, 10.6), Vector3(-6.1, -0.12, 10.1), Vector3(-6.6, -0.125, 7.0), Vector3(-7.2, -0.125, 3.4), Vector3(-7.3, 0.02, 2.9), Vector3(-7.8, 0.015, 1.4), Vector3(-7.9, 0.015, 1.1), Vector3(-5, 0.015, 1.3), Vector3(-1, 0.015, 0.9), Vector3(3, 0.015, 1.4), Vector3(6.4, 0.015, 1.0), Vector3(7.5, 0.015, 0.2), Vector3(7.7, 0.015, -3.0), Vector3(7.0, 0.015, -5.4), Vector3(6.2, 0.015, -5.8), Vector3(5.2, 0.015, -5.7), Vector3(4.6, 0.02, -5.2)]
	var p := PackedVector3Array()
	for i in key.size() - 1:
		for k in 8:
			var v: Vector3 = key[maxi(i - 1, 0)].cubic_interpolate(key[i], key[i + 1], key[mini(i + 2, key.size() - 1)], 0) if false else key[i].cubic_interpolate(key[i + 1], key[maxi(i - 1, 0)], key[mini(i + 2, key.size() - 1)], k / 8.0)
			v.y = lerpf(key[i].y, key[i + 1].y, k / 8.0)
			if absf(key[i].y - key[i + 1].y) < 0.03: v += Vector3(sin(i * 3.1 + k * 1.1), 0, cos(i * 2.3 + k * 1.4)) * 0.035
			p.append(v)
	tube(p, 0.007, m)
