extends Node
## The first chapter: what happens, when, and what it sounds like.

const CODE := "2711"
const SUBS := {
	"call1": ["קול בטלפון", "הלו? מי הדליק אצלכם את האור? רגע... כמה אתם שם?"],
	"call2": ["קול בטלפון", "לא, לא. תספרו שוב. גם את הכיסאות."],
	"call3": ["קול בטלפון", "מה שנמחק, רואים רק בחושך. תכבו הכול, ותסתכלו על הקירות."],
	"gran1": ["סבתא מזל", "ערן? הוא כבר ישן. מחר יש לו בית ספר."],
	"you1": ["אתם", "סבתא, ערן בן עשרים ושלוש."],
	"gran2": ["סבתא מזל", "איזה עשרים ושלוש? מה עובר עליכם? הוא בן שבע."],
	"gran3": ["סבתא מזל", "רק תבדקו שהוא אכל. הצלחת שלו על השולחן."],
	"moti1": ["השכן מלמטה", "מה זה פה, אולימפיאדה?!"],
	"moti2": ["השכן מלמטה", "הלו! יש פה אנשים שקמים בחמש!"],
	"moti3": ["השכן מלמטה", "אני דופק עם המטאטא! שומעים? זה המטאטא!"],
	"moti4": ["השכן מלמטה", "נשבר לי המטאטא. מרוצים?"],
	"moti5": ["השכן מלמטה", "יפה. יפה מאוד. תשברו, תשברו. זה גם ככה לא שלכם."],
	"door1": ["מוטי", "מי זה? השעה שלוש!"],
	"door2": ["מוטי", "ערן? הילד של מזל? הוא בן שבע. מה הוא צריך מכם בשלוש בלילה?"],
	"door3": ["מוטי", "רגע. יש לכם במקרה מטאטא?"],
	"tape1": ["ערן", "אוקיי. זה מקליט? יופי. אז, היי. אני ערן."],
	"tape2": ["ערן", "אני בן עשרים ושלוש. אני אומר את זה, כי מהבוקר כולם מדברים אליי כאילו אני בן שבע. סבתא חתכה לי את השניצל."],
	"tape3": ["ערן", "זה מתחיל מהסוף. קודם שוכחים מה עשית אתמול. אחר כך את השנה האחרונה. בסוף נשאר רק ילד. ואז גם הוא לא."],
	"tape4": ["ערן", "אם הגעתם לפה, אתם עוד זוכרים אותי. אז תצאו. עכשיו. ואל תעצרו אצל מוטי, הוא יחזיק אתכם שעה."],
	"end1": ["קול בטלפון", "יצאתם? יופי. כמה יצאתם?"],
	"end2": ["קול בטלפון", "מוזר. כי אני רואה אחד יותר."],
	"eran1": ["ערן", "סוף סוף. אני עומד פה כבר שעה."],
	"eran2": ["ערן", "תגידו... אתם רואים אותי, נכון?"],
	"eran3y": ["ערן", "טוב. אז אל תמצמצו."],
	"eran3n": ["ערן", "לא מצחיק."],
}
const INTRO := ["מספר לא שמור, 02:58", "זה ערן. דירה 5, רחוב הזית.", "אם אתם עוד יודעים מי אני, תבואו לפני 03:33."]
## What you notice: in the light, and with the lights out.
const LOOK := {
	"photo": ["סבתא מזל וערן, כיתה ב׳. ככה כולם זוכרים אותו.", "מאחורי הילד עומד מישהו גבוה. אותה צלקת על הגבה."],
	"heights": ["סימני גובה. ערן בן 4, בן 6, בן 7. ואז זה נפסק.", "זה לא נפסק. 9, 12, 15, 18. האחרון: ערן, בן 23."],
	"calendar": ["27 בנובמבר. יום הולדת 7 לערן.", "ה-7 מחוק. מתחתיו כתוב 23."],
	"note": ["״ערן, השארתי לך שניצל במקרר. חתכתי לך כבר. סבתא.״", ""],
	"frame": ["הים בלילה. סביב המסגרת הקיר בהיר יותר. הייתה פה תמונה גדולה יותר.", ""],
	"boxes": ["ארגזים. אתמול זה עוד היה חדר של מישהו.", ""],
	"bed": ["מיטה של מבוגר. מישהו הציע אותה בסדין של ילדים.", ""],
	"bench": ["חוט אדום. מישהי ישבה פה וסרגה, עד שהחוט נגמר.", ""],
	"poster1": ["״נמצא: חצי מטאטא. קומה ראשונה. מוטי.״", ""],
	"poster2": ["״דרוש מישהו שזוכר איפה החניתי.״", ""],
	"poster3": ["״אבד חתול אפור. עונה לשם שלוש. היו לנו ארבעה.״", ""],
	"fridge": ["שניצל, חתוך לקוביות קטנות. כמו לילד בן שבע.", ""],
}
const PROMPT := {"phone": "לענות", "tape": "להפעיל", "payphone": "לענות", "switch": "אור", "look": "להסתכל", "part": "לפתוח", "fridge": "לפתוח", "lamp": "לדחוף", "door": "דלת"}

