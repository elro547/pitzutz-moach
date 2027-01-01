class_name World
extends Node3D
## Builds the first chapter: flat 5, its stairwell, the side alley and the street.
## Street level is y=0, the flat's floor is y=6. The street lies towards +Z.

const F := 6.0          # floor height of the flat
const H := 2.85         # room height
var mats := {}
var rooms := {}         # name -> Array[Light3D] switched together
var room_on := {}
var lamp_meshes := {}
var clock_hands := {}
var bedroom_door: Node3D
var entry_door: Node3D
var phone: Node3D
var payphone: Node3D
var tape: Node3D
var notebook: Node3D
var moti_door: Node3D
var marks: Array[MeshInstance3D] = []
var flicker: Array[Light3D] = []
var street_lamps := []
var detail: Detail
var uses := {}          # every usable thing by number, the same on every computer
var props: Array = []
var things := []        # what the replay mode can erase: {node, name}
var occluders := []     # solid boxes that hide what is behind them
var raw := false         # true: leave everything as built, for the light baker

func _ready() -> void:
	_environment()
	_flat()
	_stairwell()
	_street()
	_furnish()
	_marks()
	detail = Detail.new()
	add_child(detail)
	detail.setup(self)
	if not raw: Optimize.run(self)

# ---------------------------------------------------------------- materials
func mat(tex: String, size := 2.0, tint := Color.WHITE, rough := 1.0, triplanar := true) -> StandardMaterial3D:
	var key := "%s|%s|%s|%s|%s" % [tex, size, tint, rough, triplanar]
	if mats.has(key): return mats[key]
	var m := StandardMaterial3D.new()
	var p := "res://assets/tex/%s_" % tex
	m.albedo_texture = load(p + "diff.jpg")
	m.albedo_color = tint
	if ResourceLoader.exists(p + "nor.jpg"):
		m.normal_enabled = true
		m.normal_texture = load(p + "nor.jpg")
	if ResourceLoader.exists(p + "arm.jpg"):
		var arm = load(p + "arm.jpg")
		m.ao_enabled = true
		m.ao_texture = arm
		m.ao_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
		m.roughness_texture = arm
		m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.roughness = rough
	m.uv1_triplanar = triplanar
	m.uv1_world_triplanar = triplanar
	m.uv1_triplanar_sharpness = 8.0
	m.uv1_scale = Vector3.ONE / size
	mats[key] = m
	return m

func painted(tex: String, size: float, c: Color, rough := 0.5) -> StandardMaterial3D:
	var m: StandardMaterial3D = mat(tex, size, c, rough).duplicate()
	m.albedo_texture = null
	m.normal_scale = 0.6
	return m

