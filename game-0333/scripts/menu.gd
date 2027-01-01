class_name Menu
extends Control
## The front of the game: chapter cards, friends, character, case file and settings.
## Works with a mouse, a keyboard and a controller alike.
var g
var page := "main"
var body: VBoxContainer
var strip: Control
var actor: Actor
const W := 900.0
const GOLD := Color(1.0, 0.72, 0.36)
const INK := Color(0.93, 0.91, 0.87)
const DIM := Color(0.68, 0.66, 0.62)

func setup(game) -> void:
	g = game
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var shade := TextureRect.new()
	var gr := Gradient.new()
	gr.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	gr.colors = PackedColorArray([Color(0.01, 0.01, 0.015, 0.0), Color(0.01, 0.01, 0.015, 0.55), Color(0.01, 0.01, 0.015, 0.94)])
	var gt := GradientTexture2D.new()
	gt.gradient = gr
	shade.texture = gt
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var side := Control.new()
	side.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(side)
	side.anchor_left = 1.0
	side.anchor_right = 1.0
	side.anchor_bottom = 1.0
	side.offset_left = -W - 70
	side.offset_right = -70
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	side.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	scroll.offset_top = 34
	scroll.offset_bottom = -34
	body = VBoxContainer.new()
	body.custom_minimum_size.x = W - 20
	body.add_theme_constant_override("separation", 9)
	body.layout_direction = LAYOUT_DIRECTION_RTL
	scroll.add_child(body)
	strip = Control.new()
	strip.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(strip)
	strip.set_anchors_and_offsets_preset(PRESET_FULL_RECT)

# ------------------------------------------------------------------ pieces
func box(bg: Color, edge := Color(1, 1, 1, 0.08), width := 1, pad := 14) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(10)
	s.set_content_margin_all(pad)
	return s

func label(t: String, size := 30, c := INK, parent: Node = null) -> Label:
	var l := Label.new()
	l.text = t
	l.text_direction = TEXT_DIRECTION_RTL
	l.layout_direction = LAYOUT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT      # mirrored: this is the right-hand side
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = MOUSE_FILTER_IGNORE
	(parent if parent else body).add_child(l)
	return l

func dress(b: Button, accent := false) -> void:
	var base := Color(0.2, 0.11, 0.05, 0.9) if accent else Color(0.1, 0.095, 0.09, 0.82)
	b.add_theme_stylebox_override("normal", box(base, Color(GOLD, 0.5) if accent else Color(1, 1, 1, 0.08), 2 if accent else 1))
	b.add_theme_stylebox_override("hover", box(base.lightened(0.08), GOLD, 2))
	b.add_theme_stylebox_override("pressed", box(base.lightened(0.16), GOLD, 3))
	b.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, GOLD, 3))
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", GOLD)
	b.add_theme_color_override("font_focus_color", GOLD)
	b.mouse_entered.connect(func(): if b.focus_mode != FOCUS_NONE: b.grab_focus())
	b.focus_entered.connect(func(): if g.state != "": g.snd("dial", g.pl.cam.global_position, -24, 1.6))

func button(t: String, f: Callable, size := 36, accent := false, parent: Node = null) -> Button:
	var b := Button.new()
	b.text = t
	b.text_direction = TEXT_DIRECTION_RTL
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size.y = size * 2.0
	dress(b, accent)
	b.pressed.connect(f)
	(parent if parent else body).add_child(b)
	return b

func row(parent: Node = null) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	(parent if parent else body).add_child(h)
	return h

## A big card: picture, title and one line about it.
func card(pic: String, title: String, line: String, f: Callable, tag := "", wide := true, parent: Node = null) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(W - 20, 132) if wide else Vector2((W - 44) / 2.0, 214)
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	b.clip_contents = true
	dress(b)
	b.pressed.connect(f)
	(parent if parent else body).add_child(b)
	var inner: BoxContainer = HBoxContainer.new() if wide else VBoxContainer.new()
	inner.mouse_filter = MOUSE_FILTER_IGNORE
	inner.add_theme_constant_override("separation", 18 if wide else 4)
	b.add_child(inner)
	inner.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for s in [["offset_left", 8], ["offset_top", 8], ["offset_right", -8], ["offset_bottom", -8]]: inner.set(s[0], s[1])
	var t := TextureRect.new()
	t.texture = load("res://assets/menu/%s.jpg" % pic)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.custom_minimum_size = Vector2(270, 116) if wide else Vector2(0, 104)
	t.mouse_filter = MOUSE_FILTER_IGNORE
	inner.add_child(t)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = SIZE_EXPAND_FILL
	v.size_flags_vertical = SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_theme_constant_override("separation", 2)
	inner.add_child(v)
	label(title, 34 if wide else 30, INK, v)
	label(line, 22 if wide else 20, DIM, v)
	if tag != "": label(tag, 20, GOLD, v)
	return b

