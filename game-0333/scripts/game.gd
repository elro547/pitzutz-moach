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
	"d_eran1": ["ערן", "הם באים בשבילי. כי נזכרתם בי."],
	"d_eran2": ["ערן", "תאירו להם בפנים! חזק!"],
	"d_eran3": ["ערן", "הגדול הזה... זה זה שלקח אותי."],
	"d_eran4": ["ערן", "אני זוכר הכול. את כל הארבע שנים. גם את השכירות."],
	"d_gran1": ["סבתא מזל", "אף אחד לא לוקח לי אותו פעמיים!"],
	"d_gran2": ["סבתא מזל", "תאכלו משהו, אתם חיוורים."],
	"d_moti1": ["מוטי", "שלוש בלילה?! חכו, אני יורד עם המטאטא!"],
	"d_boss1": ["האספן", "אתם זוכרים יותר מדי."],
	"eran1": ["ערן", "סוף סוף. אני עומד פה כבר שעה."],
	"eran2": ["ערן", "תגידו... אתם רואים אותי, נכון?"],
	"eran3y": ["ערן", "טוב. אז אל תמצמצו."],
	"eran3n": ["ערן", "לא מצחיק."],
	"m_eran1": ["ערן", "טוב. אז ככה זה נראה כשאף אחד לא זוכר אותך. חשוך."],
	"m_eran2": ["ערן", "החוט הזה הולך לחנות של סבתא. בואו."],
	"m_eran3": ["ערן", "היא לא רואה אותי. בסדר. אני רגיל. מאתמול."],
	"m_eran4": ["ערן", "אל תתנו להם להאיר עליכם. ואם אין ברירה, תאירו להם בפנים. הם שונאים את זה."],
	"m_eran5": ["ערן", "לא, זה לא אני. אני בחיים לא נגעתי בתוכי."],
	"m_eran6": ["ערן", "יש! זה שלי. עכשיו בשקט, הביתה."],
	"m_eran7": ["ערן", "אני דווקא אהבתי את השניצל."],
	"m_gran1": ["סבתא מזל", "סגור! אה. אתם החברים של ערן הקטן?"],
	"m_gran2": ["סבתא מזל", "מישהו לקח לי אותו מהראש. אני זוכרת ילד. ואחרי זה, כלום."],
	"m_gran3": ["סבתא מזל", "הם מוכרים הכול, שם בשוק. תחזירו לי אותו."],
	"m_gran4": ["סבתא מזל", "לא. זה לא הילד שלי."],
	"m_gran5": ["סבתא מזל", "רגע, רגע. זה ערן? הערן שלי?"],
	"m_gran6": ["סבתא מזל", "תראה איך גדלת. ואני חתכתי לך שניצל."],
	"m_moti1": ["מוטי", "באתי לקנות מטאטא. מכרו לי זיכרון של מטאטא."],
	"m_moti2": ["מוטי", "מה אני אעשה עם זה? אני אדפוק איתו בתקרה?"],
	"m_guard1": ["שומר", "מי שם?"],
	"m_guard2": ["שומר", "לא היה פה אף אחד."],
	"m_guard3": ["שומר", "תשכחו."],
	"m_end": ["קול בטלפון", "יפה. עכשיו הם יודעים שאתם זוכרים."],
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
const PROMPT := {"mazal": "לדבר", "moti2": "לדבר", "notebook": "לפתוח", "thing": "זה נמחק", "phone": "לענות", "tape": "להפעיל", "payphone": "לענות", "switch": "אור", "look": "להסתכל", "part": "לפתוח", "fridge": "לפתוח", "lamp": "לדחוף", "door": "דלת"}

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
var danger: Danger
var rounds: Rounds
var words: Words
var net: Net
var market: Market
var hot: Hot
var defense: Defense
var benching := false
var report := ""
var lens: ShaderMaterial
var props: Array = []
var words_done := false
var beacon: Label3D
var battery := 1.0
var stuck_t := 0.0
var menu_cam: Camera3D
var stuck_n := 0
var btn := {}
var page := "main"
const LEVELS := ["רגועה", "רגילה", "אמיצה"]
const LEVEL_TEXT := ["בלי לחץ זמן, עם רמזים", "בחושך מישהו מתקרב, והשוק נעלם בבוקר", "הם מהירים, הפנס נגמר, והשעון רץ"]
const FEATS := {"broom": "שברתם למוטי את המטאטא", "plate": "כפרה על הצלחת", "tall": "ראיתם את ערן גדל", "gran": "דיברתם עם סבתא מזל", "words": "חיברתם את המחברת של ערן", "end": "סיימתם את הפרק הראשון", "brave": "סיימתם ברמה האמיצה", "back": "החזרתם הכול למקום", "four": "הייתם ארבעה", "market": "החזרתם את ערן לסבתא", "quiet": "אף שומר לא תפס אתכם", "broom2": "מוטי קנה זיכרון של מטאטא", "hot": "האחרונים שזוכרים: הטלפון החם", "defend": "שמרתם על ערן", "boss": "האספן נמחק"}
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
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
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
	props = w.props
	_ambience()
	net = Net.new()
	net.name = "Net"
	net.g = self
	add_child(net)
	rounds = Rounds.new()
	rounds.g = self
	add_child(rounds)
	market = Market.new()
	market.g = self
	add_child(market)
	hot = Hot.new()
	hot.g = self
	add_child(hot)
	defense = Defense.new()
	defense.g = self
	add_child(defense)
	pl.flashed.connect(defense.flash)
	beacon = Label3D.new()
	beacon.text = "◆"
	beacon.font_size = 64
	beacon.pixel_size = 0.0016
	beacon.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	beacon.no_depth_test = true
	beacon.modulate = Color(1, 0.78, 0.4, 0.9)
	beacon.visible = false
	add_child(beacon)
	_load_settings()
	_ui()
	menu_cam = Camera3D.new()
	menu_cam.fov = 58
	add_child(menu_cam)
	menu_cam.look_at_from_position(Vector3(10.5, 1.55, 9.2), Vector3(-6.0, 4.2, 4.0))
	menu_cam.current = true
	black.color.a = 0.42
	danger = Danger.new()
	danger.g = self
	add_child(danger)
	for t in {"--auto": "autoplay", "--rounds": "roundstest", "--net": "nettest", "--market": "markettest", "--defend": "defendtest"}.keys():
		if t in OS.get_cmdline_user_args(): add_child(load("res://scripts/%s.gd" % {"--auto": "autoplay", "--rounds": "roundstest", "--net": "nettest", "--market": "markettest", "--defend": "defendtest"}[t]).new())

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
	lens = gm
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
	hint = _label(root, 40, Control.PRESET_CENTER_TOP, Vector2(-800, 235), Vector2(1600, 110))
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
	words = Words.new()
	root.add_child(words)
	words.setup(self)
	words.solved.connect(func(): event("words"))
	toast = _label(root, 36, Control.PRESET_CENTER_BOTTOM, Vector2(-500, -380), Vector2(1000, 50))
	toast.modulate = Color(0.6, 1, 0.8, 0)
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
	title = _label(menu, 150, Control.PRESET_CENTER_TOP, Vector2(-500, 60), Vector2(1000, 200))
	title.text = "03:33"
	title.text_direction = Control.TEXT_DIRECTION_LTR
	title.add_theme_color_override("font_color", Color(0.86, 0.2, 0.14))
	var v := VBoxContainer.new()
	v.name = "list"
	v.set_anchors_preset(Control.PRESET_CENTER_TOP)
	v.position = Vector2(-480, 270)
	v.custom_minimum_size = Vector2(960, 0)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 6)
	menu.add_child(v)
	net.changed.connect(func(): if page == "net" and menu.visible: _page("net"))
	_quality(quality)
	_page("main")