func flat_mat(c: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metal
	return m

# ---------------------------------------------------------------- geometry
func box(a: Vector3, b: Vector3, m: Material, solid := true, parent: Node3D = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = (b - a).abs()
	mi.mesh = bm
	mi.material_override = m
	mi.position = (a + b) * 0.5
	mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	parent.add_child(mi)
	if solid:
		var s := StaticBody3D.new()
		var c := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = bm.size
		c.shape = sh
		s.add_child(c)
		mi.add_child(s)
	return mi

## A wall along X or Z with rectangular holes given as [start, end, bottom, top].
func wall(a: Vector3, b: Vector3, h: float, t: float, m: Material, holes := []) -> void:
	var along_x: bool = abs(b.x - a.x) > abs(b.z - a.z)
	var s: float = min(a.x, b.x) if along_x else min(a.z, b.z)
	var e: float = max(a.x, b.x) if along_x else max(a.z, b.z)
	holes = holes.duplicate()
	holes.sort_custom(func(p, q): return p[0] < q[0])
	var y := a.y
	var put := func(p0: float, p1: float, y0: float, y1: float):
		if p1 - p0 < 0.005 or y1 - y0 < 0.005: return
		if (p1 - p0) * (y1 - y0) > 1.6:
			var c0 := Vector3((p0 + p1) / 2, y + (y0 + y1) / 2, a.z) if along_x else Vector3(a.x, y + (y0 + y1) / 2, (p0 + p1) / 2)
			occluders.append({"xf": Transform3D(Basis(), c0), "size": Vector3(p1 - p0, y1 - y0, t * 0.5) if along_x else Vector3(t * 0.5, y1 - y0, p1 - p0)})
		if along_x: box(Vector3(p0, y + y0, a.z - t / 2), Vector3(p1, y + y1, a.z + t / 2), m)
		else: box(Vector3(a.x - t / 2, y + y0, p0), Vector3(a.x + t / 2, y + y1, p1), m)
	var c := s
	for o in holes:
		put.call(c, o[0], 0.0, h)
		put.call(o[0], o[1], 0.0, o[2])
		put.call(o[0], o[1], o[3], h)
		c = o[1]
	put.call(c, e, 0.0, h)

## Many scans hold several versions side by side; these keep one of them.
const ONE := {
	"vintage_suitcase": ["_01_"], "rollershutter_door": ["!graffiti"], "rollershutter_window_01": ["!graffiti"], "fire_hydrant": ["!aged"], "metal_trash_can": ["rust"], "pachira_aquatica_01": ["_d"],
	"shrub_02": ["_b"], "football": ["_inflated"], "bananas": ["_bunch"], "water_manhole_cover": [], "throw_pillows_01": [],
}
func _load(n: String) -> Node3D:
	var node: Node3D = load("res://assets/models/%s/%s.gltf" % [n, n]).instantiate()
	if ONE.has(n) and not ONE[n].is_empty():
		var want: String = ONE[n][0]
		for mi in node.find_children("*", "MeshInstance3D", true, false):
			var nm := String(mi.name).replace(n, "") if n != "vintage_suitcase" else String(mi.name)
			var ok := not (want.substr(1) in nm) if want.begins_with("!") else (nm.ends_with(want) if want in ["_d", "_b"] else want in nm)
			if not ok: mi.free()
		var c := aabb_of(node).get_center()
		for k in node.get_children():
			if k is Node3D: k.position -= Vector3(c.x, 0, c.z)
	return node

const THING := {"Sofa_01": "הספה", "ArmChair_01": "הכורסה", "modern_coffee_table_01": "השולחן הנמוך", "Television_01": "הטלוויזיה", "vintage_grandfather_clock_01": "השעון הגדול", "pachira_aquatica_01": "העציץ", "dining_chair_02": "כיסא", "hanging_picture_frame_01": "תמונת הים", "hanging_picture_frame_03": "המראה העגולה", "fancy_picture_frame_02": "התמונה המוזהבת", "electric_stove": "התנור", "vintage_microwave": "המיקרוגל", "ornate_mirror_01": "המראה במסדרון", "wall_clock": "שעון הקיר", "ceramic_vase_02": "האגרטל", "vintage_electric_kettle": "הקומקום", "brass_pan_01": "המחבת", "pot_enamel_01": "הסיר", "bananas": "הבננות", "plastic_monobloc_chair_01": "כיסא הפלסטיק", "vintage_suitcase": "המזוודה", "throw_pillows_01": "הכריות"}
func model(n: String, pos: Vector3, yaw := 0.0, sc := 1.0, solid := true, parent: Node3D = self) -> Node3D:
	var node := _load(n)
	node.position = pos
	node.rotation_degrees.y = yaw
	node.scale = Vector3.ONE * sc
	parent.add_child(node)
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		mi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	if solid: _solid(node)
	if THING.has(n) and pos.y > 5.9 and pos.x < 2.9 and pos.z < 0 and pos.z > -6.45: things.append({"node": node, "name": THING[n]})
	return node

func aabb_of(node: Node3D) -> AABB:
	var out := AABB()
	var first := true
	for mi in node.find_children("*", "MeshInstance3D", true, false):
		var t: Transform3D = Transform3D.IDENTITY
		var p: Node = mi
		while p != node:
			t = p.transform * t
			p = p.get_parent()
		var bb: AABB = t * mi.get_aabb()
		out = bb if first else out.merge(bb)
		first = false
	return out

func _solid(node: Node3D) -> void:
	var bb := aabb_of(node)
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = bb.size.max(Vector3.ONE * 0.02)
	c.shape = sh
	c.position = bb.get_center()
	s.add_child(c)
	node.add_child(s)

## A thing that can be picked up and thrown.
func prop(n: String, pos: Vector3, mass := 0.6, yaw := 0.0, sc := 1.0) -> RigidBody3D:
	var rb := RigidBody3D.new()
	rb.mass = mass
	rb.position = pos
	rb.rotation_degrees.y = yaw
	rb.add_to_group("prop")
	rb.collision_layer = 8
	rb.collision_mask = 9
	rb.contact_monitor = true
	rb.max_contacts_reported = 2
	rb.continuous_cd = true
	rb.set_meta("name", n)
	add_child(rb)
	props.append(rb)
	if THING.has(n): things.append({"node": rb, "name": THING[n]})
	var node := _load(n)
	node.scale = Vector3.ONE * sc
	rb.add_child(node)
	var bb := aabb_of(node)
	bb = AABB(bb.position * sc, bb.size * sc)
	node.position = -bb.get_center()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = bb.size.max(Vector3.ONE * 0.03)
	c.shape = sh
	rb.add_child(c)
	rb.position.y += bb.size.y / 2 + 0.01
	return rb

func lamp(room: String, pos: Vector3, c: Color, energy: float, rng: float, shadow := true) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = c
	l.light_energy = energy
	l.omni_range = rng
	l.omni_attenuation = 1.4
	l.shadow_enabled = shadow
	l.shadow_bias = 0.03
	l.light_size = 0.06
	l.set_meta("e", energy)
	add_child(l)
	if not rooms.has(room):
		rooms[room] = []
		room_on[room] = true
	rooms[room].append(l)
	return l

func set_room(room: String, on: bool) -> void:
	room_on[room] = on
	for l in rooms[room]: l.visible = on
	for m in lamp_meshes.get(room, []): m.emission_energy_multiplier = 3.0 if on else 0.0

func bulb(room: String, pos: Vector3, r := 0.05) -> void:
	var mi := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2
	mi.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.9, 0.85, 0.75)
	m.emission_enabled = true
	m.emission = Color(1, 0.72, 0.42)
	m.emission_energy_multiplier = 3.0
	mi.material_override = m
	mi.position = pos
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	if not lamp_meshes.has(room): lamp_meshes[room] = []
	lamp_meshes[room].append(m)

func switch(room: String, pos: Vector3, yaw: float) -> void:
	var n := Node3D.new()
	n.position = pos
	n.rotation_degrees.y = yaw
	add_child(n)
	box(Vector3(-0.04, -0.06, 0), Vector3(0.04, 0.06, 0.012), flat_mat(Color(0.82, 0.79, 0.7), 0.35), false, n)
	box(Vector3(-0.018, -0.03, 0.01), Vector3(0.018, 0.03, 0.022), flat_mat(Color(0.9, 0.88, 0.8), 0.3), false, n)
	interact(n, Vector3(0.24, 0.28, 0.2), "switch", room)

func interact(n: Node3D, size: Vector3, kind: String, data = null, offset := Vector3.ZERO) -> Area3D:
	var a := Area3D.new()
	a.collision_layer = 4
	a.collision_mask = 0
	a.set_meta("kind", kind)
	a.set_meta("data", data)
	a.set_meta("node", n)
	a.set_meta("uid", uses.size())
	uses[uses.size()] = a
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	c.shape = sh
	c.position = offset
	a.add_child(c)
	n.add_child(a)
	return a

## A panelled door on a hinge; `id` is what the story listens for.
func door(id: String, hinge: Vector3, yaw: float, w: float, h: float, m: Material) -> Node3D:
	var n := Node3D.new()
	n.position = hinge
	n.rotation_degrees.y = yaw
	add_child(n)
	var body := AnimatableBody3D.new()
	body.sync_to_physics = false
	n.add_child(body)
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(w, h, 0.05)
	c.shape = sh
	c.position = Vector3(w / 2, h / 2, 0)
	body.add_child(c)
	box(Vector3(0, 0, -0.02), Vector3(w, h, 0.02), m, false, body)
	for y in [[0.16, 0.92], [1.08, h - 0.14]]:
		for s in [-1, 1]:
			for r in [[0.11, y[0], w - 0.11, y[0] + 0.03], [0.11, y[1] - 0.03, w - 0.11, y[1]], [0.11, y[0], 0.14, y[1]], [w - 0.14, y[0], w - 0.11, y[1]]]:
				box(Vector3(r[0], r[1], s * 0.02), Vector3(r[2], r[3], s * 0.032), m, false, body)
	var brass := flat_mat(Color(0.62, 0.47, 0.24), 0.32, 1.0)
	for s in [-1, 1]:
		box(Vector3(w - 0.1, 0.9, s * 0.02), Vector3(w - 0.05, 1.12, s * 0.028), brass, false, body)
		box(Vector3(w - 0.085, 1.02, s * 0.028), Vector3(w - 0.065, 1.04, s * 0.07), brass, false, body)
		box(Vector3(w - 0.19, 1.02, s * 0.06), Vector3(w - 0.065, 1.04, s * 0.078), brass, false, body)
	interact(n, Vector3(w, h, 0.2), "door", id, Vector3(w / 2, h / 2, 0))
	n.set_meta("open", false)
	n.set_meta("yaw", yaw)
	return n

func frame(along_x: bool, s: float, e: float, at: float, top: float, y: float, t: float, m: Material) -> void:
	var d := t / 2 + 0.015
	var w := 0.07
	for r in [[s - w, s + 0.006, 0.0, top + w], [e - 0.006, e + w, 0.0, top + w], [s, e, top - 0.006, top + w]]:
		if along_x: box(Vector3(r[0], y + r[2], at - d), Vector3(r[1], y + r[3], at + d), m, false)
		else: box(Vector3(at - d, y + r[2], r[0]), Vector3(at + d, y + r[3], r[1]), m, false)

func skirting(x0: float, z0: float, x1: float, z1: float, y: float, m: Material, gaps := []) -> void:
	# gaps: [side, from, to] with side one of "n","s","e","w"
	for side in ["n", "s", "e", "w"]:
		var horiz: bool = side in ["n", "s"]
		var c := x0 if horiz else z0
		var e := x1 if horiz else z1
		var g := gaps.filter(func(q): return q[0] == side)
		g.sort_custom(func(p, q): return p[1] < q[1])
		g.append([side, e, e])
		for q in g:
			if q[1] > c + 0.01:
				match side:
					"n": box(Vector3(c, y, z0), Vector3(q[1], y + 0.09, z0 + 0.014), m, false)
					"s": box(Vector3(c, y, z1 - 0.014), Vector3(q[1], y + 0.09, z1), m, false)
					"w": box(Vector3(x0, y, c), Vector3(x0 + 0.014, y + 0.09, q[1]), m, false)
					"e": box(Vector3(x1 - 0.014, y, c), Vector3(x1, y + 0.09, q[1]), m, false)
			c = q[2]

# ---------------------------------------------------------------- the flat
func _flat() -> void:
	var plaster := mat("painted_plaster_wall", 2.4, Color(0.86, 0.8, 0.68))
	var green := mat("painted_plaster_wall", 2.4, Color(0.6, 0.68, 0.6))
	var peel := painted("peeling_painted_wall", 2.6, Color(0.6, 0.56, 0.47), 0.8)
	var paper := mat("decrepit_wallpaper", 2.2, Color(0.85, 0.82, 0.76))
	var ceil_m := mat("white_plaster_02", 3.0, Color(0.8, 0.77, 0.7))
	var terr := mat("marble_mosaic_tiles", 1.6, Color(0.78, 0.84, 0.88), 0.5)
	var parq := mat("rectangular_parquet", 1.8, Color(0.75, 0.66, 0.58), 0.8)
	var wood := mat("dark_wood", 1.2, Color(0.5, 0.56, 0.55), 0.8)
	var white := painted("dark_wood", 1.5, Color(0.72, 0.68, 0.58), 0.62)
	var t := 0.12
	# floors and ceilings
	box(Vector3(-6, F - 0.2, -5), Vector3(3, F, 0), terr)
	box(Vector3(-6, F - 0.2, -10), Vector3(3, F, -5), terr)
	box(Vector3(-6 + t / 2, F, -10 + t / 2), Vector3(-1.5 - t / 2, F + 0.012, -6.4 - t / 2), parq, false)
	box(Vector3(-6, F + H, -10), Vector3(3, F + H + 0.15, 0), ceil_m)
	for oy in [F - 0.1, F + H + 0.07]: occluders.append({"xf": Transform3D(Basis(), Vector3(-1.5, oy, -5)), "size": Vector3(8.8, 0.08, 9.6)})
	# outer walls
	var win := [[-5.35, -3.65, 0.75, 2.25], [-2.35, -0.65, 0.75, 2.25], [0.65, 2.35, 0.95, 2.25]]
	wall(Vector3(-6, F, -0.13), Vector3(0, F, -0.13), H, 0.2, plaster, win.slice(0, 2))
	wall(Vector3(0, F, -0.13), Vector3(3, F, -0.13), H, 0.2, mat("long_white_tiles", 1.4, Color(0.85, 0.84, 0.78), 0.8), [win[2]])
	wall(Vector3(-6, F, -10), Vector3(-6, F, 0), H, 0.2, plaster)
	wall(Vector3(-6, F, -10), Vector3(3, F, -10), H, 0.2, paper)
	# flat / stairwell
	wall(Vector3(3, F, -10), Vector3(3, F, 0), H, 0.2, peel, [[-6.18, -5.24, 0.0, 2.08]])
	# living | kitchen, wide opening
	wall(Vector3(0, F, -5), Vector3(0, F, -0.2), H, t, plaster, [[-3.4, -1.9, 0.0, 2.2]])
	# living | hall
	wall(Vector3(-6, F, -5), Vector3(3, F, -5), H, t, green, [[-2.6, -1.2, 0.0, 2.2], [1.0, 1.85, 0.0, 2.08]])
	# hall | bedroom, store room
	wall(Vector3(-6, F, -6.4), Vector3(3, F, -6.4), H, t, green, [[-3.9, -3.0, 0.0, 2.08], [0.4, 1.25, 0.0, 2.08]])
	wall(Vector3(-1.5, F, -10), Vector3(-1.5, F, -6.4), H, t, paper)
	# trims
	frame(true, -2.6, -1.2, -5, 2.2, F, t, white)
	frame(true, 1.0, 1.85, -5, 2.08, F, t, white)
	frame(true, -3.9, -3.0, -6.4, 2.08, F, t, white)
	frame(true, 0.4, 1.25, -6.4, 2.08, F, t, white)
	frame(false, -3.4, -1.9, 0, 2.2, F, t, white)
	frame(false, -6.18, -5.24, 3, 2.08, F, 0.2, wood)
	skirting(-5.9, -4.94, -0.06, -0.23, F, white, [["e", -3.4, -1.9], ["n", -2.6, -1.2]])
	skirting(-5.9, -6.34, 2.9, -5.06, F, white, [["s", -2.6, -1.2], ["s", 1.0, 1.85], ["n", -3.9, -3.0], ["n", 0.4, 1.25], ["e", -6.18, -5.24]])
	skirting(-5.9, -9.9, -1.56, -6.46, F, wood, [["s", -3.9, -3.0]])
	# windows
	for w in win: _window(w[0], w[1], F + w[2], F + w[3], white)
	# doors
	bedroom_door = door("bedroom", Vector3(-3.0, F, -6.4), 180, 0.9, 2.08, white)
	entry_door = door("entry", Vector3(3, F, -6.18), -90, 0.94, 2.08, wood)
	var store := door("store", Vector3(1.25, F, -6.4), 180, 0.85, 2.08, white)
	store.rotation_degrees.y = 180 - 78
	store.set_meta("open", true)
	# lights
	model("modern_ceiling_lamp_01", Vector3(-3.0, F + H - 0.97, -2.6), 0, 1, false)
	bulb("living", Vector3(-3.0, F + H - 0.78, -2.6), 0.055)
	lamp("living", Vector3(-3.0, F + H - 0.95, -2.6), Color(1, 0.74, 0.48), 2.5, 7.5)
	var up := lamp("living", Vector3(-3.0, F + H - 0.42, -2.6), Color(1, 0.74, 0.48), 0.35, 4.0, false)
	up.light_specular = 0.0
	bulb("kitchen", Vector3(1.5, F + H - 0.32, -2.6))
	box(Vector3(1.495, F + H - 0.28, -2.605), Vector3(1.505, F + H, -2.595), flat_mat(Color(0.05, 0.05, 0.05)), false)
	lamp("kitchen", Vector3(1.5, F + H - 0.4, -2.6), Color(1, 0.8, 0.56), 1.9, 6.0)
	bulb("hall", Vector3(-0.4, F + H - 0.3, -5.7))
	box(Vector3(-0.405, F + H - 0.26, -5.705), Vector3(-0.395, F + H, -5.695), flat_mat(Color(0.05, 0.05, 0.05)), false)
	var hl := lamp("hall", Vector3(-0.4, F + H - 0.38, -5.7), Color(1, 0.68, 0.38), 1.3, 6.0)
	flicker.append(hl)
	bulb("hall", Vector3(-5.35, F + 1.5, -5.18), 0.04)
	lamp("hall", Vector3(-5.3, F + 1.5, -5.27), Color(1, 0.66, 0.36), 0.75, 4.0)
	for gx in [-4.5, -1.5, 1.5]:
		# the street lamps leak in, so the dark is never quite black
		var gl := SpotLight3D.new()
		gl.position = Vector3(gx + 0.5, F - 0.6, 2.6)
		gl.look_at_from_position(gl.position, Vector3(gx, F + 1.9, -2.4))
		gl.spot_range = 9
		gl.spot_angle = 34
		gl.light_color = Color(0.75, 0.62, 0.5)
		gl.light_energy = 3.2
		gl.shadow_enabled = true
		gl.light_volumetric_fog_energy = 0.0
		add_child(gl)
	bulb("bedroom", Vector3(-2.42, F + 0.98, -9.3), 0.035)
	lamp("bedroom", Vector3(-2.42, F + 1.05, -9.2), Color(1, 0.6, 0.32), 1.5, 5.5)
	switch("living", Vector3(-1.0, F + 1.2, -4.93), 0)
	switch("kitchen", Vector3(0.07, F + 1.2, -3.65), 90)
	switch("hall", Vector3(2.89, F + 1.2, -5.13), -90)
	switch("bedroom", Vector3(-2.75, F + 1.2, -6.47), 180)

func _window(x0: float, x1: float, y0: float, y1: float, m: Material) -> void:
	var z := -0.13
	var g := StandardMaterial3D.new()
	g.albedo_color = Color(0.5, 0.6, 0.65, 0.12)
	g.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	g.roughness = 0.03
	g.metallic_specular = 0.9
	var gl := box(Vector3(x0, y0, z + 0.045), Vector3(x1, y1, z + 0.05), g)
	gl.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mid := (x0 + x1) / 2
	for r in [[x0, x0 + 0.05, y0, y1], [x1 - 0.05, x1, y0, y1], [mid - 0.03, mid + 0.03, y0, y1], [x0, x1, y0, y0 + 0.05], [x0, x1, y1 - 0.05, y1]]:
		box(Vector3(r[0], r[2], z + 0.02), Vector3(r[1], r[3], z + 0.075), m, false)
	box(Vector3(x0 - 0.06, y0 - 0.035, z - 0.2), Vector3(x1 + 0.06, y0, z + 0.02), mat("marble_tiles", 1.5, Color(0.85, 0.82, 0.78), 0.6), false)
	# half-lowered slatted shutter
	var sh := flat_mat(Color(0.42, 0.4, 0.35), 0.7)
	for i in 9: box(Vector3(x0 + 0.05, y1 - 0.09 - i * 0.055, z + 0.085), Vector3(x1 - 0.05, y1 - 0.045 - i * 0.055, z + 0.097), sh, false)

# ---------------------------------------------------------------- stairwell
func _stairwell() -> void:
	var w := mat("worn_plaster_wall", 2.6, Color(0.72, 0.72, 0.66))
	var st := mat("granite_tile", 1.2, Color(0.7, 0.68, 0.64), 0.7)
	var c := mat("white_plaster_02", 3.0, Color(0.62, 0.6, 0.54))
	var iron := flat_mat(Color(0.09, 0.1, 0.1), 0.45, 0.8)
	# shaft walls: back, side (with the alley door at the bottom) and front
	wall(Vector3(3, 0, -7.4), Vector3(6, 0, -7.4), F + H, 0.2, w)
	wall(Vector3(6, 0, -7.4), Vector3(6, 0, 0), F + H, 0.2, w, [[-6.4, -5.3, 0.0, 2.2]])
	wall(Vector3(3, 0, -0.13), Vector3(6, 0, -0.13), F + H, 0.2, w, [[4.0, 5.0, 2.1, 3.5], [4.0, 5.0, 5.1, 6.5]])
	wall(Vector3(3, 0, -7.4), Vector3(3, 0, 0), 3.0, 0.2, w)
	wall(Vector3(3, 3, -7.4), Vector3(3, 3, 0), 3.0 - 0.2, 0.2, w, [[-6.18, -5.24, 0.0, 2.08]])
	box(Vector3(3, F + H, -7.4), Vector3(6, F + H + 0.15, 0), c)
	box(Vector3(3, -0.2, -7.4), Vector3(6, 0, 0), st)
	for y in [3.0, 6.0]:
		box(Vector3(3.1, y - 0.2, -7.3), Vector3(5.9, y, -4.6), st)
		box(Vector3(3.1, y - 1.7, -1.6), Vector3(5.9, y - 1.5, -0.23), st)
		_flight(Vector3(4.55, y, -4.6), 1.0, st, 1.35)
		_flight(Vector3(3.1, y - 1.5, -1.6), -1.0, st, 1.35)
		for i in 10:
			box(Vector3(4.53, y - 0.15 * i, -4.5 + 0.3 * i), Vector3(4.545, y - 0.15 * i + 0.92, -4.485 + 0.3 * i), iron, false)
			box(Vector3(4.455, y - 1.5 - 0.15 * i, -1.7 - 0.3 * i), Vector3(4.47, y - 1.5 - 0.15 * i + 0.92, -1.685 - 0.3 * i), iron, false)
		_rail(Vector3(4.538, y + 0.95, -4.55), Vector3(4.538, y - 0.45, -1.7), iron)
		_rail(Vector3(4.462, y - 0.55, -1.65), Vector3(4.462, y - 1.95, -4.5), iron)
	# top guard towards the shaft
	box(Vector3(3.1, F + 0.93, -4.62), Vector3(4.5, F + 0.97, -4.58), iron)
	for i in 10: box(Vector3(3.15 + i * 0.145, F, -4.607), Vector3(3.165 + i * 0.145, F + 0.93, -4.593), iron, false)
	var guard := StaticBody3D.new()
	var gc := CollisionShape3D.new()
	var gs := BoxShape3D.new()
	gs.size = Vector3(1.4, 1.1, 0.06)
	gc.shape = gs
	gc.position = Vector3(3.8, F + 0.55, -4.6)
	guard.add_child(gc)
	add_child(guard)
	# lower neighbour's door
	var wood := mat("dark_wood", 1.2, Color(0.4, 0.42, 0.4), 0.8)
	frame(false, -6.18, -5.24, 3, 2.08, 3, 0.2, wood)
	moti_door = door("moti", Vector3(3.02, 3, -6.18), -90, 0.94, 2.08, wood)
	frame(false, -6.4, -5.3, 6, 2.2, 0, 0.2, flat_mat(Color(0.16, 0.2, 0.18), 0.5, 0.5))
	door("street", Vector3(6, 0, -6.4), -90, 1.1, 2.2, painted("rusty_painted_metal", 1.8, Color(0.13, 0.19, 0.17), 0.5))
	for y in [0.0, 3.0, 6.0]:
		var pos := Vector3(4.5, y + (2.5 if y < 6 else 2.55), -6.9)
		bulb("stairs", pos, 0.06)
		var l := lamp("stairs", pos + Vector3(0, -0.12, 0.05), Color(0.88, 0.95, 0.8), 2.4, 7.5)
		if y == 3.0: flicker.append(l)
		if y > 0:
			bulb("stairs", Vector3(5.8, y + 0.75, -0.9), 0.05)
			lamp("stairs", Vector3(5.65, y + 0.75, -0.9), Color(1, 0.8, 0.55), 0.9, 5.0)
	model("power_box_01", Vector3(4.6, 1.5, -7.29), 0, 1, false)
	model("plastic_crate_01", Vector3(5.6, F, -7.0), 20)
	model("potted_plant_02", Vector3(5.45, 3, -7.0), 40, 0.9)
	model("wooden_ladder", Vector3(3.5, 0, -7.0), 90)

func _rail(a: Vector3, b: Vector3, m: Material) -> void:
	var r := box(Vector3(-0.02, -0.02, -a.distance_to(b) / 2), Vector3(0.02, 0.02, a.distance_to(b) / 2), m, false)
	r.look_at_from_position((a + b) / 2, b, Vector3.UP)

func _flight(top: Vector3, dir: float, m: Material, w: float) -> void:
	for i in 10:
		var y := top.y - 0.15 * (i + 1)
		var z := top.z + dir * 0.3 * i
		box(Vector3(top.x, y - 0.16, z), Vector3(top.x + w, y, z + dir * 0.32), m, false)
	var s := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	var l := sqrt(3.0 * 3.0 + 1.5 * 1.5)
	sh.size = Vector3(w, 0.2, l)
	c.shape = sh
	s.add_child(c)
	add_child(s)
	var mid := top + Vector3(w / 2, -0.75, dir * 1.5)
	s.look_at_from_position(mid, top + Vector3(w / 2, 0, 0), Vector3.UP)
	s.position += s.basis.y * -0.1

# ---------------------------------------------------------------- street
var kit := {}
func _kit(part: String, xf: Transform3D, override: Material = null, glass: Material = null) -> void:
	if kit.is_empty():
		var src: Node3D = load("res://assets/models/modular_urban_apartments_facade/modular_urban_apartments_facade.gltf").instantiate()
		for mi in src.find_children("*", "MeshInstance3D", true, false): kit[String(mi.name)] = mi.mesh
		src.free()
	if not kit.has(part):
		push_warning("no kit part " + part)
		return
	var m := MeshInstance3D.new()
	m.mesh = kit[part]
	m.transform = xf
	m.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF   # the solid bulk behind casts for it
	if override: m.material_override = override
	elif part.begins_with("window") or part.begins_with("door"):
		for i in m.mesh.get_surface_count():
			var sm = m.mesh.surface_get_material(i)
			if sm and "glass" in sm.resource_name: m.set_surface_override_material(i, glass if glass else dark_glass())
	add_child(m)

var _dg: StandardMaterial3D
func dark_glass() -> StandardMaterial3D:
	if _dg == null:
		_dg = flat_mat(Color(0.012, 0.015, 0.02), 0.06)
		_dg.metallic_specular = 0.9
	return _dg

func lit_glass(r: RandomNumberGenerator) -> StandardMaterial3D:
	var m := flat_mat(Color(0.05, 0.05, 0.05), 0.2)
	m.emission_enabled = true
	m.emission_texture = load("res://assets/tex/rough_linen_diff.jpg")
	m.emission_operator = BaseMaterial3D.EMISSION_OP_MULTIPLY
	m.emission = [Color(1, 0.62, 0.3), Color(1, 0.76, 0.48), Color(0.62, 0.72, 0.9)][0 if r.randf() < 0.5 else (1 if r.randf() < 0.75 else 2)]
	m.emission_energy_multiplier = r.randf_range(0.7, 2.4)
	return m

## One house front of n three-metre bays. xf's origin is its right end when facing it.
func _facade(xf: Transform3D, n: int, floors: int, seed_: int, wall_m: Material, skip := {}, bulk := true, solid := true) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = seed_
	for i in n:
		for f in floors:
			var at := xf * Transform3D(Basis(), Vector3(-3.0 * i, 3.0 * f, 0))
			if skip.has(Vector2i(i, f)): continue
			if f == 0:
				if i % 3 == 1:
					_kit("wall_door_centered_small_01", at, wall_m)
					_kit("door_centered_small_01", at)
				else:
					_kit("wall_window_centered_small_02", at, wall_m)
					_kit("window_centered_small_02", at)
			else:
				var v: String = ["wall_window_centered_large_02", "wall_window_centered_double_02"][r.randi() % 2]
				_kit(v, at, wall_m)
				_kit(v.trim_prefix("wall_"), at, null, lit_glass(r) if r.randf() < 0.3 else null)
				if r.randf() < 0.35:
					var ac: Node3D = load("res://assets/models/exterior_aircon_unit/exterior_aircon_unit.gltf").instantiate()
					ac.transform = at * Transform3D(Basis(), Vector3(-0.1, -0.35, 0.2))
					add_child(ac)
			if f == floors - 1:
				_kit("crown_standard_standard_01", at * Transform3D(Basis(), Vector3(0, 2.6, 0)))
			elif f == 0: _kit("cornice_standard_standard_01", at * Transform3D(Basis(), Vector3(0, 2.85, 0)))
	if bulk:
		var bk := box(Vector3(-3.0 * n - 0.06, 0, -7.0), Vector3(0.06, 3.0 * floors + 0.15, -0.35), flat_mat(Color(0.05, 0.05, 0.05), 1.0), false)
		bk.transform = xf * bk.transform
		occluders.append({"xf": bk.transform, "size": bk.mesh.size * Vector3(0.98, 0.98, 0.9)})
	if not solid: return
	var body := StaticBody3D.new()
	var c := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(3.0 * n, 3.0 * floors, 0.3)
	c.shape = sh
	body.transform = xf * Transform3D(Basis(), Vector3(-1.5 * n, 1.5 * floors, -0.2))
	body.add_child(c)
	add_child(body)

func _street() -> void:
	var road := ShaderMaterial.new()
	road.shader = load("res://scripts/wet.gdshader")
	road.set_meta("ground", true)
	road.set_shader_parameter("albedo_t", load("res://assets/tex/asphalt_02_diff.jpg"))
	road.set_shader_parameter("normal_t", load("res://assets/tex/asphalt_02_nor.jpg"))
	road.set_shader_parameter("arm_t", load("res://assets/tex/asphalt_02_arm.jpg"))
	road.set_shader_parameter("noise_t", _noise())
	road.set_shader_parameter("scale", 0.4)
	var pave := road.duplicate()
	pave.set_shader_parameter("albedo_t", load("res://assets/tex/concrete_pavers_02_diff.jpg"))
	pave.set_shader_parameter("normal_t", load("res://assets/tex/concrete_pavers_02_nor.jpg"))
	pave.set_shader_parameter("arm_t", load("res://assets/tex/concrete_pavers_02_arm.jpg"))
	pave.set_shader_parameter("puddles", 0.45)
	pave.set_shader_parameter("scale", 0.5)
	var L := 42.0
	box(Vector3(-L, -0.5, 3.2), Vector3(L, -0.14, 10.2), road)
	box(Vector3(-L, -0.5, 0), Vector3(L, 0, 3.0), pave)
	box(Vector3(6.1, -0.5, -12), Vector3(9.5, 0, 0), pave)
	box(Vector3(-L, -0.5, 10.4), Vector3(L, 0, 13.4), pave)
	var curb := mat("concrete_wall_004", 1.5, Color(0.7, 0.7, 0.68), 0.6)
	for k in 28:
		var paint := flat_mat(Color(0.75, 0.75, 0.72) if k % 2 else Color(0.16, 0.24, 0.42), 0.45)
		var cx := -L + k * 3.0
		var use: Material = paint if k > 7 and k < 18 else curb
		box(Vector3(cx + 0.01, -0.5, 3.0), Vector3(cx + 2.99, 0.01, 3.2), use)
		box(Vector3(cx + 0.01, -0.5, 10.2), Vector3(cx + 2.99, 0.01, 10.4), curb)
	# feet can step up onto the pavement
	for z in [3.38, 10.02]:
		var rb := StaticBody3D.new()
		var rc := CollisionShape3D.new()
		var rs := BoxShape3D.new()
		rs.size = Vector3(84, 0.06, 0.5)
		rc.shape = rs
		rb.add_child(rc)
		rb.position = Vector3(0, -0.09, z)
		rb.rotation.x = 0.38 if z < 6 else -0.38
		add_child(rb)
	var s1 := mat("white_stucco", 3.0, Color(0.62, 0.58, 0.5))
	var s2 := mat("beige_wall_001", 3.0, Color(0.66, 0.6, 0.52))
	var s3 := mat("worn_plaster_wall", 3.0, Color(0.7, 0.66, 0.6))
	var I := Basis()
	var B := Basis(Vector3.UP, PI)
	# our house: bays from x=6 leftwards; the real windows of flat 5 are skipped
	_facade(Transform3D(I, Vector3(6, 0, 0)), 4, 4, 33, s1, {Vector2i(1, 2): 1, Vector2i(2, 2): 1, Vector2i(3, 2): 1}, false)
	_own_front(s1)
	_facade(Transform3D(I, Vector3(-6.05, 0, 0)), 5, 3, 5, s3)
	_facade(Transform3D(I, Vector3(-21.1, 0, 0)), 6, 4, 6, s2)
	_facade(Transform3D(I, Vector3(24.5, 0, 0)), 5, 4, 7, s2)
	_facade(Transform3D(I, Vector3(39.6, 0, 0)), 5, 3, 8, s3)
	# the alley's far wall and end
	_facade(Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(9.5, 0, 0)), 4, 3, 9, s2)
	wall(Vector3(6, 0, -12), Vector3(9.5, 0, -12), 5.0, 0.3, mat("concrete_wall_004", 2.5, Color(0.6, 0.6, 0.58)))
	wall(Vector3(6.02, 0, -12), Vector3(6.02, 0, -7.4), 9.0, 0.2, s1)
	wall(Vector3(6.06, 2.3, -7.4), Vector3(6.06, 2.3, 0), 9.7, 0.1, s1)
	wall(Vector3(6.06, 0, -7.4), Vector3(6.06, 0, 0), 2.3, 0.1, s1, [[-6.4, -5.3, 0.0, 2.2]])
	# other side
	_facade(Transform3D(B, Vector3(-36, 0, 13.4)), 6, 3, 11, s2)
	_facade(Transform3D(B, Vector3(-17.9, 0, 13.4)), 5, 4, 12, s1)
	_facade(Transform3D(B, Vector3(-2.8, 0, 13.4)), 4, 3, 13, s3, {Vector2i(0, 0): 1, Vector2i(1, 0): 1}, false, false)
	_shop_shell()
	_facade(Transform3D(B, Vector3(9.3, 0, 13.4)), 6, 4, 14, s2)
	_facade(Transform3D(B, Vector3(27.4, 0, 13.4)), 4, 3, 15, s1)
	_facade(Transform3D(Basis(Vector3.UP, PI / 2), Vector3(-L, 0, -1.0)), 6, 4, 21, s1)
	_facade(Transform3D(Basis(Vector3.UP, -PI / 2), Vector3(L, 0, 15.5)), 6, 4, 22, s3)
	# street lamps
	for p in [[-24.0, 2.6, 1], [-9.0, 10.8, -1], [3.0, 2.6, 1], [17.0, 10.8, -1], [30.0, 2.6, 1]]:
		_street_lamp(Vector3(p[0], 0, p[1]), p[2])
	# cars, bins and the small stuff
	model("covered_car", Vector3(-4.4, -0.14, 4.3), 90)
	model("covered_car", Vector3(-15.5, -0.14, 4.35), 92)
	model("covered_car", Vector3(12.0, -0.14, 9.1), -90)
	for p in [[7.0, -1.2, 15], [7.0, -2.1, -20]]: model("metal_trash_can", Vector3(p[0], 0, p[1]), p[2])
	for p in [[7.7, -1.0, 0], [8.2, -1.5, 80], [6.6, -3.2, 200], [8.9, -9.8, 30], [8.4, -10.4, 130]]: model("trashbag", Vector3(p[0], 0, p[1]), p[2])
	model("cardboard_box_01", Vector3(9.1, 0, -2.9), 8)
	model("wooden_crate_01", Vector3(8.8, 0, -7.6), 80)
	model("old_tyre", Vector3(8.8, 0.3, -5.0), 70)
	model("utility_box_01", Vector3(-10.5, 0, 0.3), 0)
	model("utility_box_02", Vector3(14.0, 0, 0.3), 0)
	model("fire_hydrant", Vector3(1.0, 0, 2.7), 0)
	model("water_manhole_cover", Vector3(-1.0, -0.14, 6.4), 0, 1, false)
	model("water_manhole_cover", Vector3(20.0, -0.14, 6.9), 60, 1, false)
	for p in [[-19.0, 0.6], [19.5, 0.6], [-12.7, 12.6], [5.5, 12.6]]:
		model("planter_box_01", Vector3(p[0], 0, p[1]), 0, 1.3)
		model("shrub_02", Vector3(p[0], 0.45, p[1]), p[0] * 20, 0.55, false)
	for x in [-31.0, -29.3, 34.0, 35.7]: model("concrete_road_barrier", Vector3(x, -0.14, 6.7), 90 if absf(x) < 30 or x == 34.0 else 84)
	payphone = model("korean_public_payphone_01", Vector3(-8.2, 1.05, 0.45), 0, 1.15, false)
	box(Vector3(-8.5, 0, 0.25), Vector3(-7.95, 1.05, 0.62), painted("rusty_painted_metal", 1.5, Color(0.2, 0.23, 0.26), 0.45))
	interact(payphone, Vector3(0.8, 1.2, 0.8), "payphone", null, Vector3(0, 0.3, 0))
	var pl := lamp("street", Vector3(-8.2, 2.35, 0.9), Color(0.7, 0.85, 1), 1.4, 4.0)
	flicker.append(pl)
	model("industrial_wall_lamp", Vector3(6.12, 2.45, -5.85), 90, 1, false)
	lamp("street", Vector3(6.55, 2.5, -5.85), Color(1, 0.62, 0.3), 1.6, 7.0)

