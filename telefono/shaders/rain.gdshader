shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float amount = 1.0;
void vertex() {
	float h = 16.0;
	float fall = mod(UV.x * h - TIME * (19.0 + UV2.x * 7.0), h); // cada gota vuelve a empezar arriba
	VERTEX.y += fall;
	VERTEX.x -= fall * 0.16;
}
void fragment() {
	ALBEDO = vec3(0.75, 0.85, 1.0);
	ALPHA = 0.26 * amount;
}
