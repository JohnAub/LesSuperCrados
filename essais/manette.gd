extends Node
## Touche physique simulée via Input, sans écrire dans le profil du joueur.
const R=preload("res://jeu/regles.gd")
const TEST_DEVICE=3
const DOSSIER="res://preuves/manette/"
var g
var m
var rapport
var images=false
var nb=0
var echecs=0

func begin(game):
	g=game
	m=g.menu
	images=OS.get_cmdline_user_args().has("--photo")
	rapport=FileAccess.open(DOSSIER+("vulkan.txt" if images else "commandes.txt"),FileAccess.WRITE)
	executer.call_deferred()

func note(texte):
	print(texte)
	rapport.store_line(texte)
	rapport.flush()

func test(ok,t):
	nb+=1
	if not ok: echecs+=1
	note(("OK   " if ok else "ÉCHEC   ")+t)
	return ok

func delai(n=3):
	for i in n: await get_tree().process_frame

func touche(code,appui=true):
	var e=InputEventJoypadButton.new()
	e.device=TEST_DEVICE
	e.button_index=code
	e.pressed=appui
	Input.parse_input_event(e)
	await delai(2)

func clic(code):
	await touche(code)
	await touche(code,false)

func axe(id,valeur):
	var e=InputEventJoypadMotion.new()
	e.device=TEST_DEVICE
	e.axis=id
	e.axis_value=valeur
	Input.parse_input_event(e)
	await delai(2)

func photo(nom):
	if not images: return
	await delai(14)
	await RenderingServer.frame_post_draw
	var err=get_viewport().get_texture().get_image().save_jpg(DOSSIER+nom+".jpg",.94)
	if err!=OK: test(false,"écriture de "+nom)

func profils():
	var f="user://manette-essai.cfg"
	var avant=R.read_profile(f)
	test(avant.difficulty==R.TRES_FACILE and avant.help and avant.pad_bindings==R.PAD_DEFAULT,"nouveau profil en Très facile, visée active")
	avant.difficulty=1
	avant.hero=4
	avant.badges=[1,3]
	avant.erase("pad_bindings")
	R.save_profile(avant,f)
	var lu=R.read_profile(f)
	test(lu.difficulty==1 and lu.hero==4 and lu.badges==[1,3] and lu.pad_bindings==R.PAD_DEFAULT,"lecture d’un ancien profil sans perdre niveau, héros ni médailles")
	lu.pad_bindings.tir=lu.pad_bindings.vise
	R.save_profile(lu,f)
	test(R.read_profile(f).pad_bindings==R.PAD_DEFAULT,"réparation des boutons en double")
	lu.pad_bindings.tir=404
	R.save_profile(lu,f)
	test(R.read_profile(f).pad_bindings==R.PAD_DEFAULT,"réparation d’un code inconnu")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(f))

func toutes_les_touches():
	var options=R.DEFAULT.duplicate(true)
	var erreurs=[]
	for action in R.PAD_DEFAULT:
		R.pad_bind(options,action,JOY_BUTTON_DPAD_LEFT)
		await touche(JOY_BUTTON_DPAD_LEFT)
		if not Input.is_action_pressed(action): erreurs.append(action)
		await touche(JOY_BUTTON_DPAD_LEFT,false)
		if Input.is_action_pressed(action): erreurs.append(action)
		R.pad_reset(options)
	test(erreurs.is_empty(),"appui et relâchement des 14 commandes réaffectées · anomalies "+str(erreurs))
	test(InputMap.action_get_events("tir").size()==2 and InputMap.action_get_events("saut").size()==2,"clavier et souris préservés sans doublon")
	m.show_panel("accueil")
	await delai()

