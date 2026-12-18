extends Node3D
## Les éclats, taches et projectiles ont chacun une réserve bornée de maillages.
const R=preload("res://jeu/regles.gd")
var game
var flights=[]
var piles=[]
var drops=[]
var stains=[]
var spare=[]
var ball=SphereMesh.new()
var coil=ArrayMesh.new()
var decals=[]
var projection
var popups=[]
var tube=CylinderMesh.new()
var caramel=StandardMaterial3D.new()
var creme=StandardMaterial3D.new()
var paille=StandardMaterial3D.new()
var cyan=StandardMaterial3D.new()
var clock=0.
var hose

func _ready():
	caramel.albedo_color=Color("753719")
	caramel.roughness=.38
	caramel.rim_enabled=true
	caramel.rim=.36
	creme.albedo_color=Color("a9521f")
	creme.roughness=.34
	paille.albedo_color=Color("ffe23b")
	paille.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	cyan.albedo_color=Color(.28,.92,1.,.34)
	cyan.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	ball.radial_segments=10
	ball.rings=5
	ball.radius=1.
	ball.height=2.
	tube.height=1.
	tube.top_radius=.1
	tube.bottom_radius=.1
	tube.radial_segments=12
	hose=mesh_item(tube,cyan)
	hose.visible=false
	build_swirl()
	build_stain()
	# Constituer la réserve avant le premier tir, pendant l'ouverture du jeu.
	var initial=[]
	for i in 96:
		initial.append(mesh_item(ball,caramel if i%2 else creme))
	for n in initial: recycle(n)

func build_swirl():
	var s=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		for j in 10:
			for z in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
				var u=(i+z.x)/64.
				var a=u*TAU*2.85
				var b=(j+z.y)*TAU/10.
				var norm=Vector3(cos(b)*cos(a),sin(b),cos(b)*sin(a))
				var r=pow(1.-u,.82)*.69
				var center=Vector3(cos(a)*r,u*1.12+pow(u,7.)*.28,sin(a)*r)
				s.set_normal(norm)
				s.add_vertex(center+norm*.37*(1.-pow(u,4.)))
	s.index()
	coil=s.commit()
	creme.cull_mode=BaseMaterial3D.CULL_DISABLED
	caramel.cull_mode=BaseMaterial3D.CULL_DISABLED

func build_stain():
	# Une projection épouse jusqu’aux moulures en relief au-delà du mur physique.
	var img=Image.create(192,192,false,Image.FORMAT_RGBA8)
	for y in 192:
		for x in 192:
			var pt=(Vector2(x,y)-Vector2(96,96))/96.
			var a=pt.angle()
			var r=.525+.06*sin(a*7)+pow(maxf(0.,cos(a*9.+.8)),5.)*(.30+.1*sin(5.*a))
			var v=pt.length()/r
			var c=Color("763416").lerp(Color("ac541e"),clampf(.62-pt.y*.55+.08*sin(4.*a),0.,1.))
			if v>.86: c=c.darkened(.24)
			if Vector2((pt.x+.19)*.64,pt.y+.26).length()<.049: c=Color("efb073")
			c.a=1.-smoothstep(.96,1.,v)
			for u in [Vector2(-.76,.36),Vector2(.6,-.46),Vector2(.28,.74),Vector2(-.29,-.77),Vector2(-.54,.59)]:
				c.a=maxf(c.a,1.-smoothstep(.048,.059,pt.distance_to(u)))
			img.set_pixel(x,y,c)
	img.generate_mipmaps()
	projection=ImageTexture.create_from_image(img)

func spray(pos,normal,radius):
	var n
	if decals: n=decals.pop_back()
	else:
		n=Decal.new()
		n.texture_albedo=projection
		n.normal_fade=.56
		n.cull_mask=1
		n.distance_fade_enabled=true
		n.distance_fade_begin=28.
		n.distance_fade_length=6.
		n.upper_fade=.1
		n.lower_fade=.14
		add_child(n)
	n.visible=true
	var axis=Vector3.FORWARD if absf(normal.y)>.9 else Vector3.UP
	var a=axis.cross(normal).normalized()
	n.basis=Basis(a,normal,a.cross(normal))
	n.position=pos+normal*.14
	n.size=Vector3(.05,.97,.05)
	stains.append({"node":n,"age":0.,"rad":radius})
	if absf(normal.y)<.55:
		for j in 3:
			var streak=mesh_item(ball,caramel)
			streak.position=pos+a*randf_range(-.42,.42)*radius+normal*.027
			stains.append({"node":streak,"age":0.,"rad":randf_range(.35,.8)*radius,"base":streak.position})
	while stains.size()>100: recycle(stains.pop_front().node)

