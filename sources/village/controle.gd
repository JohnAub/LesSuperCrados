extends SceneTree
# Cette vérification autonome n'écrit pas dans la sauvegarde du jeu.
func _init() -> void:
	call_deferred("_exercise")

func _exercise() -> void:
	var v = load("res://monde/village.gd").new()
	root.add_child(v)
	await physics_frame
	await physics_frame
	var space = v.get_world_3d().direct_space_state
	var hero := CapsuleShape3D.new()
	hero.radius = 0.32
	hero.height = 1.62
	var probe := PhysicsShapeQueryParameters3D.new()
	probe.shape = hero
	probe.collision_mask = 1
	var fails := 0
	for p in v.homes+v.zones+v.parks:
		probe.transform = Transform3D(Basis.IDENTITY,p + Vector3.UP*0.89)
		var contacts = space.intersect_shape(probe)
		var floor1 = space.intersect_ray(PhysicsRayQueryParameters3D.create(p + Vector3.UP*.1,p - Vector3.UP*.1,1))
		if contacts or not floor1:
			print("Problème au point de départ ",p,", contacts ",contacts.size(),", sol ",not floor1.is_empty())
			fails += 1
	print("Points de contrôle : ",v.paths.size(),", interactions : ",v._actions.size(),", échelles : ",v._ladders.size())
	for p in v._ladders:
		probe.transform = Transform3D(Basis.IDENTITY,p[0]+Vector3.UP*.87)
		if v.climb(p[0]) == null or space.intersect_shape(probe):
			print("Accès à vérifier au bas de l’échelle ",p[0])
			fails += 1
	for a in v._actions:
		var usable := false
		for i in 12:
			var point: Vector3 = Vector3(a.pos.x,3.0 if a.pos.y>2.9 else 0.0,a.pos.z)+Vector3.BACK.rotated(Vector3.UP,a.yaw+i*TAU/12)*.88
			probe.transform = Transform3D(Basis.IDENTITY,point+Vector3.UP*.89)
			if space.intersect_shape(probe): continue
			if v._near(point) != a or v.climb(point)!=null: continue
			if v.prompt(point).is_empty() or v.interact(point).is_empty(): continue
			usable = true
			break
		if not usable:
			print("Interaction inaccessible ",a.kind," ",a.pos)
			fails += 1
	await create_timer(.48).timeout
	for a in v._actions:
		if a.kind != "porte": continue
		var forward := Vector3.BACK.rotated(Vector3.UP,a.yaw)
		for step in range(-4,5):
			probe.transform = Transform3D(Basis.IDENTITY, Vector3(a.pos.x,0.89,a.pos.z)+forward*step*.25)
			if space.intersect_shape(probe):
				print("Obstacle dans le passage ",a.pos," à ",step*.25)
				fails += 1
				break
	# Dans la boulangerie, les marches sont doublées d'une rampe physique.
	var last_y := 0.0
	for i in range(26):
		var base := Vector3(-5.62,0,-15.58-i*.239)
		var floor1 = space.intersect_ray(PhysicsRayQueryParameters3D.create(base+Vector3.UP*(last_y+.4),base+Vector3.DOWN*.2,1))
		if not floor1 or absf(floor1.position.y-last_y)>.29:
			print("Rupture d’escalier en ",base)
			fails += 1
			break
		last_y=floor1.position.y
	if last_y<3.0: fails += 1
	# Montée du chemin jusqu’au moulin puis traversée des deux porches.
	last_y = 0.0
	for i in range(97):
		var z := -42.0 - i*.5
		var u := clampf((-z-43.)/37.,0.,1.)
		var x := -21.-17.*u+sin(u*TAU)*1.69
		var p := Vector3(x,last_y,z)
		var floor1 = space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.43,p-Vector3.UP*.68,1))
		if not floor1 or absf(floor1.position.y-last_y)>.36:
			print("Rupture du sentier en ",p)
			fails += 1
			break
		last_y=floor1.position.y
		probe.transform = Transform3D(Basis.IDENTITY, floor1.position+Vector3.UP*.904)
		if space.intersect_shape(probe):
			print("Sentier bloqué en ",floor1.position)
			fails += 1
			break
	# Le passage dans la haie doit rester praticable en rampant sur toute sa longueur.
	last_y = 4.29
	hero.height = .78
	for i in range(23):
		var p := Vector3(-32.71+i*.451,last_y,-66)
		var floor1 = space.intersect_ray(PhysicsRayQueryParameters3D.create(p+Vector3.UP*.36,p-Vector3.UP*.39,1))
		if not floor1:
			print("Sol introuvable dans la cachette ",p)
			fails += 1
			break
		last_y=floor1.position.y
		probe.transform = Transform3D(Basis.IDENTITY, floor1.position+Vector3.UP*.461)
		if space.intersect_shape(probe):
			print("Passage sous la haie bloqué en ",floor1.position)
			fails += 1
			break
	print("Contrôles du décor, échecs : ",fails)
	quit(fails)
