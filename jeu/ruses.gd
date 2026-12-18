extends Node3D
## Décisions espacées, ligne de vue physique et souvenirs locaux pour chaque adversaire.
var game
var region=NavigationRegion3D.new()
var ready_nav=false
var mesh=NavigationMesh.new()
var rooves=[]
const R=preload("res://jeu/regles.gd")
# Quatre départs à l'est, en deux binômes de couleurs opposées.
const QUARTIERS={
	6:Vector3(26,-.2,38), 7:Vector3(46,-.9,34),
	8:Vector3(78,3,0), 9:Vector3(98,3,0)}
const BOUCLE=[Vector3(22,0,38),Vector3(41,-.9,38),Vector3(47,-.9,34),Vector3(65,0,34),
	Vector3(65,0,18),Vector3(67,.55,0),Vector3(82,3,0),Vector3(98,3,0),Vector3(98,3,9),
	Vector3(77,3,9),Vector3(65,0,18),Vector3(49,-.9,18),Vector3(41,0,28),Vector3(32,0,28)]

func depart(i,base):
	if game.demo or not QUARTIERS.has(i): return base
	return QUARTIERS[i]

func quartier(k):
	var prochain=BOUCLE[k.etape]
	if k.position.distance_to(prochain)<1.4 or k.stuck>2.:
		k.etape=posmod(k.etape+(1 if k.id%2==0 else -1),BOUCLE.size())
	return BOUCLE[k.etape]

func prepare(g):
	game=g
	mesh.geometry_parsed_geometry_type=NavigationMesh.PARSED_GEOMETRY_STATIC_COLLIDERS
	mesh.geometry_collision_mask=1
	mesh.cell_size=.18
	mesh.cell_height=.125
	mesh.agent_height=1.75
	mesh.agent_radius=.36
	mesh.agent_max_climb=.5
	mesh.agent_max_slope=47.
	mesh.filter_baking_aabb=AABB(Vector3(-83,-8,-96),Vector3(197,34,183))
	mesh.filter_walkable_low_height_spans=true
	mesh.region_min_size=2.
	mesh.region_merge_size=6.
	var input=NavigationMeshSourceGeometryData3D.new()
	NavigationServer3D.parse_source_geometry_data(mesh,input,game.town)
	add_child(region)
	NavigationServer3D.bake_from_source_geometry_data(mesh,input)
	region.navigation_mesh=mesh
	ready_nav=mesh.get_polygon_count()>0
	print("Navigation du village : ",mesh.get_polygon_count()," polygones.")
	rooves=game.town._ladders

func path(a:Vector3,b:Vector3):
	var map=get_world_3d().navigation_map
	if ready_nav and NavigationServer3D.map_get_iteration_id(map)>0:
		var course=NavigationServer3D.map_get_path(map,a,b,true)
		if course.size()>=2: return course
	return PackedVector3Array([b])

func can_see(k,other):
	if not game.enemy(k,other) or not other.visible or other.dirty>0 or other.immune>0.: return false
	var d2=k.position.distance_squared_to(other.position)
	if d2>1100. or (other.sneaky and d2>7.): return false
	if game.difficulty==R.TRES_FACILE and other==game.player and d2>18.*18.: return false
	if d2>85. and (-k.skin.global_basis.z).dot(k.position.direction_to(other.position))<-.18: return false
	return game.trace(k.position+Vector3.UP*1.27,other.position+Vector3.UP*other.stance*.64,1).is_empty()

func sense(k):
	var target=null
	var best=INF
	for other in game.kids:
		if not can_see(k,other): continue
		var b=k.position.distance_squared_to(other.position)
		if other==k.rival: b*=.62
		if b<best:
			target=other
			best=b
	if game.difficulty==R.TRES_FACILE and target and k.rival!=target:
		# Laisser le temps de voir un adversaire se tourner avant son premier tir.
		k.recovery=maxf(k.recovery,1.5 if target==game.player else .65)
	k.rival=target
	if target:
		k.memory=target.position
		k.remember=randf_range(1.7,3.8)
		k.heard=Vector3.INF

