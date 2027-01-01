shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_back, fog_disabled;
// A memory in a jar: slow coloured smoke that never repeats.
uniform vec3 tint : source_color = vec3(0.5, 1.0, 0.8);
uniform float seed = 0.0;
varying vec3 lp;
float h(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5); }
float n(vec3 p) { vec3 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h(i), h(i + vec3(1,0,0)), f.x), mix(h(i + vec3(0,1,0)), h(i + vec3(1,1,0)), f.x), f.y), mix(mix(h(i + vec3(0,0,1)), h(i + vec3(1,0,1)), f.x), mix(h(i + vec3(0,1,1)), h(i + vec3(1,1,1)), f.x), f.y), f.z); }
void vertex() { lp = VERTEX; }
void fragment() {
	float t = TIME * 0.35 + seed * 9.0;
	vec3 p = lp * 26.0 + vec3(0.0, -t, seed);
	float a = n(p + 2.0 * vec3(n(p * 0.7 + t), n(p * 0.7 - t), 0.0));
	float rim = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	ALBEDO = tint * (pow(a, 3.0) * 3.2 + 0.25) * smoothstep(0.0, 0.7, rim);
}
