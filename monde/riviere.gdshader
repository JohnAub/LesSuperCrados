shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 lieu;
void vertex() {
	lieu=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	VERTEX.y+=.014*sin(lieu.x*3.1+TIME*2.7)*cos(lieu.z*3.7-TIME*1.52);
}
void fragment() {
	vec2 p=lieu.xz;
	float a=texture(grain,p*vec2(.21,.41)+vec2(.008,-.137)*TIME).g;
	float b=texture(grain,p*vec2(.62,.48)+vec2(.05,-.095)*TIME).r;
	float f=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
	float rive=smoothstep(3.64,4.87,abs(p.x-57.)+.3*a);
	float gue=1.-smoothstep(2.6,4.1,abs(p.y-18.));
	float remous=smoothstep(.72,.93,a*.62+b*.38+.12*rive);
	vec3 fond=mix(vec3(.026,.327,.39),vec3(.11,.59,.56),.48*gue+.5*rive);
	ALBEDO=mix(fond,vec3(.76,.94,.98),min(.96,remous*.91+f*.42));
	NORMAL=normalize(NORMAL + (VIEW_MATRIX*vec4((a-.5)*.23,0.,(b-.5)*.26,0.)).xyz);
	SPECULAR=.64;
	ROUGHNESS=.21;
	ALPHA=clamp(.76+f*.12-.17*gue-.16*rive+.34*remous,.42,.98);
}
