class_name Danger
extends Node
## The one who erases. He comes only in the dark: the longer you look for what is gone,
## the closer he gets. Light sends him back.
var g
var near := 0.0        # 0 far, 1 he has you
var daze := 0.0
var step_t := 0.0
var beat_t := 0.0
var catches := 0
var told := false
const SECONDS := [0.0, 30.0, 15.0]   # how long the dark is safe, by level (calm: he never comes)

func active() -> bool:
	return g.level > 0 and g.state in ["search", "rounds"] and not g.busy and not g.paused and not g.pl.frozen

func _process(dt: float) -> void:
	if g == null or g.paused: return
	if active() and g.dark > 0.9: near += dt / SECONDS[g.level]
	else: near = maxf(0, near - dt * 0.4)
	g.lens.set_shader_parameter("fear", maxf(smoothstep(0.35, 1.0, near), maxf(g.market.alarm, daze)))
	daze = maxf(0.0, daze - dt * 0.6)
	if near > 0.3 and g.dark > 0.5:
		step_t -= dt
		if step_t < 0:
			step_t = lerpf(1.5, 0.42, near)
			var back: Vector3 = g.pl.global_basis.z * lerpf(7.0, 1.2, near) + g.pl.global_basis.x * randf_range(-1, 1)
			g.snd("step%d" % (randi() % 6), g.pl.global_position + back, lerpf(-12, 3, near), 0.72)
		if not told:
			told = true
			g.show_hint("מישהו מתקרב. הוא בא רק בחושך. להדליק אור!", 5)
	if near > 0.55:
		beat_t -= dt
		if beat_t < 0:
			beat_t = lerpf(1.0, 0.45, near)
			g.snd("heart", g.pl.global_position, lerpf(-10, 2, near))
	if near >= 1.0: caught()

func caught() -> void:
	near = 0.0
	catches += 1
	g.pl.frozen = true
	g.black.color.a = 1.0
	g.snd("sting", g.pl.global_position, 3)
	g.clock_t += 120
	await g.wait(1.6)
	g.pl.drop(0.0)
	g.pl.global_position = Vector3(-3.0, World.F + 0.05, -4.2)
	g.pl.velocity = Vector3.ZERO
	g.pl.set_torch(true)
	if not g.w.room_on["living"]: g.w.set_room("living", true)
	g.create_tween().tween_property(g.black, "color:a", 0.0, 1.6)
	g.show_hint(["לרגע שכחתם איפה הייתם.", "איך הגעתם לסלון?", "מי כיבה את האור? ...מי אתם?"][mini(catches - 1, 2)], 5)
	await g.wait(0.8)
	g.pl.frozen = false
	if g.state == "rounds": g.rounds.lose_heart()
