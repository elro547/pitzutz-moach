shader_type spatial;
render_mode unshaded, blend_add, depth_draw_opaque, fog_disabled;
uniform float dark : hint_range(0, 1) = 1.0;
void fragment() {
	float f = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.2);
	float n = fract(sin(dot(floor(FRAGCOORD.xy / 2.0) + floor(TIME * 12.0), vec2(12.9, 78.2))) * 43758.5);
	ALBEDO = vec3(0.2, 0.9, 0.68) * f * (0.35 + 0.3 * n) * dark;
}