## The house over Mazal's shop: solid everywhere except the room behind the shutters.
func _shop_shell() -> void:
	var dk := flat_mat(Color(0.05, 0.05, 0.05), 1.0)
	for b in [[Vector3(-2.86, 3.3, 13.75), Vector3(9.26, 9.15, 20.4)], [Vector3(3.35, 0, 13.75), Vector3(9.26, 3.3, 20.4)], [Vector3(-2.86, 0, 18.3), Vector3(3.35, 3.3, 20.4)]]:
		box(b[0], b[1], dk)
		occluders.append({"xf": Transform3D(Basis(), (b[0] + b[1]) / 2), "size": (b[1] - b[0]) * 0.97})
	box(Vector3(3.3, 0, 13.25), Vector3(9.2, 9, 13.75), dk)
	box(Vector3(-2.86, 3.3, 13.45), Vector3(3.3, 9, 13.75), dk)

func _own_front(s1: Material) -> void:
	# the front of flat 5 seen from outside, around its real windows
	wall(Vector3(-6, F, -0.02), Vector3(3, F, -0.02), 3.0, 0.04, s1, [[-5.35, -3.65, 0.75, 2.25], [-2.35, -0.65, 0.75, 2.25], [0.65, 2.35, 0.95, 2.25]])

func _street_lamp(p: Vector3, side: int) -> void:
	var post := model("street_lamp_01", p, 0, 1.25)
	for mi in post.find_children("*", "MeshInstance3D", true, false): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var glow := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.15
	cm.bottom_radius = 0.095
	cm.height = 0.34
	glow.mesh = cm
	var gm := flat_mat(Color(1, 0.8, 0.5))
	gm.emission_enabled = true
	gm.emission = Color(1, 0.6, 0.26)
	gm.emission_energy_multiplier = 9.0
	glow.material_override = gm
	glow.position = p + Vector3(0, 4.22, 0)
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(glow)
	var l := OmniLight3D.new()
	l.position = p + Vector3(0, 4.25, 0)
	l.omni_range = 15
	l.omni_attenuation = 1.25
	l.light_energy = 7.0
	l.light_color = Color(1, 0.62, 0.28)
	l.shadow_enabled = true
	l.light_size = 0.08
	l.light_volumetric_fog_energy = 1.6
	l.distance_fade_enabled = true
	l.distance_fade_begin = 45
	add_child(l)
	street_lamps.append([l, gm])