func _item(t: String, f: Callable, size := 42, c := Color(0.92, 0.9, 0.86)) -> Button:
	var b := Button.new()
	b.text = t
	b.flat = true
	b.text_direction = Control.TEXT_DIRECTION_RTL
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", c)
	b.add_theme_color_override("font_hover_color", Color(1, 0.72, 0.36))
	b.pressed.connect(f)
	menu.get_node("list").add_child(b)
	return b

func _text(t: String, size := 28, c := Color(0.72, 0.7, 0.66)) -> Label:
	var l := Label.new()
	l.text = t
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	menu.get_node("list").add_child(l)
	return l

func _page(p: String) -> void:
	page = p
	btn.clear()
	for c in menu.get_node("list").get_children():
		menu.get_node("list").remove_child(c)
		c.queue_free()
	var playing: bool = not state in ["menu", "over", ""]
	match p:
		"main":
			if playing: btn.go = _item("להמשיך לשחק", func(): _pause(false), 58)
			else:
				var at: String = load_value("story", "state", "")
				if at != "": btn.more = _item("להמשיך מאיפה שעצרתם", func(): _resume(at), 54)
				btn.go = _item("פרק 1: הדירה", func(): event("begin", ["story", level]), 50 if at == "" else 42)
				btn.market = _item("פרק 2: שוק הזיכרונות", func(): event("begin", ["market", level, randi() % 90000 + 2]), 50 if at == "" else 42)
				var best: int = load_value("defend", "best", 0)
				btn.defend = _item("פרק 3: באים לקחת אותו" + ("   שיא: גל %d" % best if best > 0 else ""), func(): event("begin", ["defend", level]), 50 if at == "" else 42)
				var day: int = load_value("daily", str(Market.today()), 0)
				btn.daily = _item("הלילה של היום" + ("   שיא %d:%02d" % [day / 60, day % 60] if day > 0 else ""), func(): event("begin", ["market", 1, Market.today()]), 38)
				btn.rounds = _item("מה נמחק? משחק זיכרון מהיר", func(): event("begin", ["rounds", level]), 38)
				btn.net = _item("לשחק עם חברים", func(): _page("net"))
				btn.level = _item("רמה: %s" % LEVELS[level], func():
					level = (level + 1) % 3
					_save_settings()
					_page("main"))
				_text(LEVEL_TEXT[level], 26)
			btn.opt = _item("הגדרות", func(): _page("opt"))
			if not playing: btn.feats = _item("הישגים  %d/%d" % [_feat_count(), FEATS.size()], func(): _page("feats"))
			_item("לתפריט הראשי" if playing else "לצאת", func(): if playing: to_menu() else: get_tree().quit())
		"opt":
			btn.quality = _item("", func(): _quality((quality + 1) % 3))
			btn.quality.text = "גרפיקה: " + ["קלה", "בינונית", "מלאה"][quality]
			_item("קצב יעד: %d FPS" % target_fps, func():
				target_fps = {30: 60, 60: 90, 90: 120, 120: 144, 144: 30}[target_fps]
				_save_settings()
				_page("opt"))
			_item("להציג FPS: %s" % ("כן" if fps_on else "לא"), func():
				fps_on = not fps_on
				_save_settings()
				_page("opt"))
			_item("רגישות עכבר: %d" % roundi(pl.sens * 10000), func():
				pl.sens = 0.0009 if pl.sens > 0.0040 else pl.sens + 0.0003
				_save_settings()
				_page("opt"))
			_item("עוצמת קול: %d%%" % roundi(db_to_linear(AudioServer.get_bus_volume_db(0)) * 100), func():
				var x := db_to_linear(AudioServer.get_bus_volume_db(0)) - 0.2
				AudioServer.set_bus_volume_db(0, linear_to_db(1.0 if x < 0.1 else x))
				_save_settings()
				_page("opt"))
			_text("המשחק מקטין לרגע את הרזולוציה כדי להישאר חלק, ומגדיל בחזרה כשאפשר", 24)
			_text("WASD תנועה · עכבר מבט ושימוש · F פנס · Shift ריצה · Ctrl להתכופף · רווח קפיצה\n1 נפנוף · 2 להצביע · 3 אגודל · 4 שקט · V לדבר עם חברים · Q לזרוק גרעינים · קליק ימני פלאש · אפשר גם עם שלט · Esc הפסקה", 26)
			btn.bench = _item("בדיקת ביצועים (20 שניות)", func():
				var b := Bench.new()
				b.g = self
				add_child(b)
				b.run(), 36, Color(0.6, 1, 0.8))
			_item("חזרה", func(): _page("main"))
		"feats":
			for f in FEATS: _text(("✓  " if load_value("feats", f, false) else "○  ") + (FEATS[f] if load_value("feats", f, false) else "???"), 32, Color(0.6, 1, 0.8) if load_value("feats", f, false) else Color(0.5, 0.5, 0.5))
			_text("שיא ב״מה נמחק?״: %d מתוך 5" % int(load_value("rounds", "best", 0)), 30)
			_item("חזרה", func(): _page("main"))
		"net": _net_page()

