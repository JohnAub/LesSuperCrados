shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
uniform float largeur = 1.8;
void fragment() {
	vec2 p = (UV-.5)*vec2(largeur,.51);
	vec2 d = abs(p+vec2(.0,.06))-vec2(largeur*.5-.135,.085);
	float forme = length(max(d,vec2(.0))) + min(.0,max(d.x,d.y))-.103;
	float pointe = max(abs(p.x+.15+.33*p.y)*1.15-(.247-p.y)*.75,.067-p.y);
	float bord = min(forme,pointe);
	if(bord>0.)discard;
	ALBEDO = mix(vec3(.995,.95,.782),vec3(.014,.029,.081),smoothstep(-.032,-.020,bord));
}
