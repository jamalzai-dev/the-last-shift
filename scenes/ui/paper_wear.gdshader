shader_type canvas_item;
render_mode unshaded;

// A stationary ink wash over the stock, under the type.
float grain(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(.1031, .11369, .13787));
	q += dot(q, q.yzx + 19.19);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = UV * vec2(592., 534.);
	float g = grain(floor(p));
	float fibre = grain(floor(p * vec2(.25, 1.)));
	vec2 edge = min(UV, 1. - UV);
	float stain = 1. - smoothstep(0., .07, min(edge.x, edge.y));
	float fold = abs(p.y - 268. + p.x * .01);
	float ring = abs(length(p - vec2(570., 454.)) - 61.);
	float alpha = .046*g + .022*fibre + stain * (.04 + g*.095)
		+ .10 * exp(-fold) + .14 * g * (1.-smoothstep(0., 3.5, ring));
	COLOR = vec4(.29,.17,.06,alpha);
}
