extends Node3D
const R=preload("res://jeu/regles.gd")
const Runner=preload("res://jeu/coureur.gd")
const Menu=preload("res://interface/menu.gd")
const Status=preload("res://interface/tableau.gd")
var settings={}
var world=Node3D.new()
var town=preload("res://monde/village.gd").new()
var lighting=preload("res://jeu/lumiere.gd").new()
var birds=preload("res://vie/animation.gd").new()
var foot=preload("res://vie/foot.gd").new()
var brains=preload("res://jeu/ruses.gd").new()
var fx=preload("res://jeu/eclaboussures.gd").new()
var camera=Camera3D.new()
var bras_camera=preload("res://jeu/camera_souple.gd").new()
var assistance=preload("res://jeu/assistance.gd").new()
var vue=preload("res://heros/vue.gd").new()
var ui=CanvasLayer.new()
var menu=Menu.new()
var hud=Status.new()
var kids=[]
var player
var state="menu"
var mode=0
var difficulty=0
var elapsed=0.
var pan=0.
var cam_yaw=0.
var cam_pitch=-.155
var first=false
var tight=false
var shoulder=1.
var focus=Vector3.ZERO
var gunner
var bath
var crisis=0.
var winner=""
var won=false
var flags=[]
var control=[0.,0.,0.]
var owners=[-1,-1,-1]
var scores=[0.,0.]
var next_ambience=0.
var last_empty=-10.
var announce=""
var announce_clock=0.
var visit=0
var tutorial=-1
var flash=0.
var live=true
var inspect_mode=false
var demo=false
var pad=false
var manette_active=-1
var stick_camera=Vector2.ZERO
var match_over=false
var spectator=false
var combat_time=0.
var last_type=""

func _ready():
	TranslationServer.set_locale("fr")
	var args=OS.get_cmdline_user_args()
	inspect_mode=args.has("--endurance") or args.has("--controle-export") or args.has("--test") or args.has("--photo") or args.has("--mesure") or args.has("--film")
	if inspect_mode: seed(22717)
	settings=R.DEFAULT.duplicate(true) if inspect_mode else R.read_profile()
	R.controls(settings.pad_bindings)
	var appareils=Input.get_connected_joypads()
	if not appareils.is_empty():
		manette_active=appareils[0]
		pad=true
	Input.joy_connection_changed.connect(connexion_manette)
	add_child(lighting)
	add_child(world)
	world.add_child(town)
	world.add_child(brains)
	brains.prepare(self)
	world.add_child(fx)
	world.add_child(birds)
	birds.setup(self)
	world.add_child(foot)
	foot.setup(self)
	add_child(camera)
	camera.add_child(vue)
	vue.visible=false
	camera.near=.06
	camera.far=545.
	camera.current=true
	add_child(ui)
	ui.add_child(menu)
	ui.add_child(hud)
	menu.game=self
	hud.game=self
	apply_options()
	title()
	for nom in ["hameau","interieurs","sentiers","adversaires","balade","photos15","manette"]:
		if args.has("--"+nom) and ResourceLoader.exists("res://essais/"+nom+".gd"):
			var visite=load("res://essais/"+nom+".gd").new()
			add_child(visite)
			visite.begin(self)
			return
	if args.has("--controle-export"):
		controle_export.call_deferred()
	elif args.has("--endurance") and ResourceLoader.exists("res://essais/endurance.gd"):
		var run=load("res://essais/endurance.gd").new()
		add_child(run)
		run.begin(self)
	elif inspect_mode and ResourceLoader.exists("res://essais/recette.gd"):
		var check=load("res://essais/recette.gd").new()
		add_child(check)
		check.begin(self,args)

func apply_options():
	lighting.configure(settings)
	Son.volumes(settings.music,settings.sounds,settings.voice)
	if not inspect_mode and DisplayServer.get_name()!="headless":
		var full=DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN
		if full!=settings.fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if settings.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func save():
	if not inspect_mode and R.save_profile(settings)!=OK: push_warning("Sauvegarde du profil impossible.")

func pad_text(action):
	return R.pad_name(settings.pad_bindings[action])

