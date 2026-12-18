extends Node
## Même contrôleur et mêmes actions que la partie. Le départ de chaque essai
## est placé sur la rue. Aucune correction de position pendant une traversée.
const CASES = [
	["Boulangerie",-8.83,-14.20,0.,8.52,8.52,0.],
	["Chez nous",3.86,15.42,PI,9.12,8.,-2.40],
	["Volets bleus",-6.34,15.88,PI,8.74,7.87,-1.65],
	["Volets bruns",-12.95,5.37,PI*.5,8.62,6.37,0.],
	["Garage",-14.6,-30.88,.11,9.8,7.31,0.],
	["Ancienne grange",-2.87,-34.96,-.09,9.52,8.72,0.],
	["La ferme",9.54,-36.27,-.11,9.63,7.52,0.]
]
var g
var report: FileAccess
var n := 0
var failed := 0
var place := "Village"
var door := Vector3.ZERO
var right := Vector3.RIGHT
var facade := Vector3.BACK
var length := 0.
var shift := .0
var width := 0.
var seen := 0
var obstructed := 0

func begin(game) -> void:
	g = game
	report = FileAccess.open("res://preuves/phase15/interieurs.txt", FileAccess.WRITE)
	_run.call_deferred()

func _line(t: String) -> void:
	print(t)
	if report:
		report.store_line(t)
		report.flush()

func _check(ok: bool, test: String) -> bool:
	n += 1
	if not ok:
		failed += 1
	_line(("OK  " if ok else "ÉCHEC  ")+place+" · "+test)
	return ok

func _frames(k: int) -> void:
	for i in k:
		await get_tree().physics_frame

func _at(x: float, z: float) -> Vector3:
	return door+right*x+facade*(z-length*.5)

func _reset() -> void:
	for key in ["agir","avant","marche","saut","sprint"]:
		Input.action_release(key)

func _place(c: Array) -> void:
	_reset()
	place = c[0]
	door = Vector3(c[1],0,c[2])
	right = Vector3.RIGHT.rotated(Vector3.UP,c[3])
	facade = Vector3.BACK.rotated(Vector3.UP,c[3])
	width = c[4]
	length = c[5]
	shift = c[6]
	g.player.position = door+facade*1.41+Vector3.UP*.1
	g.player.velocity = Vector3.ZERO
	g.cam_yaw = c[3]
	g.cam_pitch = -.117
	g.center_camera()
	await _frames(12)

func _walk(point: Vector3) -> bool:
	var start: Vector3 = g.player.position
	var prev := start
	var jam := 0
	var ok := false
	var cap := int(start.distance_to(point)*54.)+133
	for i in cap:
		var offset: Vector3 = (point-g.player.position).slide(Vector3.UP)
		if offset.length()<.135:
			ok = true
			break
		g.cam_yaw = atan2(-offset.x,-offset.z)
		Input.action_press("avant")
		if offset.length() < .72: Input.action_press("marche")
		else: Input.action_release("marche")
		await _frames(1)
		if g.focus.distance_squared_to(g.camera.position)>.0004:
			seen += 1
			if g.trace(g.focus,g.camera.position,1):
				obstructed += 1
		var dist := prev.distance_to(g.player.position)
		if dist>.38: break
		jam = jam+1 if dist<.003 else 0
		if jam>=34:break
		prev = g.player.position
	_reset()
	await _frames(7)
	if not ok:_line("   Blocage de %s vers %s, arrêt en %s" % [start,point,g.player.position])
	return ok

func _open(point: Vector3,what: String) -> bool:
	var focus := point+Vector3.UP*1.143
	var before := focus+facade*.612
	var after := focus-facade*.612
	var prompt: String = g.town.prompt(g.player.position)
	if not _check(prompt=="Ouvrir la porte" and not g.trace(before,after,1).is_empty(),what+" fermée, commande et arrêt du tir"):
		_line("   Action trouvée à %s « %s »"%[g.player.position,prompt])
		return false
	Input.action_press("agir")
	await _frames(2)
	Input.action_release("agir")
	await _frames(29)
	return _check(g.town.prompt(g.player.position)=="Fermer la porte" and g.trace(before,after,1).is_empty(),what+" ouverte avec la touche d’action")

func _navmesh(entry: Vector3, exit: Vector3) -> void:
	# Le plus court chemin doit traverser l’édifice et atteindre les deux seuils,
	# y compris si l’ouverture est oblique ou encadrée de deux étals.
	var nav = g.get_world_3d().navigation_map
	var course := NavigationServer3D.map_get_path(nav,entry,exit,true)
	var distance := 0.
	var through := true
	for i in range(1,course.size()):
		distance += course[i-1].distance_to(course[i])
		var lateral := (course[i]-door).dot(right)
		if absf(lateral) > width*.5-.18 or course[i].y>1.: through=false
	var reached := course.size()>1 and course[-1].distance_to(exit)<.68
	_check(through and reached and distance<length+7.5,"Itinéraire du maillage à travers le bâtiment (%.1f m)"%distance)

