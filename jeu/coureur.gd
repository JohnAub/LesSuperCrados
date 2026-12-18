extends CharacterBody3D
## Le même corps et les mêmes règles de tir sont utilisés par les dix enfants.
const R = preload("res://jeu/regles.gd")
var game
var id = 0
var team = 0
var hero = 0
var nick = ""
var skin
var shadow=MeshInstance3D.new()
var shape = CollisionShape3D.new()
var weapon = 0
var chamber = 8
var reserve = 24
var adapter = 0
var score = 0
var washes = 0
var shots = 0
var collected = 0
var reload_time = 0.0
var recovery = 0.0
var shot_time = 0.0
var immune = 0.0
var dirty = 0.0
var washing = 0.0
var protected_home = Vector3.ZERO
var memory = Vector3.INF
var heard = Vector3.INF
var walk_goal = Vector3.INF
var etape=0
var route = PackedVector3Array()
var rival
var remember = 0.0
var think = 0.0
var repath = 0.0
var tactic = 0.0
var stuck = 0.0
var blocked_time = 0.0
var anchor = Vector3.ZERO
var watch = 0.0
var desire = Vector3.ZERO
var dash_dir = Vector3.ZERO
var dash = 0.0
var rolling = false
var crouch = 0.0
var aiming = false
var yaw = 0.0
var pitch = 0.0
var look = 0.0
var coyote = 0.0
var buffer = 0.0
var foot_clk = 0.0
var action = "idle"
var landing = 0.0
var suction = 0.0
var anim_accum = 0.0
var climb_start = Vector3.ZERO
var climb_end = Vector3.ZERO
var climb_left = 0.0
var climb_span = 0.0
var sneaky = false
var seeking = false
var stance = 1.58
var jump_bot = false
var hit_flash = 0.0
var home_time = 0.0
var hiding_place = Vector3.INF
var hide_time = 0.

func create(g, number, choice, outfit, spawn):
	game = g
	id = number
	etape=[0,0,0,0,0,0,1,1,7,6][id]
	team = number%2
	hero = choice
	nick = R.HEROES[choice] if id==0 else R.NAMES[id-1]
	name = nick
	# Points de retour devant la maison familiale, distincts des départs de la manche.
	protected_home = [
		Vector3(3.86,0,13.2),Vector3(-11.58,0,5.37),Vector3(9.54,0,-34.9),
		Vector3(-8.83,0,-12.97),Vector3(-6.34,0,14.4),Vector3(-14.47,0,-29.4),
		Vector3(-3.03,0,-33.5),Vector3(3.86,0,14.35),Vector3(13.71,0,24.5),
		Vector3(-13.93,0,22.58)][number]
	position = spawn+Vector3.UP*.07
	if not game.demo and id>=6:
		protected_home=[Vector3(23.,-.05,38.),Vector3(41.,-.9,38.),Vector3(82.,3.,.0),Vector3(98.,3.,.0)][id-6]
	collision_layer=2
	collision_mask=1
	floor_snap_length=0.36
	floor_max_angle=deg_to_rad(50.)
	floor_constant_speed=true
	shape.shape=CapsuleShape3D.new()
	shape.shape.radius=0.315
	shape.shape.height=stance
	shape.position.y=stance*.5
	add_child(shape)
	shadow.mesh=PlaneMesh.new()
	shadow.mesh.size=Vector2(1.18,.88)
	shadow.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm=ShaderMaterial.new()
	sm.shader=preload("res://jeu/contact.gdshader")
	shadow.material_override=sm
	shadow.position.y=.045
	add_child(shadow)
	skin=preload("res://heros/acteur.gd").new()
	add_child(skin)
	skin.setup(choice,outfit)
	if id: skin.scale=Vector3.ONE*(.943+.014*(id%9))
	for geo in skin.find_children("*","MeshInstance3D",true,false): geo.layers=2
	weapon=[0,0,1,3,2,4,0,1,2,3][id]
	chamber=R.GUNS[weapon].cap
	if id==0 and game.difficulty==R.TRES_FACILE and game.mode!=2: reserve=R.MAX_RESERVE
	think=randf_range(.15,.55)
	recovery=randf_range(1.0,2.7) if id else 0.
	immune=3.0
	anchor=position
	animate(.016)

