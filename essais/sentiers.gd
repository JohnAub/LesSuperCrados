extends Node
## Seuls les cas indépendants replacent le personnage. Au cours de la boucle, les
## deux axes, le sprint, le saut et les interactions passent par les actions du jeu.
var g
var p
var fichier
var erreurs=0
var distance=0.
var avance_max=0.
var en_marche=false
var cinema=false
var riposte=false
var fleuve=false
var obs_camera=0
var arrivee=false
const AXES=["droite","gauche","arriere","avant"]

func begin(game):
	g=game
	fleuve=OS.get_cmdline_user_args().has("--rives")
	var nom="berges" if fleuve else "sentiers"
	if OS.get_cmdline_user_args().has("--fournil"): nom="fournil"
	fichier=FileAccess.open("res://preuves/phase15/"+nom+".txt",FileAccess.WRITE)
	demarrer.call_deferred()

func note(texte):
	print(texte)
	if fichier:
		fichier.store_line(texte)
		fichier.flush()

func controle(ok,texte):
	if not ok: erreurs+=1
	note(("OK   " if ok else "ÉCHEC   ")+texte)
	return ok

func delai(t):
	for i in t: await get_tree().physics_frame

func stop():
	for a in AXES+["sprint","saut","marche","baisse","agir","tir"]: Input.action_release(a)

func placer(x,y,z,angle):
	stop()
	p.position=Vector3(x,y+.06,z)
	p.velocity=Vector3.ZERO
	g.cam_yaw=angle
	p.yaw=angle
	p.look=angle
	p.skin.rotation.y=angle
	g.cam_pitch=-.176
	g.center_camera()
	await delai(14)

func aller(x,z,precision=.43,vite=true,limite=380):
	var but=Vector3(x,0.,z)
	var reste=limite
	var mem=p.position
	var bloque=0
	while reste>0 and g.state=="play":
		var delta=(but-p.position).slide(Vector3.UP)
		if delta.length()<precision: break
		var orient=atan2(-delta.x,-delta.z)
		var rotation=angle_difference(g.cam_yaw,orient)
		g.cam_yaw+=clampf(rotation*minf(.126,delta.length()*.037),-.058,.058)
		var local=delta.normalized().rotated(Vector3.UP,-g.cam_yaw)
		var vitesse=clampf(delta.length()*1.08,.40,1.)
		var appuis=[local.x,-local.x,local.z,-local.z]
		for i in 4:
			if appuis[i]>0.: Input.action_press(AXES[i],appuis[i]*vitesse)
			else: Input.action_release(AXES[i])
		if vite and delta.length()>1.55: Input.action_press("sprint")
		else: Input.action_release("sprint")
		if riposte and p.recovery<=0. and p.chamber>0:
			g.aim_point()
			if g.gunner: Input.action_press("tir")
			else: Input.action_release("tir")
		await get_tree().physics_frame
		Input.action_release("tir")
		reste-=1
		var pas=mem.distance_to(p.position)
		bloque=bloque+1 if pas<.003 else 0
		if en_marche:
			distance+=pas
			avance_max=maxf(avance_max,pas)
			if g.trace(g.focus,g.camera.position,1): obs_camera+=1
		mem=p.position
		if bloque>30: break
	for a in AXES+["sprint"]: Input.action_release(a)
	if reste<=0 or bloque>30 or g.state!="play":
		note("Arrêt près de %s, cible %s, état %s, action %s"%[p.position,but,g.state,p.action])
		return false
	return true

func trajet(nom,points,rapide=true):
	for q in points:
		if not await aller(q[0],q[1],.43,rapide): return controle(false,nom)
	note("Passage %s · %.1f s · %s"%[nom,g.elapsed,p.position])
	return true

func ouvrir():
	await delai(8)
	if g.town.prompt(p.position)=="Ouvrir la porte":
		Input.action_press("agir")
		await delai(2)
		Input.action_release("agir")
		await delai(25)
	return controle(g.town.prompt(p.position)=="Fermer la porte","passage à "+str(p.position)+" · "+g.town.prompt(p.position))

