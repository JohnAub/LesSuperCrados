extends Node
## Les commandes de la promenade font les déplacements, sauts et atterrissages.
## Seuls les points de départ de scénarios indépendants sont imposés.
var g
var p
var n := 0
var echecs := 0
var rapport: FileAccess

func begin(game):
	g = game
	rapport = FileAccess.open("res://preuves/phase15/hameau.txt",FileAccess.WRITE)
	_essais.call_deferred()

func _ligne(texte: String):
	print(texte)
	if rapport:
		rapport.store_line(texte)
		rapport.flush()

func _images(nombre: int):
	for i in nombre: await get_tree().physics_frame

func _verifier(ok: bool, texte: String) -> bool:
	n += 1
	if not ok: echecs += 1
	_ligne(("OK  " if ok else "ÉCHEC  ")+texte+" · "+str(p.position.snapped(Vector3.ONE*.01)))
	return ok

func _ici() -> Vector2:
	return Vector2(p.position.x,p.position.z)

func _depart(x: float, y: float, z: float, angle: float = -PI*.5):
	for action in ["avant","marche","saut","baisse","sprint"]: Input.action_release(action)
	p.velocity = Vector3.ZERO
	p.position = Vector3(x,y+.073,z)
	g.cam_yaw = angle
	g.cam_pitch = -.117
	g.center_camera()
	await _images(15)

func _trajet(x: float, z: float, y: float, titre: String) -> bool:
	var destination := Vector2(x,z)
	var precedent := _ici()
	var bloques := 0
	var limite := int(precedent.distance_to(destination)*56.)+96
	for i in limite:
		var ecart := destination-_ici()
		if ecart.length()<.099: break
		g.cam_yaw = atan2(-ecart.x,-ecart.y)
		Input.action_press("avant")
		if ecart.length()<.75: Input.action_press("marche")
		else: Input.action_release("marche")
		await _images(1)
		bloques = bloques+1 if precedent.distance_to(_ici())<.002 else 0
		if bloques>30: break
		precedent = _ici()
	Input.action_release("avant")
	Input.action_release("marche")
	await _images(18)
	return _verifier(destination.distance_to(_ici())<.144 and absf(p.position.y-y)<.107 and p.is_on_floor(),titre)

func _saut(x: float, hauteur: float, titre: String) -> bool:
	var en_vol := false
	var grimpe := false
	var sommet: float = p.position.y
	Input.action_press("avant")
	Input.action_press("saut")
	for i in 75:
		await _images(1)
		Input.action_release("saut")
		en_vol = en_vol or not p.is_on_floor()
		grimpe = grimpe or p.climb_left>0.
		sommet = maxf(sommet,p.position.y)
		# Anticiper la décélération en l'air, puis laisser le héros se poser seul.
		if p.position.x>x-.60: Input.action_release("avant")
		if en_vol and p.is_on_floor(): break
	Input.action_release("avant")
	await _images(15)
	var arrive := absf(p.position.y-hauteur)<.06 and absf(p.position.x-x)<.34
	return _verifier(en_vol and not grimpe and p.is_on_floor() and arrive, titre+" (sommet %.2f m)" % sommet)

func _fenil():
	await _depart(76.78,3,-4)
	g.cam_pitch = .125
	if not await _saut(78.88,3.814,"Saut de la cour sur la charrette"): return
	# Visibilité des bottes et de la baie avec le bras de caméra réellement utilisé.
	var cible := Vector3(84.2,6.42,-4.)
	var camera: Vector3 = g.camera.position
	_verifier(not g.tight and not g.trace(camera,cible,1) and g.camera.is_position_in_frustum(cible),
		"Baie visible de la charrette en troisième personne")
	if not await _saut(80.9,4.56,"Saut sur la première pile de foin"): return
	if not await _saut(82.92,5.34,"Saut sur la deuxième pile de foin"): return
	if not await _saut(85.04,6.12,"Saut dans le fenil"): return
	if not await _trajet(91.23,-4,6.12,"Traversée du grenier au-dessus de l’atelier"): return
	if not await _trajet(97.135,-4,4.79,"Sortie est du fenil et réception sur la pile extérieure"): return
	if not await _trajet(97.135,-2.05,3.853,"Descente par la dernière botte"): return
	await _trajet(97.68,0,3,"Retour à l’allée de la ferme")