func change_gun(next):
	if dirty>0 or climb_left>0: return
	var wanted=posmod(next,5)
	if wanted==weapon: return
	var stock=chamber+adapter
	weapon=wanted
	chamber=mini(stock,R.GUNS[weapon].cap)
	adapter=stock-chamber
	reload_time=0.
	recovery=maxf(recovery,.27)
	if id==0: Son.play("choix")

func reload_gun():
	if dirty>0 or reload_time>0.0 or chamber>=R.GUNS[weapon].cap or reserve+adapter<=0: return
	reload_time=R.GUNS[weapon].load
	if id==0: Son.play("recharge")

func fire(target:Vector3, error:float=0.):
	if dirty>0 or recovery>0 or reload_time>0 or dash>0 or climb_left>0 or suction>0: return false
	var gun=R.GUNS[weapon]
	if chamber<gun.cost:
		if chamber+reserve+adapter>=gun.cost: reload_gun()
		elif id==0 and chamber+reserve+adapter>0:
			change_gun(0)
			game.notice("Les dernières billes sont pour le Cacaboum !")
		elif id==0: game.flash_empty()
		return false
	var origin=skin.muzzle()
	var obstruction=game.trace(position+Vector3.UP*minf(1.15,stance*.74),origin,1)
	if obstruction: origin=obstruction.position+obstruction.normal*.045
	var offset=target-origin
	var direction=offset.normalized()
	var flat=Vector2(offset.x,offset.z).length()
	# Calcul balistique de l’arc bas. Au-delà de la portée, la catapulte atteint son angle maximal.
	var v2=gun.v*gun.v
	var disc=v2*v2-gun.g*(gun.g*flat*flat+2.*offset.y*v2)
	if flat>.15:
		var elev=atan2(v2-sqrt(maxf(0.,disc)),gun.g*flat)
		if disc<0: elev=minf(.78,asin(direction.y)+.4)
		direction=Vector3(offset.x,0,offset.z).normalized()*cos(elev)+Vector3.UP*sin(elev)
	var jitter=(gun.spread*(0.43 if aiming else 1.)+error)
	if id==0 and game.difficulty==R.TRES_FACILE and game.settings.help and is_instance_valid(game.gunner):
		jitter=minf(jitter,.003)
	direction=(direction+Vector3(randf_range(-jitter,jitter),randf_range(-jitter,jitter),randf_range(-jitter,jitter))).normalized()
	game.fx.launch(self,origin,direction*gun.v,weapon)
	recovery=gun.rate
	shots+=1
	shot_time=.18
	chamber-=gun.cost
	if id==0:
		game.tutorial_event("tir")
		# On peut relâcher la gâchette dès la dernière bille. Dans le tutoriel,
		# le joueur apprend toujours à demander lui-même le rechargement.
		if game.difficulty==R.TRES_FACILE and game.mode!=2 and chamber<gun.cost and chamber+reserve+adapter>=gun.cost:
			reload_gun()
	for kid in game.kids:
		if kid.id and kid!=self and position.distance_squared_to(kid.position)<400.:
			kid.heard=position+Vector3(randf_range(-3.,3.),0,randf_range(-3.,3.))
	Son.play("tir"+str(weapon),origin)
	return true

func splat():
	dirty=1.
	hide_time=0.
	washes+=1
	home_time=0.
	climb_left=0.
	dash=0.
	suction=0.
	reload_time=0.
	rival=null
	walk_goal=Vector3.INF
	route.clear()
	hit_flash=.4
	Son.play("beurk",position)
	Son.play("ploc",position)

func clean():
	position=protected_home+Vector3.UP*.08
	anchor=position
	stuck=0.
	blocked_time=0.
	desire=Vector3.ZERO
	jump_bot=false
	buffer=0.
	velocity=Vector3.ZERO
	immune=(10. if game.difficulty==R.TRES_FACILE else 5.5) if id==0 else 3.
	dirty=0.
	washing=0.
	visible=true
	collision_layer=2
	route.clear()
	walk_goal=Vector3.INF
	hide_time=0.
	remember=0.
	heard=Vector3.INF
	think=.4
	aiming=false
	yaw=0.
	pitch=0.
	look=0.
	recovery=.4
	crouch=0.
	dash=0.
	climb_left=0.

