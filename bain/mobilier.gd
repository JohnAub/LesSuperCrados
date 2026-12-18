extends "res://bain/fabrique.gd"

const MIRROR_SIZE := Vector2(1.86,1.17)
const MIRROR_CENTER := Vector3(0,1.655,0)
const SPOUT := Vector3(.112,1.091,.275)
const SPONGE_REST := Vector3(.674,.918,.374)
const SOAP_REST := Vector3(.646,.921,.166)
var sponge: Node3D
var soap: Node3D
var handle: Node3D
var duck: Node3D
var water: Node3D
var stream: MeshInstance3D
var pool: MeshInstance3D
var tap_drops: Array[MeshInstance3D] = []
var bubbles: Array[MeshInstance3D] = []
var rinse_drops: Array[MeshInstance3D] = []
var crumbs: Array[MeshInstance3D] = []
var foam: Array[MeshInstance3D] = []
var decor_rng := RandomNumberGenerator.new()

func furnish() -> void:
	decor_rng.seed = 1907
	_walls()
	_vanity()
	_toys()
	_tap()
	_bottles()
	_window()
	_back()
	_lights()
	_fx()

func _walls() -> void:
	var tile_mat := ShaderMaterial.new()
	tile_mat.shader = preload("res://bain/faience.gdshader")
	tile_mat.set_shader_parameter("carreaux",Vector2(24,14))
	tile_mat.set_shader_parameter("ton_clair",Color("d4f4e9"))
	tile_mat.set_shader_parameter("ton_fonce",Color("38aaa9"))
	quad(self,Vector3(0,1.54,-.166),Vector2(5.28,3.08),tile_mat).layers = MIRROR_LAYER
	var floor_mat := tile_mat.duplicate()
	floor_mat.set_shader_parameter("frise",false)
	floor_mat.set_shader_parameter("carreaux",Vector2(16,12))
	floor_mat.set_shader_parameter("ton_clair",Color("eeb07e"))
	floor_mat.set_shader_parameter("ton_fonce",Color("dc7354"))
	quad(self,Vector3(0,0,1.7),Vector2(5.27,3.85),floor_mat).rotation.x = -PI*.5
	block(self,Vector3(0,3.12,1.7),Vector3(5.45,.14,3.88),CREAM)
	block(self,Vector3(0,1.5,3.62),Vector3(5.43,3.13,.14),"f2b882")
	for s in [-1,1]:
		block(self,Vector3(s*2.7,1.51,1.66),Vector3(.16,3.09,3.84),"fff2d6")
	# Miroir serti de trois moulures, face sur z = 0.
	for frame in [[-.102,2.035,1.345,.117,OCEAN],[-.045,1.99,1.295,.069,HONEY],[-.018,1.918,1.232,.026,IVORY]]:
		var rim := block(self, MIRROR_CENTER + Vector3(0,0,frame[0]),Vector3(frame[1],frame[2],frame[3]),frame[4],.066)
		rim.layers = MIRROR_LAYER
	var wood = colored("b86a41",.62)
	block(self,Vector3(1.538,1.743,-.025),Vector3(.71,.043,.245),wood,.017)
	for x in [1.32,1.68]:
		bar(self,Vector3(x,1.59,-.143),Vector3(x,1.73,.049),.013,GOLD)
		block(self,Vector3(x,1.662,-.137),Vector3(.05,.178,.026),OCEAN,.012)
	_plant(Vector3(1.50,1.767,.008),.79)
	bar(self,Vector3(1.202,1.47,-.047),Vector3(1.94,1.47,-.047),.022,colored(GOLD,.3,.45))
	for x in [1.202,1.94]:
		bar(self,Vector3(x,1.47,-.155),Vector3(x,1.47,-.046),.022,GOLD)
		ball(self,Vector3(x,1.47,-.046),Vector3.ONE*.030,GOLD)
	_towel(Vector3(1.41,1.5,-.047),.31,.72,CORAL,IVORY)
	_towel(Vector3(1.75,1.5,-.047),.28,.6,YELLOW,OCEAN)

