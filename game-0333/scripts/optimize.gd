class_name Optimize
extends RefCounted
## Turns the level as it was built (1,800 parts, 500 materials) into what a graphics card likes:
## few big meshes, repeated parts drawn in one go, baked bounce light, nothing drawn behind walls.

static func run(w: World) -> void:
	var baked := Lit.ready()
	_boxes(w, baked)
	_repeats(w)
	if baked: _materials(w)
	_lights(w)
	_occluders(w)

static func _moving(n: Node, w: Node3D) -> bool:
	while n != w:
		if n is RigidBody3D or n is AnimatableBody3D or n.is_in_group("moving") or n.has_meta("yaw") or n.has_meta("rest"): return true
		n = n.get_parent()
	return false

## Merge still boxes, by material and by part of the map.
static func _boxes(w: Node3D, baked: bool) -> void:
	var groups := {}
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		if not (mi.mesh is BoxMesh) or _moving(mi, w) or not mi.is_visible_in_tree(): continue
		var m: Material = mi.material_override
		if m == null or (m is BaseMaterial3D and (m.transparency != 0 or m.emission_enabled)): continue
		var p: Vector3 = mi.global_position
		var big: float = mi.mesh.size[mi.mesh.size.max_axis_index()]
		var cell := "flat" if p.y > 5.7 and p.x < 3.05 and p.z < 0 else ("stairs" if p.x > 2.9 and p.x < 6.05 and p.z < 0 else "s%d_%d" % [floori(p.x / 16.0), int(p.z > 6.6)])
		if big > 30: cell = "wide"
		var flat: bool = baked and m is StandardMaterial3D and m.albedo_texture == null and m.normal_texture == null and not m.clearcoat_enabled
		var k := [cell, "flat" if flat else m, mi.cast_shadow]
		if not groups.has(k): groups[k] = []
		groups[k].append(mi)
	for k in groups:
		var v := PackedVector3Array()
		var nn := PackedVector3Array()
		var tg := PackedFloat32Array()
		var col := PackedColorArray()
		var uv := PackedVector2Array()
		var ix := PackedInt32Array()
		for mi in groups[k]:
			var a: Array = mi.mesh.get_mesh_arrays()
			var x: Transform3D = w.global_transform.affine_inverse() * mi.global_transform
			var base := v.size()
			v.append_array(x * (a[Mesh.ARRAY_VERTEX] as PackedVector3Array))
			var nb := x.basis.orthonormalized()
			for q in a[Mesh.ARRAY_NORMAL]: nn.append(nb * q)
			for i in a[Mesh.ARRAY_INDEX]: ix.append(base + i)
			if k[1] is String:
				var m: StandardMaterial3D = mi.material_override
				for i in a[Mesh.ARRAY_VERTEX].size():
					col.append(m.albedo_color.srgb_to_linear())
					uv.append(Vector2(m.roughness, m.metallic))
			for c in mi.get_children(): c.reparent(w, true)
			mi.queue_free()
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = v
		arr[Mesh.ARRAY_NORMAL] = nn
		arr[Mesh.ARRAY_INDEX] = ix
		if k[1] is String:
			arr[Mesh.ARRAY_COLOR] = col
			arr[Mesh.ARRAY_TEX_UV] = uv
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
		var o := MeshInstance3D.new()
		o.mesh = am
		o.material_override = Lit.flat() if k[1] is String else k[1]
		o.cast_shadow = k[2]
		o.name = "merged_" + k[0]
		w.add_child(o)

## The same scan used many times becomes one instanced draw for each stretch of street.
static func _repeats(w: Node3D) -> void:
	var groups := {}
	for mi in w.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.mesh is PrimitiveMesh or String(mi.name).begins_with("merged_") or mi.skin != null or _moving(mi, w) or not mi.is_visible_in_tree(): continue
		if mi.global_position.y > 5.7 and mi.global_position.x < 3.05 and mi.global_position.z < -0.3: continue
		var over := []
		for s in mi.mesh.get_surface_count(): over.append(mi.get_active_material(s))
		var lit := false
		for m in over: if m is BaseMaterial3D and m.emission_enabled: lit = true
		if lit: continue
		var p: Vector3 = mi.global_position
		var k := [mi.mesh, over, floori(p.x / 16.0), int(p.z > 6.6), mi.cast_shadow]
		if not groups.has(k): groups[k] = []
		groups[k].append(mi)
	for k in groups:
		if groups[k].size() < 3: continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		var mesh: Mesh = k[0]
		var same := true
		for s in mesh.get_surface_count(): same = same and mesh.surface_get_material(s) == k[1][s]
		if not same:
			mesh = mesh.duplicate()
			for s in mesh.get_surface_count(): mesh.surface_set_material(s, k[1][s])
		mm.mesh = mesh
		mm.instance_count = groups[k].size()
		for i in groups[k].size():
			var mi: MeshInstance3D = groups[k][i]
			mm.set_instance_transform(i, w.global_transform.affine_inverse() * mi.global_transform)
			mi.visible = false
			mi.queue_free()
		var o := MultiMeshInstance3D.new()
		o.multimesh = mm
		o.cast_shadow = k[4]
		w.add_child(o)

static func _materials(w: Node) -> void:
	for n in w.find_children("*", "GeometryInstance3D", true, false): convert_node(n)

static func convert_node(n: Node) -> void:
	if n is MeshInstance3D and n.mesh:
		if n.material_override: n.material_override = Lit.of(n.material_override)
		else:
			for s in n.mesh.get_surface_count():
				var m: Material = n.get_active_material(s)
				var l := Lit.of(m)
				if l != m: n.set_surface_override_material(s, l)
	elif n is MultiMeshInstance3D:
		var mesh: Mesh = n.multimesh.mesh.duplicate()
		for s in mesh.get_surface_count(): mesh.surface_set_material(s, Lit.of(mesh.surface_get_material(s)))
		n.multimesh.mesh = mesh

## Equal slots: with the default mix, lamps keep swapping between big and small slots,
## and every swap redraws a whole shadow.
static func shadow_slots(vp: Viewport, size: int) -> void:
	vp.positional_shadow_atlas_size = size
	vp.positional_shadow_atlas_16_bits = true
	for q in 4: vp.set_positional_shadow_atlas_quadrant_subdiv(q, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16)

static func _lights(w: World) -> void:
	shadow_slots(w.get_viewport(), 4096)
	# still lamps with still shadows cost nothing after the first frame: keep restless things out of them
	for n in w.find_children("*", "GeometryInstance3D", true, false):
		# anything animated by its shader (wet ground, traces) would redraw the shadows every frame
		var mo: Material = n.material_override
		if mo is ShaderMaterial and mo.shader.code.contains("TIME"): n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bb: AABB = n.get_aabb()
		if bb.size.length() < 0.16: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if bb.size.length() < 0.5 and n is MeshInstance3D: 
			n.visibility_range_end = 16.0 + bb.size.length() * 30.0
			n.visibility_range_end_margin = 2.0
	for l in w.find_children("*", "Light3D", true, false):
		if l is DirectionalLight3D: l.shadow_enabled = false
		else:
			l.distance_fade_enabled = true
			l.distance_fade_begin = 26.0 if l.global_position.y < 5.7 else 15.0
			l.distance_fade_length = 6.0
			l.distance_fade_shadow = 18.0 if l.global_position.y < 5.7 else 12.0

static func _occluders(w: World) -> void:
	for b in w.occluders:
		var o := OccluderInstance3D.new()
		var s := BoxOccluder3D.new()
		s.size = b.size
		o.occluder = s
		o.transform = b.xf
		w.add_child(o)
