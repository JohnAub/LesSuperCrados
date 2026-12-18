shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
// UV.x désigne la partie articulée. Les pivots suivent le modèle de l'atelier.
// Les instances partagent le maillage, mais battent des ailes indépendamment.
varying float morceau;
varying float robe;
vec2 tourne(vec2 p, float a) {
	float c = cos(a), s = sin(a);
	return vec2(c*p.x-s*p.y,s*p.x+c*p.y);
}
void vertex() {
	morceau = floor(UV.x+.5);
	robe = INSTANCE_CUSTOM.w;
	float aile = INSTANCE_CUSTOM.x;
	float picore = INSTANCE_CUSTOM.y;
	float vole = INSTANCE_CUSTOM.z;
	float cote = UV.y;
	if (morceau==1.0) {
		vec3 origine = vec3(0.,.179,-.061);
		vec3 p = VERTEX-origine;
		float inclinaison = -1.60*picore + .12*vole;
		p.yz = tourne(p.yz,inclinaison);
		NORMAL.yz = tourne(NORMAL.yz,inclinaison);
		VERTEX = p + origine - vec3(0.,.013*picore,0.);
	} else if (morceau==2.0) {
		vec3 origine = vec3(.071*cote,.188,-.040);
		vec3 p = VERTEX-origine;
		float replie = (1.-vole);
		p.yz = tourne(p.yz,1.21*replie);
		p.xz = tourne(p.xz,1.355*cote*replie);
		p.xy = tourne(p.xy,aile*vole*cote);
		NORMAL.yz = tourne(NORMAL.yz,1.21*replie);
		NORMAL.xz = tourne(NORMAL.xz,1.355*cote*replie);
		NORMAL.xy = tourne(NORMAL.xy,aile*vole*cote);
		VERTEX = p+origine;
	} else if (morceau==3.0) {
		VERTEX.y += (VERTEX.z-.15)*(.32*picore-.27*vole);
	} else if (morceau==4.0) {
		VERTEX.z += (.14-VERTEX.y)*.87*vole;
		VERTEX.y += .069*vole+.012*max(0.,cote*aile)*(1.-vole);
	} else if (morceau==6.0) {
		float angle = (.54+.77*aile)*cote;
		VERTEX.xy = tourne(VERTEX.xy,angle);
		NORMAL.xy = tourne(NORMAL.xy,angle);
	}
}
void fragment() {
	vec3 c = COLOR.rgb;
	if (morceau==6. && c.r>.66 && c.b<.50) {
		vec3 t = robe <.34 ? vec3(1.,.51,.055) : (robe <.67 ? vec3(.14,.79,.96) : vec3(.99,.31,.52));
		c = mix(t,vec3(1.),clamp(c.g-.5,0.,.46));
	} else if (morceau<4. && c.b>c.r && c.b>.38) {
		c = mix(c,vec3(.95,.94,.87),smoothstep(.76,.94,robe)*.85);
		c *= .89+.19*robe;
	}
	ALBEDO = pow(c,vec3(2.2));
	if (!FRONT_FACING) NORMAL=-NORMAL;
	ROUGHNESS = .69;
	SPECULAR = .24;
	BACKLIGHT = .29*ALBEDO;
	if (morceau==6.) EMISSION = .17*ALBEDO;
}
