class_name Market
extends Node3D
## Chapter two: the market where memories are sold. "One night" from Pitzutz Moach, grown up.
var g
var w: World
var phase := ""             # talk, hunt, home, done
var built := false
var jars: Array = []        # {node, holder, pics, glow, home}
var clues: Array = []
var right := 0
var mine := -1              # the jar in my hands
var guards: Array[Guard] = []
var mazal: Actor
var moti: Actor
var trail: Array[Vector3] = []
var clock := 0.0
var total := 0.0
var spent := 0.0
var seeds := 6
var fell := 0
var daily := false
var alarm := 0.0
var nearest := 0
var bulbs: Array[Vector3] = []
var net_t := 0.0
var warned := false
var moti_told := false
var glare := 0.0
const TIME := [0.0, 780.0, 480.0]
const PICS := [
	[["כלב לבן", "הוא נבח כל פעם שדפקו בדלת."], ["חתול ג׳ינג׳י", "הוא ישן לי על הברכיים, וגירגר."], ["תוכי ירוק", "הוא חזר אחריי על כל מילה."], ["דג זהב", "הוא אף פעם לא ענה לי. רק עשה בועות."], ["צב קטן", "לקח לו שעה להגיע לחסה."], ["סוס חום", "ערן טיפס עליו, והוא לא זז. חצי שעה."]],
	[["מרק עוף", "זה היה חם, ועזר כשהוא היה חולה."], ["ג׳חנון", "זה היה בתנור כל הלילה, עד שבת בבוקר."], ["שקשוקה", "אדום, עם ביצים, ישר מהמחבת."], ["עוגת יום הולדת", "הוא כיבה את הנרות, וכולם מחאו כפיים."], ["אבטיח", "קר ומתוק. ואת הגרעינים יורקים."], ["פיצה", "תמיד רבנו מי לוקח את המשולש האחרון."]],
	[["חוף הים", "היה לו מלח על השפתיים, וחול בנעליים."], ["החרמון", "היה כל כך קר, שהאף שלי קפא."], ["המדבר בלילה", "ראינו שם מיליון כוכבים, ואף בית."], ["תחנת רכבת", "עמדתי על הרציף, ונופפתי לו."], ["לונה פארק", "הסתובבנו למעלה, וכל העיר נראתה קטנה."], ["בית ספר", "הפעמון צלצל, וכולם רצו החוצה."]],
	[["גיטרה ישנה", "היו לה שישה מיתרים, ואחד תמיד נקרע."], ["אופניים אדומים", "הוא נפל מהם פעמיים, ועלה שוב."], ["מצלמה", "כולם עמדו בלי לזוז, וחייכו."], ["כדורגל", "הוא בעט חזק מדי, והחלון של מוטי נשבר."], ["צמיד זהב", "הוא קנה לי אותו מהמשכורת הראשונה."], ["צעיף", "סרגתי לו אחד, והוא לבש אותו באוגוסט. בשבילי."]],
]
const STALLS := [[-24.0, 8.9, -1], [-16.6, 8.9, -1], [-10.0, 8.9, -1], [5.6, 8.9, -1], [18.6, 8.9, -1], [-21.6, 4.5, 1], [4.6, 4.5, 1], [16.4, 4.5, 1]]

