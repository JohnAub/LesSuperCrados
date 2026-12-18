extends RefCounted
## En Très facile, viser ou tirer rapproche doucement la caméra d'un rival.
## Le tir reste déclenché par le joueur et suit la balistique du lanceur.
const R=preload("res://jeu/regles.gd")
const OUVERTURE=30.
const MAINTIEN=36.
var verrou=null

func reset():
	verrou=null

func _centre(k) -> Vector3:
	return k.position+Vector3.UP*k.stance*.60

func _choisir(g):
	var p=g.player
	var camera:Vector3=g.camera.global_position
	var avant:Vector3=-g.camera.global_basis.z
	var canon:Vector3=p.skin.muzzle()
	var portee:float=R.GUNS[p.weapon].range
	var meilleur=null
	var cout=INF
	# Un canon qui dépasse de l'autre côté d'un mur ne donne aucune accroche.
	if g.trace(p.position+Vector3.UP*minf(1.15,p.stance*.74),canon,1): return null
	for k in g.kids:
		if not g.enemy(k,p) or not k.visible or k.dirty>0. or k.immune>0.: continue
		var point=_centre(k)
		var distance=canon.distance_to(point)
		if distance>portee or (k.position-p.position).slide(Vector3.UP).dot(avant)<=0.: continue
		var alignement=avant.dot(camera.direction_to(point))
		if alignement<cos(deg_to_rad(MAINTIEN if k==verrou else OUVERTURE)): continue
		if not g.camera.is_position_in_frustum(point): continue
		# La préférence pour la cible en cours évite les oscillations dans un groupe.
		var note=(1.-alignement)+.022*distance/portee
		if k==verrou: note*=.52
		if note>=cout: continue
		var exclus=[p.get_rid(),k.get_rid()]
		if g.trace(camera,point,3,exclus) or g.trace(canon,point,3,exclus): continue
		meilleur=k
		cout=note
	return meilleur

func guider(g,dt:float,axe:Vector2):
	if g.difficulty!=R.TRES_FACILE: return
	if not g.settings.help or g.state!="play" or g.player.climb_left>0. or not (Input.is_action_pressed("vise") or Input.is_action_pressed("tir")):
		reset()
		g.gunner=null
		return
	verrou=_choisir(g)
	g.gunner=verrou
	if not verrou: return
	var direction=g.camera.global_position.direction_to(_centre(verrou))
	var horizontal=atan2(-direction.x,-direction.z)
	var vertical=asin(clampf(direction.y,-1.,1.))
	# Une poussée franche du stick droit reprend entièrement la main.
	var force=1.-smoothstep(.18,.70,axe.length())
	var poids=1.-exp(-dt*8.)
	g.cam_yaw+=force*clampf(angle_difference(g.cam_yaw,horizontal)*poids,-1.85*dt,1.85*dt)
	g.cam_pitch=clampf(g.cam_pitch+force*clampf((vertical-g.cam_pitch)*poids,-1.4*dt,1.4*dt),-1.25,1.08)

func cible(g):
	# Vérifier la visibilité à l'instant précis du tir, même pour une simple pression.
	verrou=_choisir(g)
	g.gunner=verrou
	if not verrou: return null
	var gun=R.GUNS[g.player.weapon]
	var canon:Vector3=g.player.skin.muzzle()
	var centre=_centre(verrou)
	var point=centre
	var vitesse=verrou.velocity.slide(Vector3.UP)
	# Résoudre le temps de vol de l'arc bas et actualiser la position anticipée.
	for i in 3:
		var ecart=point-canon
		var a=gun.v*gun.v-gun.g*ecart.y
		var discriminant=a*a-gun.g*gun.g*ecart.length_squared()
		if discriminant<0. or a<=0.: return centre
		var vol=sqrt(2.*ecart.length_squared()/(a+sqrt(discriminant)))
		point=centre+vitesse*minf(vol,1.35)
	if canon.distance_to(point)>gun.range or g.trace(centre,point,1): return centre
	if g.trace(canon,point,3,[g.player.get_rid(),verrou.get_rid()]): return centre
	return point
