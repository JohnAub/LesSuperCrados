extends Node
## Des buts imposés, les vrais trajets de l'IA et ses mêmes collisions.
var g
var p
var k
var sortie
var erreurs=0
var n=0

func begin(game):
	g=game
	sortie=FileAccess.open("res://preuves/phase15/adversaires.txt",FileAccess.WRITE)
	run.call_deferred()

func note(s):
	print(s)
	sortie.store_line(s)
	sortie.flush()

func test(ok,t):
	n+=1
	if not ok: erreurs+=1
	note(("OK   " if ok else "ÉCHEC   ")+t)

func pas():
	await get_tree().physics_frame
	g.elapsed+=1./60.
	k.run_step(1./60.)
	k.animate(1./60.)
	g.fx.tick(1./60.)

func isoler(point):
	k.clean()
	k.position=point+Vector3.UP*.05
	k.anchor=k.position
	k.rival=null
	k.recovery=90.
	k.immune=0.
	k.memory=Vector3.INF
	k.seeking=false
	k.repath=0.
	k.tactic=40.
	k.heard=Vector3.INF
	k.route.clear()
	k.think=.12
	k.desire=Vector3.ZERO
	k.stuck=0.
	k.walk_goal=point
	await get_tree().physics_frame

func suivre(nom,a,b,cible):
	await isoler(a)
	k.walk_goal=b
	var distance=999.
	var saute=0.
	var dernier=k.position
	var t=0
	while t<1250 and k.position.distance_to(b)>1.24:
		t+=1
		await pas()
		distance=minf(distance,k.position.distance_to(cible))
		saute=maxf(saute,k.position.distance_to(dernier))
		dernier=k.position
	test(t<1250 and distance<2.1 and saute<.26,"%s · %.1f s, passage à %.2f m de la cible, arrivée %s"%[nom,t/60.,distance,k.position])

func run():
	for i in 12: await get_tree().physics_frame
	g.settings.mode=0
	g.settings.difficulty=1
	g.start()
	g.live=false
	p=g.player
	k=g.kids[2]
	for acteur in g.kids:
		if acteur.id!=2 and acteur.id!=0:
			acteur.visible=false
			acteur.collision_layer=0
	p.immune=INF
	test(g.brains.ready_nav,"navigation · %d polygones"%g.brains.mesh.get_polygon_count())
	await suivre("boulangerie par la boutique puis la livraison",Vector3(-8.83,0,-12.1),Vector3(-8.83,0,-25),Vector3(-7.93,0,-18.7))
	var portes=0
	for a in g.town._actions:
		if a.kind=="porte" and a.on and a.pos.distance_to(Vector3(-8.83,0,-18.5))<6.: portes+=1
	test(portes==2,"le même adversaire a ouvert les deux portes")
	await suivre("arche du marché",Vector3(14,0,38),Vector3(31,-.2,38),Vector3(19,0,38))
	await suivre("passerelle",Vector3(47,-.9,34),Vector3(67,.53,34),Vector3(57,-.37,34))
	await suivre("pont de pierre",Vector3(47,0,0),Vector3(72,1.9,0),Vector3(57,0,0))
	await suivre("grange ouest-est",Vector3(79,3,0),Vector3(99,3,0),Vector3(90,3,0))
	await suivre("grange est-ouest",Vector3(99,3,0),Vector3(78,3,0),Vector3(90,3,0))
	await suivre("gué",Vector3(65,0,18),Vector3(47,-.9,18),Vector3(57,-1.83,18))
	await isoler(Vector3(74,2.4,18))
	k.chamber=0
	k.reserve=0
	for i in 1500:
		await pas()
		if k.collected>=12 and k.chamber>0: break
	test(k.collected>=12 and k.chamber>0 and k.position.distance_to(g.town.parks[2])<8.,"retour de la colline, franchissement de la clôture par une entrée, aspiration puis recharge · %d billes, position %s"%[k.collected,k.position])
	await isoler(Vector3(-11.15,0,-11.4))
	p.position=Vector3(-11.15,.03,-8.7)
	p.immune=0.
	p.sneaky=false
	for i in 2: await get_tree().physics_frame
	g.brains.sense(k)
	test(k.rival==p,"le joueur à découvert est vu")
	p.position=Vector3(-11.15,.03,-16.3)
	await pas()
	test(k.rival==null and k.memory.distance_to(Vector3(-11.15,.03,-8.7))<.1,"le mur interrompt le suivi et la dernière position reste du bon côté")
	p.immune=INF
	for i in 250: await pas()
	test(k.memory==Vector3.INF and k.rival==null,"oubli après rupture de contact")
	await isoler(Vector3(-11.15,0,-16.3))
	p.position=Vector3(-11.15,.03,-11.1)
	p.skin.rotation.y=0.
	p.recovery=0.
	p.animate(.1)
	await get_tree().physics_frame
	var avant=g.fx.stains.size()
	p.fire(k.position+Vector3.UP)
	for i in 26: await pas()
	test(k.dirty<=0. and p.score==0 and g.fx.stains.size()>avant,"tir intercepté par la façade, impact sans point")
	var places=[Rect2(g.hud.C-Vector2(57,50),Vector2(114,100))]
	for nom in ["BEURK !","Nino la Frousse","L’As du plan"]:
		var pos=g.hud.place_nom(g.hud.C,nom,18,places)
		test(pos!=Vector2.INF and absf(pos.y-g.hud.C.y)>63.,"viseur dégagé en présence du texte « "+nom+" »")
	g.live=true
	g.start()
	p=g.player
	p.immune=INF
	var dans_le_bourg=0
	var a_est=0
	var contacts=0
	var temps_bloque=0.
	for i in 60*38:
		await get_tree().physics_frame
		if i%30: continue
		var bourg=false
		var est=false
		for rival in g.kids:
			if not rival.id or not rival.visible: continue
			if rival.position.length()<20.: bourg=true
			if rival.position.x>40.: est=true
			if rival.position.x>40. and rival.shot_time>0.: contacts+=1
			temps_bloque=maxf(temps_bloque,rival.blocked_time)
		if bourg: dans_le_bourg+=1
		if est: a_est+=1
	test(dans_le_bourg>45 and a_est>35 and contacts>0,"partie libre · présence de rivaux sur la place %d/76, à l’est %d/76, tirs à l’est observés %d, immobilité maximale en déplacement %.2f s"%[dans_le_bourg,a_est,contacts,temps_bloque])
	note("Bilan · %d contrôles, %d échecs"%[n,erreurs])
	sortie.close()
	g.live=false
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	for i in 20: await get_tree().physics_frame
	get_tree().quit(1 if erreurs else 0)
