extends Node
var g
var failures=0
var count=0
var args
var report
func begin(game,argv):
	g=game
	if "--test" in argv: report=FileAccess.open("res://preuves/verification.txt",FileAccess.WRITE)
	args=argv
	run.call_deferred()

func frames(n):
	for i in n: await get_tree().process_frame

func run():
	await frames(9)
	if "--test" in args: await test()
	elif "--photo" in args: await photos()
	elif "--plafonds" in args: await plafonds()
	elif "--mesure" in args: await bench()
	elif "--film" in args: await film()
	g.live=false
	g.set_process(false)
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	await frames(30 if "--plafonds" in args else 12)
	get_tree().quit(1 if failures>0 else 0)

func check(ok,word):
	count+=1
	var line=("OK  " if ok else "ÉCHEC  ")+word
	print(line)
	if report: report.store_line(line)
	if not ok: failures+=1

func keypress(key):
	var event=InputEventKey.new()
	event.keycode=key
	event.physical_keycode=key
	event.pressed=true
	Input.parse_input_event(event)
	await frames(2)
	var up=event.duplicate()
	up.pressed=false
	Input.parse_input_event(up)
	await frames(3)

func padpress(button):
	var event=InputEventJoypadButton.new()
	event.device=0
	event.button_index=button
	event.pressed=true
	Input.parse_input_event(event)
	await frames(2)
	var up=event.duplicate()
	up.pressed=false
	Input.parse_input_event(up)
	await frames(3)

func test_controls():
	g.menu.show_panel("accueil")
	g.menu.buttons[1].grab_focus()
	await keypress(KEY_ENTER)
	check(g.menu.panel=="heros","validation du menu par Entrée")
	if g.menu.panel=="heros":
		g.menu.buttons[4].grab_focus()
		await keypress(KEY_ENTER)
		check(g.settings.hero==4 and g.player.skin.numero==4,"choix de Prout-Man dans le menu")
		await keypress(KEY_ESCAPE)
		check(g.menu.panel=="accueil","retour par Échap")
	g.menu.show_panel("options")
	var q=g.settings.quality
	g.menu.buttons[1].grab_focus()
	await keypress(KEY_ENTER)
	check(g.settings.quality==(q+1)%4,"réglage graphique par bouton")
	g.settings.quality=q
	g.settings.hero=0
	g.settings.scale=.9
	g.apply_options()
	g.menu.show_panel("modes")
	g.menu.buttons[2].grab_focus()
	await keypress(KEY_ENTER)
	check(g.settings.mode==2,"sélection de la promenade par le menu")
	g.menu.buttons[-1].grab_focus()
	await keypress(KEY_ENTER)
	check(g.state=="play" and g.kids.size()==1,"démarrage effectif par Jouer")
	if g.state=="play":
		await padpress(JOY_BUTTON_RIGHT_STICK)
		check(g.first and g.vue.visible,"commande manette de la vue subjective")
		await keypress(KEY_V)
		check(not g.first,"retour à la troisième personne au clavier")
		await padpress(JOY_BUTTON_START)
		check(g.state=="pause","pause par la touche Menu de la manette")
		await keypress(KEY_ESCAPE)
		check(g.state=="play","reprise par Échap")
	g.settings.mode=0
	g.title()
	await frames(8)