var w: World
var pl: Player
var ui: CanvasLayer
var sub: RichTextLabel
var hint: Label
var dot: Panel
var prompt: Label
var black: ColorRect
var pad: Control
var pad_labels: Array[Label] = []
var typed := ""
var menu: Control
var title: Label
var state := "menu"
var dark := 0.0
var seen := {}
var ringer: AudioStreamPlayer3D
var payring: AudioStreamPlayer3D
var voice: AudioStreamPlayer
var voice3d: AudioStreamPlayer3D
var rain: AudioStreamPlayer
var music: AudioStreamPlayer
var busy := false
var noise := 0
var moti_wait := 0.0
var ghost: Node3D
var ghost_done := false
var clock_t := 3 * 3600 + 21 * 60.0
var hint_t := 0.0
var paused := false
var quality := 2
var flick := 0.0
var level := 1          # 0 calm, 1 normal, 2 brave
var eran: Actor
var gran := 0
var choice := ""
var choosing := false
var looked := {}
var goal: RichTextLabel
const MARK_ROOM := {"mark1": "living", "mark2": "kitchen", "calendar": "kitchen", "mark3": "hall", "hands": "hall", "heights": "hall", "photo": "hall", "mark4": "store"}
const ROOM_NAME := {"living": "בסלון", "kitchen": "במטבח", "hall": "במסדרון", "bedroom": "בחדר", "store": "במחסן"}

func _ready() -> void:
	_buses()
	w = World.new()
	add_child(w)
	pl = Player.new()
	add_child(pl)
	if Lit.ready():
		for m in pl.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	pl.global_position = Vector3(-3.0, World.F + 0.02, -4.2)
	pl.rotation.y = 0.35
	pl.used.connect(_used)
	pl.step.connect(_step)
	pl.torch_toggled.connect(func(_on): snd("switch", pl.global_position + Vector3.UP, -14, 1.5))
	pl.set_torch(false)
	for p in get_tree().get_nodes_in_group("prop"): p.body_entered.connect(_bump.bind(p))
	_ambience()
	_ui()
	if "--auto" in OS.get_cmdline_user_args(): add_child(load("res://scripts/autoplay.gd").new())

# ------------------------------------------------------------------ sound
func _buses() -> void:
	if AudioServer.bus_count > 1: return   # playing again
	for b in [["Out", "Master"], ["Room", "Master"], ["Voice", "Master"], ["Phone", "Voice"], ["Floor", "Voice"]]:
		AudioServer.add_bus()
		var i := AudioServer.bus_count - 1
		AudioServer.set_bus_name(i, b[0])
		AudioServer.set_bus_send(i, b[1])
	var lp := AudioEffectLowPassFilter.new()
	lp.cutoff_hz = 900
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Out"), lp)
	var rv := AudioEffectReverb.new()
	rv.room_size = 0.35
	rv.damping = 0.6
	rv.wet = 0.12
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Room"), rv)
	var ph := AudioServer.get_bus_index("Phone")
	var hp := AudioEffectHighPassFilter.new()
	hp.cutoff_hz = 420
	var l2 := AudioEffectLowPassFilter.new()
	l2.cutoff_hz = 3100
	var ds := AudioEffectDistortion.new()
	ds.mode = AudioEffectDistortion.MODE_OVERDRIVE
	ds.drive = 0.12
	ds.post_gain = -2
	for fx in [hp, l2, ds]: AudioServer.add_bus_effect(ph, fx)
	var fl := AudioEffectLowPassFilter.new()
	fl.cutoff_hz = 1250
	var r2 := AudioEffectReverb.new()
	r2.room_size = 0.5
	r2.wet = 0.22
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Floor"), fl)
	AudioServer.add_bus_effect(AudioServer.get_bus_index("Floor"), r2)

func stream(n: String, loop := false) -> AudioStream:
	var s = load("res://assets/audio/%s.wav" % n)
	if loop and s is AudioStreamWAV:
		s = s.duplicate()
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = int(s.get_length() * s.mix_rate)
	return s

