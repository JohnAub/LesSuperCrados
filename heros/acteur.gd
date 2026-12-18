extends Node3D
## Les os des six héros partagent une pose de référence verticale.
## La géométrie, les pigments et le masque de taches viennent de l'atelier Blender.

const COSTUMES = [
	preload("res://heros/hero_0.glb"), preload("res://heros/hero_1.glb"),
	preload("res://heros/hero_2.glb"), preload("res://heros/hero_3.glb"),
	preload("res://heros/hero_4.glb"), preload("res://heros/hero_5.glb")]
const JOUETS = preload("res://heros/jouets.glb")
const ETOFFE = preload("res://heros/tissu.gdshader")
const TEINTES = [Color.TRANSPARENT, Color("22e2a8"), Color("ff812f"), Color("803bff")]
const CANONS = [.337, .46, .45, .658, .31, .391]
const RECHARGES = [1.1, 1.45, 1.7, 1.3, 1.92]
var rig: Skeleton3D
var modele: Node3D
var jouets: Node3D
var armes: Array[Node3D] = []
var tissu := ShaderMaterial.new()
var os := {}
var vue_subjective: Node3D
var temps := 0.0
var foulee := 0.0
var elan := 0.0
var poids := 1.0
var duree := 0.0
var geste := ""
var numero := 0
var arme := -1
var hauteur := .63
var inclinaison := 0.
var balancement := 0.
var pression := 0.
var salete := -1.
var recul := 0.
var tenue := 0
var pos_sol: Array[float] = [0.,0.]
var profondeur_appui: Array[float] = [0.,0.]
var contact: Array[float] = [0.,0.]

func setup(index: int, variante: int) -> void:
	if modele != null:
		modele.free()
		jouets.free()
		armes.clear()
		os.clear()
		arme = -1
		temps = 0.
		geste = ""
	numero = posmod(index, COSTUMES.size())
	tenue = posmod(variante, TEINTES.size())
	modele = COSTUMES[numero].instantiate()
	add_child(modele)
	rig = modele.find_children("*","Skeleton3D",true,false)[0]
	for b in rig.get_bone_count():
		os[rig.get_bone_name(b)] = b
	tissu.shader = ETOFFE
	tissu.set_shader_parameter("teinte", TEINTES[tenue])
	for mesh in modele.find_children("*","MeshInstance3D",true,false):
		mesh.set_surface_override_material(0,tissu)
		mesh.extra_cull_margin = .9
	jouets = JOUETS.instantiate()
	add_child(jouets)
	for j in 6:
		var obj = jouets.find_child("Jouet%d"%j,true,false)
		obj.visible = false
		obj.set_surface_override_material(0,tissu)
		armes.append(obj)
	animate(0.,0.,"idle",0.,.5,0.,0)

func muzzle() -> Vector3:
	if not visible and is_instance_valid(vue_subjective) and vue_subjective.visible:
		return vue_subjective.muzzle()
	if arme < 0:
		return to_global(Vector3(.245,1.02,-.48))
	return jouets.to_global(Vector3(0., .236 if arme==4 else .103, -CANONS[arme]))

func _tourner(nom: String, x: float, y:=0., z:=0.) -> void:
	var index: int = os[nom]
	var cible := Quaternion.from_euler(Vector3(x,y,z))
	rig.set_bone_pose_rotation(index,rig.get_bone_pose_rotation(index).slerp(cible,poids))

func _decaler(nom:String, delta:Vector3) -> void:
	var index: int = os[nom]
	var cible := rig.get_bone_rest(index).origin + delta
	rig.set_bone_pose_position(index,rig.get_bone_pose_position(index).lerp(cible,poids))

func _echelle(nom:String, sx:float, sy:float, sz:=1.) -> void:
	rig.set_bone_pose_scale(os[nom], Vector3(sx,sy,sz))

