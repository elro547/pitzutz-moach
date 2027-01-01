class_name Words
extends Control
## Eran's notebook: sixteen words, four groups of four. The "mekasher" of Pitzutz Moach.
signal solved
const SETS := [
	[["הסירים של סבתא", ["קוסקוס", "מרק", "קציצות", "שניצל"]], ["מוטי מתלונן על", ["רעש", "חניה", "ועד בית", "מטאטא"]], ["יש ברחוב הזית", ["פנס", "ספסל", "ניאון", "ברז כיבוי"]], ["נעלם מהבית", ["צלחת", "תמונה", "חתול", "שם"]]],
]
var g
var tiles: Array[Button] = []
var pick: Array[String] = []
var groups: Array = []
var done := 0
var tries := 4
var info: Label
var rows: VBoxContainer
var grid: GridContainer

func setup(game) -> void:
	g = game
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	visible = false
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.028, 0.024, 0.93)
	add_child(bg)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var v := VBoxContainer.new()
	v.custom_minimum_size = Vector2(1120, 860)
	v.add_theme_constant_override("separation", 14)
	var mid := CenterContainer.new()
	add_child(mid)
	mid.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mid.add_child(v)
	info = Label.new()
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.text_direction = TEXT_DIRECTION_RTL
	info.add_theme_font_size_override("font_size", 36)
	v.add_child(info)
	rows = VBoxContainer.new()
	rows.add_theme_constant_override("separation", 10)
	v.add_child(rows)
	grid = GridContainer.new()
	grid.columns = 4
	grid.layout_direction = LAYOUT_DIRECTION_RTL
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	v.add_child(grid)
	var b := HBoxContainer.new()
	b.alignment = BoxContainer.ALIGNMENT_CENTER
	b.add_theme_constant_override("separation", 40)
	v.add_child(b)
	for d in [["לסגור", func(): close()], ["בדיקה", func(): check()]]:
		var x := Button.new()
		x.text = d[0]
		x.custom_minimum_size = Vector2(260, 74)
		x.add_theme_font_size_override("font_size", 38)
		x.pressed.connect(d[1])
		b.add_child(x)

func open() -> void:
	visible = true
	g.pl.frozen = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if groups.is_empty(): start()

func close() -> void:
	visible = false
	g.pl.frozen = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func start() -> void:
	groups = SETS[randi() % SETS.size()].duplicate(true)
	done = 0
	tries = 4
	pick.clear()
	for c in rows.get_children(): c.queue_free()
	_deal()
	if g.level == 0: _reveal(groups[2])     # calm: one group is given
	_info("ערן כתב מילים במחברת. לחבר ארבע ששייכות יחד")

func _box(c: Color, edge := Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.border_color = edge
	s.set_border_width_all(3)
	s.set_corner_radius_all(6)
	return s

func _deal() -> void:
	for t in tiles: t.queue_free()
	tiles.clear()
	var all: Array[String] = []
	for q in groups: if q.size() < 3: for x in q[1]: all.append(x)
	all.shuffle()
	for x in all:
		var t := Button.new()
		t.text = x
		t.custom_minimum_size = Vector2(271, 92)
		t.add_theme_font_size_override("font_size", 38)
		for st in ["normal", "hover", "pressed", "focus"]: t.add_theme_stylebox_override(st, _box(Color(0.16, 0.145, 0.12) if st != "hover" else Color(0.22, 0.2, 0.165)))
		t.pressed.connect(_tap.bind(t))
		grid.add_child(t)
		tiles.append(t)

func _tap(t: Button) -> void:
	if t.text in pick: pick.erase(t.text)
	elif pick.size() < 4: pick.append(t.text)
	for k in tiles: k.add_theme_stylebox_override("normal", _box(Color(0.42, 0.27, 0.1), Color(0.95, 0.72, 0.38)) if k.text in pick else _box(Color(0.16, 0.145, 0.12)))
	g.snd("dial", g.pl.global_position + Vector3.UP, -10)

func _info(t: String) -> void: info.text = t + "\n" + "ניסיונות: %d" % tries

func check() -> void:
	if pick.size() != 4:
		_info("צריך לבחור ארבע מילים")
		return
	var best := 0
	for q in groups:
		if q.size() > 2: continue
		var n := 0
		for x in pick: n += int(x in q[1])
		best = maxi(best, n)
		if n == 4:
			_reveal(q)
			return
	tries -= 1
	g.snd("wrong", g.pl.global_position + Vector3.UP, -4)
	_info("כמעט! שלוש מתוך ארבע" if best == 3 else "לא. לנסות צירוף אחר")
	if tries <= 0:
		start()
		_info("המחברת נסגרה. מתחילים מחדש")

func _reveal(q: Array) -> void:
	q.append(true)
	done += 1
	pick.clear()
	var l := Label.new()
	l.text = "%s:  %s" % [q[0], "  ·  ".join(q[1])]
	l.text_direction = TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 32)
	l.add_theme_stylebox_override("normal", _box([Color(0.16, 0.3, 0.26), Color(0.32, 0.2, 0.1), Color(0.14, 0.2, 0.34), Color(0.3, 0.12, 0.13)][done - 1]))
	l.custom_minimum_size.y = 62
	rows.add_child(l)
	g.snd("unlock", g.pl.global_position + Vector3.UP, -6, 1.0 + done * 0.1)
	_deal()
	_info("עוד %d" % (4 - done))
	if done == 4:
		await g.wait(1.0)
		if visible: close()
		solved.emit()
