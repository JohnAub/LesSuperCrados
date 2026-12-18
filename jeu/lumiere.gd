extends Node3D
var env = Environment.new()
var sun = DirectionalLight3D.new()
var ciel = ShaderMaterial.new()
func _ready():
	var node = WorldEnvironment.new()
	node.environment=env
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	ciel.shader=preload("res://jeu/ciel.gdshader")
	env.sky.sky_material=ciel
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.reflected_light_source=Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	env.tonemap_white=5.8
	env.tonemap_exposure=.85
	env.fog_enabled=true
	env.fog_mode=Environment.FOG_MODE_DEPTH
	env.fog_depth_begin=15.
	env.fog_depth_end=330.
	env.fog_depth_curve=1.35
	env.fog_density=0.88
	env.fog_sky_affect=0.04
	env.fog_sun_scatter=0.18
	env.adjustment_enabled=true
	env.adjustment_saturation=1.07
	env.adjustment_contrast=1.11
	add_child(node)
	add_child(sun)
	sun.shadow_enabled=true
	sun.shadow_bias=0.045
	sun.shadow_normal_bias=1.4
	sun.directional_shadow_blend_splits=true
	sun.light_angular_distance=0.65

func configure(settings):
	var q = settings.quality
	var k = settings.light
	sun.rotation_degrees=[Vector3(-37,54,0),Vector3(-53,-38,0),Vector3(-23,-62,0),Vector3(-14,-112,0)][k]
	sun.light_energy=[1.65,1.82,1.71,1.48][k]
	sun.light_color=[Color("fff1d2"),Color("ffe5be"),Color("ffc179"),Color("ff9767")][k]
	env.ambient_light_color=[Color("d4e6ff"),Color("ccdffe"),Color("d3c7ef"),Color("aba8ee")][k]
	env.ambient_light_energy=[0.59,0.54,0.51,0.47][k]
	env.fog_light_color=[Color("afdcff"),Color("b1dcff"),Color("fdd1a6"),Color("ef9e99")][k]
	ciel.set_shader_parameter("direction",sun.global_transform.basis.z)
	ciel.set_shader_parameter("zenith",[Color("359bee"),Color("147edd"),Color("3379cb"),Color("443997")][k])
	ciel.set_shader_parameter("horizon",env.fog_light_color)
	ciel.set_shader_parameter("soleil",sun.light_color.lightened(0.34))
	sun.directional_shadow_max_distance=[32.,55.,80.,115.][q]
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL if q==0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.shadow_blur=[0.8,1.2,1.5,1.7][q]
	env.ssao_enabled=q>=2
	env.ssao_radius=0.72
	env.ssao_intensity=2.15
	env.glow_enabled=q>=1
	env.glow_bloom=0.015
	env.glow_intensity=0.30
	var vp=get_viewport()
	vp.msaa_3d=Viewport.MSAA_2X if q==3 else Viewport.MSAA_DISABLED
	vp.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	vp.scaling_3d_scale=clamp(settings.scale,0.5,1.)
	vp.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR if vp.scaling_3d_scale<1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	Engine.max_fps=settings.cap