func connexion_manette(id,branchee):
	if branchee:
		if manette_active<0:
			manette_active=id
			pad=true
	elif id==manette_active:
		stick_camera=Vector2.ZERO
		menu.reglages_pad.relacher()
		var autres=Input.get_connected_joypads()
		manette_active=-1 if autres.is_empty() else autres[0]
		pad=manette_active>=0
		if state=="play": pause()
		if menu.panel=="affectation": menu.back()
	if menu.panel=="manette": menu.etat_manette()

func spawn_children(number):
	for k in kids:
		world.remove_child(k)
		k.queue_free()
	kids.clear()
	for i in number:
		var k=Runner.new()
		world.add_child(k)
		k.create(self,i,settings.hero if not i else (i+settings.hero)%6,settings.variant if not i else i/3,brains.depart(i,town.homes[i]))
		kids.append(k)
	player=kids[0]
	fx.visible=true
	fx.reset(self)
	for flag in flags: flag.queue_free()
	flags.clear()
	if mode==1:
		for i in 3: build_flag(i)

func title():
	assistance.reset()
	gunner=null
	town.retablir()
	state="menu"
	first=false
	demo=true
	spectator=false
	visit=0
	tutorial=-1
	match_over=false
	mode=0
	difficulty=1
	elapsed=0.
	pan=0.
	world.visible=true
	world.process_mode=Node.PROCESS_MODE_INHERIT
	spawn_children(10)
	# Une trace de la bataille précédente sur les pavés du menu prépare l'atlas
	# des projections pendant le tout premier rendu. Le départ remet la place au propre.
	fx.spray(Vector3(-.6,.02,3.8),Vector3.UP,.27)
	player.immune=INF
	camera.current=true
	menu_camera()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	hud.hide()
	menu.show_panel("accueil")
	Son.music("menu")

func start(tuto=false):
	assistance.reset()
	gunner=null
	settings.intro=false
	save()
	demo=false
	spectator=false
	visit=0
	state="play"
	match_over=false
	elapsed=0.
	combat_time=0.
	tutorial=0 if tuto else -1
	mode=2 if tuto else settings.mode
	difficulty=settings.difficulty
	scores=[0.,0.]
	owners=[-1,-1,-1]
	control=[0.,0.,0.]
	flash=0.
	announce_clock=0.
	last_empty=-10.
	winner=""
	first=false
	cam_yaw=0.
	cam_pitch=-.145
	world.process_mode=Node.PROCESS_MODE_INHERIT
	spawn_children(1 if mode==2 else 10)
	player.immune=12. if difficulty==R.TRES_FACILE else (7. if difficulty==0 else 4.)
	menu.clear()
	hud.show()
	camera.current=true
	camera.fov=61.
	center_camera()
	if not inspect_mode: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	Son.music("balade")
	last_type="balade"
	notice(R.OBJECTIVES[mode])
	next_ambience=1.

func center_camera():
	focus=player.position+Vector3.UP*1.35
	follow(1.)

func pause():
	state="pause"
	world.process_mode=Node.PROCESS_MODE_DISABLED
	hud.hide()
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	menu.show_panel("pause")

func resume():
	state="play"
	world.process_mode=Node.PROCESS_MODE_INHERIT
	if not inspect_mode: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	menu.clear()
	hud.show()

func rescue():
	player.clean()
	player.position=town.homes[0]+Vector3.UP*.08
	center_camera()
	resume()
	notice("Retour sur la place !")

func badge(i):
	if demo or i in settings.badges: return
	settings.badges.append(i)
	save()
	Son.play("point")
	notice("Médaille !  "+R.BADGES[i])

func tutorial_event(key):
	if tutorial<0: return
	if ["marche","saut","vise","tir","recharge","aspire"][tutorial]!=key: return
	tutorial+=1
	Son.play("point")
	if tutorial>=6:
		tutorial=-1
		notice("Bravo ! Tu peux lancer une bataille depuis le menu.")

func notice(word):
	announce=word
	announce_clock=2.7

func flash_empty():
	if last_empty+1.4<elapsed:
		last_empty=elapsed
		notice("Sac vide ! Suis la patte jusqu’au parc.")
		Son.play("clic")

func enemy(a,b):
	return a!=b and (mode!=1 or a.team!=b.team)

func trace(a:Vector3,b:Vector3,mask=1,excluded=[]):
	if a.is_equal_approx(b): return {}
	var query=PhysicsRayQueryParameters3D.create(a,b,mask,excluded)
	return get_world_3d().direct_space_state.intersect_ray(query)