func menus():
	await photo("accueil")
	await axe(JOY_AXIS_LEFT_Y,.94)
	await axe(JOY_AXIS_LEFT_Y,0.)
	test(m.focus_index==1,"navigation au stick gauche sur la manette numéro 3")
	for i in 3: await clic(JOY_BUTTON_DPAD_DOWN)
	await clic(JOY_BUTTON_A)
	if not test(m.panel=="manette","accès aux réglages par la croix puis A"): return
	await photo("boutons")
	await clic(JOY_BUTTON_DPAD_RIGHT)
	test(m.focus_index==7,"passage à la colonne de droite")
	await clic(JOY_BUTTON_DPAD_LEFT)
	await clic(JOY_BUTTON_A)
	if not test(m.panel=="affectation","sélection de Tirer"): return
	await photo("attente")
	await axe(JOY_AXIS_RIGHT_Y,.83)
	await axe(JOY_AXIS_RIGHT_Y,0.)
	await axe(JOY_AXIS_TRIGGER_RIGHT,.3)
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	test(m.panel=="affectation","la caméra et une légère pression ne changent pas les boutons")
	await clic(JOY_BUTTON_X)
	test(m.panel=="manette" and g.pad_text("tir")=="X" and g.pad_text("recharge")=="RT","échange du tir et de la recharge")
	await photo("echange")
	await clic(JOY_BUTTON_A)
	await clic(JOY_BUTTON_B)
	test(g.pad_text("tir")=="B" and m.panel=="manette","B peut être affecté à une action")
	await clic(JOY_BUTTON_A)
	await clic(JOY_BUTTON_B)
	test(m.panel=="manette" and g.pad_text("tir")=="B","annulation par le bouton actuel")
	await clic(JOY_BUTTON_A)
	await axe(JOY_AXIS_TRIGGER_LEFT,.94)
	await axe(JOY_AXIS_TRIGGER_LEFT,0.)
	test(g.pad_text("tir")=="LT" and g.pad_text("vise")=="B","affectation d’une gâchette")
	var f="user://persistance.cfg"
	var err=R.save_profile(g.settings,f)
	var lu=R.read_profile(f)
	test(err==OK and lu.pad_bindings==g.settings.pad_bindings and lu.difficulty==R.TRES_FACILE,"nouvelle configuration relue à l’identique depuis le disque")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(f))
	await clic(JOY_BUTTON_DPAD_UP)
	await clic(JOY_BUTTON_DPAD_RIGHT)
	await clic(JOY_BUTTON_A)
	test(m.panel=="restaurer","confirmation avant de supprimer la configuration")
	await clic(JOY_BUTTON_B)
	test(m.panel=="manette" and g.pad_text("tir")=="LT","annulation de la remise à zéro")
	await clic(JOY_BUTTON_A)
	await clic(JOY_BUTTON_DPAD_RIGHT)
	await clic(JOY_BUTTON_A)
	test(m.panel=="manette" and g.settings.pad_bindings==R.PAD_DEFAULT,"rétablissement des 14 commandes")
	await clic(JOY_BUTTON_B)
	test(m.panel=="accueil" and m.focus_index==4,"retour en conservant la sélection")
	await clic(JOY_BUTTON_DPAD_UP)
	await clic(JOY_BUTTON_A)
	if not test(m.panel=="modes","accès à la difficulté depuis l’accueil"): return
	g.settings.help=false
	for i in 3: await clic(JOY_BUTTON_DPAD_DOWN)
	await clic(JOY_BUTTON_DPAD_RIGHT)
	await clic(JOY_BUTTON_A)
	test(g.settings.difficulty==0,"Petit héros encore disponible")
	await clic(JOY_BUTTON_DPAD_LEFT)
	await clic(JOY_BUTTON_A)
	test(g.settings.difficulty==R.TRES_FACILE and g.settings.help,"Très facile réactive l’aide à la visée")
	await photo("niveau")
	await clic(JOY_BUTTON_DPAD_DOWN)
	await clic(JOY_BUTTON_DPAD_RIGHT)
	await clic(JOY_BUTTON_A)
	test(g.state=="play" and g.difficulty==R.TRES_FACILE and g.kids.size()==10,"lancement de la bataille sans clavier")

