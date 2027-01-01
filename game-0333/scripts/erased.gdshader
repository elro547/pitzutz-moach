shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, shadows_disabled, fog_disabled;
// Traces of an erased person: they only show when the lights are out.
uniform sampler2D pic : filter_linear_mipmap;
uniform float dark : hint_range(0, 1) = 0.0;
void fragment() {
	float a = texture(pic, UV).r;
	float g = fract(sin(dot(floor(UV * 420.0), vec2(12.9, 78.2))) * 43758.5);
	float breathe = 0.82 + 0.18 * sin(TIME * 1.3 + UV.x * 3.0);
	float edge = smoothstep(dark * 1.35 - 0.35, dark * 1.35, 1.0 - UV.y * 0.6 - g * 0.3);
	ALBEDO = mix(vec3(0.16, 0.85, 0.62), vec3(0.55, 1.0, 0.85), a * a) * a * (0.72 + 0.28 * g) * breathe * dark * (1.0 - edge * (1.0 - dark)) * 1.25;
}