func _net_page() -> void:
	if not net.online:
		_text("עד ארבעה חברים, עם שיחה קולית שנחלשת כשמתרחקים", 30)
		var nm := LineEdit.new()
		nm.placeholder_text = "השם שלכם"
		nm.text = net.my_name
		nm.max_length = 14
		nm.alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.add_theme_font_size_override("font_size", 38)
		nm.text_changed.connect(func(t): net.my_name = t)
		menu.get_node("list").add_child(nm)
		btn.host = _item("לפתוח חדר", func():
			if net.my_name == "": net.my_name = "שחקן 1"
			_save_settings()
			net.host(), 50)
		_text("או להצטרף עם קוד שקיבלתם:", 30)
		var c := LineEdit.new()
		c.placeholder_text = "ABCD-EFGH"
		c.alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_theme_font_size_override("font_size", 46)
		menu.get_node("list").add_child(c)
		btn.code = c
		btn.join = _item("להצטרף", func():
			if net.my_name == "": net.my_name = "שחקן"
			_save_settings()
			net.join(c.text), 50)
		if net.status != "": _text(net.status, 30, Color(1, 0.75, 0.45))
	else:
		_text(net.status, 30, Color(1, 0.75, 0.45))
		if net.me() == 1:
			if net.code != "":
				_text("קוד לחברים: %s" % net.code, 60, Color(0.6, 1, 0.8))
				_item("להעתיק את הקוד", func(): DisplayServer.clipboard_set(net.code), 32)
			if net.home_code != "": _text("קוד למי שבאותו בית: %s" % net.home_code, 34)
		for id in net.players: _text("●  " + net.players[id].name + ("  (אתם)" if id == net.me() else ""), 36, Color(0.9, 0.9, 0.9))
		if net.me() == 1:
			btn.start = _item("פרק 1: הדירה", func(): net.send("begin", ["story", level]), 42)
			btn.start3 = _item("פרק 2: שוק הזיכרונות", func(): net.send("begin", ["market", level, randi() % 90000 + 2]), 42)
			btn.start5 = _item("פרק 3: באים לקחת אותו", func(): net.send("begin", ["defend", level]), 42)
			if net.players.size() > 1: btn.start4 = _item("הטלפון החם", func(): net.send("begin", ["hot", level]), 38)
			btn.start2 = _item("להתחיל ״מה נמחק?״", func(): net.send("begin", ["rounds", level]), 38)
	_item("חזרה", func():
		net.leave()
		net.status = ""
		_page("main"))