func _towel(p: Vector3,w: float,h: float,colour: String,accent: String) -> void:
	var cloth := group(self,p)
	for j in 10:
		var y := (j-4.5)/10.
		var z := cos(j*1.52)*.009
		var length := h+.014*sin(j*.64)
		block(cloth,Vector3(y*w,-length*.5,z),Vector3(w*.12,length,.074),colour,.021)
		for dy in [.042,.083]:
			block(cloth,Vector3(y*w,-length+dy,z),Vector3(w*.118,.012,.077),accent,.003)
		bar(cloth,Vector3(y*w,-length+.012,z),Vector3(y*w,-length-.017,z-.003),.003,colour)

func _vanity() -> void:
	var brass := colored(GOLD,.33,.41)
	var enamel := colored(CREAM,.21)
	block(self,Vector3(0,.438,.25),Vector3(2.12,.744,.712),OCEAN,.051)
	for x in [-.805,-.27,.27,.805]:
		block(self,Vector3(x,.445,.606),Vector3(.506,.66,.048),"178784",.02)
		block(self,Vector3(x,.445,.629),Vector3(.423,.565,.018),"32a69d",.009)
		bar(self,Vector3(x,.594,.628),Vector3(x,.594,.682),.016,brass)
		ball(self,Vector3(x,.594,.677),Vector3(.034,.033,.021),brass)
	block(self,Vector3(0,.818,.26),Vector3(2.28,.113,.833),HONEY,.048)
	var terrazzo := ShaderMaterial.new()
	terrazzo.shader = preload("res://bain/terrazzo.gdshader")
	block(self,Vector3(0,.856,.26),Vector3(2.293,.053,.843),terrazzo,.024)
	var origin := Vector3(0,.866,.337)
	turned(self,origin,[
		Vector2(.12,0),Vector2(.30,.012),Vector2(.392,.035),Vector2(.43,.066),Vector2(.452,.112),
		Vector2(.45,.121),Vector2(.441,.131),Vector2(.417,.132),Vector2(.406,.118),
		Vector2(.387,.085),Vector2(.329,.045),Vector2(.27,.034),Vector2(.13,.027),Vector2(.0,.027)],enamel,.605)
	turned(self,origin,[Vector2(.446,.103),Vector2(.454,.111),Vector2(.454,.116),Vector2(.45,.119)],brass,.605)
	bar(self,origin+Vector3.UP*.026,origin+Vector3.UP*.030,.042,colored(CHROME,.19,.59))
	for i in 7:
		var a := i*TAU/7.
		ball(self,origin+Vector3(.021*cos(a),.030,.021*sin(a)),Vector3(.004,.001,.004),DARK,10)
	# Le marchepied est aussi visible dans le miroir.
	block(self,Vector3(-.12,.129,1.02),Vector3(.64,.257,.47),CORAL,.068)
	block(self,Vector3(-.12,.262,1.02),Vector3(.66,.059,.49),IVORY,.025)
	for j in 7:
		block(self,Vector3(-.12,.293,.838+j*.059),Vector3(.5,.008,.021),LAGOON,.003)

func _tap() -> void:
	var silver := colored("accbd2",.22,.42)
	var brass := colored(GOLD,.27,.45)
	var pivot := Vector3(SPOUT.x,.884,.041)
	turned(self,pivot,[Vector2(.067,0),Vector2(.069,.018),Vector2(.054,.028),Vector2(.038,.05),
		Vector2(.038,.177),Vector2(.048,.184),Vector2(.048,.214),Vector2(.031,.224),Vector2(.001,.224)],brass)
	var curve := Curve3D.new()
	curve.add_point(pivot+Vector3(0,.166,0), Vector3.ZERO, Vector3(0,.227,0))
	curve.add_point(SPOUT+Vector3.UP*.032,Vector3(0,.16,0),Vector3.ZERO)
	for i in 15:
		var p := curve.sample(0,i/15.)
		var q := curve.sample(0,(i+1)/15.)
		bar(self,p,q,.024,silver)
		ball(self,p,Vector3.ONE*.024,silver)
	bar(self,SPOUT,SPOUT+Vector3.UP*.049,.032,brass)
	bar(self,SPOUT-Vector3.UP*.003,SPOUT+Vector3.UP*.004,.021,DARK)
	handle = group(self,pivot + Vector3(.085,.132,.002))
	bar(handle,Vector3(-.06,0,0),Vector3(.028,0,0),.026,silver)
	bar(handle,Vector3(.018,-.015,0),Vector3(.018,.126,0),.017,brass)
	ball(handle,Vector3(.018,.138,0),Vector3(.029,.039,.028),colored(CORAL,.21))