func test():
	await preload("res://essais/difficulty_descriptions.gd").new().run(self)
	# Configuration historique de la recette. Le scénario manette vérifie Très facile.
	g.settings.difficulty=0
	check(g.menu.visible and g.kids.size()==10,"menu animé et dix enfants")
	await test_controls()
	for page in ["heros","costumes","medailles","modes","aide","options"]:
		g.menu.show_panel(page)
		await frames(2)
		check(g.menu.buttons.size()>0,page)
	g.start()
	await frames(12)
	print("Décor : ",g.town._ladders.size()," échelles et ",g.town._actions.size()," interactions")
	check(g.player.is_on_floor(),"contact sur la place")
	var spawn_test=PhysicsShapeQueryParameters3D.new()
	spawn_test.shape=g.player.shape.shape
	spawn_test.collision_mask=1
	for k in g.kids:
		spawn_test.transform=Transform3D(Basis.IDENTITY,k.protected_home+Vector3.UP*.84)
		var contacts=g.get_world_3d().direct_space_state.intersect_shape(spawn_test,1)
		check(contacts.is_empty(),"seuil de retour libre · "+k.nick)
	g.pause()
	await frames(2)
	g.resume()
	check(g.state=="play","reprise")
	g.pause()
	g.player.position=Vector3(175,3,-170)
	g.rescue()
	check(g.state=="play" and g.player.position.distance_to(g.town.homes[0])<.2,"retour de secours depuis la périphérie")
	await frames(2)
	check(g.brains.ready_nav and g.brains.mesh.get_polygon_count()>100,"maillage de navigation issu des collisions")
	for park in g.town.parks:
		var route=g.brains.path(g.player.position,park)
		check(route.size()>1 and route[-1].distance_to(park)<1.5,"accès à pied au parc "+str(park))
	g.settings.mode=2
	g.start(true)
	var p=g.player
	await frames(20)
	check(g.kids.size()==1,"promenade sans adversaire")
	var origin=p.position
	Input.action_press("avant")
	await frames(28)
	check(p.position.z<origin.z-1.6,"course avant")
	Input.action_press("saut")
	await frames(14)
	Input.action_release("saut")
	Input.action_release("avant")
	check(p.position.y>0.72,"saut avec impulsion")
	await frames(58)
	check(p.is_on_floor(),"réception")
	Input.action_press("vise")
	await frames(9)
	check(p.aiming and g.camera.fov<50.,"visée à l’épaule")
	Input.action_press("tir")
	await frames(4)
	Input.action_release("tir")
	Input.action_release("vise")
	check(p.shots==1 and p.chamber==7,"tir du Cacaboum depuis le canon")
	Input.action_press("recharge")
	await frames(6)
	Input.action_release("recharge")
	check(p.reload_time>0.,"rechargement temporisé")
	await frames(80)
	check(p.reserve==23 and p.chamber==8,"transfert exact du sac au chargeur")
	check(g.fx.stains.size()>0,"impact persistant sur le décor")
	for i in 5:
		p.change_gun(i)
		var total=p.chamber+p.reserve+p.adapter
		var shots=p.shots
		if p.chamber<g.R.GUNS[i].cost: p.reload_gun()
		await frames(130)
		p.fire(p.position+Vector3(0,.01,-5))
		await frames(9)
		check(p.shots==shots+1 and p.chamber+p.reserve+p.adapter==total-g.R.GUNS[i].cost,"coût et cadence · "+g.R.GUNS[i].name)
	p.chamber=0
	p.adapter=0
	p.reserve=48
	var delay=p.recovery
	p.change_gun(1)
	p.change_gun(4)
	check(p.chamber==0 and p.reserve==48 and p.recovery>=delay,"changement sans recharge ni cadence accélérée")
	p.reserve=0
	p.chamber=0
	p.position=g.town.parks[0]
	await frames(8)
	Input.action_press("agir")
	await frames(38)
	Input.action_release("agir")
	check(p.reserve==12 and p.collected==12,"aspiration dans un parc")
	check(g.tutorial==-1 and 1 in g.settings.badges,"tutoriel terminé et récompense débloquée")
	await frames(123)
	check(p.chamber==8 and p.reserve==4,"rechargement automatique sur sac vide")
	Input.action_press("baisse")
	await frames(60)
	check(p.stance<.9 and p.action=="crawl","ramper")
	Input.action_release("baisse")
	await frames(5)
	Input.action_press("roulade")
	await frames(7)
	Input.action_release("roulade")
	check(p.action=="roll","roulade")
	await frames(40)
	p.position=Vector3(2,.03,8)
	p.velocity=Vector3.ZERO
	await frames(5)
	Input.action_press("avant")
	Input.action_press("sprint")
	await frames(21)
	Input.action_press("baisse")
	await frames(4)
	check(p.action=="slide","glissade en sprint")
	Input.action_release("avant")
	Input.action_release("sprint")
	Input.action_release("baisse")
	await frames(48)
	p.position=Vector3(-38,10,-84)
	await frames(4)
	check(7 in g.settings.badges,"découverte du moulin")
	g.menu.show_panel("costumes")
	g.menu.buttons[1].grab_focus()
	await keypress(KEY_ENTER)
	check(g.settings.variant==1 and p.skin.tenue==1,"couleur de costume débloquée et portée")
	g.menu.clear()
	p.velocity=Vector3.ZERO
	p.position=g.town._ladders[0][0]
	await frames(5)
	Input.action_press("agir")
	await frames(2)
	Input.action_release("agir")
	check(p.climb_left>0.,"départ d’échelle")
	await frames(170)
	check(p.position.y>4. and p.is_on_floor() and 3 in g.settings.badges,"toit accessible et stable")
	for pipe in g.town.PIPES:
		p.position=pipe[0]+Vector3.UP*.04
		p.velocity=Vector3.ZERO
		await frames(5)
		Input.action_press("agir")
		await frames(2)
		Input.action_release("agir")
		await frames(163)
		check(p.is_on_floor() and p.position.y>5.,"gouttière praticable "+str(pipe[0]))
	for a in g.town._actions:
		if a.kind!="porte": continue
		var at=Vector3(a.pos.x,0,a.pos.z)
		check(not g.town.interact(at).is_empty(),"ouverture de la porte "+str(at))
		await frames(26)
		check(a.on,"porte ouverte")
		g.town.interact(at)
		break
	for a in g.town._actions:
		if a.kind=="carton":
			var hit=g.trace(a.node.position+Vector3(0,1.3,0),a.node.position,1)
			if hit: g.fx.impact({"kind":0,"shooter":p,"r":.1},hit)
			check(a.busy and a.node.collision_layer==0,"carton aplati à l’impact")
			break
	var save_path="user://essai-profil.cfg"
	g.settings.hero=3
	g.settings.mode=0
	check(g.R.save_profile(g.settings,save_path)==OK,"écriture du profil d’essai")
	var profile=g.R.read_profile(save_path)
	check(profile==g.settings,"relecture identique des options, héros et médailles")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	g.start()
	await frames(18)
	p=g.player
	var old=[]
	for k in g.kids: old.append(k.position)
	p.immune=1000.
	var distances=[0.,0.,0.,0.,0.,0.,0.,0.,0.,0.]
	for step in 28:
		await frames(15)
		for k in g.kids:
			if not k.id: continue
			var segment=k.position.distance_to(old[k.id])
			if segment<2.6: distances[k.id]+=segment
			old[k.id]=k.position
	var moves=0
	var attacks=0
	var points=0
	for k in g.kids:
		if distances[k.id]>2.: moves+=1
		attacks+=k.shots
		points+=k.score
	print("Trajets mesurés en mètres ",distances)
	print("À 7 s : ",moves," déplacements, ",attacks," tirs, ",points," touches.")
	check(moves>=5,"déplacements autonomes de la majorité des neuf adversaires")
	check(attacks>=4 and points>=1,"bataille entre adversaires sans intervention du joueur")
	var other=g.kids[1]
	other.clean()
	other.position=Vector3(-8.83,.03,-12.97)
	other.anchor=other.position+Vector3.UP*.85
	other.desire=Vector3.FORWARD*3.
	other.watch=0.
	other.blocked_time=11.6
	var saved_score=other.score
	g.brains.control(other,1./60.)
	check(other.position.distance_to(other.protected_home)<.1 and other.score==saved_score,"déblocage d’un adversaire après plusieurs tentatives sans progrès")
	other.position=Vector3(-11.2,.03,-12.35)
	p.immune=0.
	p.position=Vector3(-11.2,.03,-16.2)
	check(not g.brains.can_see(other,p),"un mur de la boulangerie coupe la vue de l’adversaire")
	p.position=Vector3(-11.2,.03,-9.)
	p.sneaky=false
	check(g.brains.can_see(other,p),"adversaire retrouvé en terrain découvert")
	p.sneaky=true
	check(not g.brains.can_see(other,p),"un enfant dissimulé échappe à la détection à distance")
	p.sneaky=false
	p.position=g.town.homes[0]+Vector3.UP*.03
	p.immune=1000.
	other.immune=0.
	other.position=Vector3(2,.03,2)
	other.recovery=99.
	g.live=false
	await frames(4)
	var before_score=p.score
	p.weapon=0
	p.recovery=0.
	p.fire(other.position+Vector3.UP)
	for i in 25: g.fx.tick(1./60.)
	check(p.score==before_score+1 and other.dirty>0.,"touche directe par projectile et attribution du point")
	g.live=true
	for k in g.kids: k.recovery=120.
	# Les autres enfants peuvent tirer de nouveau après leur propre lavage.
	# Contrôler l'instant de la reprise, avant une éventuelle nouvelle touche.
	var passe_au_lavabo=false
	var retour=-1
	for tick in 665:
		await frames(1)
		if not other.visible and other.washing>0.: passe_au_lavabo=true
		if other.dirty==0. and other.visible:
			retour=tick+1
			break
	check(passe_au_lavabo and retour>0 and other.immune>0. and other.position.distance_to(other.protected_home)<.2,"retour de l’adversaire après lavage à %.2f s, devant sa porte, avec bouclier"%(retour/60.))
	if retour<0: print("Retour attendu à ",other.protected_home,", position ",other.position,", trajet ",other.home_time,", lavage restant ",other.washing)
	p.immune=0.
	g.mark(other,p)
	check(g.state=="panic" and p.dirty==1.,"panique après une touche")
	await frames(98)
	check(g.state=="bath" and g.bath.dirt==1. and g.bath.mirror.world_3d==g.get_world_3d(),"lavabo et miroir partageant le monde réel")
	for i in 3:
		await frames(18)
		g.bath.advance()
		check(g.bath.step==i+1,["robinet","éponge","savon"][i])
	g.bath.held=true
	await frames(110)
	check(g.bath.dirt<1. and g.bath.dirt>.1,"taches en cours de nettoyage")
	await frames(118)
	check(g.bath.step==5 and g.bath.dirt==0.,"rinçage complet")
	await frames(132)
	check(g.state=="play" and p.immune>4. and p.dirty==0.,"retour protégé sur la place")
	g.mark(other,p)
	check(p.dirty==0.,"protection contre une seconde touche")
	p.score=9
	other.clean()
	other.immune=0.
	g.mark(p,other)
	check(g.state=="result" and g.won and p.score==10,"victoire à dix touches")
	check(p.visible and not g.fx.visible and g.kids.filter(func(k): return k.visible).size()==1,"héros seul devant la caméra de victoire")
	g.settings.mode=1
	g.start()
	check(g.fx.visible and g.kids.all(func(k): return k.visible),"retour des dix enfants et des effets à la manche suivante")
	await frames(4)
	for k in g.kids:
		k.position=Vector3(3+k.id,0,-8)
	g.player.position=g.town.zones[0]
	for i in 250: g.conquest(1./60.)
	check(g.owners[0]==0 and g.scores[0]>0,"capture puis points pour les Bleus")
	check(not g.enemy(g.player,g.kids[2]) and g.enemy(g.player,g.kids[1]),"pas de tir fratricide")
	g.scores[0]=99.999
	g.conquest(.1)
	check(g.state=="result" and g.won,"victoire au score des quartiers")
	g.settings.mode=0
	g.start()
	g.kids[1].score=9
	g.kids[2].immune=0.
	g.mark(g.kids[1],g.kids[2])
	check(g.state=="result" and not g.won,"défaite et écran de revanche")
	g.title()
	await frames(16)
	check(g.state=="menu" and g.menu.visible,"retour au menu")
	var summary="%d contrôles, %d échecs" % [count,failures]
	report.store_line(summary)
	print(summary)
	report.close()

