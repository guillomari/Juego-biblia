shader_type spatial;
render_mode specular_disabled;
uniform float scroll = 0.0;
uniform vec3 sand : source_color = vec3(0.8, 0.58, 0.36);
uniform vec3 shade : source_color = vec3(0.55, 0.35, 0.22);
uniform vec3 side_color : source_color = vec3(0.4, 0.5, 0.25);
uniform float side_mix = 0.0; // hierba fuera del camino
uniform float sea = 0.0; // 1: mar a la izquierda
uniform float paved = 0.0; // 1: losas de piedra
uniform float ocean = 0.0; // 1: todo es mar
uniform float swell = 1.0; // altura de las olas
uniform sampler2D noise_tex : repeat_enable, filter_linear_mipmap;
varying vec3 wp;
varying float crest;
float sea_h(vec2 p) {
	return sin(p.y * 0.42 + p.x * 0.17 + TIME * 1.5) * 0.55 + sin(p.y * 0.27 - p.x * 0.33 - TIME * 1.1) * 0.4 + sin(p.x * 0.6 + p.y * 0.8 + TIME * 2.1) * 0.18;
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	crest = 0.0;
	if (ocean > 0.5) {
		vec2 p = vec2(wp.x, wp.z - scroll);
		float a = swell * mix(0.16, 1.5, smoothstep(4.0, 11.0, abs(wp.x))); // casi plano por donde se camina
		float h = sea_h(p);
		VERTEX.y += (h - 0.6) * a;
		crest = h;
		NORMAL = normalize(vec3((h - sea_h(p + vec2(0.3, 0.0))) * a, 0.3, (h - sea_h(p + vec2(0.0, 0.3))) * a));
	}
}
void fragment() {
	vec2 p = vec2(wp.x, wp.z - scroll);
	float big = texture(noise_tex, p * 0.018).r;
	float mid = texture(noise_tex, p * 0.09 + 0.3).r;
	float fine = texture(noise_tex, p * 0.55).r;
	float wave = sin((p.y + big * 9.0 + sin(p.x * 0.7) * 0.8) * 5.0) * 0.5 + 0.5;
	float trail = 1.0 - smoothstep(3.4, 5.6, abs(wp.x) + mid * 1.2);
	float near = 1.0 - smoothstep(12.0, 34.0, -VERTEX.z); // lejos, el detalle fino titila
	wave = mix(0.5, wave, near);
	float k = big * 0.45 + mid * 0.35 + fine * 0.3;
	k = mix(k - 0.12 + wave * 0.14, k + 0.12, trail);
	float pebble = smoothstep(0.7, 0.76, texture(noise_tex, p * 0.32 + 0.7).r) * (1.0 - paved) * near;
	vec3 c = mix(shade, sand, clamp(k, 0.0, 1.15)) * (1.0 - pebble * 0.3);
	vec3 grass = side_color * (0.55 + mid * 0.5 + fine * 0.35);
	c = mix(c, grass, side_mix * (1.0 - trail));
	if (paved > 0.5) {
		vec2 t = p / vec2(1.7, 1.3);
		t.x += floor(t.y) * 0.5;
		vec2 f = abs(fract(t) - 0.5);
		float tone = fract(sin(dot(floor(t), vec2(12.9, 78.2))) * 43758.5);
		tone = mix(0.5, tone, near);
		float joint = mix(0.25, 1.0, near) * max(smoothstep(0.455, 0.49, f.x), smoothstep(0.44, 0.49, f.y));
		c = mix(shade, sand, 0.35 + tone * 0.35 + fine * 0.3) * (1.0 - joint * 0.55);
	}
	EMISSION = vec3(0.0);
	if (sea > 0.5) {
		float edge = wp.x + 5.9 + (mid - 0.5) * 2.2 + sin(TIME * 0.9 + p.y * 0.25) * 0.22;
		float w = 1.0 - smoothstep(-0.12, 0.05, edge);
		float r1 = texture(noise_tex, p * vec2(0.1, 0.16) + vec2(TIME * 0.02, TIME * 0.03)).r;
		float r2 = texture(noise_tex, p * vec2(0.17, 0.27) - vec2(TIME * 0.025, 0.0)).r;
		float ripple = r1 * r2;
		vec3 water = mix(vec3(0.02, 0.2, 0.3), vec3(0.1, 0.5, 0.55), smoothstep(-7.0, 0.0, edge) * 0.8 + ripple * 0.5);
		float foam = smoothstep(-0.55, -0.05, edge) * smoothstep(0.35, 0.6, r1 + 0.2);
		water = mix(water, vec3(0.93, 0.97, 0.96), foam * 0.8);
		float glint = smoothstep(0.42, 0.52, ripple);
		c = mix(c * (1.0 - 0.35 * (1.0 - smoothstep(0.0, 0.8, edge))), water, w);
		EMISSION = vec3(1.0, 0.9, 0.7) * glint * w * 0.35;
	}
	if (ocean > 0.5) {
		float r1 = texture(noise_tex, p * vec2(0.08, 0.13) + vec2(TIME * 0.02, TIME * 0.035)).r;
		float r2 = texture(noise_tex, p * vec2(0.15, 0.24) - vec2(TIME * 0.03, 0.0)).r;
		float ripple = r1 * r2;
		c = mix(shade, sand, clamp(0.3 + crest * 0.4 + (ripple - 0.25) * 1.3, 0.0, 1.0));
		float foam = smoothstep(0.5, 1.0, crest + (r1 - 0.5) * 1.6) * smoothstep(0.45, 0.62, r2) * swell;
		c = mix(c, vec3(0.85, 0.92, 0.95), clamp(foam, 0.0, 0.8) * mix(0.4, 1.0, near));
		EMISSION = sand * smoothstep(0.36, 0.5, ripple) * 0.35 * near;
	}
	ALBEDO = c;
	ROUGHNESS = 1.0;
}