func word(pos:Vector3):
	var n=Label3D.new()
	n.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	n.font=preload("res://interface/Montserrat-BlackItalic.otf")
	n.font_size=84
	n.pixel_size=.0033
	n.outline_size=29
	n.modulate=Color("ffdc26")
	n.outline_modulate=Color("151433")
	n.text=["SPLOUF !","PLOP !","SPLATCH !"].pick_random()
	n.position=pos+Vector3.UP*.38
	add_child(n)
	popups.append({"node":n,"age":0.})

func mesh_item(mesh,mat):
	var n
	if spare:
		n=spare.pop_back()
		n.visible=true
		n.transform=Transform3D.IDENTITY
	else:
		n=MeshInstance3D.new()
		add_child(n)
	n.mesh=mesh
	n.material_override=mat
	n.visibility_range_end=70.
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if mesh==ball else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return n

func recycle(n):
	n.visible=false
	if n is Decal: decals.append(n)
	else: spare.append(n)

func reset(g):
	game=g
	for w in popups: w.node.queue_free()
	popups.clear()
	for group in [flights,stains,drops,piles]:
		for obj in group:
			recycle(obj.node)
			if obj.has("spark"): recycle(obj.spark)
		group.clear()
	hose.visible=false
	for center in game.town.parks:
		for i in 9:
			var a=TAU*i/9.
			var pos=center+Vector3(sin(a),0,cos(a))*(1.55 if i%2 else 3.8)
			var n=mesh_item(coil,creme)
			n.position=pos+Vector3.UP*.13
			n.scale=Vector3.ONE*.245
			var spark=mesh_item(ball,paille)
			spark.scale=Vector3(.048,.1,.048)
			piles.append({"node":n,"base":pos,"spark":spark,"wait":0.,"pull":0.,"owner":null})

func closest_dung(pos,limit=4.8):
	var result=null
	for p in piles:
		if p.wait>0 or p.pull>0: continue
		var d=pos.distance_to(p.base)
		if d<limit:
			limit=d
			result=p
	return result

func collect(kid):
	if kid.reserve>=R.MAX_RESERVE: return false
	var p=closest_dung(kid.position)
	if not p or not game.trace(kid.position+Vector3.UP,p.base+Vector3.UP*.32,1).is_empty(): return false
	p.pull=.55
	p.owner=kid
	p.spark.visible=false
	kid.suction=.65
	kid.yaw=atan2(kid.position.x-p.base.x,kid.position.z-p.base.z)
	Son.play("aspire",kid.position)
	return true

func launch(kid,origin,vel,kind):
	var n=mesh_item(coil,creme)
	n.position=origin
	var size=[.115,.09,.19,.103,.25][kind]
	n.scale=Vector3.ONE*size
	flights.append({"node":n,"shooter":kid,"speed":vel,"origin":origin,"kind":kind,"age":0.,"r":size})

func splash(pos:Vector3,normal:Vector3,radius:float,wall=true):
	Son.play("ploc",pos)
	if wall: spray(pos,normal,radius)
	game.birds.react(pos)
	for j in 16:
		var n=mesh_item(ball,creme if j%4 else paille)
		n.position=pos
		var vel=(normal*2.4+Vector3(randf_range(-3.3,3.3),randf_range(.4,4.1),randf_range(-3.3,3.3)))
		drops.append({"node":n,"speed":vel,"size":randf_range(.04,.16)*radius,"ttl":randf_range(.32,.68)})
	while drops.size()>140: recycle(drops.pop_front().node)

func impact(f,hit):
	var gun=R.GUNS[f.kind]
	var target=hit.collider
	var direct=target in game.kids
	var location=hit.position
	var carton=not direct and game.town.impact_cardboard(target)
	splash(location,hit.normal,.46+f.r*1.9,not direct and not carton)
	if carton and f.shooter.id==0: game.notice("Un carton tout raplapla !")
	if f.shooter.id==0 and not game.demo and (direct or f.kind in [2,4]): word(location+hit.normal*.54)
	if direct: game.mark(f.shooter,target)
	if gun.radius>0.:
		for kid in game.kids:
			if kid==target or not game.enemy(kid,f.shooter): continue
			var center=kid.position+Vector3.UP*.9
			if location.distance_to(center)<gun.radius and game.trace(location+hit.normal*.05,center,1).is_empty():
				game.mark(f.shooter,kid)

