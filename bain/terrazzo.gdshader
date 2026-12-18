shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
varying vec3 local;
void vertex() {
	local = VERTEX;
}
vec2 hash(vec2 p) {
	return fract(sin(vec2(dot(p,vec2(117.1,19.5)),dot(p,vec2(82.3,273.9))))*4431.137);
}
void fragment() {
	vec2 p = (local.xz+local.y*.37)*39.;
	vec2 n = floor(p);
	vec2 c = fract(p);
	vec2 seed = hash(n);
	vec2 v = c-(.21+seed*.58);
	v = vec2(v.x+v.y*.41*seed.x,v.y+v.x*.47*seed.y);
	float grain = max(abs(v.x)*.84,abs(v.y)*1.13) + .12*length(v);
	float mask = 1.-smoothstep(.085+.064*seed.y,.149+.067*seed.y,grain);
	vec3 chip = mix(vec3(.10,.40,.42),vec3(.88,.52,.24),step(.74,seed.x));
	chip = mix(chip,vec3(.97,.92,.78),smoothstep(.6,.9,seed.y));
	ALBEDO = mix(vec3(.615,.768,.687),chip,mask*.50);
	ROUGHNESS = .33+mask*.105;
	SPECULAR = .385;
}