func _escalier():
	await _depart(81.76,3,0)
	if not await _trajet(86.32,0,3,"Entrée sous le grand portail"): return
	if not await _trajet(86.32,5.015,3,"Accès à l’escalier entre les cageots et la première marche"): return
	if not await _trajet(94.46,5.015,6.12,"Escalier du fenil sans saut"): return
	if not await _trajet(94.46,-4.,6.12,"Passage au-dessus de la sortie est"): return
	if not await _trajet(85.73,-4.,6.12,"Point de vue du fenil"): return
	_verifier(not g.trace(p.position+Vector3.UP*1.35,Vector3(76.88,3.9,-1.69),1),"Vue dégagée sur la cour")
	var fleche := Vector3(-2.75,21.,-20.)
	_verifier(g.camera.is_position_in_frustum(fleche) and not g.trace(g.camera.position,fleche,1),
		"Aucun mur entre la caméra du fenil et la pointe du clocher")
	await _trajet(94.46,-4,6.12,"Retour par le plancher")
	await _trajet(94.46,5.015,6.12,"Palier supérieur")
	await _trajet(86.32,5.015,3,"Descente de l’escalier sans saut")

func _abri():
	await _depart(79,3,4,PI)
	Input.action_press("baisse")
	await _images(10)
	_verifier(p.stance<1.17 and p.stance>1.0,"Position accroupie face au passage")
	await _images(48)
	await _trajet(79,5.745,3,"Passage sous le linteau de 94 cm")
	Input.action_release("baisse")
	await _images(7)
	_verifier(p.stance<.82,"Impossible de se relever dans le linteau")
	await _trajet(79,8.35,3,"Sortie vers la cour de la maison")
	_verifier(p.stance>1.51,"Le héros se relève une fois sorti")
	await _depart(80.55,3,-7.95,0.)
	Input.action_press("baisse")
	await _images(12)
	var bas: Vector3 = p.position+Vector3.UP*p.stance
	_verifier(not g.trace(bas,bas+Vector3.FORWARD*2.7,1).is_empty(),"Le muret couvre un enfant accroupi")
	Input.action_release("baisse")
	await _images(9)
	var haut: Vector3 = p.position+Vector3.UP*(p.stance*.84)
	_verifier(g.trace(haut,haut+Vector3.FORWARD*2.7,1).is_empty(),"La vue passe au-dessus du muret en se relevant")

func _boucle():
	await _depart(65.48,.13,0)
	for etape in [
		[82.,0.,3.,"Montée depuis le pont"],
		[97.68,0.,3.,"Traversée intégrale de la grange par les deux portails"],
		[97.68,9.,3.,"Contournement de la grange"],
		[87.,9.,3.,"Ruelle des fanions"],
		[87.,18.,3.,"Descente le long du potager"],
		[87.,28.84,3.,"Traversée du verger"],
		[74.8,28.84,2.673,"Sortie vers la passerelle du lavoir"],
		[69.07,33.71,1.11,"Raccord du verger à la passerelle"],
		[65.,34.,0.,"Tablier de la passerelle"],
		[69.07,33.71,1.11,"Retour par la montée depuis le lavoir"],
		[74.8,28.84,2.673,"Retour vers l’entrée du verger"],
		[74.65,18.,2.632,"Chemin du gué"],
		[65.,18.,0.,"Rive du gué"],
		[87.,18.,3.,"Montée du gué jusqu’au potager"],
		[97.68,18.,3.,"Chemin du pressoir"],
		[97.68,24.27,3.,"Desserte du verger entre le pressoir et la clôture"],
		[74.8,24.27,2.673,"Venelle sous les pommiers et portillon ouest"],
		[74.65,8.96,2.632,"Chemin du pont jusqu’à la maison"],
		[97.68,8.96,3.,"Cour de la maison et passage au sud de la grange"],
		[97.68,0.,3.,"Accès par l’arrière de la grange"],
		[65.,0.,0.,"Traversée inverse, descente et retour au pont"]]:
		if not await _trajet(etape[0],etape[1],etape[2],etape[3]): break

func _essais():
	await _images(8)
	g.settings.mode = 2
	g.start()
	p = g.player
	await _images(12)
	await _fenil()
	await _escalier()
	await _abri()
	await _boucle()
	_ligne("Ferme · %d vérifications · %d échec(s)" % [n,echecs])
	g.live = false
	g.set_process(false)
	g.world.process_mode = Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	await _images(12)
	get_tree().quit(1 if echecs>0 else 0)
