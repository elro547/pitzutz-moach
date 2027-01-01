extends Node
## Building the street takes a few seconds: say so instead of showing a black window.
func _ready() -> void:
	var c := CanvasLayer.new()
	add_child(c)
	var bg := ColorRect.new()
	bg.color = Color(0.012, 0.011, 0.014)
	c.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var tips := ["מה שנמחק רואים רק בחושך", "מוטי שומע הכול. במיוחד כשזורקים", "שומרים רואים בעיקר מה שמואר", "כשמישהו נמחק, מסתכלים עליו בחושך", "אפשר להאיר להם בפנים"]
	for t in [["03:33", 180, Color(0.86, 0.2, 0.14), -130], [tips.pick_random(), 34, Color(0.75, 0.72, 0.66), 90], ["טוען...", 28, Color(0.5, 0.48, 0.45), 160]]:
		var l := Label.new()
		l.text = t[0]
		l.add_theme_font_size_override("font_size", t[1])
		l.add_theme_color_override("font_color", t[2])
		l.add_theme_font_override("font", load("res://assets/fonts/rubik-hebrew-500-normal.woff2" if t[0] != "03:33" else "res://assets/fonts/rubik-latin-400-normal.woff2"))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		c.add_child(l)
		l.set_anchors_and_offsets_preset(Control.PRESET_HCENTER_WIDE)
		l.offset_top = t[3] - t[1]
		l.offset_bottom = t[3] + t[1]
	for i in 3: await get_tree().process_frame
	var g: Node = load("res://scripts/game.gd").new()
	g.name = "Game"
	add_child(g)
	c.queue_free()