func snd(n: String, at: Vector3, db := 0.0, pitch := 1.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = stream(n)
	p.volume_db = db
	p.pitch_scale = pitch
	p.bus = "Room"
	p.unit_size = 5
	add_child(p)
	p.global_position = at
	p.finished.connect(p.queue_free)
	p.play()
	return p

func _loop3(n: String, at: Vector3, db: float, unit := 3.0) -> AudioStreamPlayer3D:
	var p := AudioStreamPlayer3D.new()
	p.stream = stream(n, true)
	p.volume_db = db
	p.unit_size = unit
	p.bus = "Room"
	add_child(p)
	p.global_position = at
	return p

func _ambience() -> void:
	rain = AudioStreamPlayer.new()
	rain.stream = stream("rain", true)
	rain.bus = "Out"
	rain.volume_db = -10
	add_child(rain)
	rain.play()
	music = AudioStreamPlayer.new()
	music.stream = stream("music", true)
	music.volume_db = -13
	add_child(music)
	music.play()
	_loop3("tick", Vector3(-0.42, World.F + 1.7, -4.55), -8, 2.0).play()
	_loop3("hum", Vector3(1.5, World.F + 2.4, -2.6), -22).play()
	_loop3("gutter", Vector3(7.5, 0.5, -3), -8, 4).play()
	ringer = _loop3("ring", w.phone.global_position, -2, 6)
	payring = _loop3("ring", w.payphone.global_position, 2, 9)
	voice = AudioStreamPlayer.new()
	voice.bus = "Phone"
	add_child(voice)
	voice3d = AudioStreamPlayer3D.new()
	voice3d.bus = "Floor"
	voice3d.unit_size = 9
	add_child(voice3d)

func say(id: String, from = null, bus := "Phone") -> void:
	var s: AudioStream = null
	var path := "res://assets/voice/%s.wav" % id
	if ResourceLoader.exists(path): s = load(path)
	sub.text = "[center][font_size=34][color=#e0b070]%s[/color][/font_size]\n%s[/center]" % [SUBS[id][0], SUBS[id][1]]
	sub.modulate.a = 1
	sub.visible = true
	var secs := maxf(1.6, SUBS[id][1].length() * 0.065)
	if s:
		secs = s.get_length()
		if from == null:
			voice.bus = bus
			voice.stream = s
			voice.play()
		else:
			voice3d.bus = bus
			voice3d.stream = s
			voice3d.global_position = from
			voice3d.play()
	await wait(secs + 0.35)
	if sub.text.contains(SUBS[id][1]):
		sub.text = ""
		sub.visible = false

func wait(s: float) -> void:
	await get_tree().create_timer(s, false).timeout

# ------------------------------------------------------------------ screen
func _ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var th := Theme.new()
	var f := FontVariation.new()
	f.base_font = load("res://assets/fonts/rubik-hebrew-500-normal.woff2" if ResourceLoader.exists("res://assets/fonts/rubik-hebrew-500-normal.woff2") else "res://assets/fonts/rubik-hebrew-400-normal.woff2")
	f.base_font.fallbacks = [load("res://assets/fonts/rubik-latin-400-normal.woff2")]
	th.default_font = f
	th.default_font_size = 30
	var root := Control.new()
	root.theme = th
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(root)
	var grain := ColorRect.new()
	grain.set_anchors_preset(Control.PRESET_FULL_RECT)
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var gm := ShaderMaterial.new()
	gm.shader = load("res://scripts/lens.gdshader")
	grain.material = gm
	root.add_child(grain)
	dot = Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(1, 1, 1, 0.75)
	sb.set_corner_radius_all(4)
	dot.add_theme_stylebox_override("panel", sb)
	dot.set_anchors_preset(Control.PRESET_CENTER)
	dot.size = Vector2(5, 5)
	dot.position = Vector2(-2.5, -2.5)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dot)
	prompt = _label(root, 36, Control.PRESET_CENTER, Vector2(-300, 34), Vector2(600, 50))
	hint = _label(root, 40, Control.PRESET_CENTER_TOP, Vector2(-800, 64), Vector2(1600, 110))
	hint.modulate.a = 0
	sub = RichTextLabel.new()
	sub.bbcode_enabled = true
	sub.fit_content = true
	sub.scroll_active = false
	sub.text_direction = Control.TEXT_DIRECTION_RTL
	sub.add_theme_font_size_override("normal_font_size", 46)
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0, 0, 0, 0.62)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(14)
	sub.add_theme_stylebox_override("normal", box)
	sub.visible = false
	sub.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	sub.add_theme_constant_override("outline_size", 9)
	sub.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	sub.position = Vector2(-780, -270)
	sub.size = Vector2(1560, 150)
	sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(sub)
	goal = RichTextLabel.new()
	goal.bbcode_enabled = true
	goal.fit_content = true
	goal.scroll_active = false
	goal.text_direction = Control.TEXT_DIRECTION_RTL
	goal.add_theme_font_size_override("normal_font_size", 34)
	goal.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.85))
	goal.add_theme_constant_override("outline_size", 9)
	goal.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	goal.position = Vector2(-620, 40)
	goal.size = Vector2(580, 200)
	goal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(goal)
	fps_label = _label(root, 26, Control.PRESET_TOP_LEFT, Vector2(24, 20), Vector2(160, 40))
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	fps_label.text_direction = Control.TEXT_DIRECTION_LTR
	fps_label.modulate = Color(0.7, 1, 0.8, 0.75)
	_pad(root)
	black = ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(black)
	_menu(root)

func _label(root: Control, size: int, preset: int, pos: Vector2, sz: Vector2) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7))
	l.add_theme_constant_override("outline_size", 7)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.set_anchors_preset(preset)
	l.position = pos
	l.size = sz
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(l)
	return l