func _toys() -> void:
	var sunny := colored("ffbc0a",.33)
	sponge = group(self,SPONGE_REST)
	sponge.rotation.y = -.36
	block(sponge,Vector3.ZERO,Vector3(.188,.074,.122),sunny,.029)
	block(sponge,Vector3(0,-.025,0),Vector3(.189,.03,.127),"299979",.014)
	for i in 25:
		var r := decor_rng.randf_range(.002,.009)
		var v := Vector3(decor_rng.randf_range(-.073,.073),.036,decor_rng.randf_range(-.042,.042))
		if i%2==0:
			v.z = .060
			v.y = decor_rng.randf_range(-.009,.022)
		ball(sponge,v,Vector3.ONE*r*.75,"dc8218",10)
	var plate := group(self,SOAP_REST-Vector3.UP*.029)
	plate.rotation.y = .28
	block(plate,Vector3.ZERO,Vector3(.224,.018,.156),OCEAN,.008)
	for x in [-.069,-.035,0,.035,.069]:
		block(plate,Vector3(x,.01,0),Vector3(.011,.013,.124),IVORY,.004)
	soap = group(self,SOAP_REST)
	soap.rotation.y = .31
	block(soap,Vector3(0,.014,0),Vector3(.166,.059,.105),colored("ff8097",.27),.03)
	ball(soap,Vector3(0,.043,0),Vector3(.054,.003,.026),BLUSH)
	duck = group(self,Vector3(.42,.95,.021))
	duck.rotation.y = -.31
	ball(duck,Vector3.ZERO,Vector3(.095,.062,.105),sunny)
	ball(duck,Vector3(.0,.083,.05),Vector3(.070,.070,.067),sunny)
	ball(duck,Vector3(0,.067,.111),Vector3(.055,.014,.038),"ff680c")
	ball(duck,Vector3(0,.05,.106),Vector3(.046,.009,.031),"d94c0d")
	for side in [-1,1]:
		ball(duck,Vector3(side*.035,.105,.102),Vector3(.012,.016,.009),DARK)
		ball(duck,Vector3(side*.031,.111,.111),Vector3.ONE*.004,CREAM)
		ball(duck,Vector3(side*.076,.005,-.015),Vector3(.029,.032,.066),YELLOW).rotation.x = .33
	ball(duck,Vector3(.0,.035,-.086),Vector3(.053,.03,.057),YELLOW).rotation.x = .6

func _bottles() -> void:
	var matte := colored("fffdee",.26)
	var goblet := Vector3(.918,.885,.254)
	turned(self,goblet,[Vector2(.058,0),Vector2(.064,.014),Vector2(.078,.158),Vector2(.073,.168),
		Vector2(.066,.16),Vector2(.054,.016),Vector2(0,.016)],colored("25afa4",.23))
	writing(self,goblet + Vector3(0,.091,.076),"POUF",.033,IVORY)
	for j in 3:
		var angle := (j-1)*.233
		var brush := group(self,goblet + Vector3((j-1)*.019,.063,.023*(1-j)))
		brush.rotation.z = -angle
		brush.rotation.y = -.4+j*.48
		var col: String = [CORAL,YELLOW,GLASS][j]
		bar(brush,Vector3.ZERO,Vector3.UP*.213,.012,col,.008)
		block(brush,Vector3(0,.24,0),Vector3(.027,.073,.018),col,.008)
		for k in 6:
			block(brush,Vector3(0,.216+k*.01,.014),Vector3(.022,.008,.019),IVORY if k%3 else LAGOON,.003)
	for desc in [[-.8,.278,.303,"559bd9"],[-.6,.107,.253,"ff9580"],[-.962,.104,.209,"fcc254"],[1.037,.048,.278,"88bd53"]]:
		var bottle := group(self,Vector3(desc[0],.886,desc[1]))
		var h: float = desc[2]
		turned(bottle,Vector3.ZERO,[Vector2(.051,0),Vector2(.063,.013),Vector2(.067,h*.59),
			Vector2(.052,h*.74),Vector2(.023,h*.8),Vector2(.023,h*.89)],colored(desc[3],.29),.80)
		bar(bottle,Vector3.UP*h*.82,Vector3.UP*h*.94,.032,matte)
		block(bottle,Vector3(.012,h*.98,0),Vector3(.083,.022,.04),OCEAN,.01)
		ball(bottle,Vector3(0,h*.46,.05),Vector3(.048,.052,.007),matte)
		writing(bottle,Vector3(.0,h*.48,.058),"BULLE",.02,OCEAN)
		bar(bottle,Vector3(.0,h*.27,.054),Vector3(.0,h*.29,.054),.008,CORAL)
	_plant(Vector3(-.971,.886,.502),.59)

