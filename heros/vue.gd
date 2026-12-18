extends Node3D
## Vue subjective du joueur. À placer sous la caméra active.
## Le rayon de sortie physique part du même point que le canon dessiné.
const JOUETS := preload("res://heros/jouets.glb")
const GANTS := preload("res://heros/gants.glb")
const PREMIER_PLAN := preload("res://heros/subjective.gdshader")
const EQUIPEMENT := preload("res://heros/acteur.gd")
const LATEX := [Color("ffca2a"),Color("16dce6"),Color("ffd43c"),Color("9bfc75"),Color("c4ff25"),Color("72e4ff")]
const TISSUS := [Color("ee352e"),Color("f6b51b"),Color("15bca8"),Color("fc692a"),Color("874be4"),Color("f43a83")]
const CAPACITES := [8.,12.,6.,6.,8.,1.]
const COUPS := [.94,.47,1.42,.84,1.35,.0]
const LEVEES := [.0,.135,.099,.094,.127,.0]
var materiau := ShaderMaterial.new()
var canons: Array[Node3D] = []
var maintien: Node3D
var poignee: Node3D
var visee := 0.
var pas := 0.
var temps := 0.
var recul := 0.
var impulsion := 0.
var rebond := 0.
var penche := 0.
var echange := 0.
var azimut := 0.
var fait_feu := -1
var modele := -1
var tenue := -1
var dernier_niveau := -1

func _ready() -> void:
	materiau.shader = PREMIER_PLAN
	var jouets = JOUETS.instantiate()
	var bras = GANTS.instantiate()
	add_child(jouets)
	add_child(bras)
	for i in 6:
		var outil = jouets.find_child("Jouet%d"%i,true,false)
		outil.visible=false
		canons.append(outil)
	maintien=bras.find_child("GantG",true,false)
	poignee=bras.find_child("GantD",true,false)
	for objet in find_children("*","MeshInstance3D",true,false):
		objet.material_override=materiau
		objet.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		objet.ignore_occlusion_culling=true
		objet.extra_cull_margin=.45
		objet.gi_mode=GeometryInstance3D.GI_MODE_DISABLED

func muzzle() -> Vector3:
	if modele < 0: return to_global(Vector3(0.,.103,-.336))
	return to_global(Vector3(0.,.236 if modele==4 else .103,-EQUIPEMENT.CANONS[modele]))

func update_view(dt:float,joueur) -> void:
	var hero:int=joueur.hero
	var variante:int=joueur.skin.tenue
	if joueur.skin.vue_subjective!=self:
		joueur.skin.vue_subjective=self
	if tenue!=4*hero+variante:
		tenue=4*hero+variante
		materiau.set_shader_parameter("couleur_gant",LATEX[hero])
		materiau.set_shader_parameter("couleur_manche",TISSUS[hero] if variante==0 else EQUIPEMENT.TEINTES[variante])
	var choix:int=5 if joueur.suction>0. else joueur.weapon
	var camera := get_parent() as Camera3D
	if choix!=modele:
		if modele>=0:
			canons[modele].visible=false
			echange=1.
		else:
			azimut=camera.rotation.y
		modele=choix
		canons[modele].visible=true
		dernier_niveau=-1
	if dernier_niveau!=joueur.chamber:
		dernier_niveau=joueur.chamber
		materiau.set_shader_parameter("charge",float(dernier_niveau)/CAPACITES[modele])
	if fait_feu!=joueur.shots:
		if fait_feu>=0 and joueur.shot_time>0.:
			recul=COUPS[modele]
		fait_feu=joueur.shots
	temps+=dt
	var vitesse:=clampf(Vector2(joueur.velocity.x,joueur.velocity.z).length(),0.,8.)
	var allure:=minf(vitesse/4.7,1.35)
	pas=fmod(pas+dt*(6.1+vitesse*1.77)*minf(1.,allure*2.),TAU)
	var poids:=1.-exp(-dt*17.)
	visee=lerpf(visee,float(joueur.aiming and choix!=5 and joueur.reload_time<=0.),poids)
	var changement:=angle_difference(azimut,camera.rotation.y)
	azimut=camera.rotation.y
	penche=lerpf(penche,clampf(changement/maxf(.008,dt)*.018,-.077,.077),poids)
	var baisse:=.27 if joueur.action in ["roll","climb","panic"] else 0.
	impulsion=lerpf(impulsion,baisse,poids)
	rebond=lerpf(rebond,clampf(-joueur.velocity.y*.005,-.037,.044),poids)
	var chargement:=0.
	var piston:=0.
	if joueur.reload_time>0. and choix<5:
		var phase:=clampf(1.-joueur.reload_time/EQUIPEMENT.RECHARGES[choix],0.,1.)
		chargement=sin(PI*phase)
		piston=chargement*sin(phase*PI*(3.+choix))
	var balancement:=allure*(1.-.78*visee)
	var mouv_x:=sin(pas)*.019*balancement+penche*.53
	var mouv_y:=cos(pas*2.)*.012*balancement+.0045*sin(temps*3.1)
	position=Vector3(.229,-.218,-.491).lerp(Vector3(.105,-.265,-.70),visee)
	position+=Vector3(mouv_x-.03*chargement,mouv_y+rebond-LEVEES[choix]-.16*echange-impulsion,.047*recul)
	rotation=Vector3(.103-.061*visee+.137*recul-.42*echange+.26*chargement,
			.23-.142*visee+.025*balancement*cos(pas)+penche+.18*chargement,
			-.075+.066*visee+.043*balancement*sin(pas)+chargement*(.64+.078*choix))
	if choix==5:
		position.y+=.007*sin(temps*24.)
		rotation.x-=.113
	maintien.position=Vector3(-.057*chargement,.087*chargement+.042*piston,-.045*piston)
	maintien.rotation.z=-.42*chargement
	poignee.position.y=.003*sin(temps*3.1)
	materiau.set_shader_parameter("flash",minf(recul,1.))
	echange=move_toward(echange,0.,dt*5.7)
	recul=move_toward(recul,0.,dt*8.6)