func _feat_count() -> int:
	var n := 0
	for f in FEATS: n += int(load_value("feats", f, false))
	return n

func achieve(id: String) -> void:
	if load_value("feats", id, false): return
	save_value("feats", id, true)
	toast.text = "הישג: " + FEATS[id]
	toast.modulate.a = 1
	create_tween().tween_property(toast, "modulate:a", 0.0, 1.2).set_delay(4.0)

var toast: Label
var store := ConfigFile.new()
var store_read := false
func load_value(sec: String, key: String, def = null):
	if not store_read:
		store_read = true
		store.load("user://save.cfg")
	return store.get_value(sec, key, def)

func save_value(sec: String, key: String, v) -> void:
	load_value(sec, key, 0)
	store.set_value(sec, key, v)
	store.save("user://save.cfg")

func checkpoint() -> void:
	if net.online: return
	save_value("story", "state", state)
	save_value("story", "level", level)
	save_value("story", "clock", clock_t)

var stay := false          # the tests stay in place
func to_menu() -> void:
	if stay: return
	net.leave()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().reload_current_scene()

func _load_settings() -> void:
	var c := ConfigFile.new()
	c.load("user://settings.cfg")
	quality = c.get_value("video", "quality", 2)
	target_fps = c.get_value("video", "target", 60)
	fps_on = c.get_value("video", "fps", true)
	level = c.get_value("game", "level", 1)
	pl.sens = c.get_value("game", "sens", 0.0021)
	net.my_name = c.get_value("game", "name", "")
	AudioServer.set_bus_volume_db(0, linear_to_db(c.get_value("game", "volume", 1.0)))

func _quality(q: int) -> void:
	quality = q
	if btn.has("quality"): btn.quality.text = "גרפיקה: " + ["קלה", "בינונית", "מלאה"][q]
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
var calm := 3.0
var fps_label: Label
var fps_on := true
func menu_back() -> void:
	menu.visible = true
	black.color.a = 0.42
	menu_cam.current = true
	_page("main")

func _smooth(dt: float) -> void:
	if benching: return
	if fps_label: fps_label.text = "%d FPS" % Engine.get_frames_per_second() if fps_on else ""
	if DisplayServer.get_name() == "headless" or paused or state == "menu": return
	# judge by the graphics card's own time: the screen's refresh hides how much room is left
	var vp := get_viewport()
	slow = lerpf(slow, RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid()), 0.05)
	calm -= dt
	if slow <= 0.0 or calm > 0: return
	var want := 1000.0 / target_fps
	if slow > want * 0.92 and scale_now > 0.6: scale_now = maxf(0.6, scale_now * clampf(sqrt(want * 0.8 / slow), 0.8, 0.97))
	elif slow < want * 0.6 and scale_now < scale_max: scale_now = minf(scale_max, scale_now + 0.05)
	else: return
	calm = 1.2
	vp.scaling_3d_scale = scale_now