func _menu(root: Control) -> void:
	menu = Control.new()
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(menu)
	title = _label(menu, 150, Control.PRESET_CENTER, Vector2(-500, -250), Vector2(1000, 200))
	title.text = "03:33"
	title.text_direction = Control.TEXT_DIRECTION_LTR
	title.add_theme_color_override("font_color", Color(0.86, 0.2, 0.14))
	var b := Button.new()
	b.name = "go"
	b.text = "להיכנס"
	b.flat = true
	b.add_theme_font_size_override("font_size", 58)
	b.set_anchors_preset(Control.PRESET_CENTER)
	b.position = Vector2(-250, -10)
	b.size = Vector2(500, 90)
	b.pressed.connect(_go)
	menu.add_child(b)
	var q := Button.new()
	q.name = "quality"
	q.flat = true
	q.add_theme_font_size_override("font_size", 38)
	q.set_anchors_preset(Control.PRESET_CENTER)
	q.position = Vector2(-250, 100)
	q.size = Vector2(500, 60)
	q.pressed.connect(func(): _quality((quality + 1) % 3))
	menu.add_child(q)
	var x := Button.new()
	x.text = "לצאת"
	x.flat = true
	x.add_theme_font_size_override("font_size", 38)
	x.set_anchors_preset(Control.PRESET_CENTER)
	x.position = Vector2(-150, 166)
	x.size = Vector2(300, 60)
	x.pressed.connect(func(): get_tree().quit())
	menu.add_child(x)
	var k := _label(menu, 32, Control.PRESET_CENTER_BOTTOM, Vector2(-900, -210), Vector2(1800, 150))
	k.modulate.a = 0.8
	k.text = "WASD תנועה  ·  עכבר מבט ושימוש  ·  F פנס  ·  Shift ריצה  ·  Ctrl להתכופף  ·  רווח קפיצה\n1 נפנוף  ·  2 להצביע  ·  3 אגודל  ·  4 שקט  ·  Esc הפסקה\nעדיף עם אוזניות"
	_quality(2)

func _quality(q: int) -> void:
	quality = q
	menu.get_node("quality").text = "גרפיקה: " + ["קלה", "בינונית", "מלאה"][q]
	var e: Environment = w.get_node("Env").environment
	if not Lit.ready():
		e.sdfgi_enabled = q > 0
		e.ambient_light_energy = 0.35 if q > 0 else 1.6
	e.ssil_enabled = false
	e.ssao_enabled = q > 0
	e.volumetric_fog_enabled = q > 0
	e.glow_enabled = true
	var vp := get_viewport()
	vp.use_taa = q > 0
	vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if q == 0 else Viewport.SCREEN_SPACE_AA_DISABLED
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
	Optimize.shadow_slots(vp, [2048, 4096, 8192][q])
	scale_max = [0.75, 1.0, 1.0][q]
	scale_now = scale_max
	vp.scaling_3d_scale = scale_now
	_save_settings()

## Keeps the game smooth by itself: when frames get slow the picture is drawn a little
## smaller and sharpened back up, and it grows again as soon as there is room.
var scale_max := 1.0
var scale_now := 1.0
var target_fps := 60
var slow := 0.0
var fps_label: Label
var fps_on := true
func _smooth(dt: float) -> void:
	if fps_label: fps_label.text = "%d FPS" % Engine.get_frames_per_second() if fps_on else ""
	if DisplayServer.get_name() == "headless" or paused or state == "menu": return
	var ms := dt * 1000.0
	slow = lerpf(slow, ms, 0.04)
	var want := 1000.0 / target_fps
	if slow > want * 1.1 and scale_now > 0.62:
		scale_now = maxf(0.62, scale_now - 0.04)
		slow = want
		get_viewport().scaling_3d_scale = scale_now
	elif slow < want * 0.72 and scale_now < scale_max:
		scale_now = minf(scale_max, scale_now + 0.03)
		slow = want * 0.9
		get_viewport().scaling_3d_scale = scale_now

func _save_settings() -> void:
	if state == "": return
	var c := ConfigFile.new()
	c.load("user://settings.cfg")
	c.set_value("video", "quality", quality)
	c.set_value("video", "fps", fps_on)
	c.set_value("game", "level", level)
	c.save("user://settings.cfg")

func _go() -> void:
	if state == "menu":
		_begin()
	elif state == "over":
		get_tree().reload_current_scene()
	else: _pause(false)

func _begin() -> void:
	state = "wake"
	menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hint.position.y = 420
	for l in INTRO:
		snd("dial", pl.global_position + Vector3.UP, -4)
		show_hint((hint.text + "\n" if l != INTRO[0] else "") + l, 99)
		await wait(1.9)
	await wait(1.4)
	hint_t = 0
	await wait(0.9)
	hint.position.y = 64
	var tw := create_tween()
	tw.tween_property(black, "color:a", 0.0, 4.0)
	await wait(2.0)
	pl.frozen = false
	await wait(4.0)
	state = "ringing"
	ringer.play()
	show_hint("הטלפון במסדרון מצלצל", 5)

func _pause(on: bool) -> void:
	paused = on
	menu.visible = on
	title.text = "03:33"
	menu.get_node("go").text = "להמשיך" if on else "להיכנס"
	black.color.a = 0.72 if on else 0.0
	get_tree().paused = false
	pl.frozen = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED

func show_hint(t: String, s := 4.0) -> void:
	hint.text = t
	hint_t = s

func _input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed and not e.echo:
		if pad.visible:
			var k: int = e.physical_keycode
			if k == KEY_ESCAPE: _close_pad()
			elif k == KEY_BACKSPACE:
				typed = typed.left(-1)
				_pad_show()
			elif k >= KEY_0 and k <= KEY_9: _type(str(k - KEY_0))
			elif k >= KEY_KP_0 and k <= KEY_KP_9: _type(str(k - KEY_KP_0))
			get_viewport().set_input_as_handled()
		elif choosing and e.physical_keycode in [KEY_1, KEY_KP_1]: choice = "y"
		elif choosing and e.physical_keycode in [KEY_2, KEY_KP_2]: choice = "n"
		elif e.physical_keycode == KEY_ESCAPE and not state in ["menu", "over", "ending"]: _pause(not paused)

# ------------------------------------------------------------------ the lock
func _pad(root: Control) -> void:
	pad = Control.new()
	pad.set_anchors_preset(Control.PRESET_CENTER)
	pad.visible = false
	root.add_child(pad)
	for i in 4:
		var p := Panel.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.07, 0.065, 0.055, 0.94)
		sb.border_color = Color(0.5, 0.38, 0.2)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(5)
		p.add_theme_stylebox_override("panel", sb)
		p.position = Vector2(-226 + i * 116, -80)
		p.size = Vector2(104, 150)
		pad.add_child(p)
		var l := Label.new()
		l.add_theme_font_size_override("font_size", 96)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size = p.size
		p.add_child(l)
		pad_labels.append(l)
	var t := Label.new()
	t.text = "ארבע ספרות. Esc לעזוב"
	t.text_direction = Control.TEXT_DIRECTION_RTL
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t.position = Vector2(-300, 90)
	t.size = Vector2(600, 50)
	t.add_theme_font_size_override("font_size", 36)
	t.modulate.a = 0.9
	pad.add_child(t)

func _open_pad() -> void:
	typed = ""
	pad.visible = true
	pl.frozen = true
	_pad_show()

func _close_pad() -> void:
	pad.visible = false
	pl.frozen = false

func _pad_show() -> void:
	for i in 4: pad_labels[i].text = typed[i] if i < typed.length() else "·"

func _type(c: String) -> void:
	if typed.length() >= 4: return
	typed += c
	snd("dial", pl.cam.global_position, -8, randf_range(0.95, 1.05))
	_pad_show()
	if typed.length() == 4:
		await wait(0.35)
		if typed == CODE:
			_close_pad()
			snd("unlock", w.bedroom_door.global_position + Vector3.UP)
			state = "bedroom"
			await wait(0.5)
			_swing(w.bedroom_door, -96)
		else:
			snd("wrong", w.bedroom_door.global_position + Vector3.UP)
			typed = ""
			_pad_show()

# ------------------------------------------------------------------ hands on things
func _swing(d: Node3D, deg: float) -> void:
	var open: bool = d.get_meta("open")
	d.set_meta("open", not open)
	snd("door_close" if open else "door_open", d.global_position + Vector3.UP, -3, randf_range(0.94, 1.05))
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(d, "rotation_degrees:y", d.get_meta("yaw") + (0.0 if open else deg), 0.55 if open else 1.25)

func _used(a: Area3D) -> void:
	var n: Node3D = a.get_meta("node")
	match a.get_meta("kind"):
		"switch":
			var r: String = a.get_meta("data")
			w.set_room(r, not w.room_on[r])
			snd("switch", n.global_position, -4)
		"door": _door(a.get_meta("data"), n)
		"look": _look(a.get_meta("data"))
		"part":
			snd("switch", n.global_position, -10, 0.55)
			w.detail.toggle_part(n)
		"lamp":
			w.detail.push_lamp(-pl.cam.global_basis.z, 1.5)
			snd("switch", n.global_position, -14, 0.5)
		"fridge":
			_swing(n, -112)
			var li: Light3D = n.get_meta("light")
			create_tween().tween_property(li, "light_energy", 1.5 if n.get_meta("open") else 0.0, 0.25)
			if n.get_meta("open") and not looked.has("fridge"):
				await wait(1.2)
				_look("fridge")
		"phone":
			if state == "ringing": _call()
			elif gran == 1: _gran()
			else: snd("pickup", n.global_position, -6)
		"tape":
			if state == "bedroom" and not busy: _tape()
		"payphone":
			if state == "street": _ending()

func _door(id: String, d: Node3D) -> void:
	match id:
		"bedroom":
			if state in ["bedroom", "leave", "street"]: _swing(d, -96)
			else:
				snd("locked", d.global_position + Vector3.UP, -4)
				_open_pad()
		"entry":
			if state in ["leave", "street"]: _swing(d, 100)
			else:
				snd("locked", d.global_position + Vector3.UP)
				show_hint("נעול. מבחוץ.")
		"store": _swing(d, -78)
		"moti": _moti_door()
		"street":
			_swing(d, -105)
			if state == "leave":
				state = "street"
				await wait(3.5)
				payring.play()