func nearest_park(pos):
	var best=town.parks[0]
	for p in town.parks:
		if p.distance_squared_to(pos)<best.distance_squared_to(pos): best=p
	return best

func aim_point():
	gunner=null
	if settings.help and difficulty==R.TRES_FACILE:
		var point=assistance.cible(self)
		if point!=null: return point
	var a=camera.global_position
	var ray=-camera.global_basis.z
	var gun=R.GUNS[player.weapon]
	var reach=gun.range+camera.position.distance_to(player.position)
	var dest=a+ray*minf(24. if player.weapon==4 else reach,reach)
	var hit=trace(a,dest,3,[player.get_rid()])
	if hit: dest=hit.position
	if settings.help and difficulty!=R.TRES_FACILE:
		var best=.987 if difficulty==0 else .996
		for k in kids:
			if not enemy(k,player) or k.dirty>0 or k.immune>0 or not k.visible: continue
			var mid=k.position+Vector3.UP*k.stance*.62
			var dot=ray.dot(a.direction_to(mid))
			if dot>best and a.distance_to(mid)<reach and not trace(a,mid,1):
				best=dot
				gunner=k
				dest=mid
		if gunner: dest+=gunner.velocity*minf(.42,player.position.distance_to(dest)/gun.v)*.74
	return dest

func mark(a,b):
	if not enemy(a,b) or b.dirty or b.immune>0. or match_over: return
	b.splat()
	a.score+=1
	if demo: return
	if a==player:
		settings.total+=1
		save()
		flash=.29
		Son.play("rire")
		notice("Et plouf !  "+b.nick+" file au lavabo.")
		badge(0)
		if a.position.distance_to(b.position)>18.: badge(6)
		combat_time=7.
	if b==player:
		crisis=1.48
		state="panic"
		first=false
		notice(Son.derniere_phrase)
	if mode==0 and a.score>=10: result(a.nick,a==player)

func wash():
	assistance.reset()
	gunner=null
	lighting.visible=false
	state="bath"
	hud.hide()
	world.visible=false
	world.process_mode=Node.PROCESS_MODE_DISABLED
	bath=load("res://bain/salle.gd").new()
	add_child(bath)
	bath.finished.connect(back_from_bath)
	bath.configurer_manette(pad,settings.pad_bindings)
	bath.start(settings.hero,settings.variant,player.weapon)

func back_from_bath():
	lighting.visible=true
	bath.queue_free()
	bath=null
	world.visible=true
	camera.current=true
	player.clean()
	player.animate(.04)
	cam_yaw=0.
	cam_pitch=-.14
	center_camera()
	resume()
	notice("Tout propre !  %d secondes de bouclier."%int(player.immune))
	badge(2)

func build_flag(i):
	var base=Node3D.new()
	base.position=town.zones[i]
	world.add_child(base)
	var tint=StandardMaterial3D.new()
	tint.albedo_color=Color("f6dc76")
	tint.emission_enabled=true
	tint.emission_energy_multiplier=.45
	var ring=MeshInstance3D.new()
	ring.mesh=TorusMesh.new()
	ring.mesh.inner_radius=3.85
	ring.mesh.outer_radius=4.03
	ring.position.y=.095
	ring.material_override=tint
	base.add_child(ring)
	var banner=Label3D.new()
	banner.text=["A","B","C"][i]
	banner.position.y=3.
	banner.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	banner.font=preload("res://interface/Montserrat-BlackItalic.otf")
	banner.font_size=160
	banner.pixel_size=.007
	banner.outline_size=44
	banner.outline_modulate=Color("101d38")
	base.add_child(banner)
	flags.append(base)

func conquest(dt):
	for i in 3:
		var presence=[0,0]
		for k in kids:
			if not k.dirty and k.position.distance_to(town.zones[i])<4.: presence[k.team]+=1
		var change=clampi(presence[0]-presence[1],-2,2)
		control[i]=clampf(control[i]+dt*.31*change,-1.,1.)
		var side=owners[i]
		if control[i]>=1.: side=0
		elif control[i]<=-1.: side=1
		elif (control[i]<=0 and side==0) or (control[i]>=0 and side==1): side=-1
		if owners[i]!=side:
			owners[i]=side
			var color=[Color("19caff"),Color("ff493d"),Color("f6dc76")][side]
			flags[i].get_child(0).material_override.albedo_color=color
			flags[i].get_child(0).material_override.emission=color
			flags[i].get_child(1).modulate=color
			if side!=-1:
				notice("Point %s pour les %s !" % [["A","B","C"][i],["Bleus","Rouges"][side]])
				Son.play("point")
		if side!=-1:
			scores[side]+=dt*.88
			if scores[side]>=100.:
				result(["Les Bleus","Les Rouges"][side],side==0)
				return