func _cross(c: Array) -> void:
	await _place(c)
	if place in ["Chez nous","Boulangerie"]:
		var glass := door+Vector3.UP*1.41+right*(width*.295)
		_check(not g.trace(glass+facade*.5,glass-facade*.5,1).is_empty(),"La baie vitrée arrête le tir")
	if not await _open(door,"Entrée"):return
	var rear := _at(shift,-length*.5)
	var route := [_at(0,length*.5-1.42)]
	if place=="Boulangerie":
		route.append_array([_at(.928,1.521),_at(.928,-1.761)])
	elif shift<0:
		if place=="Chez nous":
			var sink := _at(.596,-2.46)
			if not await _walk(route[0]):
				_check(false,"Entrée vers le vestibule")
				return
			if not _check(await _walk(sink) and g.player.is_on_floor(),"Passage du vestibule à la vasque"):return
			route.clear()
		route.append_array([_at(0,-1.19),_at(shift,-2.324)])
	else:
		route.append(_at(.0,.0))
	route.append(rear+facade*1.41)
	for target in route:
		if not await _walk(target):
			_check(false,"Couloir intérieur")
			return
	if not await _open(rear,"Seconde porte"):return
	var outside := rear-facade*1.863
	_navmesh(door+facade*1.41,outside)
	if not _check(await _walk(outside) and g.player.is_on_floor(),"Traversée vers la cour"):return
	route.reverse()
	route.append(door+facade*1.45)
	for target in route:
		if not await _walk(target):
			_check(false,"Retour vers la rue")
			return
	_check(g.player.is_on_floor(),"Retour vers la rue, sans replacer le héros")
	if place=="Boulangerie":
		# Repartir du même trottoir sans correction de position, traverser
		# à nouveau la boutique puis enchaîner sur le toit depuis la cour.
		route.pop_back()
		route.reverse()
		route.append_array([outside,Vector3(-12.63,0,-23.68)])
		for target in route:
			if not await _walk(target):
				_check(false,"Chemin du comptoir à la gouttière")
				return
		var destination := Vector3(-12.22,7.02,-21.95)
		if not _check(g.town.climb(g.player.position)==destination,"Accès à la gouttière depuis le fournil"):return
		Input.action_press("agir")
		await _frames(2)
		Input.action_release("agir")
		var ascension: bool = g.player.climb_left>0.
		await _frames(161)
		_check(ascension and g.player.is_on_floor() and g.player.position.distance_to(destination)<.65,"Ascension depuis les livraisons et réception stable sur le toit")

func _upstairs(c: Array) -> void:
	await _place(c)
	var x := width*.5-1.05
	var z := minf(2.98,length*.5-.643)
	for spot in [_at(0,z),_at(x,z),_at(x,-2.935)]:
		if not await _walk(spot):
			_check(false,"Approche ou montée de l’escalier")
			return
	if not _check(g.player.position.y>3.0 and g.player.is_on_floor(),"Escalier et palier"):return
	var redir := minf(2.974,length*.5-.503)
	for spot in [_at(shift,-redir),_at(shift,-length*.5-.521)]:
		if not await _walk(spot):
			_check(false,"Porte-fenêtre de l’étage")
			return
	_check(g.player.position.y>3.0 and g.player.is_on_floor(),"Sortie par le balcon")
	var escaped := await _walk(_at(shift,-length*.5-3.49))
	await _frames(40)
	_check(escaped and g.player.is_on_floor() and g.player.position.y<.24,"Réception dans la cour")

func _run() -> void:
	await _frames(9)
	g.settings.mode=2
	g.start()
	await _frames(12)
	_line("Montcrottin · contrôleur du héros, commandes simulées en promenade libre, 60 Hz")
	var doors := 0
	for a in g.town._actions:
		if a.kind=="porte":doors+=1
	if _check(doors>=14,"%d portes interactives détectées"%doors):
		for c in CASES: await _cross(c)
		for c in CASES: await _upstairs(c)
	_reset()
	place="Caméra"
	_check(seen>0 and obstructed==0,"%d segments visée-caméra testés en mouvement, %d intersections avec le décor"%[seen,obstructed])
	_line("Bilan %d contrôles, %d échec(s)."%[n,failed])
	if report: report.close()
	g.live=false
	Son.set_process(false)
	Son.silence()
	await _frames(9)
	get_tree().quit(int(failed>0))