func _plant(p: Vector3, factor: float) -> void:
	var pot := group(self,p)
	pot.scale = Vector3.ONE*factor
	turned(pot,Vector3.ZERO,[Vector2(.09,0),Vector2(.12,.17),Vector2(.135,.175),Vector2(.135,.207),Vector2(.106,.207),Vector2(.1,.176)],"ec6b42")
	bar(pot,Vector3.UP*.16,Vector3.UP*.19,.112,"684332")
	for i in 17:
		var a := i*2.4
		var tip := Vector3(.212*cos(a),.32+.14*sin(i*.36),.212*sin(a))
		var base := Vector3.UP*.171
		var leaf := ball(pot,base.lerp(tip,.63),Vector3(.053,.138,.027),["429c61","8fbe42","4ba345"][i%3],14)
		leaf.quaternion = Quaternion(Vector3.UP,base.direction_to(tip))
		bar(pot,base,tip,.004,"41793d")

func _window() -> void:
	var casement := group(self,Vector3(-1.687,1.714,-.082))
	var outside := colored("8fd6fc",.7,0.,.58)
	block(casement,Vector3(0,0,-.042),Vector3(.947,1.15,.023),outside).layers = MIRROR_LAYER
	for i in 16:
		var x := -.365+.048*i
		var y := -.389+.083*sin(i*.63)
		ball(casement,Vector3(x,y,-.021),Vector3(.114,.162,.014),colored(["8fca51","74b451","bddd5f"][i%3],.5,0.,.37)).layers = MIRROR_LAYER
	for side in [-1,1]:
		block(casement,Vector3(side*.511,0,0),Vector3(.085,1.29,.126),IVORY,.012)
		block(casement,Vector3(0,side*.611,0),Vector3(1.083,.076,.125),IVORY,.013)
	block(casement,Vector3.ZERO,Vector3(.046,1.145,.052),IVORY,.007)
	block(casement,Vector3(0,.196,0),Vector3(.95,.051,.056),IVORY,.008)
	block(casement,Vector3(0,-.645,.03),Vector3(1.21,.066,.288),HONEY,.017)
	_plant(Vector3(-1.44,1.108,.005),.79)