func boucle():
	# Une partie ordinaire, sans modifier la protection, la vitesse, le score ou l'IA.
	g.settings.mode=0
	g.settings.difficulty=0
	var graine=8751
	if cinema:
		for arg in OS.get_cmdline_user_args():
			if arg.begins_with("--graine="): graine=int(arg.trim_prefix("--graine="))
	note("Graine %d"%graine)
	seed(graine)
	g.start()
	p=g.player
	await delai(11)
	en_marche=true
	riposte=true
	if not await trajet("Fontaine",[[.4,4],[.4,.4]]): return
	if not await trajet("Devant la maison",[[.3,9],[3.86,14.23]]): return
	if not await ouvrir(): return
	if not await trajet("Vestibule",[[3.86,17.1],[3.86,20.61],[6.26,21.98]],false): return
	if not await ouvrir(): return
	if not await trajet("Rue du marché",[[6.26,25.9],[6.26,28.46],[11.68,29.7]]): return
	if not await trajet("Arche et cour",[[12.34,34.4],[15.27,37.9],[22.7,38],[33.5,38]]): return
	if not await trajet("Lavoir",[[41.8,38],[44,37.95],[44.05,36.03],[46,35],[49,34]]): return
	if not await trajet("Passerelle",[[57,34],[65.4,34]]): return
	if not await trajet("Côte de la ferme",[[68.7,34],[74.8,28.85],[74.65,18],[74.65,9],[73.7,0],[77.4,0],[82,0]]): return
	if not await trajet("Grange traversée",[[89.8,0],[98.4,0],[98.5,9]]): return
	if not await trajet("Cour de ferme",[[87,9],[87,18],[76,18],[65,18]]): return
	var avant=g.town.riviere.nombre
	if not await trajet("Gué",[[57,18],[49,18]]): return
	controle(g.town.riviere.nombre>avant,"pas dans l’eau durant la boucle")
	if not await trajet("Clos des Chiots",[[46,23.1],[41.45,28],[37.25,28],[34.48,28]]): return
	var stock=p.reserve
	Input.action_press("agir")
	await delai(41)
	Input.action_release("agir")
	controle(p.reserve>stock,"aspiration dans le parc (%d puis %d billes)"%[stock,p.reserve])
	if not await trajet("Retour par la rue de l’épicerie",[[32,28],[32,19.5],[30.5,18.3],[30.45,12],[29.24,7],[29.24,3],[26.8,0],[14,0],[8.8,.4],[2,1.3]]): return
	en_marche=false
	arrivee=true
	controle(avance_max<.35 and p.washes==0 and g.kids.size()==10,"boucle sans repositionnement, neuf rivaux, %.1f m en %.1f s, plus grand déplacement par pas %.3f m"%[distance,g.elapsed,avance_max])
	controle(obs_camera==0,"aucun mur entre la caméra et son pivot pendant le parcours (%d intersections)"%obs_camera)

func traverser():
	g.settings.mode=2
	g.start()
	p=g.player
	for z in [18.,11.,-11.,26.,-23.,45.]:
		for sens in [-1,1]:
			var x=57.-sens*7.7
			var sol=g.trace(Vector3(x,6,z),Vector3(x,-6,z))
			if not sol:
				controle(false,"berge introuvable")
				continue
			await placer(x,sol.position.y,z,-sens*PI*.5)
			var n=g.town.riviere.nombre
			var ok=await aller(57,z,.16,false)
			var profondeur=g.town.riviere.NIVEAU-p.position.y
			ok=ok and await aller(57.+sens*7.7,z,.32,false)
			await delai(12)
			controle(ok and p.is_on_floor() and p.position.y> -1.32 and profondeur>.20 and profondeur<(.33 if z==18 else .71) and g.town.riviere.nombre-n>=3,"rive Z %.0f, sens %d, immersion %.2f m, %d gerbes, sortie %.2f m"%[z,sens,profondeur,g.town.riviere.nombre-n,p.position.y])
	for z in [0.,34.]:
		await placer(48,.12 if z==0. else -.83,z,-PI*.5)
		var n=g.town.riviere.nombre
		var ok=await aller(66,z)
		controle(ok and g.town.riviere.nombre==n,"traversée au sec à Z %.0f"%z)

func saut(x,z,haut):
	var delta=(Vector3(x,0,z)-p.position).slide(Vector3.UP)
	g.cam_yaw=atan2(-delta.x,-delta.z)
	Input.action_press("avant")
	Input.action_press("saut")
	await delai(2)
	Input.action_release("saut")
	var limite=80
	var vole=false
	while limite>0:
		limite-=1
		if not p.is_on_floor() or p.climb_left>0: vole=true
		var reste=(Vector3(x,0,z)-p.position).slide(Vector3.UP)
		if reste.dot(delta.normalized())<(.62 if not p.is_on_floor() else .18): Input.action_release("avant")
		if vole and p.is_on_floor() and p.climb_left<=0: break
		await delai(1)
	Input.action_release("avant")
	await delai(8)
	var ok=p.is_on_floor() and absf(p.position.y-haut)<.20
	return controle(ok,"saut vers %.2f m, réception %s"%[haut,p.position])