func tick(dt):
	clock+=dt
	hose.visible=false
	for i in range(flights.size()-1,-1,-1):
		var f=flights[i]
		var gun=R.GUNS[f.kind]
		var p=f.node.position
		var step=(f.speed-Vector3.UP*gun.g*dt*.5)*dt
		f.speed.y-=gun.g*dt
		f.age+=dt
		var hit=game.trace(p,p+step,3,[f.shooter.get_rid()])
		if hit or f.origin.distance_to(p)>gun.range or f.age>4.:
			if hit: impact(f,hit)
			else: splash(p,Vector3.UP,.23,false)
			recycle(f.node)
			flights.remove_at(i)
		else:
			f.node.position+=step
			f.node.rotate_x(dt*14.)
			f.node.rotate_y(dt*8.)
	for i in range(drops.size()-1,-1,-1):
		var d=drops[i]
		d.ttl-=dt
		if d.ttl<=0:
			recycle(d.node)
			drops.remove_at(i)
		else:
			d.speed.y-=13.*dt
			d.node.position+=d.speed*dt
			d.node.scale=Vector3(.89,1.3,.89)*d.size*minf(1.,d.ttl*5.)
	for i in range(stains.size()-1,-1,-1):
		var s=stains[i]
		s.age+=dt
		var factor=minf(1.,s.age*9.)*minf(1.,(36.-s.age)*.65)
		if s.age>=36.:
			recycle(s.node)
			stains.remove_at(i)
		elif s.has("base"):
			var length=s.rad*factor*minf(1.,s.age*.24)
			s.node.position=s.base-Vector3.UP*length
			s.node.scale=Vector3(.045*factor,maxf(.001,length),.045*factor)
		else: s.node.size=Vector3(s.rad*factor*2.35,.97,s.rad*factor*2.35)
	for i in range(popups.size()-1,-1,-1):
		var w=popups[i]
		w.age+=dt
		w.node.position.y+=dt*1.35
		w.node.scale=Vector3.ONE*(.45+.56*sin(minf(1.,w.age*4.)*PI*.52))*maxf(.001,1.-smoothstep(.45,.7,w.age))
		if w.age>.7:
			w.node.queue_free()
			popups.remove_at(i)
	for p in piles:
		if p.wait>0.:
			p.wait-=dt
			continue
		p.node.visible=true
		if p.pull>0.:
			var kid=p.owner
			p.pull-=dt
			var t=clampf(1.-p.pull/.55,0.,1.)
			var tank=kid.position+Vector3.UP*1.09+kid.skin.basis.z*.34
			var muzzle=kid.skin.muzzle()
			var origin=p.base+Vector3.UP*.19
			p.node.position=origin.lerp(muzzle,minf(1.,t*1.5)).lerp(tank,smoothstep(.66,1.,t))
			p.node.scale=Vector3.ONE*lerpf(.23,.05,t)
			if kid.id==0:
				hose.visible=true
				hose.position=(origin+muzzle)*.5
				hose.quaternion=Quaternion(Vector3.UP,origin.direction_to(muzzle))
				hose.scale=Vector3(1.,origin.distance_to(muzzle),1.)
			if p.pull<=0.:
				p.wait=14.
				p.node.visible=false
				p.owner=null
				var gain=mini(12,R.MAX_RESERVE-kid.reserve)
				kid.reserve+=gain
				kid.collected+=gain
				if kid.id==0:
					game.badge(1)
					game.notice("+%d dans le sac !" % gain)
					game.tutorial_event("aspire")
				if kid.chamber<R.GUNS[kid.weapon].cost: kid.reload_gun()
		else:
			p.node.scale=Vector3.ONE*.245
			p.node.position=p.base+Vector3.UP*(.135+.038*sin(clock*3.+p.base.x))
			p.node.rotation.y=clock*1.4
			p.spark.visible=true
			p.spark.position=p.node.position+Vector3.UP*(.57+.06*cos(clock*4.))
