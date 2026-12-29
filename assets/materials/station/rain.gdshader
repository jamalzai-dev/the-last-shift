shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never, fog_disabled;

uniform vec3 entry_center = vec3(2.8, 2.3, 5.2);
uniform vec3 fuel_center = vec3(2.6, 3.5, 13.5);
uniform float porch = 1.0;
uniform float canopy = 1.0;
varying vec3 glint;

void vertex() {
	// Each seed describes one column. Offset the next fall within its reserved margin.
	vec4 seed = INSTANCE_CUSTOM;
	float cycle = TIME * (0.91 + 0.49 * seed.y) + seed.x;
	float age = fract(cycle);
	vec3 base = MODEL_MATRIX[3].xyz;
	base.x += fract(floor(cycle) * 0.618 + seed.z) * 0.4 - 0.2;
	float h = 0.115 + seed.z * 0.19;
	float y = (1.0 - age) * 8.0 + VERTEX.y * h;
	base.y = y;
	base.x += (4.0 - y) * (0.05 + 0.026 * seed.y);
	float d = distance(base, CAMERA_POSITION_WORLD);
	float width = clamp(d * 0.0021, 0.006, 0.038);
	vec3 p = base + INV_VIEW_MATRIX[0].xyz * VERTEX.x * width;
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(p, 1.0);
	float entry = porch * max(0.0, 1.0 - distance(vec3(abs(base.x), y, base.z), entry_center) * 0.18);
	float fuel = canopy * max(0.0, 1.0 - distance(vec3(abs(base.x), y, base.z), fuel_center) * 0.135);
	float fade = smoothstep(0.35, 1.8, d) * (1.0 - smoothstep(9.0, 23.0, d));
	glint = (vec3(0.026, 0.04, 0.062) + vec3(0.33, 0.27, 0.19) * entry
			+ vec3(0.22, 0.34, 0.42) * fuel) * fade * (0.24 + seed.w * 0.76);
}

void fragment() {
	vec2 t = 1.0 - abs(2.0 * UV - 1.0);
	ALBEDO = glint;
	ALPHA = t.x * t.y;
}