func result(nick,success):
	town.retablir()
	if match_over: return
	# La caméra revient devant la fontaine, même si la bataille s'est finie ailleurs.
	for k in kids:
		if k!=player: k.visible=false
	fx.visible=false
	for f in flags: f.visible=false
	match_over=true
	state="result"
	winner=nick
	won=success
	if won:
		settings.wins+=1
		badge(4)
		save()
	first=false
	hud.hide()
	player.position=Vector3(1.95,.024,6.65)
	player.skin.rotation.y=PI+.16
	player.visible=true
	camera.position=player.position+Vector3(.4,1.23,3.55)
	camera.fov=44.
	camera.look_at(player.position+Vector3(-1.,1.,0.))
	player.action="win" if won else "panic"
	player.velocity=Vector3.ZERO
	Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
	Son.music("victoire" if won else "défaite")
	menu.show_panel("resultat")

func _input(e):
	var joy=e is InputEventJoypadButton or e is InputEventJoypadMotion
	if joy:
		# Ne pas laisser la dérive au repos voler les consignes clavier.
		if (e is InputEventJoypadButton and e.pressed) or (e is InputEventJoypadMotion and absf(e.axis_value)>.22):
			pad=true
			if manette_active!=e.device: stick_camera=Vector2.ZERO
			manette_active=e.device
		if e is InputEventJoypadMotion and e.device==manette_active:
			if e.axis==JOY_AXIS_RIGHT_X: stick_camera.x=e.axis_value
			if e.axis==JOY_AXIS_RIGHT_Y: stick_camera.y=e.axis_value
	elif e is InputEventKey or e is InputEventMouseButton:
		pad=false
	if state=="bath": return
	if menu.visible and menu.entree_manette(e):
		get_viewport().set_input_as_handled()
		return
	if (state=="play" and e.is_action_pressed("pause")) or (not joy and state!="play" and (e.is_action_pressed("ui_cancel") or e.is_action_pressed("pause"))):
		get_viewport().set_input_as_handled()
		if state=="play": pause()
		elif state=="pause" or state=="menu" or state=="result": menu.back()
		return
	if state!="play": return
	if e is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		var factor=.00235*settings.sensitivity*(.62 if player.aiming else 1.)
		cam_yaw-=e.screen_relative.x*factor
		cam_pitch=clampf(cam_pitch-e.screen_relative.y*factor,-1.25,1.08)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: player.change_gun(player.weapon-1)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: player.change_gun(player.weapon+1)
	if e is InputEventKey and e.pressed and not e.echo:
		if e.physical_keycode>=KEY_1 and e.physical_keycode<=KEY_5: player.change_gun(e.physical_keycode-KEY_1)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and not inspect_mode:
		stick_camera=Vector2.ZERO
		menu.reglages_pad.relacher()
		if state=="play": pause()

func _physics_process(dt):
	if not live or state not in ["play","panic","menu"]: return
	elapsed+=dt
	announce_clock=maxf(0.,announce_clock-dt)
	flash=maxf(0.,flash-dt)
	if not demo:
		# La vitesse repart de zéro à la sortie de la zone morte, même sur une
		# manette reconnectée dont l'identifiant n'est plus 0.
		var force=clampf((stick_camera.length()-.19)/.81,0.,1.)
		var axis=stick_camera.normalized()*pow(force,1.4)
		var vitesse=settings.sensitivity*(.72 if difficulty==R.TRES_FACILE else 1.)
		if player.aiming: vitesse*=.62
		cam_yaw-=axis.x*dt*2.85*vitesse
		cam_pitch=clampf(cam_pitch-axis.y*dt*2.*vitesse,-1.25,1.08)
		if state=="play" and difficulty==R.TRES_FACILE:
			assistance.guider(self,dt,axis)
		if state=="panic":
			crisis-=dt
			if crisis<=0.:
				wash()
				return
		next_ambience-=dt
		if next_ambience<=0.:
			next_ambience=randf_range(2.,4.)
			var park=nearest_park(player.position)
			if park.distance_to(player.position)<22.: Son.play("chien",park)
			if player.position.length()<20.:
				Son.play("eau",Vector3(-3,1,-2))
				Son.play("bavardage",Vector3(9,1,-1))
		for i in 3:
			if player.position.distance_to(town.parks[i])<6.:
				visit=visit|(1<<i)
				if visit==7: badge(5)
		if Vector2(player.position.x+38.,player.position.z+84.).length()<9.: badge(7)
		combat_time-=dt
		if player.shot_time>0. and mode!=2: combat_time=7.
		var type="bataille" if combat_time>0. else "balade"
		if type!=last_type:
			last_type=type
			Son.music(type)
	for k in kids:
		if demo and k==player: continue
		k.run_step(dt)
	fx.tick(dt)
	for k in kids: k.animate(dt)
	if mode==1 and not match_over: conquest(dt)

