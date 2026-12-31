class_name Hands
extends Node3D
## First-person arms: the arm triangles of a full character, posed by code.
## Everything below works in this node's space: -Z is where the player looks.

const G := ["Clavicle", "UpperArm", "Forearm", "Hand", "Finger"]
var sk: Skeleton3D
var rest := {}
var ids := {}
var torch: Node3D
var pose := {"L": {}, "R": {}}
var gesture := ""
var gesture_t := 0.0
var reach := 0.0
var walk := 0.0
var speed := 0.0
var t := 0.0
var holding := false
var torch_on := true

func setup(char_name: String) -> void:
	var src: Node3D = load("res://assets/chars/%s.glb" % char_name).instantiate()
	add_child(src)
	sk = src.find_children("*", "Skeleton3D", true, false)[0]
	var arm := {}
	for i in sk.get_bone_count():
		var n := sk.get_bone_name(i).replace("_", " ")
		ids[n] = i
		for s in G:
			if s in n and s != "Clavicle": arm[i] = true
	for mi in src.find_children("*", "MeshInstance3D", true, false): _only_arms(mi, arm)
	# put the shoulders just under the eyes, looking down -Z
	var xf := _to_me(sk)
	var l: Vector3 = xf * sk.get_bone_global_rest(ids["Bip01 L UpperArm"]).origin
	var r: Vector3 = xf * sk.get_bone_global_rest(ids["Bip01 R UpperArm"]).origin
	var right := (r - l).normalized()
	var turn := Basis(Vector3.UP, right.signed_angle_to(Vector3.RIGHT, Vector3.UP))
	src.transform = Transform3D(turn, Vector3.ZERO) * src.transform
	xf = _to_me(sk)
	var mid: Vector3 = (xf * sk.get_bone_global_rest(ids["Bip01 L UpperArm"]).origin + xf * sk.get_bone_global_rest(ids["Bip01 R UpperArm"]).origin) / 2
	src.position += Vector3(0, -0.24, 0.1) - mid
	xf = _to_me(sk)
	for n in ids: rest[n] = xf * sk.get_bone_global_rest(ids[n])
	torch = load("res://assets/models/vintage_flashlight/vintage_flashlight.gltf").instantiate()
	add_child(torch)
	for m in find_children("*", "VisualInstance3D", true, false):
		m.layers = 2
		if m is GeometryInstance3D: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _to_me(n: Node3D) -> Transform3D:
	var x := Transform3D.IDENTITY
	var p: Node = n
	while p != self:
		x = p.transform * x
		p = p.get_parent()
	return x

func _only_arms(mi: MeshInstance3D, arm: Dictionary) -> void:
	var out := ArrayMesh.new()
	var bind := {}
	if mi.skin:
		for i in mi.skin.get_bind_count():
			var b := mi.skin.get_bind_bone(i)
			if b < 0: b = sk.find_bone(mi.skin.get_bind_name(i))
			bind[i] = b
	for s in mi.mesh.get_surface_count():
		var a := mi.mesh.surface_get_arrays(s)
		if a[Mesh.ARRAY_BONES] == null: continue
		var bn = a[Mesh.ARRAY_BONES]
		var wt = a[Mesh.ARRAY_WEIGHTS]
		var ix = a[Mesh.ARRAY_INDEX]
		var per: int = bn.size() / a[Mesh.ARRAY_VERTEX].size()
		var ok := PackedByteArray()
		ok.resize(a[Mesh.ARRAY_VERTEX].size())
		for v in ok.size():
			var w := 0.0
			for k in per:
				if arm.has(bind.get(bn[v * per + k], -1)): w += wt[v * per + k]
			ok[v] = 1 if w > 0.6 else 0
		var keep := PackedInt32Array()
		for f in range(0, ix.size(), 3):
			if ok[ix[f]] and ok[ix[f + 1]] and ok[ix[f + 2]]: keep.append_array([ix[f], ix[f + 1], ix[f + 2]])
		if keep.is_empty(): continue
		a[Mesh.ARRAY_INDEX] = keep
		out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, (Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if per == 8 else 0))
		var m = mi.get_active_material(s).duplicate()
		out.surface_set_material(out.get_surface_count() - 1, m)
	if out.get_surface_count() == 0: mi.queue_free()
	else:
		mi.mesh = out
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.extra_cull_margin = 4

