class_name Avatar
extends Node3D
## Another player, as the others see them.
var body: Actor
var torch: SpotLight3D
var tag: Label3D
var to := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var flags := 0
var speed := 0.0
var gest := ""
var out: AudioStreamPlayer3D
var gen: AudioStreamGeneratorPlayback
var loud := 0.0
var spook: ShaderMaterial
var gone := false

func setup(look: String, nm: String) -> void:
	body = Actor.make("res://assets/chars/%s.glb" % look)
	body.rotation.y = PI
	add_child(body)
	if Lit.ready():
		for m in body.find_children("*", "MeshInstance3D", true, false): Optimize.convert_node(m)
	torch = SpotLight3D.new()
	torch.spot_range = 13
	torch.spot_angle = 28
	torch.light_energy = 4.0
	torch.light_color = Color(1, 0.93, 0.8)
	torch.position = Vector3(0.2, 1.3, -0.35)
	torch.visible = false
	add_child(torch)
	tag = Label3D.new()
	tag.text = nm
	tag.position.y = 2.02
	tag.pixel_size = 0.0022
	tag.font_size = 56
	tag.outline_size = 14
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.font = load("res://assets/fonts/rubik-hebrew-500-normal.woff2")
	tag.modulate.a = 0.8
	add_child(tag)
	out = AudioStreamPlayer3D.new()
	var s := AudioStreamGenerator.new()
	s.mix_rate = 16000
	s.buffer_length = 0.5
	out.stream = s
	out.unit_size = 4.0          # near voices are clear, far ones fade: that is half the fun
	out.max_distance = 26
	out.position.y = 1.6
	out.bus = "Room"
	add_child(out)
	out.play()
	gen = out.get_stream_playback()

func target(p: Vector3, y: float, pt: float, f: int, g: String) -> void:
	if global_position.distance_to(p) > 4: global_position = p
	to = p
	yaw = y
	pitch = pt
	flags = f
	if g != "" and g != gest: body.play({"wave": "wave_m", "thumb": "shrug"}.get(g, "look"))
	gest = g

func hear(d: PackedByteArray) -> void:
	if gen == null: return
	var x := Net.unpack(d)
	if gen.can_push_buffer(x.size()): gen.push_buffer(x)
	loud = 1.0

func ghostly(k: float) -> void:
	if spook == null:
		spook = ShaderMaterial.new()
		spook.shader = load("res://scripts/ghost.gdshader")
	visible = k > 0.05
	tag.visible = false
	torch.visible = false
	spook.set_shader_parameter("dark", k)
	for m in body.find_children("*", "MeshInstance3D", true, false): m.material_override = spook

func erase(on: bool) -> void:
	gone = on
	visible = not on
	tag.visible = not on
	if not on:
		for m in body.find_children("*", "MeshInstance3D", true, false): m.material_override = null

func _process(dt: float) -> void:
	var before := global_position
	global_position = global_position.lerp(to, 1.0 - exp(-dt * 14.0))
	rotation.y = lerp_angle(rotation.y, yaw, 1.0 - exp(-dt * 14.0))
	speed = lerpf(speed, before.distance_to(global_position) / maxf(dt, 0.001), 0.2)
	if not gone: torch.visible = bool(flags & 1)
	torch.rotation.x = pitch
	body.scale.y = lerpf(body.scale.y, 0.72 if flags & 2 else 1.0, dt * 8)
	body.fps = 15.0 if body.clip != "walk_m" else clampf(speed * 13.0, 8, 44)
	if speed > 0.5 and body.clip in ["idle_m", "look"]: body.play("walk_m", "walk_m")
	elif speed < 0.25 and body.clip == "walk_m": body.play("idle_m")
	body.look_at_pos = global_transform * Vector3(0, 1.62 + tan(pitch) * 3.0, -3.0)
	loud = maxf(0, loud - dt * 3)
	tag.modulate = Color(0.6, 1, 0.8, 0.95) if loud > 0 else Color(1, 1, 1, 0.75)