func heading(t: String, back := "main") -> void:
	label(t, 52, INK)
	if back != "": g.btn.back = button("חזרה", func(): show_page(back), 28)

func choice(title: String, names: Array, now: int, f: Callable) -> void:
	label(title, 24, DIM)
	var h := row()
	for i in names.size():
		var b := button(names[i], f.bind(i), 27, i == now, h)
		b.size_flags_horizontal = SIZE_EXPAND_FILL

func slider(title: String, lo: float, hi: float, step: float, now: float, fmt: Callable, f: Callable) -> void:
	var l := label("%s: %s" % [title, fmt.call(now)], 26, DIM)
	var s := HSlider.new()
	s.min_value = lo
	s.max_value = hi
	s.step = step
	s.value = now
	s.custom_minimum_size.y = 36
	s.layout_direction = LAYOUT_DIRECTION_RTL
	s.value_changed.connect(func(v):
		l.text = "%s: %s" % [title, fmt.call(v)]
		f.call(v))
	body.add_child(s)

# ------------------------------------------------------------------ pages
func show_page(p: String) -> void:
	var same := p == page
	page = p
	g.page = p
	var keep := -1
	var owner_ := get_viewport().gui_get_focus_owner()
	var list := body.find_children("*", "Button", true, false)
	if same and owner_ in list: keep = list.find(owner_)
	g.btn.clear()
	for c in body.get_children():
		body.remove_child(c)
		c.queue_free()
	for c in strip.get_children(): c.queue_free()
	_dummy(p == "look")
	call("_page_" + p)
	var bs := body.find_children("*", "Button", true, false)
	if not bs.is_empty() and visible: (bs[clampi(keep, 0, bs.size() - 1)] if keep >= 0 else bs[0]).grab_focus.call_deferred()
	if g.state in ["menu", "over", ""]: _profile_strip()

func _unhandled_input(e: InputEvent) -> void:
	if visible and e.is_action_pressed("ui_cancel") and page != "main":
		show_page("main")
		get_viewport().set_input_as_handled()

func _profile_strip() -> void:
	var points := Profile.xp(g)
	var r := Profile.rank(points)
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(Color(0.06, 0.055, 0.05, 0.85)))
	p.position = Vector2(48, 64)
	p.custom_minimum_size.x = 440
	strip.add_child(p)
	var v := VBoxContainer.new()
	v.layout_direction = LAYOUT_DIRECTION_RTL
	p.add_child(v)
	label(g.net.my_name if g.net.my_name != "" else Profile.LOOKS[Profile.look(g)][1], 32, INK, v)
	label(Profile.RANKS[r], 24, GOLD, v)
	if r < Profile.RANKS.size() - 1:
		var bar := ProgressBar.new()
		bar.min_value = Profile.NEED[r]
		bar.max_value = Profile.NEED[r + 1]
		bar.value = points
		bar.show_percentage = false
		bar.custom_minimum_size.y = 12
		bar.fill_mode = ProgressBar.FILL_END_TO_BEGIN
		bar.add_theme_stylebox_override("background", box(Color(1, 1, 1, 0.1), Color.TRANSPARENT, 0, 0))
		bar.add_theme_stylebox_override("fill", box(GOLD, Color.TRANSPARENT, 0, 0))
		v.add_child(bar)
		label("עוד %d לדרגה הבאה" % (Profile.NEED[r + 1] - points), 20, DIM, v)
	var t := Label.new()
	t.text = "03:33"
	t.add_theme_font_size_override("font_size", 190)
	t.add_theme_color_override("font_color", Color(0.86, 0.2, 0.14))
	t.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	t.add_theme_constant_override("outline_size", 16)
	t.anchor_top = 1.0
	t.anchor_bottom = 1.0
	strip.add_child(t)
	t.offset_left = 48
	t.offset_top = -290