func run_step(dt):
	for key in [&"recovery",&"immune",&"shot_time",&"hit_flash",&"dash",&"landing",&"suction",&"coyote",&"buffer"]:
		if get(key)>0.: set(key,maxf(0.,get(key)-dt))
	if reload_time>0:
		reload_time=maxf(0,reload_time-dt)
		if reload_time==0.:
			var n=mini(R.GUNS[weapon].cap-chamber,reserve+adapter)
			var loose=mini(n,adapter)
			adapter-=loose
			reserve-=n-loose
			chamber+=n
			if id==0: game.tutorial_event("recharge")
	if washing>0.:
		washing-=dt
		if washing<=0: clean()
		return
	if climb_left>0:
		climb_left=maxf(0.,climb_left-dt)
		var t=1.-climb_left/climb_span
		position=climb_start.lerp(climb_end,smoothstep(.55,1.,t))
		position.y=lerpf(climb_start.y,climb_end.y,smoothstep(0.,.85,t))+.18*sin(PI*t)
		velocity=Vector3.ZERO
		action="climb"
		if climb_left==0 and id==0:
			if position.y>2.7: game.badge(3)
			elif game.town.rebond(position): Son.play("alarme",position)
		return
	if id==0 and dirty==0.:
		player_control(dt)
	elif id==0:
		desire=position.direction_to(protected_home)
		if position.distance_to(protected_home)<.7: desire=Vector3.FORWARD.rotated(Vector3.UP,yaw)
		desire.y=0.
		desire*=6.
		yaw=atan2(-desire.x,-desire.z)
	else:
		game.brains.control(self,dt)
	move_runner(dt)

func player_control(dt):
	var axes=Input.get_vector("gauche","droite","avant","arriere")
	var forward=Vector3(axes.x,0,axes.y).rotated(Vector3.UP,game.cam_yaw)
	aiming=Input.is_action_pressed("vise")
	if Input.is_action_just_pressed("arme"): change_gun(weapon+1)
	if Input.is_action_just_pressed("recharge"): reload_gun()
	if Input.is_action_just_pressed("camera"): game.first=not game.first
	if Input.is_action_just_pressed("centre"):
		game.cam_yaw=look
		game.cam_pitch=-.14
	if Input.is_action_just_pressed("saut"): buffer=.18
	if Input.is_action_pressed("baisse"):
		if crouch==0. and is_on_floor() and velocity.length()>5.5 and dash<=0.:
			dash=.57
			dash_dir=velocity.slide(Vector3.UP).normalized()
			rolling=false
			Son.play("roule")
		crouch+=dt
	else: crouch=0.
	if is_on_floor() and dash<=0. and Input.is_action_just_pressed("roulade"):
		dash=.55
		rolling=true
		dash_dir=forward.normalized() if forward.length()>.1 else Vector3.FORWARD.rotated(Vector3.UP,game.cam_yaw)
		Son.play("roule")
	var speed=7.65 if Input.is_action_pressed("sprint") else 4.9
	if aiming: speed=3.35
	if Input.is_action_pressed("marche"): speed=1.95
	if Input.is_action_just_pressed("epaule"): game.shoulder*=-1.
	if crouch>0: speed=1.92 if crouch<.85 else 1.18
	desire=forward*speed
	if desire.length()>.1:
		game.tutorial_event("marche")
		yaw=atan2(-desire.x,-desire.z)
	var firing=Input.is_action_pressed("tir")
	if aiming or firing or shot_time>0. or game.first:
		yaw=game.cam_yaw
		pitch=game.cam_pitch
	else: pitch=0.
	if Input.is_action_just_pressed("agir") or (buffer>0 and game.town.climb(position)!=null):
		var ledge=game.town.climb(position)
		if ledge!=null:
			climb(ledge)
			buffer=0.
		elif not game.fx.closest_dung(position):
			var word=game.town.interact(position)
			if not word.is_empty():
				Son.play("cloche" if word.begins_with("Ding") else "porte",position)
				game.notice(word)
	if Input.is_action_pressed("agir") and suction<=0.: game.fx.collect(self)
	if firing and recovery<=0: fire(game.aim_point())
	if aiming: game.tutorial_event("vise")
	sneaky=crouch>0 and game.town.near_bush(position) and shot_time<=0

func climb(dest):
	climb_start=position
	climb_end=dest+Vector3.UP*.05
	climb_span=maxf(.39,climb_start.distance_to(climb_end)/3.45)
	climb_left=climb_span
	look=atan2(position.x-dest.x,position.z-dest.z)
	yaw=look
	skin.rotation.y=look