func _save_settings() -> void:
	if state == "": return
	var c := ConfigFile.new()
	c.load("user://settings.cfg")
	c.set_value("video", "quality", quality)
	c.set_value("video", "fps", fps_on)
	c.set_value("game", "level", level)
	c.set_value("video", "target", target_fps)
	c.set_value("game", "sens", pl.sens)
	c.set_value("game", "name", net.my_name)
	c.set_value("game", "volume", db_to_linear(AudioServer.get_bus_volume_db(0)))
	c.save("user://settings.cfg")

func _go() -> void: event("begin", ["story", level])

func _enter() -> void:
	pl.cam.current = true
	black.color.a = 1.0
	menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	net.mic_on()
	var i: int = maxi(0, net.players.keys().find(net.me())) if net.online else 0
	pl.global_position = Vector3(-3.0 + [0.0, 0.75, -0.75, 1.3][i], World.F + 0.02, -4.2 + [0.0, 0.1, 0.1, 0.25][i])

## Back to where the story stopped last time.
func _resume(at: String) -> void:
	level = load_value("story", "level", level)
	clock_t = load_value("story", "clock", clock_t)
	_enter()
	gran = 2
	state = at
	create_tween().tween_property(black, "color:a", 0.0, 2.0)
	pl.frozen = false
	if at in ["bedroom", "leave", "street"]:
		_swing(w.bedroom_door, -96)
		for m in 4: seen["mark%d" % (m + 1)] = true
	if at in ["leave", "street"]:
		words_done = true
		_swing(w.entry_door, 100)
	match at:
		"search": gran = 0
		"bedroom": pl.global_position = Vector3(-3.4, World.F + 0.05, -5.7)
		"leave": pl.global_position = Vector3(2.2, World.F + 0.05, -5.7)
		"street":
			pl.global_position = Vector3(7.6, 0.05, -4.6)
			await wait(3.0)
			payring.play()

func _begin(mode := "story", sd := 1) -> void:
	_enter()
	if mode == "defend":
		defense.begin()
		return
	if mode == "market":
		market.begin(sd)
		return
	if mode == "hot":
		pl.frozen = false
		create_tween().tween_property(black, "color:a", 0.0, 1.5)
		hot.begin()
		return
	if mode == "rounds":
		pl.frozen = false
		state = "rounds"
		create_tween().tween_property(black, "color:a", 0.0, 2.0)
		rounds.begin()
		return
	state = "wake"
	hint.position.y = 420
	for l in INTRO:
		snd("dial", pl.global_position + Vector3.UP, -4)
		show_hint((hint.text + "\n" if l != INTRO[0] else "") + l, 99)
		await wait(1.9)
	await wait(1.4)
	hint_t = 0
	await wait(0.9)
	hint.position.y = 235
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
	if on: _page("main")
	black.color.a = 0.8 if on else 0.0
	pl.frozen = on
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if on else Input.MOUSE_MODE_CAPTURED

## What the chosen level changes while you play.
func _level_rules(dt: float) -> void:
	if state == "menu" or paused: return
	if level == 2:
		if pl.torch_on: battery -= dt / 80.0
		else: battery = minf(1.0, battery + dt / 45.0)
		if battery <= 0:
			battery = 0.0
			pl.set_torch(false)
			show_hint("הסוללה נגמרה. לתת לפנס לנוח", 4)
		if state in ["search", "bedroom", "leave"] and clock_t > 3 * 3600 + 33 * 60:
			state = "over"
			pl.frozen = true
			black.color.a = 1
			snd("chime", pl.global_position, 2)
			show_hint("03:33. נשכחתם.", 9999)
			get_tree().create_timer(5.0).timeout.connect(to_menu)
	elif state == "search" and not busy:
		# quietly help somebody who is stuck
		stuck_t = stuck_t + dt if seen.size() == stuck_n else 0.0
		stuck_n = seen.size()
		if stuck_t > (45.0 if level == 0 else 100.0):
			stuck_t = 0.0
			for i in 4:
				if not seen.has("mark%d" % (i + 1)):
					show_hint(["בסלון, על הקיר בין הארון הגדול לפתח. לכבות שם את האור", "במטבח, על הקיר מעל השידה, ליד לוח השנה. לכבות שם את האור", "במסדרון, על הקיר מול הפתח של הסלון. לכבות שם את האור", "במחסן, על הקיר משמאל. לכבות את הפנס"][i], 9)
					break
	# a mark over the thing that matters now
	var at = null
	if level < 2 and net.erased != net.me():
		match state:
			"ringing": at = w.phone.global_position + Vector3(0, 0.42, 0)
			"search":
				if gran == 1: at = w.phone.global_position + Vector3(0, 0.42, 0)
				elif seen.has("mark1") and seen.has("mark2") and seen.has("mark3") and seen.has("mark4"): at = Vector3(-3.72, World.F + 1.35, -6.3)
			"bedroom": at = (w.tape.global_position + Vector3(0, 0.35, 0)) if words_done else (w.notebook.global_position + Vector3(0, 0.3, 0))
			"street": at = w.payphone.global_position + Vector3(0, 1.15, 0)
			"market":
				if market.phase in ["talk", "home"]: at = Vector3(-0.35, 2.05, 17.0) if market._inside(pl.global_position) else Vector3(2.2, 2.0, 12.9)
	beacon.visible = at != null and not busy and not words.visible
	if at != null: beacon.global_position = at + Vector3(0, sin(Time.get_ticks_msec() * 0.004) * 0.03, 0)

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
		elif choosing and e.physical_keycode in [KEY_1, KEY_KP_1]: event("choice", ["y"])
		elif choosing and e.physical_keycode in [KEY_2, KEY_KP_2]: event("choice", ["n"])
		elif words.visible and e.physical_keycode == KEY_ESCAPE: words.close()
		elif e.physical_keycode == KEY_ESCAPE and not state in ["menu", "over", "ending", "wake"]: _pause(not paused)
	if e is InputEventKey and e.pressed and not e.echo and state == "defend" and e.physical_keycode in [KEY_1, KEY_2, KEY_3] and defense.offers.size() > 0: defense.pick(e.physical_keycode - KEY_1)
	if e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_START and not state in ["menu", "over", "ending", "wake"]: _pause(not paused)
		elif state == "defend" and e.button_index in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT]: defense.pick([JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_RIGHT].find(e.button_index))
	if e is InputEventKey and e.pressed and not e.echo and e.physical_keycode == KEY_Q and not paused: market.toss()
	if e is InputEventKey and e.physical_keycode == KEY_V: net.talk = e.pressed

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
			event("code")
		else:
			snd("wrong", w.bedroom_door.global_position + Vector3.UP)
			typed = ""
			_pad_show()