func _noise() -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.frequency = 0.006
	n.fractal_octaves = 4
	var t := NoiseTexture2D.new()
	t.noise = n
	t.seamless = true
	t.width = 512
	t.height = 512
	return t

# ---------------------------------------------------------------- furniture
func _furnish() -> void:
	# living room
	model("dirty_rug", Vector3.ZERO) if false else null
	box(Vector3(-4.9, F, -3.3), Vector3(-2.6, F + 0.012, -1.5), mat("dirty_carpet", 1.7, Color(0.62, 0.34, 0.28)), false)
	model("Sofa_01", Vector3(-5.35, F, -2.4), 90, 1.15)
	model("ArmChair_01", Vector3(-3.7, F, -0.85), 200)
	model("modern_coffee_table_01", Vector3(-3.95, F, -2.4), 0)
	model("vintage_cabinet_01", Vector3(-4.35, F, -4.6), 0)
	model("Television_01", Vector3(-0.75, F + 0.68, -0.75), 215)
	model("painted_wooden_nightstand", Vector3(-0.72, F, -0.72), 215)
	model("vintage_grandfather_clock_01", Vector3(-0.42, F, -4.55), -90)
	model("pachira_aquatica_01", Vector3(-5.35, F, -0.8), 0, 0.85)
	model("wooden_bookshelf_worn", Vector3(-0.38, F, -1.35), -90) if false else null
	_curtain(-5.55, -3.45)
	_curtain(-2.55, -0.45)
	# four chairs, three plates
	model("dining_table", Vector3(-2.05, F, -2.7), 90, 0.72)
	for c in [[-2.72, -2.3, 95], [-2.72, -3.1, 84], [-1.36, -2.25, -92], [-1.32, -3.15, -70]]: model("dining_chair_02", Vector3(c[0], F, c[1]), c[2])
	prop("wine_bottles_01", Vector3(-1.75, F + 0.635, -2.75), 0.8) if false else null
	prop("ceramic_vase_02", Vector3(-2.05, F + 0.635, -2.7), 0.7)
	prop("food_apple_01", Vector3(-3.85, F + 0.4, -2.05), 0.2)
	prop("tea_set_01", Vector3(-3.95, F + 0.4, -2.5), 0.6)
	prop("round_spectacles", Vector3(-3.8, F + 0.4, -2.85), 0.05, 30)
	prop("throw_pillows_01", Vector3(-5.3, F + 0.45, -2.9), 0.3, 80)
	prop("football", Vector3(-5.6, F, -4.6), 0.45)
	# the walls
	model("hanging_picture_frame_01", Vector3(-5.88, F + 1.62, -2.1), 90, 0.9, false)
	model("hanging_picture_frame_03", Vector3(-5.88, F + 1.6, -3.0), 90, 1, false)
	model("fancy_picture_frame_02", Vector3(-2.97, F + 1.55, -4.93) if false else Vector3(-0.08, F + 1.6, -4.0) if false else Vector3(-5.88, F + 1.62, -1.25), 90, 0.9, false)
	# kitchen
	_kitchen()
	# hall
	var tw := model("painted_wooden_cabinet", Vector3(-5.2, F, -5.72), 90, 0.72)
	phone = _phone(Vector3(-5.25, F + 0.855, -5.72), 80)
	model("ornate_mirror_01", Vector3(-0.9, F + 1.6, -5.08), 180, 1, false)
	model("hanging_picture_frame_02", Vector3(-4.8, F + 1.6, -6.33), 0, 0.8, false)
	model("standing_picture_frame_01", Vector3(-5.2, F + 0.85, -5.45), -75, 1, false)
	prop("vintage_suitcase", Vector3(2.45, F, -6.15), 3.0, 10)
	# store room
	model("Shelf_01", Vector3(-0.8, F, -9.75), 0)
	model("Shelf_01", Vector3(0.4, F, -9.75), 0)
	for c in [[-1.0, 0.72, 10], [0.2, 0.3, -12], [0.55, 1.1, 5]]: model("cardboard_box_01", Vector3(c[0], F + c[1], -9.72), c[2], 0.85, false)
	for c in [[2.3, 0.0, -9.4, 10], [2.2, 0.35, -9.42, 30], [1.6, 0.0, -9.3, -20]]: model("cardboard_box_01", Vector3(c[0], F + c[1], c[2]), c[3])
	model("ladder_sectioned_01", Vector3(-1.32, F, -8.4), 88)
	prop("baseball_bat", Vector3(2.4, F, -7.3), 0.9)
	prop("rubber_duck_toy", Vector3(1.6, F + 0.36, -9.3), 0.15, 200)
	prop("Megaphone_01", Vector3(2.2, F + 0.72, -9.4), 0.8, 60)
	prop("plastic_broom", Vector3(2.5, F, -8.0), 0.7, 0)
	prop("plunger", Vector3(1.2, F, -9.5), 0.4)
	# the locked room
	model("old_bed_frame", Vector3(-5.2, F, -8.7), 0)
	var linen := mat("rough_linen", 0.8, Color(0.62, 0.6, 0.55))
	_soft(Vector3(-5.6, F + 0.36, -9.6), Vector3(-4.8, F + 0.56, -7.8), linen)
	_soft(Vector3(-5.5, F + 0.55, -9.55), Vector3(-4.92, F + 0.68, -9.15), mat("rough_linen", 0.5, Color(0.8, 0.78, 0.72)))
	_soft(Vector3(-5.64, F + 0.5, -8.95), Vector3(-4.76, F + 0.62, -7.75), mat("fabric_pattern_07", 0.9, Color(0.55, 0.5, 0.5)) if ResourceLoader.exists("res://assets/tex/fabric_pattern_07_diff.jpg") else mat("rough_linen", 0.5, Color(0.42, 0.24, 0.2)))
	model("painted_wooden_nightstand", Vector3(-4.3, F, -9.55), 0)
	model("painted_wooden_cabinet", Vector3(-2.1, F, -9.5), 0, 0.8)
	tape = model("cassette_player", Vector3(-2.15, F + 0.945, -9.42), 20, 1.2, false)
	interact(tape, Vector3(0.4, 0.3, 0.4), "tape")
	model("desk_lamp_arm_01", Vector3(-2.42, F + 0.945, -9.55), 30, 0.55, false)
	model("wooden_bookshelf_worn", Vector3(-1.9, F, -7.6), -90)
	prop("alarm_clock_01", Vector3(-4.42, F + 0.66, -9.68), 0.25, 0)
	prop("book_encyclopedia_set_01", Vector3(-1.95, F + 0.95, -9.5), 2.0) if false else null
	model("standing_picture_frame_02", Vector3(-4.18, F + 0.625, -9.7), 0, 1, false)
	_curtain_side()