func _look(id: String) -> void:
	looked[id] = true
	var t: Array = LOOK[id]
	show_hint(t[1] if dark > 0.6 and t[1] != "" else t[0], 5.5)

## The phone rings again: Eran's grandmother.
func _gran() -> void:
	gran = 2
	busy = true
	ringer.stop()
	hint_t = 0
	snd("pickup", w.phone.global_position, -3)
	var hs: Node3D = w.phone.get_node("handset")
	hs.visible = false
	await wait(0.6)
	await say("gran1")
	await wait(0.2)
	await say("you1")
	await say("gran2")
	await wait(0.5)
	await say("gran3")
	snd("pickup", w.phone.global_position, -5)
	hs.visible = true
	busy = false

func _call() -> void:
	state = "call"
	busy = true
	ringer.stop()
	snd("pickup", w.phone.global_position, -3)
	var hs: Node3D = w.phone.get_node("handset")
	hs.visible = false
	await wait(0.7)
	await say("call1")
	await wait(0.5)
	await say("call2")
	await wait(0.3)
	await say("call3")
	snd("pickup", w.phone.global_position, -5)
	hs.visible = true
	busy = false
	state = "search"
	show_hint("לכבות את האורות ולהסתכל על הקירות", 6)

func _tape() -> void:
	busy = true
	snd("tape_click", w.tape.global_position, -2)
	var h := _loop3("tape_hiss", w.tape.global_position, -6)
	h.play()
	await wait(1.1)
	for i in 4:
		await say("tape%d" % (i + 1), w.tape.global_position, "Phone")
		await wait(0.55)
	h.stop()
	snd("tape_click", w.tape.global_position, -2)
	await wait(1.2)
	for r in w.rooms:
		if r != "street" and r != "stairs": w.set_room(r, false)
	snd("sting", pl.global_position, -6)
	pl.set_torch(false)
	await wait(1.4)
	snd("chime", Vector3(-0.42, World.F + 1.6, -4.55), 2)
	await wait(2.6)
	snd("unlock", w.entry_door.global_position + Vector3.UP, 4)
	_swing(w.entry_door, 100)
	state = "leave"
	busy = false
	show_hint("הדלת נפתחה", 4)

var moti_said := false
func _moti_door() -> void:
	snd("thud1", w.moti_door.global_position + Vector3(0, 1.2, 0), -4)
	if moti_said or busy: return
	moti_said = true
	await wait(0.9)
	var at := w.moti_door.global_position + Vector3(-0.4, 1.5, 0.5)
	await say("door1", at, "Floor")
	await wait(0.9)
	await say("door2", at, "Floor")
	await wait(1.6)
	await say("door3", at, "Floor")

func _ending() -> void:
	state = "ending"
	payring.stop()
	snd("pickup", w.payphone.global_position, 0)
	await wait(0.8)
	await say("end1")
	await wait(1.4)
	# he has been standing behind you the whole time
	eran = Actor.make("res://assets/chars/m16.glb")
	add_child(eran)
	if Lit.ready():
		for m in eran.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	var back := pl.global_basis.z
	back.y = 0
	eran.global_position = Vector3(clampf(pl.global_position.x + back.x * 2.3, -30, 5), 0.0, clampf(pl.global_position.z + back.z * 2.3, 0.7, 2.8))
	var to := pl.global_position - eran.global_position
	eran.rotation.y = atan2(to.x, to.z)
	var key := OmniLight3D.new()
	key.light_color = Color(1, 0.78, 0.55)
	key.light_energy = 1.1
	key.omni_range = 3.6
	key.shadow_enabled = true
	key.light_volumetric_fog_energy = 0
	add_child(key)
	key.global_position = eran.global_position + to.normalized() * 1.1 + Vector3(0.5, 2.1, 0.5)
	await say("end2")
	await wait(1.3)
	eran.play("shrug")
	await say("eran1", eran.global_position + Vector3(0, 1.65, 0), "Room")
	await wait(1.1)
	eran.play("look")
	await say("eran2", eran.global_position + Vector3(0, 1.65, 0), "Room")
	choosing = true
	hint.position.y = 560
	hint.add_theme_font_size_override("font_size", 56)
	show_hint("1  כן          2  לא", 9999)
	var left := 9.0
	while choice == "" and left > 0:
		await get_tree().process_frame
		left -= get_process_delta_time()
	choosing = false
	hint_t = 0
	hint.modulate.a = 0
	hint.position.y = 64
	hint.add_theme_font_size_override("font_size", 40)
	eran.play("shrug" if choice == "n" else "idle_m")
	await say("eran3n" if choice == "n" else "eran3y", eran.global_position + Vector3(0, 1.65, 0), "Room")
	await wait(0.7)
	# 03:33. The street goes out, lamp by lamp, towards you
	snd("chime", pl.global_position, 0)
	var ls: Array = w.street_lamps.duplicate()
	ls.sort_custom(func(p, q): return p[0].global_position.distance_to(pl.global_position) > q[0].global_position.distance_to(pl.global_position))
	for l in ls:
		snd("switch", l[0].global_position, 12, 0.6)
		l[0].light_energy = 0
		l[1].emission_energy_multiplier = 0
		await wait(0.55)
	key.visible = false
	eran.visible = false
	await wait(0.8)
	snd("sting", pl.global_position, 0)
	pl.frozen = true
	black.color.a = 1
	await wait(3.0)
	title.text = "03:33"
	menu.get_node("go").text = "מההתחלה"
	menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	show_hint("סוף הפרק הראשון\nבבוקר אף אחד לא זכר שהיה ערן. חוץ מכם.", 9999)
	state = "over"