# ------------------------------------------------------------------ building
func build() -> void:
	built = true
	var r := RandomNumberGenerator.new()
	r.seed = 9
	var wood := w.mat("dark_wood", 1.0, Color(0.4, 0.5, 0.5), 1.6)
	var cols := [Color(0.34, 0.07, 0.06), Color(0.09, 0.16, 0.26), Color(0.12, 0.2, 0.12), Color(0.3, 0.2, 0.07)]
	for i in STALLS.size():
		var s := Node3D.new()
		s.position = Vector3(STALLS[i][0], -0.14, STALLS[i][1])
		s.rotation_degrees.y = 180 if STALLS[i][2] < 0 else 0
		add_child(s)
		w.box(Vector3(-1.1, 0.78, -0.42), Vector3(1.1, 0.83, 0.42), wood, false, s)
		w.box(Vector3(-1.06, 0, -0.38), Vector3(1.06, 0.78, 0.38), w.mat("rough_linen", 0.7, cols[i % 4] * 2.2), true, s)
		for x in [-1.08, 1.04]:
			w.box(Vector3(x, 0, -0.5), Vector3(x + 0.045, 2.15, -0.455), wood, false, s)
			w.box(Vector3(x, 0, 0.5), Vector3(x + 0.045, 2.4, 0.545), wood, false, s)
		for k in 8:
			var cl := w.box(Vector3(-0.15, -0.012, -0.72), Vector3(0.15, 0.012, 0.72), w.flat_mat(cols[i % 4] * 1.5 if k % 2 else Color(0.56, 0.52, 0.44), 0.95), false, s)
			cl.position = Vector3(-1.05 + k * 0.3, 2.3, 0.02)
			cl.rotation.x = -0.24
			w.box(Vector3(-1.2 + k * 0.3, 2.28, 0.7), Vector3(-0.9 + k * 0.3, 2.47, 0.715), w.flat_mat(cols[i % 4] * 1.5 if k % 2 else Color(0.56, 0.52, 0.44), 0.95), false, s)
		# the things around the memory: what people leave behind
		for k in 5:
			var n: String = ["cardboard_box_01", "wooden_crate_01", "plastic_crate_01"][r.randi() % 3]
			if k < 2: w.model(n, Vector3(r.randf_range(-0.8, 0.8), 0, -0.75 - k * 0.1), r.randf() * 360, 0.8, false, s)
		for k in [["alarm_clock_01", -0.8, 1.2], ["round_spectacles", 0.75, 1], ["standing_picture_frame_02", -0.5, 0.8], ["cassette_player", 0.5, 1]].slice(0, 2 + i % 2): w.model(k[0], Vector3(k[1], 0.83, r.randf_range(-0.1, 0.25)), r.randf_range(-40, 40), k[2], false, s)
		var l := OmniLight3D.new()
		l.position = Vector3(0, 1.95, 0.25)
		l.light_color = Color(1, 0.66, 0.34)
		l.light_energy = 1.3
		l.omni_range = 4.2
		l.light_volumetric_fog_energy = 1.5
		s.add_child(l)
		var b := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.045
		sm.height = 0.09
		b.mesh = sm
		b.material_override = _shine(Color(1, 0.66, 0.34), 5)
		b.position = l.position
		s.add_child(b)
		bulbs.append(s.to_global(l.position))
		_jar(s, i)
	_string_lights()
	# the red thread goes on, over the road, to her door
	var th := _shine(Color(0.5, 0.01, 0.01), 0.45)
	var key := [Vector3(-7.9, 0.02, 1.1), Vector3(-5.9, 0.02, 2.9), Vector3(-5.5, -0.125, 3.6), Vector3(0.6, -0.125, 9.8), Vector3(0.9, 0.02, 10.4), Vector3(2.2, 0.02, 13.2), Vector3(0.5, 0.02, 15.7)]
	for i in key.size() - 1:
		w.detail.cable(key[i], key[i + 1], 0.0, 0.008, th)
		w.detail.get_child(w.detail.get_child_count() - 1).reparent(self)
	Optimize._boxes(self, Lit.ready())
	Optimize._repeats(self)
	if Lit.ready(): Optimize._materials(self)
	# people
	mazal = _person("h1", Vector3(-0.35, 0, 17.15), PI)
	w.interact(mazal, Vector3(1.0, 1.9, 1.6), "mazal", null, Vector3(0, 0.95, 0.5))
	moti = _person("h0", Vector3(3.1, -0.14, 8.3), 1.0)
	w.interact(moti, Vector3(0.9, 1.9, 0.9), "moti2", null, Vector3(0, 0.95, 0))
	var br := w.model("plastic_broom", Vector3(3.55, 0.1, 8.1), 40, 1, false, self)
	br.rotation_degrees.z = 8
	g.eran = _person("m16", Vector3(-6.0, 0, 1.2), -1.2)