func snap(n):
	await frames(12)
	await RenderingServer.frame_post_draw
	var im=get_viewport().get_texture().get_image()
	var path="res://preuves/"+n+".jpg"
	print(path," ",im.get_size()," ",im.save_jpg(path,.96))

func compose(eye,point,n,fov=53.):
	g.spectator=true
	g.camera.position=eye
	g.camera.look_at(point)
	g.camera.fov=fov
	await snap(n)

func photos():
	Engine.max_fps=60
	await frames(20)
	await snap("01-menu")
	g.menu.show_panel("heros")
	await frames(16)
	await snap("02-heros")
	for page in ["modes","options","aide","medailles","costumes"]:
		g.menu.show_panel(page)
		await frames(19)
		await snap("menu-"+page)
	g.settings.mode=0
	g.start()
	await frames(28)
	await snap("03-bataille")
	g.player.immune=6.
	g.first=true
	await frames(20)
	await snap("11-subjective")
	Input.action_press("vise")
	await frames(20)
	await snap("12-visee")
	Input.action_release("vise")
	g.first=false
	Input.action_press("avant")
	Input.action_press("sprint")
	await frames(21)
	Input.action_press("saut")
	await frames(8)
	await snap("13-elan")
	Input.action_release("avant")
	Input.action_release("sprint")
	Input.action_release("saut")
	g.player.clean()
	g.player.position=g.town.homes[0]+Vector3.UP*.03
	g.player.immune=6.
	g.center_camera()
	await frames(26)
	g.hud.hide()
	g.player.look=PI+.21
	g.player.yaw=PI+.21
	g.player.skin.rotation.y=PI+.21
	await compose(Vector3(2.47,1.19,11.25),Vector3(2,1.04,9),"04-portrait",40.)
	await compose(Vector3(6,11,9),Vector3(-3,2,-6),"05-toits")
	await compose(Vector3(-21,2.2,12),Vector3(-27,.9,9),"06-parc")
	await compose(Vector3(-8.8,1.6,-15.7),Vector3(-8.6,1.4,-19),"07-boulangerie",76.)
	g.settings.light=0
	g.apply_options()
	await compose(Vector3(-11,2.1,29),Vector3(-1,1.4,25),"14-marche",58.)
	g.settings.light=3
	g.apply_options()
	await compose(Vector3(38,13,31),Vector3(0,4,-3),"15-crepuscule",52.)
	g.settings.light=2
	g.apply_options()
	await compose(Vector3(-6,2.,9),Vector3(0,3,-12),"08-soleil")
	await compose(Vector3(-33,13,-61),Vector3(-38,14,-83),"20-moulin",55.)
	await compose(Vector3(-29,2.6,-17),Vector3(-35.5,1.1,-20),"21-stade",53.)
	await compose(Vector3(61,3.1,7.6),Vector3(54,.7,-.2),"22-pont",55.)
	g.settings.light=1
	g.apply_options()
	g.settings.mode=1
	g.start()
	g.player.immune=4.
	await frames(55)
	await snap("16-quartiers")
	g.hud.hide()
	g.player.position=Vector3(0,0,-8)
	g.player.recovery=0.
	g.player.change_gun(2)
	g.player.recovery=0.
	g.player.aiming=true
	g.player.yaw=0.
	g.player.look=0.
	g.player.skin.rotation.y=0.
	g.spectator=true
	g.camera.position=Vector3(2.1,1.38,-8.6)
	g.camera.look_at(Vector3(0,1.2,-13))
	g.camera.fov=39.
	await frames(4)
	g.player.fire(Vector3(0,1.16,-14.))
	await frames(14)
	await snap("17-plouf")
	g.wash()
	await frames(70)
	await snap("09-miroir")
	for i in 3:
		g.bath.advance()
		await frames(17)
	g.bath.held=true
	await frames(40)
	await snap("10-savon")
	g.bath.held=true
	while g.bath and g.bath.step<5:
		await frames(4)
	if g.bath: await snap("18-propre")
	if g.bath: g.back_from_bath()
	# Dix touches attribuées par le code de jeu. Aucun score écrit par la caméra.
	g.settings.mode=0
	g.start()
	g.player.immune=18.
	await frames(16)
	for i in 10:
		var rival=g.kids[1+i%9]
		rival.clean()
		rival.position=Vector3(2,.03,3)
		rival.immune=0.
		g.player.recovery=0.
		if g.player.chamber==0:
			g.player.reload_gun()
			await frames(72)
		g.player.fire(rival.position+Vector3.UP)
		await frames(24)
	check(g.won and g.state=="result","cadrage de victoire après dix tirs réussis")
	await frames(23)
	if g.won and g.state=="result": await snap("19-victoire")
	g.title()
	await frames(3)