func _unlock() -> void:
	if state != "search": return
	if pad.visible: _close_pad()
	snd("unlock", w.bedroom_door.global_position + Vector3.UP)
	state = "bedroom"
	checkpoint()
	await wait(0.5)
	_swing(w.bedroom_door, -96)

# ------------------------------------------------------------------ hands on things
func _swing(d: Node3D, deg: float) -> void:
	var open: bool = d.get_meta("open")
	d.set_meta("open", not open)
	snd("door_close" if open else "door_open", d.global_position + Vector3.UP, -3, randf_range(0.94, 1.05))
	var tw := create_tween()
	tw.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(d, "rotation_degrees:y", d.get_meta("yaw") + (0.0 if open else deg), 0.55 if open else 1.25)

## One door for everything that changes the world: alone it happens here, online it happens for all.
func event(what: String, args := []) -> void:
	if net.online and state != "menu": net.send(what, args)
	else: _on_event(what, args)

func master() -> bool: return not net.online or net.me() == 1

func _on_event(what: String, args: Array) -> void:
	match what:
		"begin":
			level = args[1]
			_begin(args[0], args[2] if args.size() > 2 else 1)
		"take": market.take(args[0], multiplayer.get_remote_sender_id() if net.online else 1)
		"put": market.put(args[0])
		"give": market.give(args[0])
		"talk": market.talk()
		"caught": market.caught(args[0])
		"alert": market.alert(args[0])
		"stun": if args[0] < market.guards.size(): market.guards[args[0]].stun()
		"noise": market.noise(args[0])
		"hot": hot.give(args[0])
		"wave": defense.start_wave(args[0])
		"flash": defense.on_flash(args[0], args[1], args[2], args[3])
		"fade": defense.fade(args[0])
		"rest": defense.rest(args[0])
		"dazed": defense.dazed(args[0])
		"broom": defense.broom()
		"food": defense.food()
		"dend": defense.lose()
		"boom": hot.boom(args[0])
		"use": if w.uses.has(args[0]) and is_instance_valid(w.uses[args[0]]): _do_use(w.uses[args[0]])
		"seen":
			if not seen.has(args[0]):
				seen[args[0]] = true
				if String(args[0]).begins_with("mark"): snd("dial", pl.global_position + Vector3.UP, -2, 0.7)
				if args[0] == "heights": achieve("tall")
				if seen.size() == 1: show_hint("הסימנים מתחת לספרה: באיזה מקום היא בקוד", 6)
		"code": _unlock()
		"words":
			words_done = true
			if words.visible: words.close()
			show_hint("מאחורי הדף האחרון היו סוללות. הטייפ עובד", 5)
			achieve("words")
		"choice": if choice == "": choice = args[0]
		"round": rounds.set_round(args[0])
		"gap": rounds.on_gap(args[0])
		"wrong": rounds.on_wrong(args[0])
		"erase": _erase(args[0])
		"found": _found(args[0])

