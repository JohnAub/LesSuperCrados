shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec2 carreaux = vec2(20.0,12.0);
uniform vec3 ton_clair: source_color = vec3(.73,.92,.89);
uniform vec3 ton_fonce: source_color = vec3(.35,.76,.76);
uniform bool frise = true;
float hash(vec2 p) {
	return fract(52.982 * fract(dot(p, vec2(.06711056,.00583715))));
}
void fragment() {
	vec2 p = UV * carreaux;
	vec2 n = floor(p);
	vec2 c = fract(p) - .5;
	vec2 q = abs(c) - .426;
	float d = length(max(q,vec2(0.0))) + min(max(q.x,q.y),0.0) - .063;
	float joint = smoothstep(-.008,.003,d);
	float liseret = smoothstep(-.055,-.002,d) * (1.-joint);
	float motif = sin(32.*c.x + sin(16.*c.y + 4.*n.y)) * sin(21.*c.y);
	vec3 base = mix(ton_clair,ton_fonce, hash(n)*.37 + .024*motif);
	if (frise && abs(n.y - floor(carreaux.y*.632)) < .1) {
		float x = abs(c.x)+abs(c.y);
		float fleur = abs(length(c) - .154 - .045 * cos(4.*atan(c.y,c.x)));
		base = mix(ton_clair,ton_fonce,smoothstep(.31,.33,x));
		base = mix(base,vec3(.994,.574,.111),1.-smoothstep(.043,.061,length(c)));
		base = mix(base,vec3(.012,.29,.31),1.-smoothstep(.01,.025,fleur));
	}
	ALBEDO = mix(base,vec3(.72,.74,.675),joint);
	ROUGHNESS = .24 + joint*.6 + .038*motif;
	SPECULAR = .54;
	vec3 normal = normalize(NORMAL + (TANGENT*c.x - BINORMAL*c.y)*(.43*liseret + .011*motif));
	NORMAL = normal;
}