func _shine(c: Color, e: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = e
	return m

func _person(n: String, p: Vector3, yaw: float) -> Actor:
	var a := Actor.make("res://assets/chars/%s.glb" % n)
	add_child(a)
	a.global_position = p
	a.rotation.y = yaw
	if Lit.ready(): for m in a.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	return a

func _jar(s: Node3D, i: int) -> void:
	var holder := Node3D.new()
	holder.position = Vector3(0.05, 0.83, 0.12)
	s.add_child(holder)
	var n := Node3D.new()
	n.add_to_group("moving")
	holder.add_child(n)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.75, 0.9, 0.9, 0.16)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.04
	glass.metallic_specular = 1.0
	w._lathe(n, [[0.0, 0.0], [0.0, 0.1], [0.03, 0.115], [0.26, 0.115], [0.3, 0.08], [0.32, 0.08]], glass, Vector3.ONE)
	w._lathe(n, [[0.31, 0.0], [0.31, 0.088], [0.35, 0.088], [0.355, 0.0]], w.flat_mat(Color(0.35, 0.28, 0.14), 0.35, 0.9), Vector3.ONE)
	var c: Color = [Color(0.45, 1, 0.8), Color(1, 0.75, 0.4), Color(0.55, 0.75, 1), Color(1, 0.55, 0.6)][i % 4]
	var core := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.075
	sm.height = 0.17
	core.mesh = sm
	var m := ShaderMaterial.new()
	m.shader = load("res://scripts/memory.gdshader")
	m.set_shader_parameter("tint", c)
	m.set_shader_parameter("seed", i * 1.7)
	core.material_override = m
	core.position.y = 0.15
	core.cast_shadow = 0
	n.add_child(core)
	var l := OmniLight3D.new()
	l.light_color = c
	l.light_energy = 0.9
	l.omni_range = 2.0
	l.position.y = 0.2
	n.add_child(l)
	w.interact(holder, Vector3(0.5, 0.6, 0.5), "jar", i, Vector3(0, 0.2, 0))
	jars.append({"node": n, "holder": holder, "pics": [], "taken": false})

func _string_lights() -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var sm := SphereMesh.new()
	sm.radius = 0.035
	sm.height = 0.07
	sm.radial_segments = 8
	sm.rings = 4
	mm.mesh = sm
	var pts: Array[Vector3] = []
	for c in [[Vector3(-26, 4.2, 10.6), Vector3(-19, 4.4, 2.6)], [Vector3(-19, 4.4, 2.6), Vector3(-9, 4.3, 10.8)], [Vector3(2.5, 4.3, 2.6), Vector3(8.5, 4.2, 10.7)], [Vector3(14, 4.4, 2.6), Vector3(17, 4.3, 10.8)], [Vector3(17, 4.3, 10.8), Vector3(23, 4.4, 2.6)]]:
		w.detail.cable(c[0], c[1], 0.7, 0.006)
		var cb := w.detail.get_child(w.detail.get_child_count() - 1)
		cb.reparent(self)
		for i in 17: pts.append(c[0].lerp(c[1], i / 16.0) - Vector3(0, 0.7 * sin(PI * i / 16.0) + 0.05, 0))
	mm.instance_count = pts.size()
	for i in pts.size(): mm.set_instance_transform(i, Transform3D(Basis(), pts[i]))
	var o := MultiMeshInstance3D.new()
	o.multimesh = mm
	o.material_override = _shine(Color(1, 0.72, 0.4), 4)
	o.cast_shadow = 0
	add_child(o)

# ------------------------------------------------------------------ the night
func begin(sd: int) -> void:
	w = g.w
	if not built: build()
	daily = sd == today()
	_deal(sd)
	g.state = "market"
	phase = "talk"
	total = TIME[g.level]
	clock = total
	_guards()
	var i: int = maxi(0, g.net.players.keys().find(g.net.me())) if g.net.online else 0
	g.pl.global_position = Vector3(-7.2 + i * 0.9, 0.05, 1.5)
	g.pl.rotation.y = -2.4
	g.pl.pitch = 0.0
	g.show_hint("הלילה של היום. אותו לילה לכולם" if daily else "פרק שני: שוק הזיכרונות", 5)
	g.create_tween().tween_property(g.black, "color:a", 0.0, 3.0)
	g.pl.frozen = false
	g.eran.look_at_pos = g.pl.cam.global_position
	await g.wait(1.6)
	g.eran.play("shrug")
	await g.say("m_eran1", _mouth(g.eran), "Room")
	await g.wait(0.5)
	if phase == "talk": await g.say("m_eran2", _mouth(g.eran), "Room")