func _erase(id: int) -> void:
	net.erased = id
	snd("sting", pl.global_position, -4)
	if id == net.me():
		show_hint("הם לא רואים אותך. הם לא שומעים אותך.\nתזיז דברים. תדליק אור. תוכיח שאתה כאן.", 9999)
		lens.set_shader_parameter("fear", 0.3)
	else:
		if net.bodies.has(id): net.bodies[id].erase(true)
		var n: int = net.players.size() - 1
		show_hint("אתם %s. תמיד הייתם %s." % [["", "אחד", "שניים", "שלושה"][n], ["", "אחד", "שניים", "שלושה"][n]], 7)
	get_tree().create_timer(150.0).timeout.connect(func(): if net.erased == id and master(): event("found", [id]))

func _found(id: int) -> void:
	if net.erased != id: return
	net.erased = 0
	hint_t = 0
	snd("good", pl.global_position + Vector3.UP, 0)
	if net.bodies.has(id): net.bodies[id].erase(false)
	show_hint("רואים אותך!" if id == net.me() else "רגע. %s. איך שכחנו?" % net.players.get(id, {"name": ""}).name, 5)
	if state == "leave" and not w.entry_door.get_meta("open"):
		snd("unlock", w.entry_door.global_position + Vector3.UP, 4)
		_swing(w.entry_door, 100)

func _used(a: Area3D) -> void:
	var kind: String = a.get_meta("kind")
	if kind == "thing": rounds.press(a.get_meta("data"))
	elif kind == "look": _look(a.get_meta("data"))
	elif kind == "jar":
		if market.phase == "talk": show_hint("קודם לדבר עם סבתא מזל, בחנות", 4)
		else: event("take", [a.get_meta("data")])
	elif kind == "mazal": event("talk") if market.mine < 0 else event("give", [market.mine])
	elif kind == "moti2": market.speak_moti()
	elif kind == "notebook":
		if state != "bedroom": show_hint("מחברת ישנה.", 3)
		elif words_done: show_hint("המחברת של ערן. כל המילים מחוברות.", 3)
		else: words.open()
	elif kind == "door" and a.get_meta("data") == "bedroom" and state == "search": _door("bedroom", a.get_meta("node"))
	else: event("use", [a.get_meta("uid")])

func _do_use(a: Area3D) -> void:
	var n: Node3D = a.get_meta("node")
	match a.get_meta("kind"):
		"switch":
			var r: String = a.get_meta("data")
			w.set_room(r, not w.room_on[r])
			snd("switch", n.global_position, -4)
		"door": _door(a.get_meta("data"), n)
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
			if state == "bedroom" and not words_done: show_hint("אין בו סוללות. ערן השאיר מחברת ליד המיטה", 5)
			elif state == "bedroom" and not busy: _tape()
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
			if state == "leave" and net.erased != 0: show_hint("הדלת לא נפתחת. מישהו חסר.", 4)
			elif state in ["leave", "street"]: _swing(d, 100)
			else:
				snd("locked", d.global_position + Vector3.UP)
				show_hint("נעול. מבחוץ.")
		"store": _swing(d, -78)
		"shop":
			if state == "market": _swing(d, -98)
			else:
				snd("locked", d.global_position + Vector3.UP)
				show_hint("פיצוחי מזל. סגור. אבל דולק שם אור.", 4)
		"moti": _moti_door()
		"street":
			_swing(d, -105)
			if state == "leave":
				state = "street"
				checkpoint()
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
	achieve("gran")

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
	checkpoint()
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
	state = "leave"
	busy = false
	checkpoint()
	if net.online and net.players.size() > 1:
		# the door will not open while somebody is missing
		if master(): event("erase", [net.players.keys().pick_random()])
		return
	snd("unlock", w.entry_door.global_position + Vector3.UP, 4)
	_swing(w.entry_door, 100)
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
	if net.online: back = Vector3(0.35, 0, 1)
	var near := w.payphone.global_position + Vector3(0, 0, 0.9) if net.online else pl.global_position
	eran.global_position = Vector3(clampf(near.x + back.x * 2.3, -30, 5), 0.0, clampf(near.z + back.z * 2.3, 0.7, 2.9))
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
	hint.position.y = 235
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
	achieve("end")
	if level == 2: achieve("brave")
	if net.online and net.players.size() == 4: achieve("four")
	save_value("story", "state", "")
	show_hint("סוף הפרק הראשון\nבבוקר אף אחד לא זכר שהיה ערן. חוץ מכם.", 9999)
	state = "over"
	await wait(5.0)
	to_menu()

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
		achieve("plate")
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
	if noise == 4: achieve("broom")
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
		"rounds": t = rounds.text()
		"market": t = market.text()
		"hot": t = hot.text()
		"defend": t = defense.text()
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
		"bedroom": t = "להפעיל את הטייפ בחדר" if words_done else "לפתור את המחברת של ערן, על השידה ליד המיטה"
		"leave": t = "מישהו חסר. לכבות אורות ולחפש אותו" if net.erased != 0 and net.erased != net.me() else "לצאת מהבניין"
		"street": t = "לענות לטלפון הציבורי ברחוב"
	if level == 2 and not state in ["over", "market", "hot", "rounds", "defend"] and t != "":
		t += "\n[font_size=28][color=#ff9a80]%02d:%02d  ·  סוללה %d%%[/color][/font_size]" % [int(clock_t / 60) % 60 if false else int(fmod(clock_t, 3600) / 60), int(fmod(clock_t, 60)), int(battery * 100)]
	var full := "[left]%s[/left]" % t if t != "" else ""
	if goal.text != full: goal.text = full
	goal.visible = t != "" and not pad.visible and not menu.visible and not words.visible