# ------------------------------------------------------------------ things that react
func _step() -> void:
	var out := pl.global_position.y < 1.0 and (pl.global_position.x > 6.1 or pl.global_position.z > 0)
	snd(("wet%d" % (randi() % 5)) if out else ("step%d" % (randi() % 6)), pl.global_position, -13 if out else -15, randf_range(0.9, 1.1))

func _bump(_other: Node, p: RigidBody3D) -> void:
	var v: float = maxf(p.linear_velocity.length(), maxf(p.get_meta("v0", 0.0), p.get_meta("v1", 0.0)))
	if state in ["menu", "wake"] or v < 1.0: return
	if Engine.get_physics_frames() - int(p.get_meta("hit", 0)) < 8: return
	p.set_meta("hit", Engine.get_physics_frames())
	snd("thud%d" % (randi() % 4), p.global_position, clampf(-20 + v * 3.2, -20, 2), clampf(1.5 - p.mass * 0.4, 0.6, 1.6) * randf_range(0.92, 1.08))
	if p.has_meta("breaks") and v > 3.6:
		snd("shatter%d" % (randi() % 2), p.global_position, -2, randf_range(0.92, 1.1))
		if pl.held == p: pl.held = null
		w.detail.shatter.call_deferred(p)
	if v > 2.0 and pl.global_position.y > 5: _angry()

func _angry() -> void:
	if moti_wait > 0 or busy or noise >= 5 or state in ["ringing", "call", "ending"]: return
	noise += 1
	moti_wait = 9.0
	var at := pl.global_position + Vector3(0.6, -2.6, 0.4)
	await wait(0.7)
	if noise < 5:
		snd("broom", at, 5, randf_range(0.94, 1.04))
		for i in 4: get_tree().create_timer(0.3 * i).timeout.connect(func(): w.detail.push_lamp(Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)), 0.16))
	await wait(1.5)
	if busy: return
	await say("moti%d" % noise, at, "Floor")

func _figure(at: Vector3, close: bool) -> void:
	if ghost: ghost.queue_free()
	ghost = Actor.make("res://assets/chars/m16.glb")
	add_child(ghost)
	ghost.global_position = at
	var to := pl.global_position - at
	ghost.rotation.y = atan2(to.x, to.z)
	if not close:
		var m := ShaderMaterial.new()
		m.shader = load("res://scripts/ghost.gdshader")
		for mi in ghost.find_children("*", "MeshInstance3D", true, false):
			for i in mi.mesh.get_surface_count(): mi.set_surface_override_material(i, m)

## The line in the corner: what to do now, what was found, and what still shines.
func _goal() -> void:
	var t := ""
	match state:
		"ringing": t = "לענות לטלפון במסדרון"
		"call": t = ""
		"search":
			if gran == 1: t = "הטלפון שוב מצלצל"
			else:
				var c := ""
				var n := 0
				for i in [3, 2, 1, 0]:   # a right-to-left line: written backwards, it reads like the lock
					var ok: bool = seen.has("mark%d" % (i + 1))
					c += ("[color=#7fffd0]%s[/color]" % CODE[i] if ok else "_") + "  "
					n += int(ok)
				if n == 4: t = "להקיש את הקוד בדלת הנעולה במסדרון"
				else: t = "למצוא ארבע ספרות שנראות רק בחושך"
				t += "\n[font_size=52]%s[/font_size]" % c
				var here := _room_at(pl.global_position)
				if n < 4 and here != "stairs":
					var why := []
					if pl.torch_on: why.append("הפנס דולק (F)")
					if w.room_on.get(here, false): why.append("האור %s דולק" % ROOM_NAME[here])
					t += "\n[font_size=28][color=%s]%s[/color][/font_size]" % (["#e0b070", " · ".join(why)] if not why.is_empty() else ["#7fffd0", "חשוך כאן. להסתכל על הקירות"])
		"bedroom": t = "להיכנס לחדר ולהפעיל את הטייפ"
		"leave": t = "לצאת מהבניין"
		"street": t = "לענות לטלפון הציבורי ברחוב"
	var full := "[left]%s[/left]" % t if t != "" else ""
	if goal.text != full: goal.text = full
	goal.visible = t != "" and not pad.visible and not menu.visible

