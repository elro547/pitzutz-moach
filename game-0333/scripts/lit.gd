class_name Lit
extends RefCounted
## Materials that read bounced light from the baked volumes instead of computing it live.
## One small shader is written for each combination of features that is really used.

static var shaders := {}
static var cache := {}
static var vols := {}
static var flat_cache: ShaderMaterial

static func ready() -> bool:
	if not vols.is_empty(): return true
	if not FileAccess.file_exists("res://assets/light/light.json"): return false
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/light/light.json"))
	for n in meta:
		var sz: Array = meta[n].size
		var raw := FileAccess.get_file_as_bytes("res://assets/light/%s.bin" % n)
		var x := int(sz[0])
		var y := int(sz[1])
		var z := int(sz[2])
		var per := x * y * 8
		var im: Array[Image] = []
		for i in z * 6: im.append(Image.create_from_data(x, y, false, Image.FORMAT_RGBAH, raw.slice(i * per, (i + 1) * per)))
		var t := ImageTexture3D.new()
		t.create(Image.FORMAT_RGBAH, x, y, z * 6, false, im)
		vols[n] = t
		RenderingServer.global_shader_parameter_set("gi_" + n, t)
		if n == "inside_rooms":
			for g in 4: RenderingServer.global_shader_parameter_set("gi_tint%d" % g, Vector3(meta[n].tint[g][0], meta[n].tint[g][1], meta[n].tint[g][2]))
	RenderingServer.global_shader_parameter_set("gi_on", Vector4.ONE)
	return true

const GI := """
global uniform sampler3D gi_inside_rooms : filter_linear, repeat_disable;
global uniform sampler3D gi_inside_always : filter_linear, repeat_disable;
global uniform sampler3D gi_outside : filter_linear, repeat_disable;
global uniform sampler3D gi_shop : filter_linear, repeat_disable;
global uniform vec4 gi_on;
global uniform vec3 gi_tint0; global uniform vec3 gi_tint1; global uniform vec3 gi_tint2; global uniform vec3 gi_tint3;
vec4 gi_side(sampler3D v, vec3 q, vec3 size, float side) {
	// six volumes stacked along z: stay half a cell away from the neighbours
	float z = clamp(q.z, 0.0, size.z - 1.0) + 0.5 + side * size.z;
	return texture(v, vec3((q.xy + 0.5) / size.xy, z / (size.z * 6.0)));
}
vec3 gi_light(vec3 p, vec3 n) {
	vec3 w = n * n;
	vec3 s = vec3(n.x < 0.0 ? 1.0 : 0.0, n.y < 0.0 ? 3.0 : 2.0, n.z < 0.0 ? 5.0 : 4.0);
	vec3 pi = p + n * 0.15;
	if (pi.x > -5.95 && pi.x < 5.95 && pi.y > -0.05 && pi.y < 8.88 && pi.z > -9.95 && pi.z < -0.18 && (pi.y > 5.9 || (pi.x > 3.0 && pi.z > -7.35))) {
		vec3 q = (pi - vec3(-6.2, -0.15, -10.25)) / 0.24;
		vec3 size = vec3(53.0, 40.0, 44.0);
		vec4 r = (gi_side(gi_inside_rooms, q, size, s.x) * w.x + gi_side(gi_inside_rooms, q, size, s.y) * w.y + gi_side(gi_inside_rooms, q, size, s.z) * w.z) * gi_on;
		vec3 a = gi_side(gi_inside_always, q, size, s.x).rgb * w.x + gi_side(gi_inside_always, q, size, s.y).rgb * w.y + gi_side(gi_inside_always, q, size, s.z).rgb * w.z;
		return a + gi_tint0 * r.x + gi_tint1 * r.y + gi_tint2 * r.z + gi_tint3 * r.w;
	}
	if (pi.x > -2.69 && pi.x < 3.27 && pi.y > -0.05 && pi.y < 3.2 && pi.z > 13.42 && pi.z < 18.25) {
		vec3 q = (pi - vec3(-2.9, -0.15, 13.0)) / 0.24;
		vec3 size = vec3(28.0, 17.0, 24.0);
		return gi_side(gi_shop, q, size, s.x).rgb * w.x + gi_side(gi_shop, q, size, s.y).rgb * w.y + gi_side(gi_shop, q, size, s.z).rgb * w.z;
	}
	vec3 q = p + n * 0.6 - vec3(-43.0, -0.4, -13.0);
	vec3 size = vec3(87.0, 15.0, 30.0);
	return gi_side(gi_outside, q, size, s.x).rgb * w.x + gi_side(gi_outside, q, size, s.y).rgb * w.y + gi_side(gi_outside, q, size, s.z).rgb * w.z;
}
"""

