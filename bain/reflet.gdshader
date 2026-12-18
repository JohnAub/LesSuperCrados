shader_type spatial;
render_mode unshaded, cull_back, fog_disabled, shadows_disabled;
uniform sampler2D reflet: source_color, filter_linear, repeat_disable;
uniform vec2 dimensions = vec2(1.82,1.22);
void fragment(){
	vec2 p = (abs(UV-.5)-.5)*dimensions+.112;
	float distance_bord = length(max(p,vec2(0.))) + min(0.,max(p.x,p.y)) - .112;
	if (distance_bord>0.) discard;
	// La caméra virtuelle se trouve derrière le plan, son axe droit est inversé.
	vec3 vue = texture(reflet,vec2(1.-SCREEN_UV.x,SCREEN_UV.y)).rgb;
	float bord = smoothstep(-.021,-.006,distance_bord);
	vec3 verre = vue * vec3(.965,.997,1.) + vec3(.005,.012,.017);
	float rai = dot(UV,vec2(1.,.51));
	verre += vec3(.034) * (smoothstep(.70,.71,rai)-smoothstep(.76,.77,rai));
	ALBEDO = mix(verre,vec3(.90,1.,1.),bord*.42);
}
