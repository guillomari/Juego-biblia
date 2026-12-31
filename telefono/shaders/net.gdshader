shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, depth_test_disabled, cull_disabled, shadows_disabled, fog_disabled;
uniform float fade = 1.0;
void fragment() {
	vec2 q = UV - 0.5;
	float r = length(q) * 2.0;
	vec2 g = abs(fract(vec2(q.x + q.y, q.x - q.y) * 9.0) - 0.5);
	float line = max(smoothstep(0.4, 0.47, g.x), smoothstep(0.4, 0.47, g.y));
	float rim = smoothstep(0.88, 0.94, r) * (1.0 - smoothstep(0.97, 1.0, r));
	float a = (line * 0.75 + 0.12) * (1.0 - smoothstep(0.93, 0.95, r)) + rim;
	ALBEDO = vec3(1.0, 0.8, 0.4) * a * fade;
}