func move_runner(dt):
	var on_ground=is_on_floor()
	var pre_y=velocity.y
	if on_ground: coyote=.12
	if jump_bot:
		buffer=.16
		jump_bot=false
	if buffer>0 and coyote>0 and dash<=0.:
		buffer=0.
		coyote=0.
		var dir=desire.slide(Vector3.UP).normalized()
		if dir.length()>.1 and game.trace(position+Vector3.UP*.48,position+Vector3.UP*.48+dir*.85,1):
			var top=position+dir*.93+Vector3.UP*1.82
			var edge=game.trace(top,top-Vector3.UP*1.53,1)
			if edge and edge.normal.y>.65 and not game.trace(position+Vector3.UP*1.85,top,1) and not game.trace(edge.position+Vector3.UP*.08,edge.position+Vector3.UP*1.72,1):
				climb(edge.position)
				return
		velocity.y=6.9
		if id==0:
			game.tutorial_event("saut")
			Son.play("saut")
	var height=1.58
	if crouch>0: height=.78 if crouch>.85 else 1.12
	if dash>0: height=.75
	if height>stance:
		var tall=CapsuleShape3D.new()
		tall.radius=shape.shape.radius
		tall.height=height-.045
		var check=PhysicsShapeQueryParameters3D.new()
		check.collision_mask=1
		check.shape=tall
		check.transform=Transform3D(Basis.IDENTITY,position+Vector3.UP*(height*.5+.024))
		if get_world_3d().direct_space_state.intersect_shape(check,1): height=stance
	if height!=stance:
		stance=height
		shape.shape.height=height
		shape.position.y=height*.5
	var motion=dash_dir*(6.4+dash*5.2) if dash>0. else desire
	if stance<1.3 and dash<=0: motion=motion.limit_length(1.95)
	var accel=(45. if on_ground else 18.)*dt
	velocity.x=move_toward(velocity.x,motion.x,accel)
	velocity.z=move_toward(velocity.z,motion.z,accel)
	velocity.y=maxf(velocity.y-19.*dt,-30.)
	move_and_slide()
	if not on_ground and is_on_floor() and pre_y < -3.2:
		landing=.14
		if id==0:
			Son.play("atterri")
			if game.town.has_method("rebond") and game.town.rebond(position): Son.play("alarme",position)
	var eau=game.town.riviere
	var gué=eau.mouille(position)
	if gué and is_on_floor() and not on_ground and pre_y< -2.:
		eau.pas(position,velocity,true)
		Son.play("gue",position)
		foot_clk=.19
	if (id==0 or gué) and is_on_floor() and motion.length()>.5 and dash<=0:
		foot_clk-=dt
		if foot_clk<=0.:
			foot_clk=1.55/maxf(3.,motion.length())
			if gué:
				eau.pas(position,velocity,false)
				Son.play("gue",position)
			else:
				Son.play("herbe" if game.nearest_park(position).distance_to(position)<7. or position.length()>55. else "pas",position)
	look=lerp_angle(look,yaw,1.-exp(-dt*(27. if aiming else 17.)))
	skin.rotation.y=look
	action="run" if motion.length()>.25 else "idle"
	if aiming: action="aim"
	if landing>0: action="land"
	if stance<1.3: action="crawl" if stance<.95 else "crouch"
	if not is_on_floor(): action="jump"
	if dash>0: action="roll" if rolling else "slide"
	if shot_time>0: action="fire"
	if reload_time>0: action="reload"
	if suction>0: action="vacuum"
	if dirty>0: action="panic"
	if position.y< -14 or abs(position.x)>204 or abs(position.z)>204: clean()

func animate(dt):
	if not visible: return
	anim_accum+=dt
	var distance=position.distance_squared_to(game.camera.position)
	if id and distance>420. and anim_accum<(.14 if distance>1500. else .055): return
	shadow.visible=(is_on_floor() or (id==0 and game.demo)) and climb_left<=0. and distance<520.
	skin.visible=not (id==0 and (game.first or game.tight) and game.state=="play")
	if skin.visible:
		skin.animate(anim_accum,Vector2(velocity.x,velocity.z).length(),action,pitch,float(reserve)/R.MAX_RESERVE,dirty,weapon)
	anim_accum=0.