func _lamp_level(r: String) -> float:
	if not w.room_on[r]: return 0.0
	var l: Light3D = w.rooms[r][0]
	return l.light_energy / maxf(0.001, l.get_meta("e", l.light_energy))

func _room_at(p: Vector3) -> String:
	if p.y < 5.5: return "stairs"
	if p.x > 3: return "stairs"
	if p.z > -5: return "living" if p.x < 0 else "kitchen"
	if p.z > -6.4: return "hall"
	return "bedroom" if p.x < -1.5 else "store"

func _process(dt: float) -> void:
	moti_wait -= dt
	_smooth(dt)
	if not paused and state != "menu": clock_t += dt * 1.15
	if w.clock_hands.has("s"):
		w.clock_hands["s"].rotation.z = -floorf(fmod(clock_t, 60)) / 60.0 * TAU
	hint_t -= dt
	hint.modulate.a = move_toward(hint.modulate.a, 0.8 if hint_t > 0 else 0.0, dt * 1.2)
	# aiming
	var t := pl.target
	dot.modulate.a = 0.0 if pl.frozen else (1.0 if t else 0.35)
	prompt.text = PROMPT.get(t.get_meta("kind"), "") if t and not (t.get_meta("kind") == "phone" and state != "ringing" and gran != 1) and not (t.get_meta("kind") == "tape" and state != "bedroom") and not (t.get_meta("kind") == "payphone" and state != "street") else ""
	# darkness is local: what matters is the lamp of that room, and where the torch points
	var here := _room_at(pl.global_position)
	var lit: bool = pl.torch_on or w.room_on.get(here, false) or here == "stairs"
	dark = move_toward(dark, 0.0 if lit else 1.0, dt * (4.0 if lit else 0.7))
	for m in w.marks:
		var id: String = m.get_meta("id")
		var room: String = MARK_ROOM[id]
		var to: Vector3 = m.global_position - pl.cam.global_position
		var facing := to.normalized().dot(-pl.cam.global_basis.z)
		var on: bool = w.room_on.get(room, false) or (pl.torch_on and (facing > 0.75 or to.length() < 1.5))
		var d: float = move_toward(m.get_meta("dark", 0.0), 0.0 if on else 1.0, dt * (4.0 if on else 0.7))
		m.set_meta("dark", d)
		m.material_override.set_shader_parameter("dark", smoothstep(0.1, 0.9, d))
		if d > 0.7 and not seen.has(id) and to.length() < 5.5 and facing > 0.8 and _room_at(pl.global_position) in [room, "living", "kitchen", "hall"]:
			seen[id] = true
			if id.begins_with("mark"): snd("dial", m.global_position, 0, 0.7)
			if seen.size() == 1: show_hint("הסימנים מתחת לספרה: באיזה מקום היא בקוד", 6)
	_goal()
	for m in w.detail.dark_mats: m.set_shader_parameter("dark", 0.0 if w.room_on["living"] or pl.torch_on else dark)
	if eran: eran.look_at_pos = pl.cam.global_position
	# once enough has come back, somebody calls
	if gran == 0 and seen.size() >= 2 and state == "search" and not busy:
		gran = -1
		get_tree().create_timer(7.0).timeout.connect(func():
			if state == "search":
				gran = 1
				ringer.play())
	if ghost and state != "ending":
		if lit or ghost.global_position.distance_to(pl.global_position) < 1.1:
			ghost.queue_free()
			ghost = null
			snd("sting", pl.global_position, -12, 1.2)
	elif seen.size() >= 3 and not ghost_done and gran == 2 and dark > 0.95 and state == "search" and here in ["living", "hall"]:
		ghost_done = true
		_figure(Vector3(-0.75, World.F, -3.75) if here == "hall" else Vector3(-1.9, World.F, -5.75), false)
	w.get_node("Env").environment.ssr_enabled = quality == 2 and pl.global_position.y < 2.6
	# the rain opens up outside
	var out := pl.global_position.y < 2.6 and (pl.global_position.x > 6.05 or pl.global_position.z > 0.0)
	var lp: AudioEffectLowPassFilter = AudioServer.get_bus_effect(AudioServer.get_bus_index("Out"), 0)
	lp.cutoff_hz = lerpf(lp.cutoff_hz, 14000.0 if out else 850.0, dt * 3)
	rain.volume_db = lerpf(rain.volume_db, -5.0 if out else -13.0, dt * 3)
	RenderingServer.global_shader_parameter_set("gi_on", Vector4(_lamp_level("living"), _lamp_level("kitchen"), _lamp_level("hall"), _lamp_level("bedroom")))
	# tired bulbs
	flick -= dt
	if flick < 0:
		flick = randf_range(0.04, 0.12) if randf() < 0.75 else randf_range(1.5, 6)
		for l in w.flicker: l.light_energy = l.get_meta("e") * (randf_range(0.45, 1.05) if flick < 0.2 else 1.0)
	if pl.global_position.y < -4: pl.global_position = Vector3(7.5, 0.1, -3)
	var rn = w.get_node_or_null("Rain")
	if rn: rn.global_position = Vector3(clampf(pl.global_position.x, -26, 26), 13, 7)