func _soft(a: Vector3, b: Vector3, m: Material) -> void:
	# a cushion: a box whose top bulges and edges sag
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 18
	var s := b - a
	for i in n + 1:
		for j in n + 1:
			var u := float(i) / n
			var v := float(j) / n
			var e: float = pow(clampf(min(min(u, 1 - u), min(v, 1 - v)) * 7.0, 0, 1), 0.45)
			var y: float = s.y * (e * (0.86 + 0.14 * sin(u * 9.0 + v * 5.0) * sin(v * 11.0 - u * 3.0)))
			st.set_uv(Vector2(u, v))
			st.add_vertex(Vector3(a.x + s.x * u, a.y + y, a.z + s.z * v))
	for i in n:
		for j in n:
			var k := i * (n + 1) + j
			for q in [k, k + n + 1, k + 1, k + 1, k + n + 1, k + n + 2]: st.add_index(q)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var mm := m.duplicate()
	mm.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = mm
	add_child(mi)

func _curtain(x0: float, x1: float) -> void:
	for part in [[x0, x0 + 0.42], [x1 - 0.42, x1]]:
		_drape(Vector3(part[0], F + 0.25, -0.33), Vector3(part[1], F + 2.5, -0.33))
	box(Vector3(x0 - 0.1, F + 2.5, -0.35), Vector3(x1 + 0.1, F + 2.525, -0.32), flat_mat(Color(0.35, 0.25, 0.12), 0.35, 0.9), false)

