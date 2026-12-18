extends RefCounted
## Le bras est balayé par une sphère. Le côté et la détente sont interpolés.
## La distance autorisée par la géométrie reste une borne stricte à chaque image.
var longueur:=0.
var decalage:=.64
var volume:=SphereShape3D.new()
var requete:=PhysicsShapeQueryParameters3D.new()
var premiere:=true
var retard:=Vector3.ZERO
var visee_lente:=Vector3.ZERO

func _init():
	# Les volets dépassent la collision de la façade d'environ vingt centimètres.
	volume.radius=.29
	requete.shape=volume
	requete.collision_mask=1

func suivre(g,dt):
	var p=g.player
	var axe=Vector3.FORWARD.rotated(Vector3.RIGHT,g.cam_pitch).rotated(Vector3.UP,g.cam_yaw)
	var cote=Vector3.RIGHT.rotated(Vector3.UP,g.cam_yaw)
	var pivot=p.position+Vector3.UP*(minf(p.stance*.84,1.34)+.05)
	var reset=dt>=.9 or premiere or g.focus.distance_squared_to(pivot)>9.
	var haut=g.focus.lerp(pivot,1.-exp(-dt*20.))
	# Lissage plus rapide à hauteur d'enfant sous les linteaux et en rampant.
	if pivot.y<haut.y: haut.y=lerpf(haut.y,pivot.y,1.-exp(-dt*35.))
	if reset or g.trace(pivot,haut,1): haut=pivot
	g.focus=haut
	var avance=2.03 if p.aiming else 3.78
	if g.state=="panic": avance=2.9
	# Rentrer l'épaule en longeant un mur. Sonde aussi le milieu et le bout du
	# bras pour que le décalage revienne seulement après le dernier volet.
	var marge=1.
	if not g.first:
		for profondeur in [0.,avance*.52,avance]:
			var centre=haut-axe*profondeur
			var voisin=g.trace(centre,centre+cote*g.shoulder*1.65,1)
			if voisin:
				marge=minf(marge,smoothstep(.72,1.65,centre.distance_to(voisin.position)))
	var epaule=g.shoulder*(.56 if p.aiming else .64)*marge
	decalage=epaule if reset else lerpf(decalage,epaule,1.-exp(-dt*(17. if marge<1. else 9.)))
	var bras=-axe*avance+cote*decalage
	var but=haut
	if g.first:
		g.tight=false
		longueur=0.
		but=pivot+axe*.06
	else:
		var limite=bras.length()
		var direction=bras/limite
		requete.transform=Transform3D(Basis.IDENTITY,haut)
		requete.motion=bras
		var espace=g.get_world_3d().direct_space_state
		var mouvement=espace.cast_motion(requete)
		if mouvement.size()>0: limite=minf(limite,bras.length()*mouvement[0])
		# La capsule peut déjà toucher une pente au départ du balayage.
		var rayon=g.trace(haut,haut+bras,1)
		if rayon: limite=minf(limite,maxf(.0,haut.distance_to(rayon.position)-.16))
		# Anticiper une fermeture de l'angle, sans traverser un mur à la détente.
		var demande=limite
		var pred=p.velocity.slide(Vector3.UP).limit_length(6.)*.11
		if pred.length_squared()>.016:
			var prochain=g.trace(haut+pred,haut+pred+bras,1)
			if prochain: demande=minf(demande,maxf(.0,(haut+pred).distance_to(prochain.position)-.17))
		if reset: longueur=limite
		else: longueur=minf(limite,lerpf(longueur,demande,1.-exp(-dt*(19. if demande<longueur else 6.8))))
		g.tight=longueur<(1.29 if g.tight else 1.04)
		var sortie=smoothstep(.22,1.24,longueur)
		but=haut+direction*longueur*sortie
	g.camera.position=but
	g.camera.rotation=Vector3(g.cam_pitch,g.cam_yaw,0)
	var fov=43. if p.aiming else (70. if p.velocity.length()>6.2 or g.first else 61.)
	g.camera.fov=lerpf(g.camera.fov,fov,1.-exp(-dt*9.))
	var visee=but+axe*7.5
	if reset:
		retard=but
		visee_lente=visee
	retard=retard.lerp(but,1.-exp(-dt*10.))
	visee_lente=visee_lente.lerp(visee,1.-exp(-dt*12.))
	g.town.degager(but,p.position+Vector3.UP*p.stance*.58,visee,retard,visee_lente)
	premiere=false