func cover(k,threat:Vector3):
	# Choix local. Un véhicule doit masquer la ligne de vue entre la cache et la cible vue.
	var best=11.
	var hide_at=Vector3.INF
	for car in game.town._cars:
		var away=(car.position-threat).slide(Vector3.UP).normalized()
		for offset in [-2.7,-1.7,1.7,2.7]:
			var point=car.position+away*absf(offset)+away.cross(Vector3.UP)*signf(offset)*.51
			var d=k.position.distance_to(point)
			if d>=best: continue
			if game.trace(point+Vector3.UP*2.,point+Vector3.UP*.1,1): continue
			if not game.trace(point+Vector3.UP*.56,threat+Vector3.UP,1): continue
			hide_at=point
			best=d
	return hide_at

func control(k,dt):
	k.hide_time-=dt
	k.think-=dt
	k.repath-=dt
	k.remember-=dt
	k.tactic-=dt
	k.watch-=dt
	k.crouch=0.
	k.aiming=false
	k.pitch=0.
	if k.remember<=0. and k.rival==null and k.memory!=Vector3.INF and k.hide_time<=0.:
		k.memory=Vector3.INF
		k.tactic=0.
	if k.watch<=0:
		# Un saut sur place ne compte pas comme un progrès dans la rue.
		var blocked=(k.position-k.anchor).slide(Vector3.UP).length_squared()<.2 and k.desire.length()>1.5
		k.stuck=(k.stuck+.58) if blocked else 0.
		k.blocked_time=(k.blocked_time+.58) if blocked else 0.
		k.watch=.58
		k.anchor=k.position
		if k.blocked_time>12. and k.dirty<=0.:
			k.clean()
			k.rival=null
			k.tactic=0.
			return
		if k.stuck>.52:
			k.repath=0.
			k.jump_bot=true
		if k.stuck>2.2:
			k.walk_goal=Vector3.INF
			k.tactic=0.
			k.route.clear()
			k.stuck=0.
	var dest=k.walk_goal
	var speed=[3.05,3.9,4.7,2.1][game.difficulty]+.21*(k.id%3)
	if k.dirty>0.:
		k.home_time+=dt
		dest=k.protected_home
		speed=6.9
		if k.position.distance_to(dest)<1.25 or k.home_time>22.:
			k.washing=randf_range(3.,5.)
			k.visible=false
			k.collision_layer=0
			k.velocity=Vector3.ZERO
			k.rival=null
			return
	else:
		if k.rival and not can_see(k,k.rival): k.rival=null
		if k.think<=0.:
			k.think=randf_range(.15,.32)
			sense(k)
			if k.rival and k.id in [1,6,8] and k.hide_time< -1.6 and (k.reload_time>0. or k.recovery>1. or k.id==1):
				k.hiding_place=cover(k,k.memory)
				if k.hiding_place!=Vector3.INF: k.hide_time=randf_range(2.2,3.8)
		var gun=R.GUNS[k.weapon]
		if k.chamber<gun.cost and k.reserve+k.chamber>=gun.cost: k.reload_gun()
		if k.chamber+k.reserve<gun.cost or (k.id==5 and k.reserve<12):
			k.seeking=true
		if k.seeking:
			dest=game.nearest_park(k.position)
			var pile=game.fx.closest_dung(k.position,13.)
			if pile:
				dest=pile.base
				if k.suction<=0 and game.fx.collect(k) and k.reserve>=20:
					k.seeking=false
					k.tactic=0.
			elif k.position.distance_to(dest)<6. and k.reserve>=gun.cost: k.seeking=false
		elif k.hide_time>0.:
			dest=k.hiding_place
			if k.position.distance_to(dest)<1.:
				k.crouch=.25
				k.yaw=atan2(k.position.x-k.memory.x,k.position.z-k.memory.z)
				k.desire=Vector3.ZERO
				if k.rival and k.recovery<=0.: k.hide_time=0.
				return
		elif k.rival:
			var other=k.rival
			var to=other.position-k.position
			var dist=to.length()
			var optimum=[10.,14.,8.,20.,5.,12.,16.,7.,9.,15.][k.id]
			var dir=to.slide(Vector3.UP).normalized()
			k.yaw=atan2(-dir.x,-dir.z)
			k.pitch=atan2(to.y,maxf(.1,dist))
			k.aiming=true
			var side=dir.cross(Vector3.UP)*signf(sin(game.elapsed*1.6+k.id))
			if dist>optimum+2.:
				dest=other.position-dir*(optimum*.54)
			elif dist<optimum*.68:
				dest=k.position-dir*4.+side*2.
			else:
				dest=k.position+side*(.35 if k.id in [3,6] else 3.)
				if k.id in [1,6]: k.crouch=.25
			if k.recovery<=0 and dist<gun.range*.96 and can_see(k,other):
				var error=[.095,.055,.024,.15][game.difficulty]
				if k.id==7: error*=1.6
				if k.id==3: error*=.72
				var lead=other.velocity*(dist/gun.v)*[.18,.52,.86,.04][game.difficulty]
				if k.fire(other.position+Vector3.UP*other.stance*.64+lead,error):
					k.recovery+=randf_range(.38,.93)*[2.35,1.3,.6,4.8][game.difficulty]
		elif k.remember>0 and k.memory!=Vector3.INF:
			dest=k.memory
		elif k.heard!=Vector3.INF:
			dest=k.heard
			k.heard=Vector3.INF
			k.tactic=2.2
		elif not game.demo and k.id>=6 and (game.mode==0 or (k.id>=8 and fmod(game.elapsed,42.)<16.)):
			dest=quartier(k)
		elif game.mode==1 and k.id!=3:
			var goal=(k.id/2+int(game.elapsed/28.))%3
			dest=game.town.zones[goal]
			if k.position.distance_to(dest)<2.5:
				k.desire=Vector3.ZERO
				k.yaw+=dt*1.5
				return
		elif k.tactic<=0 or dest==Vector3.INF or k.position.distance_to(dest)<1.2:
			k.tactic=randf_range(4.,8.)
			if k.id==3 and k.position.y>2.5 and randf()<.75:
				dest=k.position
				k.yaw+=dt
			elif game.town.paths and randf()<.46: dest=game.town.paths.pick_random()
			else: dest=game.town.homes.pick_random()
	# Les quatre porteurs de fanion continuent à avancer en tirant.
	if game.mode==1 and k.id in [1,2,4,5] and k.dirty<=0. and not k.seeking:
		dest=game.town.zones[1 if k.id<=2 else 2]
		if k.position.distance_to(dest)<2.35:
			k.desire=Vector3.ZERO
			if not k.aiming: k.yaw+=dt*1.15
			return
	if k.id==3 and k.dirty<=0. and k.position.y<1.65 and not k.seeking and rooves:
		var ladder=rooves[0]
		for l in rooves:
			if k.position.distance_squared_to(l[0])<k.position.distance_squared_to(ladder[0]): ladder=l
		dest=ladder[0]
		if k.position.distance_to(dest)<1.5:
			k.climb(ladder[1])
			k.tactic=5.
			return
	if dest==Vector3.INF: dest=k.protected_home
	if k.repath<=0 or k.walk_goal==Vector3.INF or dest.distance_squared_to(k.walk_goal)>8.:
		k.repath=randf_range(.38,.75)
		k.walk_goal=dest
		k.route=path(k.position,dest)
	while k.route.size() and k.route[0].slide(Vector3.UP).distance_to(k.position.slide(Vector3.UP))<.31:
		k.route.remove_at(0)
	var pos=k.route[0] if k.route.size() else dest
	var dir=(pos-k.position).slide(Vector3.UP)
	if dir.length()>.18: dir=dir.normalized()
	else: dir=Vector3.ZERO
	if dir!=Vector3.ZERO and k.watch>.35:
		var seuil=game.trace(k.position+Vector3.UP,k.position+Vector3.UP+dir*1.72,1)
		if seuil and game.town.ouvrir_passage(seuil.collider):
			Son.play("porte",k.position)
	if k.stuck>1.1: dir=dir.rotated(Vector3.UP,1.2)
	k.desire=dir*speed
	if not k.aiming and dir.length()>.1: k.yaw=atan2(-dir.x,-dir.z)
