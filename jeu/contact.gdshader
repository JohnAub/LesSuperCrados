shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	float r = length((UV-.5)*2.);
	ALBEDO=vec3(.043,.024,.044);
	ALPHA=.46*(1.-smoothstep(.0,.97,r));
}
