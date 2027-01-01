shader_type spatial;
render_mode unshaded, cull_back, depth_draw_always, blend_mix;
// The ones who erase, seen in the dark: a hole in the night with a cold edge.
uniform float hurt : hint_range(0, 1) = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5); }
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.2);
	float g = h(floor(FRAGCOORD.xy / 3.0) + floor(TIME * 14.0));
	ALBEDO = mix(vec3(0.005, 0.01, 0.015), vec3(0.25, 0.95, 0.72) * 1.6, f) + vec3(1.0, 0.5, 0.3) * hurt;
	ALPHA = clamp(0.55 + f * 0.45 - g * 0.18 + hurt, 0.0, 1.0);
}