func _curtain_side() -> void:
	pass

func _drape(a: Vector3, b: Vector3) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 60
	var rows := 6
	for j in rows + 1:
		for i in n + 1:
			var u := float(i) / n
			var v := float(j) / rows
			var w: float = sin(u * 38.0 + sin(v * 2.0) * 0.6) * 0.035 + sin(u * 17.0 + 1.0) * 0.015
			st.set_uv(Vector2(u * 0.9, v * 2.2))
			st.add_vertex(Vector3(lerpf(a.x, b.x, u), lerpf(b.y, a.y, v), a.z + w * (0.55 + 0.45 * v)))
	for j in rows:
		for i in n:
			var k := j * (n + 1) + i
			for q in [k, k + 1, k + n + 1, k + 1, k + n + 2, k + n + 1]: st.add_index(q)
	st.generate_normals()
	st.generate_tangents()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/tex/rough_linen_diff.jpg")
	m.normal_enabled = true
	m.normal_texture = load("res://assets/tex/rough_linen_nor.jpg")
	m.albedo_color = Color(0.55, 0.47, 0.36)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.backlight_enabled = true
	m.backlight = Color(0.12, 0.1, 0.07)
	mi.material_override = m
	add_child(mi)

func _kitchen() -> void:
	var ply := mat("plywood", 1.2, Color(0.42, 0.5, 0.44), 0.7)
	var top := mat("granite_tile", 1.0, Color(0.5, 0.48, 0.45), 0.45)
	var steel := flat_mat(Color(0.6, 0.6, 0.58), 0.28, 1.0)
	# lower units along the outer (east) wall and under the window
	for u in [[0.9, 1.45], [1.5, 2.05], [2.1, 2.85]]:
		box(Vector3(u[0], F + 0.09, -0.83), Vector3(u[1], F + 0.86, -0.25), ply)
		box(Vector3(u[0] + 0.015, F + 0.11, -0.852), Vector3(u[1] - 0.015, F + 0.84, -0.83), ply, false)
		box(Vector3(u[1] - 0.09, F + 0.68, -0.875), Vector3(u[1] - 0.075, F + 0.8, -0.852), steel, false)
	for z in [[-1.45, -0.87], [-2.65, -2.1], [-3.2, -2.7]]:
		box(Vector3(2.3, F + 0.09, z[0]), Vector3(2.88, F + 0.86, z[1]), ply)
		box(Vector3(2.278, F + 0.11, z[0] + 0.015), Vector3(2.3, F + 0.84, z[1] - 0.015), ply, false)
		box(Vector3(2.255, F + 0.68, z[1] - 0.09), Vector3(2.278, F + 0.8, z[1] - 0.075), steel, false)
		box(Vector3(2.55, F + 1.5, z[0]), Vector3(2.89, F + 2.2, z[1]), ply)
		box(Vector3(2.528, F + 1.515, z[0] + 0.015), Vector3(2.55, F + 2.185, z[1] - 0.015), ply, false)
	box(Vector3(0.86, F + 0.86, -0.87), Vector3(2.89, F + 0.9, -0.23), top)
	box(Vector3(2.26, F + 0.86, -1.46), Vector3(2.89, F + 0.9, -0.87), top)
	box(Vector3(2.26, F + 0.86, -3.22), Vector3(2.89, F + 0.9, -2.08), top)
	model("electric_stove", Vector3(2.58, F, -1.77), -90, 1.02)
	# sink and tap
	box(Vector3(1.25, F + 0.895, -0.72), Vector3(1.8, F + 0.905, -0.38), steel, false)
	box(Vector3(1.29, F + 0.9, -0.69), Vector3(1.76, F + 0.907, -0.41), flat_mat(Color(0.1, 0.1, 0.1), 0.3, 0.9), false)
	box(Vector3(1.515, F + 0.9, -0.35), Vector3(1.535, F + 1.15, -0.33), steel, false)
	box(Vector3(1.515, F + 1.13, -0.55), Vector3(1.535, F + 1.15, -0.33), steel, false)
	model("vintage_microwave", Vector3(2.62, F + 0.9, -2.45), -90, 0.5, false)
	prop("vintage_electric_kettle", Vector3(2.55, F + 0.9, -2.98), 0.8, 30)
	prop("brass_pan_01", Vector3(2.55, F + 0.9, -1.25), 0.8, 20)
	prop("pot_enamel_01", Vector3(2.1, F + 0.9, -0.55), 0.8)
	prop("food_pomegranate_01", Vector3(1.0, F + 0.9, -0.5), 0.2)
	prop("wooden_bowl_01", Vector3(0.45, F + 0.76, -4.4), 0.5) if false else null
	model("painted_wooden_cabinet", Vector3(0.45, F, -4.25), 90, 0.95)
	prop("bananas", Vector3(0.45, F + 1.13, -4.3), 0.3)
	wall_clock_at(Vector3(0.075, F + 2.05, -4.25), 90)
	prop("plastic_monobloc_chair_01", Vector3(1.3, F, -3.9), 2.2, 160)