func commandes():
	var p=g.player
	test(p.reserve==48 and p.immune>11.,"sac plein et douze secondes de protection au départ")
	await delai(24)
	var z=p.position.z
	await axe(JOY_AXIS_LEFT_Y,-.99)
	await delai(20)
	await axe(JOY_AXIS_LEFT_Y,0.)
	test(p.position.z<z-1.,"déplacement par le stick gauche")
	var angle=g.cam_yaw
	await axe(JOY_AXIS_RIGHT_X,.1)
	await delai(6)
	test(is_equal_approx(g.cam_yaw,angle),"zone morte du stick droit")
	await axe(JOY_AXIS_RIGHT_X,.95)
	await delai(9)
	await axe(JOY_AXIS_RIGHT_X,0.)
	test(absf(g.cam_yaw-angle)>.16,"rotation sur une manette dont l’identifiant n’est pas zéro")
	await clic(JOY_BUTTON_START)
	test(g.state=="pause","mise en pause")
	await clic(JOY_BUTTON_DPAD_DOWN)
	await clic(JOY_BUTTON_DPAD_DOWN)
	await clic(JOY_BUTTON_A)
	test(m.panel=="manette","configuration accessible pendant la pause")
	await clic(JOY_BUTTON_A)
	await clic(JOY_BUTTON_A)
	test(g.pad_text("tir")=="A" and g.pad_text("saut")=="RT","A et RT échangés en cours de partie")
	await clic(JOY_BUTTON_B)
	await clic(JOY_BUTTON_B)
	await delai(4)
	test(g.state=="play" and p.shots==0,"retour en jeu sans tir involontaire")
	await axe(JOY_AXIS_TRIGGER_RIGHT,.93)
	await delai(8)
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	test(p.position.y>.38 and p.shots==0,"le saut répond à la gâchette à la place du tir")
	await delai(55)
	await clic(JOY_BUTTON_A)
	test(p.shots==1,"le bouton A tire une seule fois")
	g.connexion_manette(TEST_DEVICE,false)
	test(g.state=="pause" and g.stick_camera==Vector2.ZERO,"pause et neutralisation de la caméra en cas de déconnexion")
	R.pad_reset(g.settings)
	g.title()
	await delai()

func partie_debutant():
	# Seulement RT, aucun mouvement de caméra programmé ni modification des rivaux.
	seed(113)
	g.settings.difficulty=R.TRES_FACILE
	g.settings.mode=0
	g.start()
	await axe(JOY_AXIS_TRIGGER_RIGHT,1.)
	await delai(670)
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	var p=g.player
	test(g.state=="play" and g.kids.size()==10 and p.shots>8 and p.score>0,"bataille de 11 s avec RT seul · %d tirs, %d touches, %d lavages"%[p.shots,p.score,p.washes])
	g.title()
	await delai()