func plafonds():
	# Configuration normale de la fenêtre, VSync du projet et limiteur réellement utilisé dans les options.
	var file=FileAccess.open("res://preuves/plafonds.csv",FileAccess.WRITE)
	file.store_line("qualite,echelle,plafond,images,duree_s,moyenne_ips,mediane_ms,p95_ms,p99_ms,plus_de_1_5_periode,maximum_ms")
	# Retour à 60 en fin de parcours pour distinguer la première manche d'une relance.
	for cap in [60,30,60]:
		seed(34567)
		g.settings.quality=2
		g.settings.scale=.9
		g.settings.cap=cap
		g.apply_options()
		g.start()
		g.player.immune=120.
		await frames(cap*2)
		var timings=[]
		var initial=Time.get_ticks_usec()
		var last=initial
		var slow=0
		while last-initial<15000000:
			var t=(last-initial)*.000001
			g.cam_yaw=sin(t*.72)*1.32
			g.cam_pitch=-.14+.09*sin(t*1.35)
			await get_tree().process_frame
			var stamp=Time.get_ticks_usec()
			var ms=(stamp-last)*.001
			if ms>1500./cap:
				slow+=1
				print("Retard à %.3f s · %.2f ms · %d projectiles · %d traces · %d gouttes · %d bulles" % [g.elapsed,ms,g.fx.flights.size(),g.fx.stains.size(),g.fx.drops.size(),g.fx.popups.size()])
			timings.append(ms)
			last=stamp
		timings.sort()
		var n=timings.size()
		var total=(last-initial)*.000001
		var line="Haute qualité,0.90,%d,%d,%.3f,%.2f,%.3f,%.3f,%.3f,%d,%.3f" % [cap,n,total,n/total,timings[int(n*.5)],timings[int(n*.95)],timings[int(n*.99)],slow,timings[-1]]
		file.store_line(line)
		file.flush()
		print("PLAFOND ",line)
	file.close()

