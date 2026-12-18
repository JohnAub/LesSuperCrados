shader_type spatial;
render_mode blend_mix, depth_prepass_alpha, cull_back;
uniform bool filet = false;
uniform bool goutte = false;
uniform bool bassin = false;
void fragment() {
	float fres = 1.-clamp(dot(NORMAL,VIEW),0.,1.);
	float bulle = sin(UV.y*33.+UV.x*2.7+TIME*2.5);
	vec3 turquoise = mix(vec3(.44,.94,1.),vec3(.992,.72,.95),.5+.5*bulle);
	float a = .16+.79*fres*fres;
	if (filet) {
		float strie = sin(UV.x*38.+sin(UV.y*32.-TIME*16.));
		a = .53+.21*strie+.16*sin(UV.y*52.-TIME*19.);
		turquoise = vec3(.35,.89,.98);
	}
	if (bassin || goutte) {
		a = .71+.15*sin(UV.y*24.-TIME*12.);
		turquoise = vec3(.28,.80,.93);
	}
	float point = smoothstep(.92,.99,dot(NORMAL,normalize(vec3(-.5,.51,.73))));
	ALBEDO = mix(turquoise,vec3(1.),point);
	EMISSION = turquoise*(.15+.5*fres)+point*.59;
	ROUGHNESS = .106;
	SPECULAR = .82;
	ALPHA = clamp(a+point,.1,1.);
}