static func today() -> int:
	var d := Time.get_date_dict_from_system()
	return d.year * 10000 + d.month * 100 + d.day

func _mouth(a: Node3D) -> Vector3: return a.global_position + Vector3(0, 1.6, 0)

func _deal(sd: int) -> void:
	var r := RandomNumberGenerator.new()
	r.seed = sd
	var kinds := [0, 1, 2, 3]
	kinds.remove_at(r.randi() % 4)
	var goal := []
	clues.clear()
	for k in kinds:
		var p: Array = PICS[k][r.randi() % 6]
		goal.append(p[0])
		clues.append(p[1])
	right = r.randi() % jars.size()
	var share := [2, 2, 1, 1, 1, 0, 0]
	for i in jars.size():
		if i == right:
			jars[i].pics = goal.duplicate()
			continue
		var n: int = share.pop_front()
		var keep := [0, 1, 2]
		while keep.size() > n: keep.remove_at(r.randi() % keep.size())
		var pics := []
		for j in 3:
			if j in keep: pics.append(goal[j])
			else:
				var o: String = goal[j]
				while o == goal[j]: o = PICS[kinds[j]][r.randi() % 6][0]
				pics.append(o)
		jars[i].pics = pics

func _guards() -> void:
	var y := -0.1
	var paths: Array = [
		[Vector3(-10, y, 6.6), Vector3(-17, y, 6.9), Vector3(-25, y, 6.6), Vector3(-19, y, 6.5)],
		[Vector3(20, y, 6.7), Vector3(13, y, 6.5), Vector3(6, y, 6.8), Vector3(24, y, 6.6)],
		[Vector3(1.5, y, 6.4), Vector3(-7.5, y, 6.8), Vector3(8.5, y, 6.5)],
		[Vector3(-14, 0.05, 1.6), Vector3(4, 0.05, 1.7), Vector3(-24, 0.05, 1.6)]]
	for i in [2, 3, 4][g.level]:
		var gd := Guard.new()
		add_child(gd)
		var p: Array[Vector3] = []
		p.assign(paths[i])
		gd.setup(g, self, i, p)
		guards.append(gd)

## Everybody the guards could see.
func people() -> Array:
	var a := [{"id": g.net.me(), "pos": g.pl.global_position, "torch": g.pl.torch_on, "low": g.pl.eye < 1.3, "safe": _inside(g.pl.global_position) or g.pl.frozen}]
	for id in g.net.bodies:
		var b: Avatar = g.net.bodies[id]
		a.append({"id": id, "pos": b.to, "torch": bool(b.flags & 1), "low": bool(b.flags & 2), "safe": _inside(b.to)})
	return a

func _inside(p: Vector3) -> bool: return p.z > 13.3 and p.x > -2.7 and p.x < 3.3

func lit(p: Vector3) -> bool:
	for l in w.street_lamps: if Vector2(l[0].global_position.x - p.x, l[0].global_position.z - p.z).length() < 4.6: return true
	for b in bulbs: if Vector2(b.x - p.x, b.z - p.z).length() < 2.6: return true
	return false

# ------------------------------------------------------------------ what players do
func label(i: int) -> String: return " · ".join(jars[i].pics)

