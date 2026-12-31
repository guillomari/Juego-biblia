shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform vec4 tint : source_color = vec4(1.0, 0.8, 0.3, 1.0);
void fragment() {
	float edge = max(smoothstep(0.42, 0.5, abs(UV.x - 0.5)), smoothstep(0.4, 0.5, abs(UV.y - 0.5)));
	float beam = sin(UV.y * 26.0 - TIME * 5.0 + sin(UV.x * 9.0)) * 0.5 + 0.5;
	ALBEDO = tint.rgb * (0.75 + edge * 0.9 + beam * 0.15);
	ALPHA = clamp(0.4 + edge * 0.6 + beam * 0.08, 0.0, 1.0);
}
