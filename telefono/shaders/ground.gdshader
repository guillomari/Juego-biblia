shader_type spatial;
render_mode specular_disabled;
uniform float scroll = 0.0;
uniform vec3 sand : source_color = vec3(0.8, 0.58, 0.36);
uniform vec3 shade : source_color = vec3(0.55, 0.35, 0.22);
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = vec2(wp.x, wp.z - scroll);
	float big = texture(noise_tex, p * 0.018).r;
	float mid = texture(noise_tex, p * 0.09 + 0.3).r;
	float fine = texture(noise_tex, p * 0.55).r;
	float wave = sin((p.y + big * 9.0 + sin(p.x * 0.7) * 0.8) * 5.0) * 0.5 + 0.5;
	float trail = 1.0 - smoothstep(3.4, 5.6, abs(wp.x) + mid * 1.2);
	float k = big * 0.45 + mid * 0.35 + fine * 0.3;
	k = mix(k - 0.12 + wave * 0.14, k + 0.12, trail);
	float pebble = smoothstep(0.7, 0.76, texture(noise_tex, p * 0.32 + 0.7).r);
	ALBEDO = mix(shade, sand, clamp(k, 0.0, 1.15)) * (1.0 - pebble * 0.3);
	ROUGHNESS = 1.0;
}