func visee():
	g.settings.mode=0
	g.settings.difficulty=R.TRES_FACILE
	g.settings.help=true
	g.start()
	var p=g.player
	var cible=g.kids[1]
	# Des figurants immobiles isolent la trajectoire, les collisions et la caméra.
	for k in g.kids:
		if k!=p:
			k.washing=180.
			k.immune=0.
			k.position=Vector3(10.+k.id,0.,26.)
	cible.position=Vector3(6,.03,1.5)
	cible.skin.rotation.y=PI
	await delai(30)
	var dir=g.camera.global_position.direction_to(cible.position+Vector3.UP)
	var angle=rad_to_deg(dir.angle_to(-g.camera.global_basis.z))
	test(angle>11. and angle<30. and p.shots==0,"rival à %.1f degrés, aucun tir sans appui"%angle)
	g.settings.help=false
	g.aim_point()
	test(g.gunner==null,"désactivation de la visée assistée")
	g.settings.help=true
	g.difficulty=0
	g.aim_point()
	test(g.gunner==null,"la même cible est hors de l’aide de Petit héros")
	g.difficulty=R.TRES_FACILE
	g.mode=1
	cible.team=p.team
	g.aim_point()
	test(g.gunner==null,"aucune accroche sur un allié")
	cible.team=1
	g.mode=0
	cible.immune=2.
	g.aim_point()
	test(g.gunner==null,"aucune accroche sur un héros protégé")
	cible.immune=0.
	await axe(JOY_AXIS_TRIGGER_LEFT,.94)
	await delai(23)
	test(g.gunner==cible and g.hud.cible_accrochee() and g.cam_yaw<-.12 and p.shots==0,"LT seul rapproche doucement la visée et allume le viseur sans tirer")
	await photo("visee")
	await axe(JOY_AXIS_TRIGGER_LEFT,0.)
	await delai(10)
	test(g.gunner==null,"la cible est relâchée quand on lâche la gâchette")
	g.cam_yaw=0.
	g.cam_pitch=-.145
	g.center_camera()
	await delai(18)
	await axe(JOY_AXIS_TRIGGER_RIGHT,1.)
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	await delai(31)
	test(p.shots==1 and cible.dirty>0. and p.score==1,"RT seul touche le rival décentré, par projectile")
	p.chamber=1
	await axe(JOY_AXIS_TRIGGER_RIGHT,.96)
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	test(p.reload_time>0.,"rechargement dès la dernière bille")
	await delai(80)
	test(p.chamber==8 and p.reserve==40,"rechargement terminé sans appui supplémentaire")
	cible.dirty=0.
	cible.position=Vector3(-11.15,.03,-16.3)
	p.position=Vector3(-11.15,.03,-11.1)
	g.cam_yaw=0.
	g.cam_pitch=-.14
	g.center_camera()
	await delai(9)
	await axe(JOY_AXIS_TRIGGER_LEFT,1.)
	test(g.gunner==null and not g.hud.cible_accrochee(),"la façade de la boulangerie coupe l’accroche")
	await axe(JOY_AXIS_TRIGGER_LEFT,0.)
	g.title()

func lavabo():
	R.pad_bind(g.settings,"agir",R.PAD_RT)
	g.start(true)
	g.tutorial=5
	test(g.hud.consigne_tutoriel().contains("RT"),"le tutoriel montre la nouvelle touche d’aspiration")
	g.wash()
	await delai(28)
	test(g.bath.info.pad and g.bath.info.boutons=="A ou RT","les commandes du lavabo s’affichent dès l’arrivée")
	await photo("lavabo")
	await axe(JOY_AXIS_TRIGGER_RIGHT,.79)
	await delai(14)
	await axe(JOY_AXIS_TRIGGER_RIGHT,.98)
	test(g.bath.step==1,"une gâchette maintenue valide une seule étape")
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	await clic(JOY_BUTTON_A)
	await delai(16)
	await axe(JOY_AXIS_TRIGGER_RIGHT,.95)
	await delai(230)
	test(g.bath and g.bath.step==5 and g.bath.dirt==0.,"lavage et rinçage complets à la manette")
	await axe(JOY_AXIS_TRIGGER_RIGHT,0.)
	await delai(125)
	test(g.state=="play" and g.player.immune>8.,"retour en jeu avec dix secondes de protection")
	R.pad_reset(g.settings)

func executer():
	await delai(25)
	note("Événements de manette simulés dans Godot · "+DisplayServer.get_name()+" · manettes physiques détectées "+str(Input.get_connected_joypads().size()))
	profils()
	await toutes_les_touches()
	await menus()
	if g.state=="play": await commandes()
	await visee()
	await lavabo()
	await partie_debutant()
	note("%d contrôles, %d échecs"%[nb,echecs])
	rapport.close()
	g.live=false
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	await delai(26)
	get_tree().quit(1 if echecs else 0)