func _back() -> void:
	# La porte, l'affiche et les patères sont visibles dans le miroir.
	var room := group(self,Vector3(-.03,0,3.53))
	room.rotation.y = PI
	block(room,Vector3(0,1.078,0),Vector3(1.22,2.255,.147),IVORY,.034)
	block(room,Vector3(0,1.077,.059),Vector3(1.084,2.117,.089),"2f8e98",.023)
	for j in 3:
		block(room,Vector3(0,.365+j*.7,.104),Vector3(.88,.514,.071),"24717f",.017)
		block(room,Vector3(0,.365+j*.7,.139),Vector3(.79,.445,.041),"52a69e",.017)
	bar(room,Vector3(.408,.904,.149),Vector3(.408,.904,.27),.035,GOLD)
	ball(room,Vector3(.408,.904,.263),Vector3(.063,.061,.049),GOLD)
	var art := group(room,Vector3(1.658,1.586,.038))
	art.rotation.z = -.074
	block(art,Vector3.ZERO,Vector3(.91,1.184,.079),HONEY,.034)
	block(art,Vector3(0,0,.043),Vector3(.818,1.09,.025),IVORY,.009)
	block(art,Vector3(0,0,.059),Vector3(.764,1.033,.014),LAGOON,.005)
	ball(art,Vector3(-.112,.084,.085),Vector3(.249,.249,.019),YELLOW)
	for j in 4:
		ball(art,Vector3(.051-j*.06,-.164-j*.037,.101+j*.013),Vector3(.27+j*.01,.126,.024),[GLASS,IVORY,"164f87","1177a4"][j])
	for j in 3:
		var bird := Vector3(.085+j*.065,.29+j*.052,.11)
		bar(art,bird-Vector3(.066,-.023,0),bird,.009,IVORY)
		bar(art,bird,bird+Vector3(.057,.044,0),.009,IVORY)
	block(room,Vector3(-1.419,1.75,.092),Vector3(1.026,.156,.121),HONEY,.017)
	for j in 3:
		var x := -1.742+j*.32
		ball(room,Vector3(x,1.738,.186),Vector3.ONE*.056,GOLD)
		_towel(Vector3(-x-.03,1.73,3.289),.297,.814-.097*j,[CORAL,LAGOON,YELLOW][j],IVORY)

func _lights() -> void:
	for x in [-1.052,1.052]:
		bar(self,Vector3(x,1.82,-.145),Vector3(x,1.82,.011),.033,colored(GOLD,.31,.47))
		bar(self,Vector3(x,1.672,.021),Vector3(x,1.726,.021),.071,GOLD)
		bar(self,Vector3(x,1.72,.021),Vector3(x,1.98,.021),.063,colored("fff3bf",.32,0.,1.03))
		for y in [1.713,1.985]:
			ball(self,Vector3(x,y,.021),Vector3(.073,.039,.073),GOLD)
	for data in [
		[Vector3(-1.38,2.086,.81),"fff5d5",1.56,4.6],
		[Vector3(.76,2.183,.523),"fff4df",.91,3.4],
		[Vector3(.013,2.477,2.464),"d8feff",.85,4.7]]:
		var lamp := OmniLight3D.new()
		lamp.light_color = Color(data[1])
		lamp.light_energy = data[2]
		lamp.omni_range = data[3]
		lamp.light_specular = .61
		lamp.omni_attenuation = 1.18
		lamp.shadow_enabled = data[0].x < -1.0
		lamp.shadow_blur = 2.
		lamp.shadow_normal_bias = .5
		add_child(lamp)
		lamp.position = data[0]

func _fx() -> void:
	water = group(self, Vector3.ZERO)
	water.visible = false
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://bain/mousse.gdshader")
	var jet_mat := mat.duplicate()
	jet_mat.set_shader_parameter("filet",true)
	stream = bar(water,SPOUT-Vector3.UP*.193,SPOUT,.015,jet_mat,.018)
	var wet := mat.duplicate()
	wet.set_shader_parameter("bassin",true)
	pool = ball(water,Vector3(0,.923,.337),Vector3(.294,.008,.164),wet,36)
	var spray := mat.duplicate()
	spray.set_shader_parameter("goutte",true)
	for i in 26:
		tap_drops.append(ball(water,SPOUT,Vector3(.004,.008,.004),spray,8))
	for i in 53:
		var drop := ball(self,Vector3.ZERO,Vector3(.007,.017,.007),spray,10)
		drop.visible = false
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rinse_drops.append(drop)
	for i in 14:
		var stain := ball(water,Vector3.ZERO,Vector3(.018,.004,.013),colored("995126",.25),10)
		stain.visible = false
		crumbs.append(stain)
	for i in 34:
		var bubble := ball(self,Vector3.ZERO,Vector3.ONE*.03,mat,14)
		bubble.visible = false
		bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		bubbles.append(bubble)
	for i in 30:
		var cloud := ball(self,Vector3.ZERO,Vector3.ONE*.018,colored("f6fffe",.22,.02,.22),12)
		cloud.visible = false
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		foam.append(cloud)
