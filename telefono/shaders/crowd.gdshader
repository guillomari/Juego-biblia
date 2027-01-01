shader_type spatial;
render_mode cull_disabled, specular_disabled;
uniform float shoulder = 1.4;
uniform float hip = 0.5;
uniform float stride = 0.7;
uniform float walk = 1.0;
uniform float pace = 9.0;
uniform float raise_r = 0.0;
uniform float raise_l = 0.0;
uniform float flap = 0.35;
uniform vec4 flash : source_color = vec4(0.0);
uniform vec4 rim : source_color = vec4(1.0, 0.85, 0.6, 0.35);
uniform float glow = 2.2;
varying flat float part;
varying float sick;

vec3 rot_x(vec3 p, float py, float a) {
	p.y -= py;
	float c = cos(a), s = sin(a);
	p = vec3(p.x, c * p.y - s * p.z, s * p.y + c * p.z);
	p.y += py;
	return p;
}

void vertex() {
	part = floor(UV.x + 0.5);
	sick = INSTANCE_CUSTOM.y;
	float t = TIME * pace + INSTANCE_CUSTOM.x * 6.283;
	float sw = sin(t) * walk;
	float a = 0.0;
	float py = shoulder;
	if (part == 1.0) { a = sw * stride; py = hip; }
	else if (part == 2.0) { a = -sw * stride; py = hip; }
	else if (part == 3.0) { a = -sw * 0.35 + raise_l + INSTANCE_CUSTOM.z; } // z: brazos en alto de cada persona
	else if (part == 4.0) { a = sw * 0.35 * (1.0 - min(raise_r, 1.0)) + raise_r + INSTANCE_CUSTOM.z; }
	if (a != 0.0) {
		VERTEX = rot_x(VERTEX, py, a);
		NORMAL = rot_x(NORMAL, 0.0, a);
	}
	if (part == 5.0) {
		float f = sin(t * 0.55) * flap;
		VERTEX.z += abs(VERTEX.x) * (0.25 + f);
		VERTEX.y += abs(VERTEX.x) * f * 0.5;
	}
	if (part == 7.0) {
		float k = 1.0 - clamp(VERTEX.y / 1.1, 0.0, 1.0);
		VERTEX.z += (sin(t * 0.5 + VERTEX.x * 5.0) * 0.05 + 0.07) * k * walk;
		VERTEX.x += sin(t + VERTEX.y * 4.0) * 0.03 * k * walk;
	}
	VERTEX.y += abs(sin(t)) * 0.06 * walk;
}

void fragment() {
	vec3 c = COLOR.rgb;
	c = mix(c, vec3(dot(c, vec3(0.33))) * vec3(0.75, 0.8, 0.7), sick * 0.4);
	ALBEDO = c;
	ROUGHNESS = 0.85;
	float r = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	EMISSION = rim.rgb * rim.a * r * (0.4 + c) + flash.rgb * flash.a;
	if (part == 6.0) { EMISSION = c * glow; }
}