func bench():
	var file=FileAccess.open("res://preuves/performances.csv",FileAccess.WRITE)
	file.store_line("rendu,carte,largeur,hauteur,qualite,echelle,images,duree_s,ips_moyenne,mediane_ms,p95_ms,p99_ms,appels_dessin,triangles")
	var width=get_viewport().get_texture().get_image().get_size()
	print("VUE ",width,"  ",RenderingServer.get_video_adapter_name())
	for q in [1,0,2,3]:
		seed(34567)
		g.settings.quality=q
		g.settings.scale=[.65,.8,.9,1.][q]
		g.settings.cap=0
		g.apply_options()
		g.start()
		g.player.immune=1000.
		await frames(65)
		var timings=[]
		var initial=Time.get_ticks_usec()
		var last=initial
		var calls=0.
		var tris=0.
		while Time.get_ticks_usec()-initial<6500000 and timings.size()<1050:
			g.cam_yaw=sin((Time.get_ticks_usec()-initial)*.000000965)*1.39
			await get_tree().process_frame
			var stamp=Time.get_ticks_usec()
			timings.append((stamp-last)*.001)
			last=stamp
			calls+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			tris+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		timings.sort()
		var n=timings.size()
		var total=(last-initial)*.000001
		var line="%s,%s,%d,%d,%s,%.2f,%d,%.3f,%.2f,%.3f,%.3f,%.3f,%d,%d" % [RenderingServer.get_current_rendering_method(),RenderingServer.get_video_adapter_name(),width.x,width.y,g.R.GRAPHICS[q],g.settings.scale,n,total,n/total,timings[int(n*.5)],timings[int(n*.95)],timings[int(n*.99)],calls/n,tris/n]
		file.store_line(line)
		file.flush()
		print("MESURE ",line)
	file.close()
	await parcours()

