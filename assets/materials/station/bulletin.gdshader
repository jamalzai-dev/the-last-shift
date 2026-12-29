shader_type spatial;
uniform sampler2D broadcast : source_color,filter_linear_mipmap;
uniform float power = 1.0;
uniform float phase = 0.0;
void fragment(){
	vec2 p = UV - 0.5;
	vec2 t = p*(1.0 + dot(p,p)*0.16)+0.5;
	float grain = fract(sin(dot(floor(t*vec2(376.,252.)),vec2(33.21,45.3))+floor(TIME*30.))*4243.);
	float breakup = smoothstep(8.52,8.63,mod(phase,9.0));
	t.x += breakup*(grain-0.5)*0.18;
	float mask = step(max(abs(t.x-0.5),abs(t.y-0.5)),0.5);
	t.y = t.y*0.5 + step(9.,phase)*0.5;
	vec3 rgb = texture(broadcast,t).rgb;
	float scan = 0.88+0.12*sin(p.y*746.);
	ALBEDO = vec3(0.023);
	ROUGHNESS = 0.29;
	EMISSION = power*mask*scan*mix(rgb,vec3(grain*0.34),breakup)*1.65;
}