func _physics_process(_dt:float) -> void:
	# La pose est interpolée au rythme du rendu. Les deux sondes d'appui
	# utilisent le pas de physique, seul moment où l'espace de collision est sûr.
	if not is_visible_in_tree() or geste not in ["idle","run","aim","fire","reload","panic","vacuum","land","crouch"]:
		contact.fill(0.)
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null or cam.global_position.distance_squared_to(global_position)>144.:
		contact.fill(0.)
		return
	contact[0] = _sol(1,profondeur_appui[0])
	contact[1] = _sol(-1,profondeur_appui[1])

func _sol(cote:int, z:float) -> float:
	# Projection sur le décor uniquement, en ignorant les autres participants.
	var point := to_global(Vector3(.11*cote,.26,z))
	var requete := PhysicsRayQueryParameters3D.create(point,point-Vector3.UP*.54,1)
	var sol := get_world_3d().direct_space_state.intersect_ray(requete)
	if sol.is_empty(): return 0.
	return clampf(sol.position.y - global_position.y,-.11,.16)

func _jambe(s: int, t: String, phase: float, vitesse: float, pose: String) -> void:
	# Cible de cheville en espace local. Les deux segments font 25,8 cm.
	# La loi des cosinus donne l'ouverture du genou sur tout le cycle de marche.
	var amplitude := minf(.318,.113+.039*vitesse) * elan
	var profondeur := sin(phase)*amplitude
	var levee := clampf(-cos(phase),0.,1.) * (.08+.027*vitesse)*elan
	var j := 0 if s==1 else 1
	profondeur_appui[j] = profondeur
	pos_sol[j] = lerpf(pos_sol[j],contact[j],poids)
	var descente := hauteur-.132-levee-pos_sol[j]
	var a := atan2(-profondeur,descente)
	var b := acos(clampf(Vector2(profondeur,descente).length()/.516,.033,.999))
	var cuisse := a+b
	var genou := -2.*b
	var pied := -a+b - levee*1.35
	match pose:
		"jump":
			cuisse = 1.12 if s==1 else -.25
			genou = -1.32 if s==1 else -.82
			pied = -.14
		"climb":
			cuisse = 1.03+.63*s*sin(temps*10.)
			genou = -1.52-.43*s*sin(temps*10.)
			pied = .44
		"roll":
			cuisse = 1.77
			genou = -2.35
			pied = -.26
		"slide":
			cuisse = 1.38 if s==1 else 1.8
			genou = -.23 if s==1 else -1.48
			pied = -.35
		"crawl":
			cuisse = -.81+.42*sin(phase)
			genou = -.87-.48*sin(phase)
			pied = .16
		"win":
			cuisse = .12+.27*maxf(0.,s*sin(temps*8.))
			genou = -.25-.57*maxf(0.,s*sin(temps*8.))
			pied = .11
	_tourner("Cuisse"+t,cuisse,0.,.026*s)
	_tourner("Mollet"+t,genou)
	_tourner("Pied"+t,pied,-s*.058,-.026*s)