func _page_main() -> void:
	var playing: bool = not g.state in ["menu", "over", ""]
	if playing:
		label("הפסקה", 60)
		g.btn.go = button("להמשיך לשחק", func(): g._pause(false), 44, true)
		g.btn.opt = button("הגדרות", func(): show_page("opt"), 32)
		button("לתפריט הראשי", func(): g.to_menu(), 32)
		return
	var at: String = g.load_value("story", "state", "")
	if at != "": g.btn.more = button("להמשיך מאיפה שעצרתם", func(): g._resume(at), 40, true)
	g.btn.go = card("ch1", "פרק 1: הדירה", "ארבע ספרות, טלפון, וצלחת אחת יותר מדי", func(): g.event("begin", ["story", g.level]), "הושלם" if g.load_value("feats", "end", false) else "")
	g.btn.market = card("ch2", "פרק 2: שוק הזיכרונות", "שלושה רמזים, שמונה צנצנות, ושומרים בלי פנים", func(): g.event("begin", ["market", g.level, randi() % 90000 + 2]), "הושלם" if g.load_value("feats", "market", false) else "")
	var best: int = g.load_value("defend", "best", 0)
	g.btn.defend = card("ch3", "פרק 3: באים לקחת אותו", "גלים, פלאש, שדרוגים ובוס", func(): g.event("begin", ["defend", g.level]), "שיא: גל %d" % best if best > 0 else "")
	var h := row()
	var day: int = g.load_value("daily", str(Market.today()), 0)
	g.btn.daily = card("daily", "הלילה של היום", "אותו לילה לכולם", func(): g.event("begin", ["market", 1, Market.today()]), "השיא שלכם: %d:%02d" % [day / 60, day % 60] if day > 0 else "עוד לא שיחקתם היום", false, h)
	var rb: int = g.load_value("rounds", "best", 0)
	g.btn.rounds = card("rounds", "מה נמחק?", "משחק זיכרון מהיר", func(): g.event("begin", ["rounds", g.level]), "שיא: %d מתוך 5" % rb if rb > 0 else "", false, h)
	var tasks := Profile.today(g)
	var done := tasks.filter(func(t): return t.have >= t.need).size()
	var h2 := row()
	for d in [["net", "עם חברים"], ["look", "דמות"], ["file", "התיק %d/3" % done], ["opt", "הגדרות"]]:
		var b := button(d[1], show_page.bind(d[0]), 30, d[0] == "net", h2)
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		g.btn[d[0]] = b
	choice("רמת קושי: " + g.LEVEL_TEXT[g.level], g.LEVELS, g.level, func(i):
		g.level = i
		g._save_settings()
		show_page("main"))
	button("לצאת", func(): get_tree().quit(), 22)

func _page_opt() -> void:
	heading("הגדרות")
	choice("גרפיקה", ["קלה", "בינונית", "מלאה"], g.quality, func(i):
		g._quality(i)
		show_page("opt"))
	choice("קצב יעד (פריימים בשנייה)", ["30", "60", "90", "120", "144"], [30, 60, 90, 120, 144].find(g.target_fps), func(i):
		g.target_fps = [30, 60, 90, 120, 144][i]
		g._save_settings()
		show_page("opt"))
	label("כשהפריימים יורדים, המשחק מקטין לרגע את הרזולוציה, ומחזיר אותה כשאפשר", 20, DIM)
	slider("עוצמת קול", 0, 100, 5, db_to_linear(AudioServer.get_bus_volume_db(0)) * 100, func(v): return "%d%%" % v, func(v):
		AudioServer.set_bus_volume_db(0, linear_to_db(maxf(0.001, v / 100.0)))
		g._save_settings())
	slider("רגישות עכבר", 8, 45, 1, g.pl.sens * 10000, func(v): return "%d" % v, func(v):
		g.pl.sens = v / 10000.0
		g._save_settings())
	choice("להציג FPS", ["כן", "לא"], 0 if g.fps_on else 1, func(i):
		g.fps_on = i == 0
		g._save_settings()
		show_page("opt"))
	g.btn.bench = button("בדיקת ביצועים (20 שניות)", func():
		var b := Bench.new()
		b.g = g
		g.add_child(b)
		b.run(), 30, true)
	label("WASD תנועה · עכבר מבט ושימוש · F פנס · Shift ריצה · Ctrl להתכופף · רווח קפיצה", 21, DIM)
	label("קליק ימני פלאש · Q גרעינים · V לדבר עם חברים · 1–4 תנועות ידיים · Esc הפסקה", 21, DIM)
	label("שלט: מקלות תנועה ומבט · A שימוש · X פנס · RB פלאש או זריקה · Start הפסקה · B חזרה בתפריט", 21, DIM)

func _page_file() -> void:
	heading("התיק")
	label("המשימות של היום", 30, GOLD)
	for t in Profile.today(g):
		var done: bool = t.have >= t.need
		label("%s  %s" % ["✓" if done else "○", t.text], 28, Color(0.6, 1, 0.8) if done else INK)
		label("%d מתוך %d  ·  שווה %d" % [t.have, t.need, t.reward], 21, DIM)
	label("הישגים  %d מתוך %d" % [g._feat_count(), g.FEATS.size()], 30, GOLD)
	for f in g.FEATS:
		var has: bool = g.load_value("feats", f, false)
		label(("✓  " + g.FEATS[f]) if has else "○  ???", 25, Color(0.6, 1, 0.8) if has else Color(0.45, 0.45, 0.45))

