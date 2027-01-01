extends Node
## Developer tool: walks a camera through the level and saves pictures.
## godot --path . res://shots.tscn -- out_dir name1,name2
const FR := 9
const V := {
	"living": [Vector3(-0.7, 7.6, -3.7), Vector3(-4.4, 6.75, -1.6), 70, true],
	"dining": [Vector3(-4.6, 7.6, -0.7), Vector3(-1.2, 6.9, -3.6), 68, true],
	"kitchen": [Vector3(0.35, 7.6, -4.6), Vector3(2.3, 7.0, -1.0), 72, true],
	"hall": [Vector3(2.5, 7.6, -5.7), Vector3(-5.0, 7.0, -5.7), 66, true],
	"phone": [Vector3(-4.2, 7.35, -5.6), Vector3(-5.3, 6.85, -5.72), 48, true],
	"bedroom": [Vector3(-3.4, 7.6, -6.8), Vector3(-3.8, 6.8, -9.6), 74, true],
	"dark": [Vector3(-1.4, 7.55, -1.4), Vector3(-2.8, 7.4, -4.9), 68, false],
	"stairs": [Vector3(3.6, 7.6, -6.9), Vector3(5.2, 5.6, -2.5), 74, true],
	"stairs2": [Vector3(5.3, 4.6, -6.9), Vector3(3.3, 3.9, -4.0), 74, true],
	"alley": [Vector3(8.4, 1.65, -9.0), Vector3(7.6, 1.4, 2.0), 70, true],
	"street": [Vector3(9.0, 1.65, 1.6), Vector3(-8.0, 2.4, 7.0), 68, true],
	"street2": [Vector3(-3.0, 1.65, 11.8), Vector3(1.5, 5.0, 0.0), 78, true],
	"payphone": [Vector3(-6.9, 1.6, 2.4), Vector3(-8.3, 1.3, 0.4), 60, true],
	"heights": [Vector3(-1.9, 7.55, -5.25), Vector3(-2.6, 7.2, -6.35), 62, true],
	"heightsdark": [Vector3(-1.9, 7.55, -5.25), Vector3(-2.6, 7.2, -6.35), 62, false],
	"fridge": [Vector3(0.75, 7.55, -3.75), Vector3(2.4, 6.9, -4.6), 66, true],
	"bench": [Vector3(-2.2, 1.65, 9.6), Vector3(-5.4, 0.9, 12.4), 66, true],
	"shop": [Vector3(3.4, 1.65, 6.4), Vector3(-0.3, 2.2, 13.0), 72, true],
	"calendar": [Vector3(0.95, 7.55, -4.0), Vector3(0.05, 7.5, -4.7), 58, true],
	"shelf": [Vector3(-3.6, 7.6, -8.6), Vector3(-1.9, 7.0, -7.6), 64, true],
	"roofs": [Vector3(3.0, 1.65, 11.5), Vector3(-8.0, 7.5, -1.0), 74, true],
	"photo": [Vector3(-4.3, 7.6, -5.35), Vector3(-4.85, 7.5, -6.33), 52, true],
	"photodark": [Vector3(-4.3, 7.6, -5.35), Vector3(-4.85, 7.5, -6.33), 52, false],
	"window": [Vector3(-3.4, 7.6, -1.9), Vector3(-1.4, 6.6, 6.0), 62, true],
}
func _ready() -> void:
	var a := OS.get_cmdline_user_args()
	var out: String = a[0]
	var w := World.new()
	add_child(w)
	var cam := Camera3D.new()
	add_child(cam)
	cam.current = true
	for n in (a[1].split(",") if a.size() > 1 else V.keys()):
		var v = V[n]
		cam.fov = v[2]
		cam.look_at_from_position(v[0], v[1])
		for r in w.rooms:
			if r != "street" and r != "stairs": w.set_room(r, v[3])
		RenderingServer.global_shader_parameter_set("gi_on", Vector4.ONE * (1.0 if v[3] else 0.0))
		for m in w.marks: m.material_override.set_shader_parameter("dark", 0.0 if v[3] else 1.0)
		var t := Time.get_ticks_msec()
		for i in FR: await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("%s/%s.png" % [out, n])
		print(n, " ", (Time.get_ticks_msec() - t) / FR, " ms/frame")
	get_tree().quit()
