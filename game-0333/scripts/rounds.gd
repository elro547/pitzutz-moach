class_name Rounds
extends Node
## "What was erased?": learn the flat, the lights die, and something is gone.
## The night shift of Pitzutz Moach, grown up. Five rounds, three hearts.
var g
var n := 0
var hearts := 3
var left := 0.0
var phase := ""            # learn, black, search
var gone: Array = []       # indexes that are missing now
var found := {}
var areas: Array[Area3D] = []
var ghosts: Array[Node3D] = []
var best := 0
var mat: ShaderMaterial
const LEARN := [45.0, 30.0, 20.0]
const SEARCH := [120.0, 80.0, 55.0]

func things() -> Array: return g.w.things

func begin() -> void:
	g.state = "rounds"
	n = 0
	hearts = 3
	if areas.is_empty():
		for i in things().size():
			var t: Dictionary = things()[i]
			var bb: AABB = g.w.aabb_of(t.node) if not t.node is RigidBody3D else AABB(Vector3.ONE * -0.15, Vector3.ONE * 0.3)
			var holder := Node3D.new()
			g.w.add_child(holder)
			holder.global_transform = t.node.global_transform
			var a: Area3D = g.w.interact(holder, (bb.size + Vector3.ONE * 0.06).max(Vector3.ONE * 0.16), "thing", i, bb.get_center())
			areas.append(a)
	mat = ShaderMaterial.new()
	mat.shader = load("res://scripts/ghost.gdshader")
	mat.set_shader_parameter("dark", 0.0)
	_arm(false)
	for r in ["living", "kitchen", "hall", "bedroom"]: g.w.set_room(r, true)
	if g.master(): next()

func _arm(on: bool) -> void:
	for a in areas: a.collision_layer = 4 if on else 0

## Only the host (or a lone player) draws the lot; everybody hears the result.
func next() -> void:
	var k: int = [1, 1, 2, 2, 3][mini(n, 4)] + (1 if g.level == 2 else 0)
	var pool := range(things().size())
	pool.shuffle()
	g.event("round", [pool.slice(0, k)])

func set_round(ids: Array) -> void:
	_back()
	n += 1
	gone = ids
	found = {}
	phase = "learn"
	left = LEARN[g.level] * (1.0 if n == 1 else 0.6)
	_arm(false)

func _vanish() -> void:
	phase = "black"
	left = 3.2
	for r in ["living", "kitchen", "hall", "bedroom"]: g.w.set_room(r, false)
	g.pl.set_torch(false)
	g.snd("chime", Vector3(-0.42, World.F + 1.6, -4.55), 0)
	for i in gone:
		var nd: Node3D = things()[i].node
		var gh := nd.duplicate(0) as Node3D
		g.w.add_child(gh)
		gh.global_transform = nd.global_transform
		for c in gh.find_children("*", "", true, false): if c is CollisionObject3D: c.queue_free()
		if gh is RigidBody3D: gh.freeze = true
		for m in gh.find_children("*", "MeshInstance3D", true, false):
			m.material_override = mat
			m.cast_shadow = 0
		ghosts.append(gh)
		_show(nd, false)

func _show(nd: Node3D, on: bool) -> void:
	nd.visible = on
	for c in nd.find_children("*", "CollisionShape3D", true, false): c.set_deferred("disabled", not on)
	if nd is RigidBody3D: nd.freeze = not on

func _back() -> void:
	for i in gone: _show(things()[i].node, true)
	for x in ghosts: x.queue_free()
	ghosts.clear()
	gone = []

func press(i: int) -> void:
	if phase != "search": return
	if i in gone and not found.has(i): g.event("gap", [i])
	elif not i in gone: g.event("wrong", [i])

func on_gap(i: int) -> void:
	found[i] = true
	Profile.track(g, "gap")
	Profile.add_xp(g, 8)
	g.snd("good", g.pl.global_position + Vector3.UP, -4)
	g.show_hint("נכון! %s" % things()[i].name, 3)
	if found.size() == gone.size():
		phase = "won"
		if n >= 5: _finish(true)
		else:
			left = 3.0
			_arm(false)

func on_wrong(i: int) -> void:
	g.snd("wrong", g.pl.global_position + Vector3.UP, -2)
	g.show_hint("%s עדיין כאן" % things()[i].name, 3)
	lose_heart()

func lose_heart() -> void:
	if phase in ["", "over"]: return
	hearts -= 1
	if hearts <= 0: _finish(false)

func _finish(won: bool) -> void:
	phase = "over"
	var names := ", ".join(gone.filter(func(i): return not found.has(i)).map(func(i): return things()[i].name))
	best = maxi(best, n if won else n - 1)
	g.save_value("rounds", "best", maxi(best, int(g.load_value("rounds", "best", 0))))
	if won: g.achieve("back")
	_back()
	g.show_hint("הכול חזר למקום. כל הכבוד." if won else "נמחק: %s" % names, 7)
	await g.wait(6.5)
	phase = ""
	g.to_menu()

func _process(dt: float) -> void:
	if g == null or g.state != "rounds" or g.paused: return
	mat.set_shader_parameter("dark", smoothstep(0.3, 1.0, g.dark) if phase == "search" else 0.0)
	left -= dt
	if left > 0: return
	match phase:
		"learn": _vanish()
		"black":
			phase = "search"
			left = SEARCH[g.level]
			for r in ["living", "kitchen", "hall", "bedroom"]: g.w.set_room(r, true)
			g.snd("switch", g.pl.global_position + Vector3.UP, 0)
			_arm(true)
		"search":
			left = 25.0
			g.show_hint("הזמן נגמר. יש עוד רגע", 3)
			lose_heart()
		"won":
			phase = "wait"
			if g.master(): next()

func text() -> String:
	var h := ""
	for i in 3: h += "● " if i < hearts else "○ "
	var t := "סיבוב %d מתוך 5      %s" % [n, h]
	match phase:
		"learn": t += "\nלזכור איפה כל דבר. עוד %d שניות" % ceili(left)
		"black": t += "\nמשהו נמחק..."
		"search": t += "\nמה חסר? להסתכל על המקום הריק וללחוץ. %d/%d  ·  %d שנ׳\n[font_size=28][color=#7fffd0]בחושך רואים מה היה. אבל לא לבד.[/color][/font_size]" % [found.size(), gone.size(), ceili(left)]
	return t
