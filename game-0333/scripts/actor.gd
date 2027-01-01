class_name Actor
extends Node3D
## A full character moved by recorded human motion, blending between clips.
static var bones: Array = []
static var clips := {}        # name -> {n, q: Array[Quaternion]}
var sk: Skeleton3D
var map := {}
var slots := PackedInt32Array()
var clip := "idle_m"
var t := 0.0
var old: Array[Quaternion] = []
var blend := 1.0
var then := ""
var look_at_pos = null
var fps := 15.0
var skip := 0.0

static func _read() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/motion.json"))
	bones = d.bones
	for c in d.clips:
		var f: Array = d.clips[c].q
		var qs: Array[Quaternion] = []
		for i in range(0, f.size(), 4): qs.append(Quaternion(f[i], f[i + 1], f[i + 2], f[i + 3]).normalized())
		clips[c] = {"n": int(d.clips[c].n), "q": qs}

static func make(path: String) -> Actor:
	if clips.is_empty(): _read()
	var a := Actor.new()
	var n: Node3D = load(path).instantiate()
	a.add_child(n)
	a.sk = n.find_children("*", "Skeleton3D", true, false)[0]
	for i in a.sk.get_bone_count(): a.map[a.sk.get_bone_name(i).replace(" ", "_")] = i
	for b in bones: a.slots.append(a.map.get(b, -1))
	a.t = randf() * 2.0
	# a body that moves would make every lamp around it redraw all its shadows, every frame.
	# so people throw a soft round shadow of their own instead
	for m in n.find_children("*", "MeshInstance3D", true, false): m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	a._soft_shadow()
	return a

static var blob_tex: GradientTexture2D
func _soft_shadow() -> void:
	if blob_tex == null:
		blob_tex = GradientTexture2D.new()
		blob_tex.fill = GradientTexture2D.FILL_RADIAL
		blob_tex.fill_from = Vector2(0.5, 0.5)
		blob_tex.fill_to = Vector2(0.5, 0.0)
		var gr := Gradient.new()
		gr.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
		gr.colors = PackedColorArray([Color(0, 0, 0, 0.85), Color(0, 0, 0, 0.55), Color(0, 0, 0, 0)])
		blob_tex.gradient = gr
	var d := Decal.new()
	d.texture_albedo = blob_tex
	d.size = Vector3(1.0, 0.5, 1.0)
	d.distance_fade_enabled = true
	d.distance_fade_begin = 20
	d.cull_mask = 1
	add_child(d)
	for m in find_children("*", "MeshInstance3D", true, false): m.layers = 4      # the shadow is for the ground, not for shoes

func play(c: String, and_then := "idle_m") -> void:
	old = _sample(clip, t)
	clip = c
	then = and_then
	t = 0.0
	blend = 0.0

func _sample(c: String, time: float) -> Array[Quaternion]:
	var d: Dictionary = clips[c]
	var q: Array[Quaternion] = d.q
	var x := fmod(time * fps, d.n - 1)
	var i := int(x)
	var nb := bones.size()
	var out: Array[Quaternion] = []
	out.resize(nb)
	for b in nb: out[b] = q[i * nb + b].slerp(q[(i + 1) * nb + b], x - i)
	return out

func _process(dt: float) -> void:
	# far people move with fewer pictures a second: nobody can tell, and it is almost free
	skip += dt
	var cam := get_viewport().get_camera_3d()
	var far := cam.global_position.distance_to(global_position) if cam else 0.0
	if not is_visible_in_tree() or skip < (0.0 if far < 7 else (0.03 if far < 16 else 0.08)): return
	dt = skip
	skip = 0.0
	t += dt
	blend = minf(1.0, blend + dt * 2.6)
	if then != "" and clip != then and t * fps > clips[clip].n - 6: play(then)
	var p := _sample(clip, t)
	var w := smoothstep(0.0, 1.0, blend)
	var mix := w < 1 and not old.is_empty()
	for b in slots.size():
		if slots[b] >= 0: sk.set_bone_pose_rotation(slots[b], old[b].slerp(p[b], w) if mix else p[b])
	if look_at_pos != null and map.has("Bip01_Head"):
		# turn the head, within what a neck allows
		var h: int = map["Bip01_Head"]
		var g := sk.get_bone_global_pose(h)
		var want: Vector3 = (sk.global_transform.affine_inverse() * (look_at_pos as Vector3) - g.origin).normalized()
		var fwd: Vector3 = (sk.global_basis.inverse() * global_basis.z).normalized()
		var q := Quaternion(fwd, want)
		if q.get_angle() > 0.9: q = Quaternion(q.get_axis(), 0.9)
		sk.set_bone_global_pose(h, Transform3D(Basis(q) * g.basis, g.origin))

## Walk, run or stand, by how fast the body really moves.
func stride(speed: float) -> void:
	if speed > 2.8:
		fps = clampf(speed * 4.6, 12, 26)
		if clip != "run_m": play("run_m", "run_m")
	elif speed > 0.35:
		fps = clampf(speed * 13.0, 8, 40)
		if clip != "walk_m": play("walk_m", "walk_m")
	elif clip in ["walk_m", "run_m"]:
		fps = 15.0
		play("idle_m")