## Nothing solid between the eyes and a trace on the wall.
func _clear(m: Node3D) -> bool:
	var q := PhysicsRayQueryParameters3D.create(pl.cam.global_position, m.global_position + m.global_basis.z * 0.12, 1, [pl.get_rid()])
	return pl.get_world_3d().direct_space_state.intersect_ray(q).is_empty()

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
	_level_rules(dt)
	_smooth(dt)
	if state == "menu" and menu_cam:
		var mt := Time.get_ticks_msec() * 0.00006
		menu_cam.look_at_from_position(Vector3(10.5 + sin(mt) * 1.2, 1.55, 9.2), Vector3(-6.0, 4.2 + sin(mt * 1.7) * 0.4, 4.0))
	if not paused and state != "menu": clock_t += dt * 1.15
	if w.clock_hands.has("s"):
		w.clock_hands["s"].rotation.z = -floorf(fmod(clock_t, 60)) / 60.0 * TAU
	hint_t -= dt
	hint.modulate.a = move_toward(hint.modulate.a, 0.8 if hint_t > 0 else 0.0, dt * 1.2)
	# aiming
	var t := pl.target
	dot.modulate.a = 0.0 if pl.frozen else (1.0 if t else 0.35)
	prompt.text = PROMPT.get(t.get_meta("kind"), "") if t and not (t.get_meta("kind") == "phone" and state != "ringing" and gran != 1) and not (t.get_meta("kind") == "tape" and state != "bedroom") and not (t.get_meta("kind") == "payphone" and state != "street") else ""
	prompt.offset_top = 130.0 if t and t.get_meta("kind") == "jar" else 34.0
	if state == "defend" and t and t.get_meta("kind") == "door": prompt.text = ""
	if t and t.get_meta("kind") == "jar": prompt.text = market.label(t.get_meta("data")) + "\nלקחת"
	# darkness is local: what matters is the lamp of that room, and where the torch points
	var here := _room_at(pl.global_position)
	var lit: bool = pl.torch_on or w.room_on.get(here, false) or here == "stairs"
	dark = move_toward(dark, 0.0 if lit else 1.0, dt * (4.0 if lit else 0.7))
	for m in w.marks:
		if state == "rounds":
			m.material_override.set_shader_parameter("dark", 0.0)
			continue
		var id: String = m.get_meta("id")
		var room: String = MARK_ROOM[id]
		var to: Vector3 = m.global_position - pl.cam.global_position
		var facing := to.normalized().dot(-pl.cam.global_basis.z)
		var on: bool = w.room_on.get(room, false) or (pl.torch_on and (facing > 0.75 or to.length() < 1.5))
		var d: float = move_toward(m.get_meta("dark", 0.0), 0.0 if on else 1.0, dt * (4.0 if on else 0.7))
		m.set_meta("dark", d)
		m.material_override.set_shader_parameter("dark", smoothstep(0.1, 0.9, d))
		if d > 0.7 and not seen.has(id) and to.length() < 5.5 and facing > 0.8 and _clear(m):
			if state == "search" and not m.has_meta("sent"):
				m.set_meta("sent", true)
				event("seen", [id])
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
	# outdoors the torch's shadow costs millions of triangles a frame and hides right behind what casts it
	var at := pl.global_position
	var indoors := (at.z < 0.0 and at.x < 6.1) or (at.z > 13.3 and at.x > -2.7 and at.x < 3.3)
	pl.light.shadow_enabled = indoors and quality > 0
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