func take(i: int, id: int) -> void:
	if phase != "hunt" and phase != "home" or jars[i].taken: return
	var me: bool = id == g.net.me()
	if me and mine >= 0: g.event("put", [mine])
	jars[i].taken = true
	g.snd("pickup", jars[i].holder.global_position, 0, 1.3)
	if me: Profile.track(g, "jar")
	var n: Node3D = jars[i].node
	if me:
		mine = i
		n.reparent(g.pl.cam, false)
		n.transform = Transform3D(Basis().scaled(Vector3.ONE * 0.72), Vector3(-0.15, -0.3, -0.5))
		g.pl.carrying = true
	else: n.visible = false
	if i == right:
		phase = "home"
		_line("m_eran6")
		for gd in guards: gd.hear(jars[i].holder.global_position)
	elif me and "תוכי ירוק" in jars[i].pics: _line("m_eran5")

func put(i: int) -> void:
	var j: Dictionary = jars[i]
	j.taken = false
	j.node.visible = true
	j.node.reparent(j.holder, false)
	j.node.transform = Transform3D.IDENTITY
	if mine == i:
		mine = -1
		g.pl.carrying = false
	if i == right and phase == "home": phase = "hunt"

func _line(id: String) -> void:
	await g.wait(0.4)
	g.say(id, _mouth(g.eran), "Room")

func give(i: int) -> void:
	if phase == "done": return
	if i != right:
		put(i)
		g.busy = true
		await g.say("m_gran4", _mouth(mazal), "Room")
		g.busy = false
		var same := 0
		for p in jars[i].pics: same += int(p in jars[right].pics)
		g.show_hint("הצנצנת חזרה לשוק. %s" % ["שום דבר שם לא היה שלו", "רק דבר אחד שם היה שלו", "שני דברים היו נכונים, השלישי לא"][same], 6)
		return
	_finish()

func talk() -> void:
	if g.busy: return
	if phase == "talk":
		g.busy = true
		mazal.play("look")
		await g.say("m_gran1", _mouth(mazal), "Room")
		await g.wait(0.3)
		await g.say("m_eran3", _mouth(g.eran), "Room")
		await g.say("m_gran2", _mouth(mazal), "Room")
		await g.wait(0.3)
		await g.say("m_gran3", _mouth(mazal), "Room")
		g.busy = false
		phase = "hunt"
		g.show_hint("סבתא זוכרת שלושה דברים ממנו.\nלמצוא בשוק את הצנצנת שמתאימה לשלושתם", 8)
	elif mine >= 0: g.event("give", [mine])
	elif phase == "hunt": g.show_hint("״%s״" % clues.pick_random(), 5)

func speak_moti() -> void:
	if g.busy: return
	moti.play("shrug")
	g.busy = true
	await g.say("m_moti1" if not moti_told else "m_moti2", _mouth(moti), "Room")
	if not moti_told:
		moti_told = true
		await g.wait(0.5)
		moti.play("angry", "idle_m")
		await g.say("m_moti2", _mouth(moti), "Room")
		g.achieve("broom2")
	g.busy = false

func caught(id: int) -> void:
	if id != g.net.me() or g.pl.frozen: return
	fell += 1
	g.pl.frozen = true
	if mine >= 0: g.event("put", [mine])
	g.say("m_guard3", g.pl.global_position + Vector3.UP * 1.7, "Room")
	g.snd("sting", g.pl.global_position, 0)
	g.black.color.a = 1
	clock -= 60.0 if g.level > 0 else 0.0
	await g.wait(1.9)
	g.pl.global_position = Vector3(0.8, 0.05, 14.5)
	g.pl.velocity = Vector3.ZERO
	g.pl.rotation.y = 0.0
	g.pl.set_torch(false)
	seeds = maxi(seeds, 3)
	g.create_tween().tween_property(g.black, "color:a", 0.0, 1.5)
	g.show_hint(["חזרתם לחנות. ומה עשיתם בשעה האחרונה?", "שוב בחנות. יש לכם גרעינים בכיס. למה?", "הם כבר מכירים אתכם. אתם אותם, לא."][mini(fell - 1, 2)], 5)
	g.pl.frozen = false