func parcours():
	var file=FileAccess.open("res://preuves/parcours.csv",FileAccess.WRITE)
	file.store_line("scene,qualite,echelle,images,duree_s,moyenne_ips,mediane_ms,p95_ms,p99_ms")
	g.settings.quality=2
	g.settings.scale=.9
	g.settings.cap=0
	g.apply_options()
	g.start()
	g.player.immune=360.
	g.spectator=true
	var spots=[
		["Place en combat",Vector3(3,3,11),Vector3(-1,2,-5)],
		["Parc des Toutous",Vector3(-21,2.2,12),Vector3(-27,.9,9)],
		["Stade",Vector3(-29,2.6,-17),Vector3(-35.5,1.1,-20)],
		["Boulangerie",Vector3(-8.8,1.6,-15.7),Vector3(-8.6,1.4,-19)],
		["Toits",Vector3(6,11,9),Vector3(-3,2,-6)],
		["Moulin",Vector3(-48,13,-61),Vector3(-37,14,-83)],
		["Miroir et mousse",Vector3.ZERO,Vector3.ZERO]]
	for view in spots:
		if view[0]=="Miroir et mousse":
			g.wash()
			for i in 3:
				await get_tree().create_timer(.25).timeout
				g.bath.advance()
			g.bath.held=true
		else:
			g.camera.position=view[1]
			g.camera.look_at(view[2])
			g.camera.fov=55.
		await frames(32)
		var timings=[]
		var initial=Time.get_ticks_usec()
		var last=initial
		while Time.get_ticks_usec()-initial<2350000:
			await get_tree().process_frame
			var stamp=Time.get_ticks_usec()
			timings.append((stamp-last)*.001)
			last=stamp
		timings.sort()
		var n=timings.size()
		var total=(last-initial)*.000001
		var line="%s,Haute qualité,0.90,%d,%.3f,%.2f,%.3f,%.3f,%.3f" % [view[0],n,total,n/total,timings[int(n*.5)],timings[int(n*.95)],timings[int(n*.99)]]
		file.store_line(line)
		file.flush()
		print("PARCOURS ",line)
	if g.bath: g.back_from_bath()
	file.close()

func film():
	var crew=load("res://essais/cinema.gd").new()
	add_child(crew)
	await crew.shoot(g)