func play(g: String) -> void:
	gesture = g
	gesture_t = 0.0

func _process(dt: float) -> void:
	if sk == null: return
	t += dt
	gesture_t += dt
	if gesture_t > 1.7: gesture = ""
	walk += dt * speed * 3.4
	var amp := clampf(speed / 3.0, 0, 1)
	var bob := Vector3(sin(walk) * 0.012, -absf(cos(walk)) * 0.016, 0) * amp + Vector3(0, sin(t * 1.4) * 0.003, 0)
	# right: carries the torch.  [hand position, finger direction, palm direction, curl, elbow]
	var r := [Vector3(0.25, -0.17, -0.42) + bob, Vector3(-0.8, -0.25, -0.55), Vector3(-0.15, -1, 0.1), [1.0, 1.05, 0.6], Vector3(0.75, -1, 0.25)]
	if not torch_on: r[0] += Vector3(0.02, -0.12, 0.05)
	# left: hangs low, out of sight
	var l := [Vector3(-0.24, -0.56, -0.2) - bob, Vector3(0.1, -0.5, -0.8), Vector3(0.9, -0.2, 0), [0.4, 0.4, 0.3], Vector3(-0.5, -1, 0.3)]
	if holding: l = [Vector3(-0.13, -0.24, -0.42) + bob, Vector3(0.45, 0.35, -0.8), Vector3(0.6, 0.75, 0.1), [0.65, 0.6, 0.45], Vector3(-0.6, -1, 0.2)]
	if reach > 0:
		reach = maxf(0, reach - dt * 1.9)
		var k := sin(minf(1, 1.0 - reach) * PI)
		l = _mix(l, [Vector3(-0.03, -0.12, -0.55), Vector3(0.12, 0.15, -1), Vector3(0.2, -0.95, -0.1), [0.25, 0.35, 0.2], Vector3(-0.7, -1, 0.2)], k)
	if gesture != "":
		var g := l
		match gesture:
			"wave": g = [Vector3(-0.19 + sin(t * 11) * 0.03, -0.05, -0.42), Vector3(sin(t * 11) * 0.42, 1, -0.12), Vector3(0, 0.1, -1), [0.08, 0.1, 0.1], Vector3(-0.7, -1, 0.1)]
			"point": g = [Vector3(-0.09, -0.13, -0.5), Vector3(0.12, 0.08, -1), Vector3(0.75, -0.6, 0), [0.0, 1.45, 0.9], Vector3(-0.8, -1, 0.1)]
			"thumb": g = [Vector3(-0.14, -0.13, -0.42), Vector3(0.9, 0, -0.45), Vector3(0.45, 0, 0.9), [1.5, 1.5, -0.35], Vector3(-0.8, -1, 0.1)]
			"hush": g = [Vector3(-0.05, -0.17, -0.27), Vector3(0.05, 1, -0.08), Vector3(0.9, 0, 0.3), [0.0, 1.5, 0.9], Vector3(-0.9, -1, 0.1)]
		var k: float = smoothstep(0, 0.22, gesture_t) * (1.0 - smoothstep(1.35, 1.7, gesture_t))
		l = _mix(l, g, k)
	_arm("R", r, dt)
	_arm("L", l, dt)

func _mix(a: Array, b: Array, k: float) -> Array:
	return [a[0].lerp(b[0], k), a[1].normalized().slerp(b[1].normalized(), k), a[2].normalized().slerp(b[2].normalized(), k),
		[lerpf(a[3][0], b[3][0], k), lerpf(a[3][1], b[3][1], k), lerpf(a[3][2], b[3][2], k)], a[4].lerp(b[4], k)]

