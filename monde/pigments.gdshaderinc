render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain: repeat_enable, filter_linear_mipmap;
uniform sampler2D paves: repeat_enable, filter_linear_mipmap_anisotropic;
#ifdef DEGAGEMENT
uniform vec3 oeil = vec3(0.,-800.,0.);
uniform vec3 heros;
uniform vec3 visee;
uniform vec3 oeil_precedent;
uniform vec3 visee_precedente;
#endif
varying vec3 monde;
varying vec3 normale;
varying float type;
void vertex() {
	monde = (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	normale = MODEL_NORMAL_MATRIX * NORMAL;
	type = floor(COLOR.a*255.+.5);
	if (type == 3. || type == 4.) {
		float rafale = sin(TIME*1.7 + monde.z*.73 + monde.x*.61);
		float ampleur = type == 4. ? .087 : .042;
		VERTEX.xz += ampleur*vec2(rafale, sin(monde.x*2. + TIME*1.52));
	} else if (type == 5.) {
		VERTEX.y += .017 * sin(monde.x*4.+TIME*2.1)*cos(monde.z*3.+TIME*2.8);
	}
}
#ifdef DEGAGEMENT
// La distance au segment évite de trouer toute une haie au-delà du joueur.
float couloir(vec3 p, vec3 a, vec3 b, float largeur) {
	vec3 ab = b-a;
	float t = clamp(dot(p-a,ab)/max(.001,dot(ab,ab)),0.,1.);
	vec3 d = p-a-t*ab;
	return 1.-smoothstep(largeur*.53,largeur,length(d));
}
#endif
void fragment() {
#ifdef DEGAGEMENT
	if(type == 11. && distance(oeil,monde)<3.54) {
		float bruit = fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
		if (bruit < 1.-smoothstep(2.35,3.54,distance(oeil,monde))) discard;
	}
	if ((type == 3. || type == 4. || type == 10.) && distance(oeil,monde)<9.) {
		vec3 p = monde;
		float pres = 1.-smoothstep(1.12,2.52,distance(oeil,p));
		float masque = max(couloir(p,oeil,heros,1.58),couloir(p,oeil,visee,1.08));
		float ancien = max(couloir(p,oeil_precedent,heros,1.52),couloir(p,oeil_precedent,visee_precedente,1.0));
		float efface = max(pres,max(masque,.86*ancien))*(1.-smoothstep(6.1,8.35,distance(oeil,p)));
		// Tramage à la résolution de l'écran. Les tuiles, façades et troncs restent opaques.
		float grain_ecran = fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711056,.00583715))));
		if (grain_ecran < efface) discard;
	}
#endif
	vec3 base = COLOR.rgb;
	vec3 n = abs(normale);
	vec2 p = n.y>max(n.x,n.z)?monde.xz:(n.z>n.x?monde.xy:monde.zy);
	vec3 grain1 = texture(grain,p*.16).rgb;
	vec3 grain2 = texture(grain,p*.041+vec2(.4,.1)).rgb;
	float patine = .91+.14*grain2.g+.048*grain1.r;
	ROUGHNESS = .87;
	SPECULAR = .26;
	if(type == 1.) {
		vec4 pierre = texture(paves,p * vec2(.37,.45));
		base *= (.80 + pierre.r*.34)*patine;
		NORMAL = normalize(NORMAL+(VIEW_MATRIX*vec4(pierre.g-.5,0.,pierre.b-.5,0.)).xyz*.42);
	} else if(type == 2.) {
		base *= .72 + .26*grain2.g + .22*grain1.g + .06*grain1.r;
	} else if(type == 3. || type == 4.) {
		base *= .77 + .25*grain2.g + .22*grain1.g;
		base *= .89 + .21 * smoothstep(.34,.66,texture(grain,p*.56).g);
		BACKLIGHT = base*base*.38;
	} else if(type == 5.) {
		float r = texture(grain,p*.44+vec2(TIME*.06,TIME*.13)).g;
		float q = texture(grain,p*.32+vec2(-TIME*.06,TIME*.09)).r;
		float f = pow(1.-max(0.,dot(NORMAL,VIEW)),3.);
		base = mix(base,vec3(.78,.93,1.),f*.65 + smoothstep(.62,.95,r*q));
		NORMAL = normalize(NORMAL + (VIEW_MATRIX*vec4((r-.5)*.24,0.,(q-.5)*.21,0.)).xyz);
		ROUGHNESS = .17;
		SPECULAR = .75;
	} else if(type == 6.) {
		ROUGHNESS = .21;
		SPECULAR = .78;
		base += (1.-max(0.,dot(NORMAL,VIEW))) * vec3(.24,.27,.25);
	} else if(type == 7.) {
		base *= .90 + grain1.g*.12 + .085*grain1.r;
	} else if(type == 8.) {
		EMISSION = base*base*.46;
	} else {
		base *= patine;
	}
	ALBEDO = pow(max(base,vec3(.0)),vec3(2.2));
}
