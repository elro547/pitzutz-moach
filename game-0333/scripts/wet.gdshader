shader_type spatial;
// Wet ground: puddles pool where the noise is low, everything else is damp.
uniform sampler2D albedo_t : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_t : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D arm_t : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D noise_t : filter_linear_mipmap, repeat_enable;
uniform float scale = 0.4;
uniform float puddles = 0.56;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; UV = wp.xz * scale; TANGENT = vec3(1, 0, 0); BINORMAL = vec3(0, 0, 1); }
float drop(vec2 p, float t) {
	vec2 c = floor(p), f = fract(p) - 0.5;
	float h = fract(sin(dot(c, vec2(127.1, 311.7))) * 43758.5);
	float life = fract(t * 0.9 + h);
	float d = length(f + 0.25 * (vec2(h, fract(h * 17.0)) - 0.5)) - life * 0.45;
	return sin(d * 60.0) * smoothstep(0.07, 0.0, abs(d)) * (1.0 - life);
}
void fragment() {
	vec3 a = texture(albedo_t, UV).rgb;
	vec3 arm = texture(arm_t, UV).rgb;
	float n = texture(noise_t, wp.xz * 0.06).r * 0.75 + texture(noise_t, wp.xz * 0.31).r * 0.25;
	float w = smoothstep(puddles + 0.07, puddles - 0.09, n);
	ALBEDO = a * mix(0.52, 0.28, w);
	ROUGHNESS = mix(clamp(arm.g * 0.62, 0.2, 1.0), 0.025, w);
	SPECULAR = mix(0.5, 0.65, w);
	AO = arm.r;
	vec3 nm = texture(normal_t, UV).rgb;
	float e = 0.03;
	vec2 q = wp.xz * 3.2;
	float r0 = drop(q, TIME) + drop(q * 1.7 + 4.0, TIME * 1.2);
	float rx = drop(q + vec2(e, 0), TIME) + drop((q + vec2(e, 0)) * 1.7 + 4.0, TIME * 1.2);
	float ry = drop(q + vec2(0, e), TIME) + drop((q + vec2(0, e)) * 1.7 + 4.0, TIME * 1.2);
	vec3 pn = vec3(0.5 + clamp(vec2(r0 - rx, r0 - ry) * 0.22, -0.05, 0.05), 1.0);
	NORMAL_MAP = mix(nm, pn, w);
	NORMAL_MAP_DEPTH = 1.0;
}
