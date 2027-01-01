shader_type canvas_item;
// Film grain, a dark rim and a breath of colour fringing at the edges.
uniform sampler2D scr : hint_screen_texture, filter_linear;
uniform float fear = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	vec2 d = SCREEN_UV - 0.5;
	float r = dot(d, d);
	vec2 o = d * r * 0.007;
	vec3 c = vec3(texture(scr, SCREEN_UV - o).r, texture(scr, SCREEN_UV).g, texture(scr, SCREEN_UV + o).b);
	float l = dot(c, vec3(0.3, 0.6, 0.1));
	c += (h(FRAGCOORD.xy + fract(TIME) * 91.0) - 0.5) * 0.045 * (1.0 - l * 0.6);
	float pulse = 0.75 + 0.25 * sin(TIME * (5.0 + fear * 6.0));
	c = mix(c, vec3(l) * vec3(1.0, 0.75, 0.72), fear * 0.6);
	COLOR = vec4(c * (1.0 - r * 0.75) * (1.0 - smoothstep(0.05, 0.42, r) * fear * pulse), 1.0);
}