func _bras(s:int,t:String,phase:float,pose:String,visee:float,arme_id:int) -> void:
	var pompe := sin(phase)*elan
	var bras := .08+.66*pompe
	var coude := .36+.56*elan
	var ecart := .16*s
	var lacet := 0.
	var poignet := 0.
	if s==1:
		bras = .12+.28*pompe
		coude = .89+.18*elan
		poignet = -.27+.14*pompe
	match pose:
		"aim","fire":
			if s==1:
				bras = 1.24+.84*visee+recul*.18
				coude = .63+.25*visee+recul*.13
				ecart = .061
				poignet = visee+recul*.2
			else:
				bras = .42+.13*visee
				coude = 1.01
				ecart = -.21
				lacet = -.36
		"reload":
			var progression := clampf(duree/RECHARGES[arme_id],0.,1.)
			var geste_main := sin(PI*progression)
			var tour := sin((2.+arme_id)*PI*progression)
			if s==1:
				bras = .46+.2*tour
				coude = .79+.58*geste_main
				poignet = (.72+arme_id*.14)*geste_main
				ecart = -.23*geste_main
				lacet = .39*geste_main
			else:
				bras = .42+.32*geste_main
				coude = .66+1.17*geste_main+.27*tour
				ecart = .45*geste_main
				lacet = -.36*geste_main
		"vacuum":
			bras = .41+.06*sin(22.*temps)
			coude = .43
			poignet = -.79
			lacet = .12*sin(7.*temps)
		"panic":
			if s==-1:
				bras = 1.79
				coude = 1.07
				ecart = .46
				lacet = -.18
			else:
				bras = 1.61+.84*pompe
				coude = .66
				ecart = .99+.41*sin(temps*16.)
		"wash":
			var scrub := sin(temps*13.+s)
			bras = 1.28+.38*scrub
			coude = 1.28+.21*cos(temps*13.)
			ecart = -.28*s+.13*scrub
			lacet = .15*s
		"win":
			bras = 2.48+.38*sin(temps*8.+s)
			coude = .38+.24*sin(temps*9.)
			ecart = .75*s
		"jump":
			bras = .82*s
			ecart = .83*s
			coude = .55
		"climb":
			bras = 1.94-.52*s*sin(temps*10.)
			coude = .69
			ecart = .09*s
		"crawl":
			bras = 1.71+.5*sin(phase)
			coude = .83
		"roll","slide":
			bras = 1.32 if pose=="roll" else -.73
			coude = 1.1 if pose=="roll" else .28
	_tourner("Bras"+t,bras,lacet,ecart)
	_tourner("Coude"+t,coude)
	_tourner("Main"+t,poignet-bras-coude-inclinaison if s==1 and jouets.visible else .0)