## Q: a handful of sunflower seeds. Guards go and look.
func toss() -> void:
	if g.state != "market" or phase not in ["hunt", "home"] or g.pl.frozen: return
	if seeds <= 0:
		g.show_hint("נגמרו הגרעינים. אכלתם אותם.", 3)
		return
	seeds -= 1
	Profile.track(g, "seeds")
	g.pl.hands.reach = 1.0
	var c: Camera3D = g.pl.cam
	var a := c.global_position
	var q := PhysicsRayQueryParameters3D.create(a, a - c.global_basis.z * 14.0 + Vector3.DOWN * 2.0, 1, [g.pl.get_rid()])
	var h := get_world_3d().direct_space_state.intersect_ray(q)
	var p: Vector3 = h.position if h else a - c.global_basis.z * 12.0
	g.event("noise", [p])

func noise(p: Vector3) -> void:
	for i in 4: get_tree().create_timer(0.45 + i * 0.07).timeout.connect(func(): g.snd("thud%d" % (i % 4), p, 4, 1.9 + i * 0.1))
	await g.wait(0.6)
	for gd in guards: if gd.global_position.distance_to(p) < 17: gd.hear(p)

func alert(i: int) -> void:
	g.snd("sting", guards[i].global_position, 0, 1.25)
	guards[i].mode = "chase"
	guards[i].left = 4.0
	if not warned:
		warned = true
		g.show_hint("ראו אתכם! לרוץ לחנות, או להאיר לו בפנים", 5)

func _finish() -> void:
	phase = "done"
	g.busy = true
	if mine >= 0:
		g.pl.carrying = false
		jars[mine].node.visible = false
		mine = -1
	for gd in guards: gd.visible = false; gd.set_physics_process(false); gd.lamp.visible = false
	g.snd("good", mazal.global_position, 2)
	await g.wait(1.4)
	# for the first time tonight she looks at him
	g.eran.global_position = Vector3(0.9, 0, 15.2)
	g.eran.rotation.y = 0.35
	trail.clear()
	g.eran.look_at_pos = _mouth(mazal)
	mazal.look_at_pos = _mouth(g.eran)
	await g.say("m_gran5", _mouth(mazal), "Room")
	await g.wait(1.5)
	await g.say("m_gran6", _mouth(mazal), "Room")
	await g.wait(0.9)
	g.eran.play("shrug")
	await g.say("m_eran7", _mouth(g.eran), "Room")
	await g.wait(1.6)
	g.ringer.global_position = Vector3(-1.6, 1.1, 16.1)
	g.ringer.play()
	await g.wait(2.6)
	g.ringer.stop()
	g.snd("pickup", g.pl.global_position, -3)
	await g.say("m_end")
	g.black.color.a = 1
	g.snd("sting", g.pl.global_position, 0)
	g.pl.frozen = true
	g.achieve("market")
	Profile.track(g, "chapter")
	Profile.add_xp(g, 80)
	if fell == 0: g.achieve("quiet")
	var secs := int(spent)
	var line := "%d:%02d דקות, %s" % [secs / 60, secs % 60, "אף שומר לא תפס אתכם" if fell == 0 else "נתפסתם %d פעמים" % fell]
	if daily:
		var key := str(today())
		var old: int = g.load_value("daily", key, 0)
		if old == 0 or secs < old: g.save_value("daily", key, secs)
		DisplayServer.clipboard_set("03:33 · הלילה של היום\n%s\nתנצחו אותי?" % line)
		line += "\nהתוצאה הועתקה. אפשר להדביק אותה לחברים"
	g.show_hint("סוף הפרק השני\n" + line, 9999)
	g.state = "over"
	await g.wait(9.0)
	g.to_menu()