func wall_clock_at(p: Vector3, yaw: float) -> void:
	var c := model("wall_clock", p, yaw, 1, false)
	for h in [["wall_clock_hours_hand", "h"], ["wall_clock_minute_hand", "m"], ["wall_clock_second_hand", "s"]]:
		var n := c.find_child(h[0], true, false)
		if n:
			clock_hands[h[1]] = n
			if n is GeometryInstance3D: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

## A black rotary telephone, turned from simple curves.
func _phone(p: Vector3, yaw: float) -> Node3D:
	var n := Node3D.new()
	n.position = p
	n.rotation_degrees.y = yaw
	add_child(n)
	var bk := flat_mat(Color(0.012, 0.012, 0.013), 0.18)
	bk.clearcoat_enabled = true
	bk.clearcoat = 0.8
	_lathe(n, [[0.0, 0.125], [0.012, 0.128], [0.03, 0.12], [0.06, 0.092], [0.085, 0.072], [0.095, 0.0]], bk, Vector3(1.0, 1, 0.86))
	var dial := _lathe(n, [[0.0, 0.05], [0.006, 0.05], [0.008, 0.044], [0.008, 0.0]], flat_mat(Color(0.75, 0.72, 0.62), 0.35), Vector3.ONE)
	dial.position = Vector3(0, 0.055, 0.078)
	dial.rotation_degrees.x = 52
	for i in 10:
		var a := deg_to_rad(40 + i * 28)
		var hole := _lathe(dial, [[0.0085, 0.0068], [0.0088, 0.0]], bk, Vector3.ONE)
		hole.position = Vector3(cos(a) * 0.034, 0, -sin(a) * 0.034)
	var hs := Node3D.new()
	hs.name = "handset"
	hs.position = Vector3(0, 0.118, -0.012)
	n.add_child(hs)
	var bar := CapsuleMesh.new()
	bar.radius = 0.014
	bar.height = 0.2
	var bi := MeshInstance3D.new()
	bi.mesh = bar
	bi.material_override = bk
	bi.rotation_degrees.z = 90
	bi.position.y = 0.012
	hs.add_child(bi)
	for s in [-1, 1]:
		var e := _lathe(hs, [[-0.03, 0.0], [-0.03, 0.03], [-0.02, 0.032], [0.0, 0.022], [0.014, 0.0]], bk, Vector3.ONE)
		e.position = Vector3(s * 0.098, 0.004, 0)
	interact(n, Vector3(0.4, 0.4, 0.4), "phone")
	return n