func animate(delta:float, speed:float, action:String, aim:float, ammo:float, dirt:float, weapon:int) -> void:
	var cible_arme := 5 if action=="vacuum" else clampi(weapon,0,4)
	if cible_arme != arme:
		if arme>=0: armes[arme].visible=false
		arme=cible_arme
		armes[arme].visible=true
	jouets.visible=action not in ["climb","roll","slide","crawl","panic","wash","win"]
	var nouveau := geste!=action
	if nouveau or salete!=dirt:
		tissu.set_shader_parameter("flexible",jouets.visible and dirt==0.)
	if nouveau:
		duree=0.
		geste=action
		if action=="fire": recul=1.
	duree+=delta
	temps+=delta
	poids = 1. if delta==0. else 1.-exp(-delta*(32. if action=="fire" or speed>4. else 22.))
	var marche := clampf(speed/1.65,0.,1.)
	elan=lerpf(elan,marche,poids)
	foulee=fmod(foulee+delta*TAU*(.86+.265*speed)*elan,TAU)
	var souffle := sin(temps*3.07+numero*2.7)
	var bond := (absf(cos(foulee))-.5)*elan
	var danse := .044*bond+.007*souffle
	var niveau := .624+danse-.0065*speed
	var penche := -.039*speed+.015*souffle
	var avance := 0.
	var roulis := .05*elan*sin(foulee)
	var direction := .115*sin(foulee)*elan
	var angle_corps := 0.
	var menton := .019+aim*.79-.64*penche
	var non := .05*sin(temps*1.41+numero)*(1.-elan)
	var sale := clampf(dirt,0.,1.)
	var rire := 0.
	match action:
		"jump":
			niveau=.66
			penche=-.18
		"land":
			niveau=.449
			penche=-.51
		"crouch":
			niveau=.33+danse
			penche=-.74
			menton=.52
		"crawl":
			niveau=.221+.017*sin(foulee)
			penche=-1.38
			menton=.78
		"slide":
			niveau=.205
			penche=.79
			menton=-.61
		"roll":
			var fraction := clampf(duree/.53,0.,1.)
			angle_corps=-TAU*smoothstep(.04,.96,fraction)
			avance=.17*sin(angle_corps)
			penche=-.79
			menton=-.54
			# Les trois points de roulement sont le bassin, le sac puis le casque.
			var dos := angle_corps+penche
			var sommet := .042*cos(angle_corps)+.387*cos(dos)+.012*sin(dos)+.283*cos(dos+menton)
			var bocal := .042*cos(angle_corps)+.248*cos(dos)-.286*sin(dos)
			niveau=maxf(.32,maxf(.34-sommet,.224-bocal))
		"climb":
			niveau=.51+.053*sin(temps*10.)
			penche=-.22
			menton=.44
		"panic":
			penche=-.28
			non=.24*sin(temps*17.)
			menton=.34
			roulis=.13*sin(temps*15.)
		"wash":
			menton=-.098+.077*cos(13.*temps)
			penche=-.106
			non=.16*sin(temps*9.)
		"vacuum":
			penche=-.49
			menton=-.14
			niveau=.531
		"win","laugh":
			rire=absf(sin(temps*9.))
			menton=.19+.12*rire
			roulis=.14*sin(temps*8.)
			niveau=.59+(.26 if action=="win" else .06)*rire
		"aim","fire":
			penche=-.11+recul*.09
			direction=.12
			menton=.07+aim*.74
			non=-.12
		"reload":
			menton=-.38
			non=-.16
	hauteur=lerpf(hauteur,niveau,poids)
	inclinaison=penche
	_decaler("Bassin",Vector3(.019*elan*cos(foulee),niveau-.648,avance))
	_tourner("Bassin",angle_corps)
	_tourner("Buste",penche,direction,roulis)
	_tourner("Tete",menton,non,.027*sin(temps*1.8)-roulis*.5)
	var clin := 1.-smoothstep(.0,.082,absf(fmod(temps+numero*.41,3.37)-2.51))
	var grimace := maxf(float(action=="panic"),smoothstep(.15,.43,sale))
	for s in [1,-1]:
		var suffixe := "D" if s==1 else "G"
		var phase := foulee if s==1 else foulee+PI
		_jambe(s,suffixe,phase,speed,action)
		_bras(s,suffixe,phase,action,aim,weapon)
		_tourner("Cheveux"+suffixe,.17*bond,0.,s*(.038*souffle+.18*bond))
		_tourner("Sourcil"+suffixe,0.,0.,s*(.055+.16*float(action in ["aim","fire"])-.33*sale))
		_decaler("Sourcil"+suffixe, Vector3(0.,.009*grimace+.004*souffle*s-.009*clin,0.))
		_echelle("Oeil"+suffixe,1.,maxf(.038,(1.-clin)*(1.-.39*rire+.07*grimace)))
	_echelle("Bouche",1.-.41*sale,.82+.38*rire+.09*souffle)
	_decaler("Bouche",Vector3(0.,0.,.042*grimace))
	_decaler("Degout",Vector3(0.,0.,-.052*grimace))
	_echelle("Degout",1.+.11*sin(temps*8.),1.+.13*cos(temps*13.))
	# Le pan de la cape réagit en retard à l'accélération et au vent.
	balancement = lerpf(balancement,clampf(speed*.083,0.,.69),1.-exp(-8.*delta))
	var cape_haute := -.85 if action=="slide" else (.31 if action=="roll" else 0.)
	_tourner("Cape",cape_haute-.055-.24*balancement+.035*sin(temps*4.3),roulis,.047*sin(temps*3.7))
	_tourner("Pan",-.82*balancement+.085*sin(temps*6.2+foulee),.12*sin(temps*5.2),roulis)
	_decaler("Sac",Vector3(.008*sin(foulee)*elan,.037*bond+.027*recul,0.))
	_tourner("Sac",.074*bond,0.,-.64*roulis)
	pression=lerpf(pression,clampf(ammo,0.,1.),poids)
	_echelle("Reserve",1.,maxf(.015,pression))
	_tourner("Aiguille",0.,0.,1.69-3.38*pression+.046*sin(temps*14.))
	_decaler("Pompe",Vector3(0.,.028*recul+.019*float(action in ["vacuum","reload"])*sin(temps*24.),0.))
	tissu.set_shader_parameter("pression",pression)
	if sale!=salete:
		salete=sale
		tissu.set_shader_parameter("salete",salete)
	if jouets.visible:
		jouets.transform = rig.get_bone_global_pose(os.MainD).translated_local(Vector3(0.,-.058,0.))
	recul=move_toward(recul,0.,delta*6.3)
