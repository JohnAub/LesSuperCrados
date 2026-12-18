shader_type sky;
render_mode use_half_res_pass;
uniform vec3 zenith : source_color = vec3(0.075,0.43,0.86);
uniform vec3 horizon : source_color = vec3(0.84,0.95,1.);
uniform vec3 soleil : source_color = vec3(1.,0.93,0.74);
uniform vec3 direction = vec3(.3,.6,.7);
float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx)*.1031);
	q += dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float bruit(vec2 p) {
	vec2 i=floor(p); vec2 f=fract(p); f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
void sky(){
	vec3 d=EYEDIR;
	if (AT_HALF_RES_PASS) {
		vec2 p=d.xz/max(.06,d.y)*2.3+vec2(TIME*.008,TIME*.003);
		float v=bruit(p)*.52+bruit(p*2.15)*.26+bruit(p*4.43)*.13+bruit(p*9.15)*.065+bruit(p*18.4)*.03;
		float c=smoothstep(.495,.64,v)*smoothstep(.025,.20,d.y);
		COLOR=vec3(c,v,0.);
	} else {
		vec3 grad=mix(horizon,zenith,pow(clamp(d.y*1.25,0.,1.),.55));
		float illum=max(dot(direction,d),0.);
		vec2 cloud=HALF_RES_COLOR.rg;
		vec3 fluff=mix(horizon*.75,vec3(1.13,1.08,1.02)*soleil,smoothstep(.48,.72,cloud.y+d.y*.07));
		COLOR=mix(grad,fluff,cloud.x*.91)+soleil*(pow(illum,7.)*.28+pow(illum,240.)*.74+smoothstep(.9994,.9998,illum)*5.);
	}
}
