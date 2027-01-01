extends Node
## Developer tool: writes the level's triangles and lamps for tools/bake_light.py.
## godot --headless --path . res://bake_export.tscn -- /tmp/bake
func _ready() -> void:
	var out: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute(out)
	var w := World.new()
	w.raw = true
	add_child(w)
	var pos := FileAccess.open(out + "/tris.f32", FileAccess.WRITE)
	var ids := FileAccess.open(out + "/mat.i32", FileAccess.WRITE)
	var mats := []
	var seen := {}
	var n := 0
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		if not mi.is_visible_in_tree() or mi.mesh == null: continue
		var p: Node = mi
		var skip := false
		while p != w:
			if p is RigidBody3D or p.is_in_group("nobake"): skip = true
			p = p.get_parent()
		if skip: continue
		for s in mi.mesh.get_surface_count():
			var m: Material = mi.get_active_material(s)
			if m is ShaderMaterial and not m.has_meta("ground"): continue
			if m is BaseMaterial3D and m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA: continue
			if not seen.has(m):
				seen[m] = mats.size()
				var c := Color(0.25, 0.24, 0.22)
				var t := ""
				if m is BaseMaterial3D:
					c = m.albedo_color
					if m.albedo_texture: t = m.albedo_texture.resource_path
				else: c = Color(0.16, 0.155, 0.15)
				mats.append({"c": [c.r, c.g, c.b], "t": t, "scissor": m is BaseMaterial3D and m.transparency != 0})
			var a: Array = mi.mesh.surface_get_arrays(s)
			var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var ix = a[Mesh.ARRAY_INDEX]
			var tri := PackedVector3Array()
			var gt: Transform3D = mi.global_transform
			if ix == null or ix.size() == 0: tri = gt * v
			else:
				var tv: PackedVector3Array = gt * v
				tri.resize(ix.size())
				for i in ix.size(): tri[i] = tv[ix[i]]
			pos.store_buffer(tri.to_byte_array())
			var id := PackedInt32Array()
			id.resize(tri.size() / 3)
			id.fill(seen[m])
			ids.store_buffer(id.to_byte_array())
			n += tri.size() / 3
	var lights := []
	for l in w.find_children("*", "Light3D", true, false):
		var g := "always"
		for r in ["living", "kitchen", "hall", "bedroom"]: if l in w.rooms[r]: g = r
		if l.has_meta("fridge"): continue
		var d := {"g": g, "c": [l.light_color.srgb_to_linear().r, l.light_color.srgb_to_linear().g, l.light_color.srgb_to_linear().b], "e": l.light_energy, "p": [l.global_position.x, l.global_position.y, l.global_position.z], "d": [-l.global_basis.z.x, -l.global_basis.z.y, -l.global_basis.z.z]}
		if l is OmniLight3D: d.merge({"k": "omni", "r": l.omni_range, "a": l.omni_attenuation})
		elif l is SpotLight3D: d.merge({"k": "spot", "r": l.spot_range, "a": l.spot_attenuation, "angle": l.spot_angle})
		else: d["k"] = "sun"
		lights.append(d)
	FileAccess.open(out + "/scene.json", FileAccess.WRITE).store_string(JSON.stringify({"mats": mats, "lights": lights}))
	print("triangles ", n, " materials ", mats.size(), " lights ", lights.size())
	get_tree().quit()