static func _chan(c: int) -> String: return ["r", "g", "b", "a"][mini(c, 3)]

static func of(src: Material) -> Material:
	if not (src is StandardMaterial3D or src is ORMMaterial3D) or not ready(): return src
	if cache.has(src): return cache[src]
	var m: BaseMaterial3D = src
	# lamps, lit windows, glass and effects keep their own simple materials
	if m.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED or m.emission_enabled or m.billboard_mode != 0 or m.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA: return src
	var tri := m.uv1_triplanar
	var f := {
		"alb": m.albedo_texture != null, "nor": m.normal_enabled and m.normal_texture != null, "rou": m.roughness_texture != null, "met": m.metallic_texture != null,
		"ao": m.ao_enabled and m.ao_texture != null, "cut": m.transparency != 0, "two": m.cull_mode == BaseMaterial3D.CULL_DISABLED, "tri": tri, "coat": m.clearcoat_enabled,
		"rc": _chan(m.roughness_texture_channel), "mc": _chan(m.metallic_texture_channel), "ac": _chan(m.ao_texture_channel),
		# glTF packs these three in one picture: read it once
		"one": m.roughness_texture != null and (m.metallic_texture == null or m.metallic_texture == m.roughness_texture) and (m.ao_texture == null or not m.ao_enabled or m.ao_texture == m.roughness_texture),
	}
	var key := str(f)
	if not shaders.has(key):
		var s := Shader.new()
		s.code = _code(f)
		shaders[key] = s
	var o := ShaderMaterial.new()
	o.shader = shaders[key]
	o.set_shader_parameter("tint", m.albedo_color)
	o.set_shader_parameter("rough", m.roughness)
	o.set_shader_parameter("metal", m.metallic)
	o.set_shader_parameter("spec", m.metallic_specular)
	if f.alb: o.set_shader_parameter("t_alb", m.albedo_texture)
	if f.nor:
		o.set_shader_parameter("t_nor", m.normal_texture)
		o.set_shader_parameter("depth", m.normal_scale)
	if f.rou: o.set_shader_parameter("t_rou", m.roughness_texture)
	if f.met and not f.one: o.set_shader_parameter("t_met", m.metallic_texture)
	if f.ao and not f.one: o.set_shader_parameter("t_ao", m.ao_texture)
	if f.cut: o.set_shader_parameter("cut", m.alpha_scissor_threshold)
	if f.coat: o.set_shader_parameter("coat", m.clearcoat)
	o.set_shader_parameter("uvs", m.uv1_scale)
	o.set_shader_parameter("uvo", m.uv1_offset)
	o.resource_name = m.resource_name
	cache[src] = o
	return o