func _arm(s: String, want: Array, dt: float) -> void:
	# ease towards the wanted pose so every change has weight
	var p: Dictionary = pose[s]
	if p.is_empty(): p["v"] = want
	p["v"] = _mix(p["v"], want, 1.0 - exp(-dt * 14.0))
	var v: Array = p["v"]
	var A := "Bip01 %s UpperArm" % s
	var B := "Bip01 %s Forearm" % s
	var C := "Bip01 %s Hand" % s
	var ra: Transform3D = rest[A]
	var rb: Transform3D = rest[B]
	var rc: Transform3D = rest[C]
	var l1 := ra.origin.distance_to(rb.origin)
	var l2 := rb.origin.distance_to(rc.origin)
	var a := ra.origin
	var d: Vector3 = v[0] - a
	var dist := clampf(d.length(), 0.05, l1 + l2 - 0.002)
	d = d.normalized()
	var x := (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
	var h := sqrt(maxf(0, l1 * l1 - x * x))
	var pole: Vector3 = (v[4] - d * v[4].dot(d)).normalized()
	var e := a + d * x + pole * h
	var c := a + d * dist
	var inv := _to_me(sk).affine_inverse()
	var qa := Basis(Quaternion((rb.origin - ra.origin).normalized(), (e - a).normalized()))
	sk.set_bone_global_pose(ids[A], inv * Transform3D(qa * ra.basis, a))
	var qb := Basis(Quaternion((qa * (rc.origin - rb.origin)).normalized(), (c - e).normalized())) * qa
	# the hand's own frame: fingers forward, palm normal
	var f1: Vector3 = rest["Bip01 %s Finger1" % s].origin
	var f2: Vector3 = rest["Bip01 %s Finger2" % s].origin
	var f4: Vector3 = rest["Bip01 %s Finger4" % s].origin
	var rf := (f2 - rc.origin).normalized()
	var across := (f4 - f1).normalized()
	var rn := across.cross(rf).normalized() * (1.0 if s == "L" else -1.0)
	var bf: Vector3 = v[1].normalized()
	var bn: Vector3 = (v[2] - bf * v[2].dot(bf)).normalized()
	rn = (rn - rf * rn.dot(rf)).normalized()
	var R := Basis(bf, bn, bf.cross(bn)) * Basis(rf, rn, rf.cross(rn)).inverse()
	# let the forearm share the wrist's roll
	var fore := (c - e).normalized()
	var want_n := (bn - fore * bn.dot(fore)).normalized()
	var have_n := (qb * rn - fore * (qb * rn).dot(fore)).normalized()
	var roll := have_n.signed_angle_to(want_n, fore)
	qb = Basis(fore, clampf(roll, -1.4, 1.4) * 0.55) * qb
	sk.set_bone_global_pose(ids[B], inv * Transform3D(qb * rb.basis, e))
	sk.set_bone_global_pose(ids[C], inv * Transform3D(R * rc.basis, c))
	var axis := (R * across).normalized() * (1.0 if s == "L" else -1.0)
	for f in 5:
		var pivot := Transform3D(R, c - R * rc.origin)
		for k in 3:
			var n := "Bip01 %s Finger%s" % [s, str(f) + ("" if k == 0 else str(k))]
			if not rest.has(n): continue
			var rr: Transform3D = rest[n]
			var o: Vector3 = pivot * rr.origin
			var curl: float = v[3][2] * 0.55 if f == 0 else (v[3][0] if f == 1 else v[3][1]) * (0.75 if k == 0 else 1.0) + f * 0.03
			var ax := axis if f > 0 else (axis * 0.35 + R * rf * 0.9 * (1.0 if s == "L" else -1.0)).normalized()
			var q := Basis(ax, curl)
			pivot = Transform3D(q * pivot.basis, o - q * pivot.basis * rr.origin)
			sk.set_bone_global_pose(ids[n], inv * Transform3D(pivot.basis * rr.basis, o))
	if s == "R" and torch:
		var fw := Vector3(-0.1, 0.03, 1).normalized()
		torch.transform = Transform3D(Basis.looking_at(fw, Vector3.UP), c + R * rf * 0.075 + bn * 0.105)