func _page_look() -> void:
	heading("הדמות שלכם")
	label("כך החברים רואים אתכם, ואלה הידיים שלכם", 24, DIM)
	var r := Profile.rank(Profile.xp(g))
	var now := Profile.look(g)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	body.add_child(grid)
	for i in Profile.LOOKS.size():
		var l: Array = Profile.LOOKS[i]
		var open: bool = r >= l[2]
		var b := button(l[1] if open else "🔒 " + Profile.RANKS[l[2]], func():
			g.save_value("profile", "look", i)
			g.pl.wear(Profile.LOOKS[i][0])
			show_page("look"), 30 if open else 20, i == now, grid)
		b.custom_minimum_size = Vector2((W - 60) / 4.0, 90)
		b.disabled = not open

## The chosen character stands in the street in front of the menu camera.
func _dummy(on: bool) -> void:
	if actor:
		actor.queue_free()
		actor = null
	if not on or g.menu_cam == null or not g.menu_cam.current: return
	actor = Actor.make("res://assets/chars/%s.glb" % Profile.LOOKS[Profile.look(g)][0])
	g.add_child(actor)
	if Lit.ready(): for m in actor.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	var c: Camera3D = g.menu_cam
	var f := -c.global_basis.z
	f.y = 0
	var p := c.global_position + f.normalized() * 2.7 - c.global_basis.x * 0.9
	actor.global_position = Vector3(p.x, 0.0 if p.z > 10.2 or p.z < 3.2 else -0.14, p.z)
	var to := c.global_position - actor.global_position
	actor.rotation.y = atan2(to.x, to.z)
	actor.play("wave_m")
	var key := OmniLight3D.new()
	key.light_color = Color(1, 0.82, 0.62)
	key.light_energy = 1.6
	key.omni_range = 4
	key.position = Vector3(0.7, 2.1, 1.2)
	actor.add_child(key)

func _page_net() -> void:
	var net: Net = g.net
	if not net.online:
		heading("לשחק עם חברים")
		label("עד ארבעה, עם שיחה קולית שנחלשת כשמתרחקים. אחד פותח חדר ושולח קוד", 26, DIM)
		var nm := _field("השם שלכם", net.my_name, 14, 34)
		nm.text_changed.connect(func(t): net.my_name = t)
		g.btn.host = button("לפתוח חדר", func():
			if net.my_name == "": net.my_name = Profile.LOOKS[Profile.look(g)][1]
			g._save_settings()
			net.host(), 40, true)
		label("או להצטרף עם קוד שקיבלתם:", 28)
		var c := _field("ABCD-EFGH", "", 24, 44)
		g.btn.code = c
		g.btn.join = button("להצטרף", func():
			if net.my_name == "": net.my_name = Profile.LOOKS[Profile.look(g)][1]
			g._save_settings()
			net.join(c.text), 38)
		if net.status != "": label(net.status, 26, GOLD)
	else:
		label("החדר", 52)
		label(net.status, 26, GOLD)
		if net.me() == 1:
			if net.code != "":
				label("קוד לחברים: %s" % net.code, 54, Color(0.6, 1, 0.8))
				button("להעתיק את הקוד", func(): DisplayServer.clipboard_set(net.code), 26)
			if net.home_code != "": label("קוד למי שבאותו בית: %s" % net.home_code, 28, DIM)
		for id in net.players: label("●  " + net.players[id].name + ("  (אתם)" if id == net.me() else ""), 32)
		if net.me() == 1:
			label("במה משחקים?", 28, GOLD)
			var h := row()
			g.btn.start = card("ch1", "פרק 1", "הדירה", func(): net.send("begin", ["story", g.level]), "", false, h)
			g.btn.start3 = card("ch2", "פרק 2", "שוק הזיכרונות", func(): net.send("begin", ["market", g.level, randi() % 90000 + 2]), "", false, h)
			var h2 := row()
			g.btn.start5 = card("ch3", "פרק 3", "באים לקחת אותו", func(): net.send("begin", ["defend", g.level]), "", false, h2)
			g.btn.start2 = card("rounds", "מה נמחק?", "זיכרון, ביחד", func(): net.send("begin", ["rounds", g.level]), "", false, h2)
			if net.players.size() > 1: g.btn.start4 = button("הטלפון החם", func(): net.send("begin", ["hot", g.level]), 34, true)
		else: label("ממתינים שהמארח יבחר", 28, DIM)
		button("לצאת מהחדר", func():
			net.leave()
			net.status = ""
			show_page("main"), 28)

func _field(hint: String, text: String, n: int, size: int) -> LineEdit:
	var c := LineEdit.new()
	c.placeholder_text = hint
	c.text = text
	c.max_length = n
	c.alignment = HORIZONTAL_ALIGNMENT_CENTER
	c.add_theme_font_size_override("font_size", size)
	c.add_theme_stylebox_override("normal", box(Color(0.05, 0.05, 0.05, 0.9)))
	c.add_theme_stylebox_override("focus", box(Color.TRANSPARENT, GOLD, 3))
	body.add_child(c)
	return c