static func _code(f: Dictionary) -> String:
	var c := "shader_type spatial;\nrender_mode %s;\n" % ("cull_disabled" if f.two else "cull_back")
	c += GI
	c += "uniform vec4 tint : source_color = vec4(1.0);\nuniform float rough = 1.0;\nuniform float metal = 0.0;\nuniform float spec = 0.5;\nuniform vec3 uvs = vec3(1.0);\nuniform vec3 uvo = vec3(0.0);\n"
	var flt := "filter_linear_mipmap_anisotropic, repeat_enable"
	if f.alb: c += "uniform sampler2D t_alb : source_color, %s;\n" % flt
	if f.nor: c += "uniform sampler2D t_nor : hint_normal, %s;\nuniform float depth = 1.0;\n" % flt
	if f.rou: c += "uniform sampler2D t_rou : %s;\n" % flt
	if f.met and not f.one: c += "uniform sampler2D t_met : %s;\n" % flt
	if f.ao and not f.one: c += "uniform sampler2D t_ao : %s;\n" % flt
	if f.cut: c += "uniform float cut = 0.5;\n"
	if f.coat: c += "uniform float coat = 0.5;\n"
	c += "varying vec3 wp;\nvarying vec3 wn;\nvoid vertex() {\n	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;\n	wn = normalize(mat3(MODEL_MATRIX) * NORMAL);\n"
	if not f.tri: c += "	UV = UV * uvs.xy + uvo.xy;\n"
	c += "}\nvoid fragment() {\n"
	if f.tri:
		# walls are flat: look along the strongest axis only, a third of the texture reads
		c += "	vec3 an = abs(wn);\n	vec3 q = wp * uvs;\n	vec2 uv; vec3 tx; vec3 ty;\n"
		c += "	if (an.y > an.x && an.y > an.z) { uv = q.xz; tx = vec3(1,0,0); ty = vec3(0,0,-1); }\n	else if (an.x > an.z) { uv = vec2(q.z, -q.y); tx = vec3(0,0,1); ty = vec3(0,1,0); }\n	else { uv = vec2(q.x, -q.y); tx = vec3(1,0,0); ty = vec3(0,1,0); }\n"
	else: c += "	vec2 uv = UV;\n"
	c += "	vec4 a = tint%s;\n" % (" * texture(t_alb, uv)" if f.alb else "")
	if f.cut: c += "	if (a.a < cut) discard;\n"
	c += "	ALBEDO = a.rgb;\n"
	if f.rou: c += "	vec4 orm = texture(t_rou, uv);\n	ROUGHNESS = rough * orm.%s;\n" % f.rc
	else: c += "	ROUGHNESS = rough;\n"
	if f.met: c += "	METALLIC = metal * %s.%s;\n" % ["orm" if f.one else "texture(t_met, uv)", f.mc]
	else: c += "	METALLIC = metal;\n"
	if f.ao: c += "	AO = %s.%s;\n	AO_LIGHT_AFFECT = 0.25;\n" % ["orm" if f.one else "texture(t_ao, uv)", f.ac]
	c += "	SPECULAR = spec;\n"
	if f.coat: c += "	CLEARCOAT = coat;\n	CLEARCOAT_ROUGHNESS = 0.08;\n"
	c += "	vec3 n = normalize(wn)%s;\n" % (" * (FRONT_FACING ? 1.0 : -1.0)" if f.two else "")
	if f.nor:
		c += "	vec3 nm = texture(t_nor, uv).xyz * 2.0 - 1.0;\n	nm.xy *= depth;\n"
		if f.tri: c += "	n = normalize(n + tx * nm.x + ty * nm.y);\n	NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);\n"
		else: c += "	nm.z = sqrt(max(0.0, 1.0 - dot(nm.xy, nm.xy)));\n	NORMAL = normalize(TANGENT * nm.x + BINORMAL * nm.y + NORMAL * nm.z);\n	n = normalize((INV_VIEW_MATRIX * vec4(NORMAL, 0.0)).xyz);\n"
	c += "	IRRADIANCE = vec4(gi_light(wp, n), 1.0);\n}\n"
	return c

## Plain coloured boxes share one material: colour in the vertex, roughness and metal in UV.
static func flat() -> Material:
	if flat_cache == null:
		var s := Shader.new()
		s.code = "shader_type spatial;\n" + GI + """varying vec3 wp; varying vec3 wn;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; wn = normalize(mat3(MODEL_MATRIX) * NORMAL); }
void fragment() { ALBEDO = COLOR.rgb; ROUGHNESS = UV.x; METALLIC = UV.y; IRRADIANCE = vec4(gi_light(wp, normalize(wn)), 1.0); }
"""
		flat_cache = ShaderMaterial.new()
		flat_cache.shader = s
	return flat_cache