func parcours():
	await placer(24.23,-.2,40.65,-PI*.5)
	for but in [[25.9,40.65,.54],[27.16,40.65,1.30],[28.79,40.65,2.08]]:
		if not await saut(but[0],but[1],but[2]): return
	await aller(30.58,40.65,.16,false)
	await delai(8)
	for but in [[31.83,40.65,2.87],[33.19,40.65,3.64],[33.15,42.85,4.34]]:
		if not await saut(but[0],but[1],but[2]): return

func fournil():
	g.settings.mode=0
	g.settings.difficulty=0
	seed(8751)
	g.start()
	p=g.player
	await delai(12)
	en_marche=true
	if not await trajet("Du départ à la fontaine",[[.42,3.8],[.35,.2],[.1,-6.8],[-4.5,-11.25],[-8.93,-12.96]]): return
	if not await ouvrir(): return
	for c in [[-8.83,-15.73],[-7.91,-16.93],[-7.91,-20.3],[-8.83,-21.38]]:
		if not await aller(c[0],c[1],.17,false):
			controle(false,"passage entre présentoir et four")
			return
	if not await ouvrir(): return
	if not await trajet("Sortie rue des livraisons",[[-8.83,-25.23],[-12.61,-25.04],[-12.61,-23.77]],false): return
	Input.action_press("agir")
	await delai(2)
	Input.action_release("agir")
	await delai(147)
	if not controle(p.position.y>6. and p.is_on_floor(),"ascension du fournil par la gouttière"): return
	if not await trajet("Tuiles du fournil",[[-12.3,-18.68]],false): return
	var debut=g.cam_yaw
	for tick in 32:
		var t=smoothstep(.0,1.,float(tick+1)/32.)
		g.cam_yaw=lerp_angle(debut,2.57,t)
		g.cam_pitch=lerpf(-.145,-.31,t)
		await delai(1)
	await delai(35)
	var vue=false
	for i in 12:
		var pt=g.town.parks[0]+Vector3(4.5*cos(TAU*i/12),1.2,4.5*sin(TAU*i/12))
		if not g.trace(g.camera.position,pt,1) and g.camera.is_position_in_frustum(pt):
			vue=true
			break
	controle(vue,"ligne de vue du toit vers le parc des Toutous")
	if not await trajet("Descente vers le parc des Toutous",[[-19.8,-18.5],[-22.1,-13.7],[-24.4,-9.6],[-26.92,-2.5],[-27,3.4],[-27,6.3]]): return
	var avant=p.reserve
	Input.action_press("agir")
	await delai(44)
	Input.action_release("agir")
	controle(p.reserve>avant,"aspiration effective depuis le jardin")
	if not await trajet("Retour par la rue du petit vélo",[[-27,3.5],[-27,-.23],[-22.4,.15],[-14.,.28],[-9,.05],[-5,1.4],[.65,1.45]]): return
	arrivee=true
	controle(avance_max<.35 and p.washes==0,"partie complète sans replacement · %.1f mètres, %.1f secondes"%[distance,g.elapsed])
	controle(obs_camera==0,"caméra libre de la boutique au parc puis à la place")

func demarrer():
	await delai(45 if not fleuve and not OS.get_cmdline_user_args().has("--fournil") else 14)
	if OS.get_cmdline_user_args().has("--fournil"):
		await fournil()
		stop()
		await terminer()
		return
	if not fleuve:
		await boucle()
		stop()
		en_marche=false
		riposte=false
	await traverser()
	if not fleuve:
		await placer(24.35,-.2,41.55,PI)
		Input.action_press("baisse")
		await delai(56)
		var ok=await aller(24.35,47.5,.3,false,480)
		stop()
		await delai(30)
		controle(ok and p.stance>1.5,"passage sous la remise et retour debout")
		await parcours()
	stop()
	await terminer()

func terminer():
	note("%d échecs"%erreurs)
	fichier.close()
	g.live=false
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	await delai(20)
	get_tree().quit(1 if erreurs else 0)
