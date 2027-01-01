class_name Actor
extends Node3D
## A full character moved by recorded human motion, blending between clips.
static var data := {}
var sk: Skeleton3D
var map := {}
var clip := "idle_m"
var t := 0.0
var old := []
var blend := 1.0
var then := ""
var look_at_pos = null
var fps := 15.0

static func make(path: String) -> Actor:
	var a := Actor.new()
	if data.is_empty(): data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/motion.json"))
	var n: Node3D = load(path).instantiate()
	a.add_child(n)
	a.sk = n.find_children("*", "Skeleton3D", true, false)[0]
	for i in a.sk.get_bone_count(): a.map[a.sk.get_bone_name(i).replace(" ", "_")] = i
	return a

func play(c: String, and_then := "idle_m") -> void:
	old = _sample(clip, t)
	clip = c
	then = and_then
	t = 0.0
	blend = 0.0

func _sample(c: String, time: float) -> Array:
	var d: Dictionary = data.clips[c]
	var n := int(d.n)
	var x := fmod(time * fps, n - 1)
	var i := int(x)
	var out := []
	var nb: int = data.bones.size()
	for b in nb:
		var a := (i * nb + b) * 4
		var e := ((i + 1) * nb + b) * 4
		out.append(Quaternion(d.q[a], d.q[a + 1], d.q[a + 2], d.q[a + 3]).normalized().slerp(Quaternion(d.q[e], d.q[e + 1], d.q[e + 2], d.q[e + 3]).normalized(), x - i))
	return out

func _process(dt: float) -> void:
	t += dt
	blend = minf(1.0, blend + dt * 2.6)
	if then != "" and clip != then and t * fps > data.clips[clip].n - 6: play(then)
	var p := _sample(clip, t)
	var w := smoothstep(0.0, 1.0, blend)
	for b in data.bones.size():
		if not map.has(data.bones[b]): continue
		sk.set_bone_pose_rotation(map[data.bones[b]], old[b].slerp(p[b], w) if w < 1 and not old.is_empty() else p[b])
	if look_at_pos != null and map.has("Bip01_Head"):
		# turn the head, within what a neck allows
		var h: int = map["Bip01_Head"]
		var g := sk.get_bone_global_pose(h)
		var want: Vector3 = (sk.global_transform.affine_inverse() * (look_at_pos as Vector3) - g.origin).normalized()
		var fwd: Vector3 = (sk.global_basis.inverse() * global_basis.z).normalized()
		var q := Quaternion(fwd, want)
		if q.get_angle() > 0.9: q = Quaternion(q.get_axis(), 0.9)
		sk.set_bone_global_pose(h, Transform3D(Basis(q) * g.basis, g.origin))