func _lathe(parent: Node3D, prof: Array, m: Material, sc: Vector3) -> MeshInstance3D:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 40
	for i in prof.size():
		for j in seg + 1:
			var a := TAU * j / seg
			st.set_uv(Vector2(float(j) / seg, float(i) / prof.size()))
			st.add_vertex(Vector3(cos(a) * prof[i][1] * sc.x, prof[i][0] * sc.y, sin(a) * prof[i][1] * sc.z))
	for i in prof.size() - 1:
		for j in seg:
			var k := i * (seg + 1) + j
			for q in [k, k + 1, k + seg + 1, k + 1, k + seg + 2, k + seg + 1]: st.add_index(q)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.material_override = m
	parent.add_child(mi)
	return mi

# ---------------------------------------------------------------- what the dark shows
func _marks() -> void:
	# picture, position, yaw, size
	for d in [
		["mark1", Vector3(-3.0, F + 1.45, -4.93), 0.0, Vector2(1.1, 1.1)],
		["mark2", Vector3(0.5, F + 1.72, -4.93), 0.0, Vector2(0.86, 0.86)],
		["mark3", Vector3(-1.35, F + 1.35, -6.33), 0.0, Vector2(1.5, 1.5)],
		["mark4", Vector3(-1.43, F + 1.4, -7.6), 90.0, Vector2(1.0, 1.0)],
		["hands", Vector3(-3.45, F + 1.15, -6.335), 0.0, Vector2(0.8, 1.2)],
	]:
		var mi := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = d[3]
		mi.mesh = q
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/erased.gdshader")
		m.set_shader_parameter("pic", load("res://assets/marks/%s.png" % d[0]))
		m.set_shader_parameter("dark", 0.0)
		mi.material_override = m
		mi.position = d[1]
		mi.rotation_degrees.y = d[2]
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.set_meta("id", d[0])
		add_child(mi)
		marks.append(mi)

# ---------------------------------------------------------------- sky, fog, rain
func _environment() -> void:
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var pm := PanoramaSkyMaterial.new()
	pm.panorama = load("res://assets/tex/qwantani_night_puresky.hdr")
	pm.energy_multiplier = 0.05
	sky.sky_material = pm
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.ambient_light_energy = 0.35 if not Lit.ready() else 1.0
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.15
	e.ssao_enabled = true
	e.ssao_radius = 0.8
	e.ssao_intensity = 2.2
	e.ssil_enabled = true
	e.ssil_intensity = 0.8
	e.ssr_enabled = true
	e.ssr_max_steps = 48
	e.sdfgi_enabled = not Lit.ready()
	e.sdfgi_use_occlusion = true
	e.sdfgi_min_cell_size = 0.1
	e.sdfgi_cascades = 5
	e.sdfgi_energy = 1.0
	e.glow_enabled = true
	e.glow_intensity = 0.55
	e.glow_bloom = 0.06
	e.volumetric_fog_enabled = true
	e.volumetric_fog_density = 0.014
	e.volumetric_fog_albedo = Color(0.75, 0.8, 0.9)
	e.volumetric_fog_length = 48
	e.volumetric_fog_ambient_inject = 0.1
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.06
	e.adjustment_saturation = 0.92
	var we := WorldEnvironment.new()
	we.environment = e
	we.name = "Env"
	add_child(we)
	# no fog indoors
	var fv := FogVolume.new()
	fv.shape = RenderingServer.FOG_VOLUME_SHAPE_BOX
	fv.size = Vector3(12, 3.1, 10)
	fv.position = Vector3(0, F + 1.45, -5.1)
	var fm := FogMaterial.new()
	fm.density = -0.0095
	fv.material = fm
	add_child(fv)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-48, 28, 0)
	moon.light_color = Color(0.55, 0.68, 1)
	moon.light_energy = 0.1
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 45
	add_child(moon)
	_rain()

func _rain() -> void:
	var g := GPUParticles3D.new()
	g.name = "Rain"
	g.amount = 5000
	g.lifetime = 1.1
	g.preprocess = 1.1
	g.visibility_aabb = AABB(Vector3(-20, -14, -20), Vector3(40, 28, 40))
	var p := ParticleProcessMaterial.new()
	p.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(16, 0.5, 7)
	p.direction = Vector3(0.08, -1, 0.02)
	p.spread = 1.5
	p.initial_velocity_min = 11
	p.initial_velocity_max = 14
	p.gravity = Vector3(0, -4, 0)
	g.process_material = p
	var q := QuadMesh.new()
	q.size = Vector2(0.007, 0.42)
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.8, 0.86, 0.95, 0.3)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 0.2
	q.material = m
	g.draw_pass_1 = q
	g.position = Vector3(0, 13, 7)
	g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(g)