func _process(dt):
	if not live: return
	if state=="menu":
		pan+=dt
		menu_camera()
	elif state in ["play","panic"] and not spectator: follow(dt)
	vue.visible=(first or tight) and state=="play"
	if vue.visible: vue.update_view(dt,player)
	if state=="result": player.animate(dt)
	if hud.visible: hud.queue_redraw()

func follow(dt):
	bras_camera.suivre(self,dt)

func menu_camera():
	# La caméra reste devant le héros pendant les choix. Elle survole ensuite les toits.
	var showcase=menu.panel in ["heros","costumes"]
	var t=pan*.23
	var fly=0. if showcase else smoothstep(.18,.95,-cos(pan*.27))
	var hero_at=Vector3(1.95,.024,6.65)
	var a=.16+sin(t)*.23
	var aim=Vector3(sin(a),0,cos(a))
	var close=hero_at+aim*(2.85 if showcase else 3.38)+Vector3.UP*(1.12 if showcase else 1.27)
	var far=Vector3(sin(t)*8.5,12.2,9.3+cos(t)*3.)
	camera.position=close.lerp(far,fly)
	camera.fov=lerpf(46. if showcase else 51.,61.,fly)
	var point=hero_at+Vector3.UP*(.88 if showcase else .99)-Vector3(cos(a),0,-sin(a))*(.96 if showcase else .88)
	camera.look_at(point.lerp(Vector3(-2,1.6,-7.3),fly))
	if is_instance_valid(player):
		player.position=hero_at
		player.look=PI+a+.14*sin(t*.71)
		player.skin.rotation.y=player.look
		player.action="win" if showcase and fmod(pan,5.)<1.6 else "idle"

func controle_export():
	# Séquence autonome, aucun accès au profil de l’enfant.
	await get_tree().create_timer(.65).timeout
	if not town.paths or not player.skin.rig or not menu.visible:
		get_tree().quit(2)
		return
	menu.show_panel("manette")
	if menu.buttons.size()!=R.PAD_DEFAULT.size()+2 or not R.pad_bind(settings,"tir",JOY_BUTTON_X):
		get_tree().quit(5)
		return
	start()
	await get_tree().create_timer(.45).timeout
	if difficulty!=R.TRES_FACILE or not settings.help or player.reserve!=R.MAX_RESERVE:
		get_tree().quit(6)
		return
	cam_pitch=-.55
	center_camera()
	var bouton=InputEventJoypadButton.new()
	bouton.button_index=JOY_BUTTON_X
	bouton.pressed=true
	Input.parse_input_event(bouton)
	await get_tree().create_timer(.12).timeout
	var relache=bouton.duplicate()
	relache.pressed=false
	Input.parse_input_event(relache)
	await get_tree().create_timer(.85).timeout
	if player.shots!=1 or fx.stains.is_empty():
		get_tree().quit(3)
		return
	wash()
	await get_tree().create_timer(.87).timeout
	if not bath or not bath.mirror or bath.actor.rig.get_bone_count()<28:
		get_tree().quit(4)
		return
	back_from_bath()
	print("AUTONOME OK · Très facile, manette simulée, tir réaffecté à X, lavabo et retour au jeu")
	live=false
	Son.set_process(false)
	Son.silence()
	await get_tree().create_timer(.3).timeout
	get_tree().quit()