func _process(dt: float) -> void:
	if g == null or g.state != "market" or g.paused: return
	if phase in ["hunt", "home"]:
		spent += dt
		if total > 0:
			clock -= dt
			if clock <= 0:
				phase = "done"
				g.state = "over"
				g.pl.frozen = true
				g.create_tween().tween_property(g.black, "color:a", 1.0, 2.0)
				g.show_hint("הבוקר הגיע, והשוק נעלם.\nמחר בלילה הוא יהיה שם שוב.", 9999)
				await g.wait(6.0)
				g.to_menu()
				return
	_follow(dt)
	# how close they are to seeing me
	var worst := 0.0
	var best_d := 1e9
	for gd in guards:
		var dd: float = gd.global_position.distance_to(g.pl.global_position)
		if dd < best_d:
			best_d = dd
			nearest = gd.id
	for gd in guards: if gd.global_position.distance_to(g.pl.global_position) < 16: worst = maxf(worst, 1.0 if gd.mode == "chase" else gd.sus)
	alarm = lerpf(alarm, worst * 0.75, 1.0 - exp(-dt * 5.0))
	# a torch in the eyes
	if g.pl.torch_on and not g.pl.frozen:
		for gd in guards:
			var to: Vector3 = gd.global_position + Vector3.UP * 1.5 - g.pl.cam.global_position
			if to.length() < 7.5 and to.normalized().dot(-g.pl.cam.global_basis.z) > 0.965 and -to.normalized().dot(gd.global_basis.z) > 0.25 and gd.mode != "blind" and gd.immune <= 0:
				gd.glare += dt
				if gd.glare > 0.55:
					gd.glare = 0
					if g.level == 2: g.battery -= 0.25
					g.event("stun", [gd.id])
					Profile.track(g, "stun")
			else: gd.glare = maxf(0, gd.glare - dt)
	if g.net.online and g.master():
		net_t -= dt
		if net_t < 0:
			net_t = 0.1
			var a := []
			for gd in guards: a.append([gd.global_position, gd.rotation.y, gd.mode, gd.sus])
			g.net.send_guards.rpc(a, clock)

var rest := 0.0
## Eran walks where you walked, a few steps behind.
func _follow(dt: float) -> void:
	if phase == "done" or g.eran == null: return
	var lead: Vector3 = g.pl.global_position if g.master() or not g.net.bodies.has(1) else g.net.bodies[1].to
	if trail.is_empty() or trail[-1].distance_to(lead) > 0.35: trail.append(lead)
	if trail.size() > 300: trail.pop_front()
	var e: Node3D = g.eran
	var before := e.global_position
	if lead.distance_to(before) > 9 and trail.size() > 6: e.global_position = trail[-6]
	elif lead.distance_to(before) > 1.9 and not trail.is_empty():
		while trail.size() > 1 and trail[0].distance_to(before) < 0.45: trail.pop_front()
		var d := trail[0] - before
		if d.length() > 0.05:
			e.global_position += d.normalized() * minf(d.length(), dt * clampf((lead.distance_to(before) - 1.2) * 2.2, 0.8, 4.4))
			e.rotation.y = lerp_angle(e.rotation.y, atan2(d.x, d.z), 1.0 - exp(-dt * 7.0))
	else:
		while trail.size() > 3: trail.pop_front()
	e.global_position.y = 0.0 if e.global_position.z < 3.2 or e.global_position.z > 10.2 else -0.14
	e.stride(before.distance_to(e.global_position) / maxf(dt, 0.001))
	if phase == "hunt" and not has_meta("told") and g.pl.global_position.z < 12.6:
		set_meta("told", true)
		await g.say("m_eran4", _mouth(e), "Room")
		g.show_hint("Q לזרוק גרעינים ולהסיח את השומרים  ·  Ctrl להתכופף", 6)

func text() -> String:
	var t := ""
	match phase:
		"talk": t = "ללכת אחרי החוט האדום לחנות של סבתא מזל" if not _inside(g.pl.global_position) else "לדבר עם סבתא מזל"
		"hunt", "home":
			t = "להחזיר את הזיכרון לסבתא, בלי להיתפס" if mine >= 0 else "למצוא בשוק את הזיכרון של ערן"
			t += "\n[font_size=27][color=#e0b070]מה סבתא זוכרת:[/color]"
			for c in clues: t += "\n• " + c
			if mine >= 0: t += "\n[color=#7fffd0]בידיים: %s[/color]" % label(mine)
			t += "\nגרעינים: %d" % seeds
			if total > 0:
				var m := int(lerpf(360, 213, clock / total))
				t += "   ·   %02d:%02d, בשש השוק נעלם" % [m / 60, m % 60]
			t += "[/font_size]"
	return t
