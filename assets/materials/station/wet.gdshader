shader_type spatial;
uniform sampler2D asphalt : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D grain : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough : filter_linear_mipmap, repeat_enable;
uniform sampler2D depressions : filter_linear_mipmap, repeat_disable;
uniform vec2 canopy_center = vec2(0.0, 13.5);
uniform vec2 canopy_span = vec2(6.8, 3.04);
uniform vec2 lamp_offset = vec2(2.51, 1.63);
uniform vec2 fascia = vec2(5.21, 6.0);
uniform bool expanded = false;
uniform float canopy = 1.0;
uniform float signage = 1.0;
uniform float strength = 0.72;
varying vec2 paving;

// Intersect the reflected eye ray with the panel and fascia planes. All units are metres.
// Rough pavement scatters the image and water in depressions preserves the highlights.
vec3 reflected_lights(vec2 slope, float blur) {
	vec2 ceiling = abs(paving + slope * 4.38 - canopy_center);
	vec2 panel = abs(ceiling - lamp_offset);
	if (expanded) { panel = min(panel, abs(ceiling - vec2(6.0, 3.0))); }
	float light = 1.0 - smoothstep(0.18, 0.47 + blur, max(panel.x - 0.2, panel.y));
	vec2 rim = ceiling - canopy_span;
	float band = 1.0 - smoothstep(0.02, 0.18 + blur, abs(max(rim.x, rim.y)));
	// The shop front faces +Z. Rays heading away from it miss the fascia.
	float height = (paving.y - fascia.x) / max(0.02, -slope.y);
	float x = abs(paving.x + slope.x * height);
	float frontage = 1.0 - smoothstep(fascia.y, fascia.y + 0.35, x);
	float strip = 1.0 - smoothstep(0.02, 0.12 + blur, abs(height - 2.8));
	float sign = 1.0 - smoothstep(0.06, 0.19 + blur, abs(height - 3.26));
	vec3 red = vec3(0.48, 0.047, 0.006);
	return vec3(1.28, 1.58, 1.8) * light * canopy +
			(red * band + frontage * (red * strip + vec3(0.32, 0.43, 0.41) * sign)) * signage;
}

void vertex() {
	paving = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
}

void fragment() {
	vec2 uv = paving * vec2(0.5, 0.694237);
	float r = texture(rough, uv).r;
	vec2 field = (paving - vec2(-9.0, 6.6)) / vec2(18.0, 13.1);
	float low = texture(depressions, expanded ? abs(fract(field * 0.5)*2.0-1.0) : field).r;
	vec2 edge = abs(paving - canopy_center) - canopy_span;
	float exposed = smoothstep(-2.0, 0.45, max(edge.x, edge.y));
	float water = smoothstep(0.36, 0.62, low - 0.09 * r) * exposed;
	ALBEDO = texture(asphalt, uv).rgb * mix(0.198, 0.09, 0.48 * exposed + 0.52 * water);
	ROUGHNESS = mix(r * 0.47 + 0.17 - 0.13 * exposed, 0.095, water);
	SPECULAR = mix(0.42, 0.35, water);
	NORMAL_MAP = texture(grain, uv).rgb;
	NORMAL_MAP_DEPTH = mix(0.45 - 0.17 * exposed, 0.055, water);
	if (strength > 0.0) {
		vec2 ray = (paving - CAMERA_POSITION_WORLD.xz) / max(0.25, CAMERA_POSITION_WORLD.y);
		float blur = mix(0.21, 0.035, water);
		// Small ripples break up long reflections at grazing angles.
		vec2 ripple = vec2(texture(depressions, fract(paving * 0.63)).r,
				texture(depressions, fract(paving.yx * 0.86)).r) - 0.5;
		vec2 spread = (NORMAL_MAP.xy - 0.5) * 2.0 + ripple * 0.42;
		spread *= (1.0 + dot(ray, ray) * 0.24);
		float fresnel = 0.035 + 0.72 * pow(1.0 - clamp(dot(VIEW, NORMAL), 0.0, 1.0), 5.0);
		EMISSION = reflected_lights(ray + spread * (blur + 0.1), blur) *
				strength * (0.09 + 0.21 * exposed + 1.24 * water) * fresnel;
	}
}
