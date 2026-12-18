extends "res://bain/mobilier.gd"
## Mini-jeu autonome. La seconde caméra lit le même World3D et donc le même
## squelette, les mêmes taches, la même eau et la même mousse que la caméra joueur.
signal finished
signal step_changed(index: int)

const HERO := preload("res://heros/acteur.gd")
const INFO := preload("res://bain/consignes.gd")
const R := preload("res://jeu/regles.gd")
const DURATION_SCRUB := 2.58
const DURATION_RINSE := .97
const HERO_AT := Vector3(-.111,.296,1.027)
var camera: Camera3D
var mirror: SubViewport
var reflection: Camera3D
var step := 0
var dirt := 1.0
var held := false
var actor
var info
var _weapon := 0
var _time := 0.0
var _age := 0.0
var _fill := 0.0
var _boost := 0.0
var _next_water := 0.0
var _next_scrub := 0.0
var _next_bubble := 0.0
var _live := false
var _pad := false
var _agir: int = R.PAD_DEFAULT["agir"]
var _appuis := {}

func configurer_manette(manette: bool, boutons: Dictionary) -> void:
	_pad = manette
	_agir = boutons.get("agir",R.PAD_DEFAULT["agir"])

func start(hero: int, variant: int, weapon: int) -> void:
	if _live:
		return
	position = Vector3(0,450,0)
	_weapon = weapon
	furnish()
	_cameras()
	actor = HERO.new()
	add_child(actor)
	actor.position = HERO_AT
	actor.rotation.y = -.17
	actor.setup(hero,variant)
	actor.animate(0.,0.,"panic",0.,.42,dirt,_weapon)
	var layer := CanvasLayer.new()
	layer.layer = 15
	add_child(layer)
	info = INFO.new()
	info.pad = _pad
	info.boutons = "A" if _agir == JOY_BUTTON_A else "A ou "+R.pad_name(_agir)
	layer.add_child(info)
	Input.joy_connection_changed.connect(_connexion)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_live = true
	_update_view()
	_update_fx(0.)

func _cameras() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("bedcec")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d3f0ff")
	env.ambient_light_energy = .62
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.2
	env.tonemap_exposure = .94
	env.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.ssao_enabled = true
	env.ssao_radius = .19
	env.ssao_intensity = 1.3
	env.glow_enabled = true
	env.glow_intensity = .32
	camera = Camera3D.new()
	camera.near = .037
	camera.far = 12.
	camera.environment = env
	add_child(camera)
	camera.current = true
	mirror = SubViewport.new()
	mirror.name = "RefletDuLavabo"
	var render_scale := get_viewport().scaling_3d_scale
	mirror.size = Vector2i(864,540) if render_scale<.72 else (Vector2i(1280,800) if render_scale<.94 else Vector2i(1568,980))
	mirror.world_3d = get_world_3d()
	mirror.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	mirror.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA
	mirror.disable_3d = false
	mirror.gui_disable_input = true
	add_child(mirror)
	reflection = Camera3D.new()
	reflection.cull_mask = camera.cull_mask & ~MIRROR_LAYER
	reflection.near = .13
	reflection.far = 12.
	reflection.environment = env
	mirror.add_child(reflection)
	reflection.current = true
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://bain/reflet.gdshader")
	glass.set_shader_parameter("reflet",mirror.get_texture())
	glass.set_shader_parameter("dimensions",MIRROR_SIZE)
	var plane := quad(self,MIRROR_CENTER,MIRROR_SIZE,glass)
	plane.layers = MIRROR_LAYER
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _update_view() -> void:
	# La vitre est le plan z = 0. Les deux caméras restent strictement symétriques,
	# même pendant le travelling d'entrée et le petit panoramique de victoire.
	var intro := 1.-smoothstep(.0,.68,_time)
	var outro := smoothstep(.0,.58,_age) if step == 5 else 0.
	camera.position = Vector3(1.038+.153*intro,1.658+.093*intro,2.411+.18*intro+.161*outro)
	var aimed := Vector3(.041+.044*intro,1.349+.014*sin(_time*1.1)+.103*outro,.039)
	camera.look_at(to_global(aimed))
	camera.fov = 44.65+intro*3.9-outro*2.7
	var flip := Vector3(1,1,-1)
	reflection.global_position = to_global(camera.position*flip)
	reflection.look_at(to_global(aimed*flip))
	reflection.fov = camera.fov

func _input(event: InputEvent) -> void:
	if not _live:
		return
	if event is InputEventKey and event.keycode in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		if event.echo:
			return
		_commande("clavier"+str(event.keycode),event.pressed,false)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_commande("souris",event.pressed,false)
	elif event is InputEventJoypadButton and event.button_index in [JOY_BUTTON_A,_agir]:
		_commande("manette%d/%d" % [event.device,event.button_index],event.pressed,true)
	elif event is InputEventJoypadMotion and R.pad_trigger(event.axis)==_agir:
		# Deux seuils pour éviter qu'une pression analogique ne valide plusieurs étapes.
		if event.axis_value >= .60 or event.axis_value <= .22:
			_commande("manette%d/%d" % [event.device,_agir],event.axis_value >= .60,true)
	elif event is InputEventMouseMotion and held and step == 3:
		_boost = minf(1.0,_boost+event.relative.length()*.011)
	elif event is InputEventJoypadMotion and held and step == 3:
		_boost = maxf(_boost,absf(event.axis_value)*.75)

func _commande(source: String, presse: bool, manette: bool) -> void:
	get_viewport().set_input_as_handled()
	if presse:
		_pad = manette
		if _appuis.has(source): return
		_appuis[source] = true
		if not held:
			held = true
			advance()
	elif _appuis.erase(source):
		held = not _appuis.is_empty()

func _connexion(id: int, connectee: bool) -> void:
	if connectee: return
	for source in _appuis.keys():
		if source.begins_with("manette%d/" % id): _appuis.erase(source)
	held = not _appuis.is_empty()
	if Input.get_connected_joypads().is_empty(): _pad = false

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_appuis.clear()
		held = false

func advance() -> void:
	if not _live or _age < .18:
		return
	match step:
		0:
			Son.play("robinet")
			water.visible = true
			_go(1)
		1:
			Son.play("eponge")
			_go(2)
		2:
			Son.play("savon")
			_go(3)
		5:
			if _age > .5:
				_done()

func _go(next_step: int) -> void:
	_age = 0.
	_fill = 0.
	step = next_step
	step_changed.emit(step)

func _done() -> void:
	if not _live:
		return
	_live = false
	mirror.render_target_update_mode = SubViewport.UPDATE_DISABLED
	finished.emit()

func _process(dt: float) -> void:
	if not _live:
		return
	_time += dt
	_age += dt
	if step == 3 and held:
		_fill = minf(1.,_fill+dt*(1.+_boost*.63)/DURATION_SCRUB)
		dirt = lerpf(1.,.115,_fill)
		if _time >= _next_scrub:
			Son.play("frotte")
			_next_scrub = _time+.319
		if _fill >= 1.:
			_go(4)
			Son.play("rince")
	elif step == 4 and held:
		_fill = minf(1.,_fill+dt/DURATION_RINSE)
		dirt = lerpf(.115,0.,_fill)
		if _fill >= 1.:
			_go(5)
			water.visible = false
			Son.play("point")
			Son.play("rire")
	elif step == 5 and _age >= 2.04:
		_done()
		return
	if step in [1,2,3,4] and _time >= _next_water:
		Son.play("eau")
		_next_water = _time+1.57
	if step in [2,3,4] and _time >= _next_bubble:
		Son.play("bulle")
		_next_bubble = _time+decor_rng.randf_range(.33,.86)
	_boost = move_toward(_boost,0.,dt*1.58)
	var action := "panic" if _time < .87 else "idle"
	if step == 5:
		action = "win"
	elif step in [3,4] and held:
		action = "wash"
	actor.animate(dt,0.,action,-.06,.42,dirt,_weapon)
	actor.jouets.visible = false
	_update_view()
	_update_fx(dt)
	info.age = _time
	info.arrival = _age
	info.step = step
	info.fraction = _fill
	info.pad = _pad
	var target: Vector3 = [handle.position+Vector3(.023,.132,0),sponge.position,soap.position,SPOUT,SPOUT,HERO_AT][step]
	info.point = camera.unproject_position(to_global(target))
	info.queue_redraw()

func _update_fx(dt: float) -> void:
	handle.rotation.x = lerp_angle(handle.rotation.x,1.17 if water.visible else 0.,1.-exp(-dt*13.))
	duck.rotation.x = .024*sin(_time*3.7)
	duck.rotation.y = -.31+.086*sin(_time*2.7)
	if water.visible:
		stream.scale.x = 1.+.103*sin(_time*29.)
		stream.rotation.y = _time*2.8
		pool.scale.x = .268+.019*sin(_time*6.8)+.051*smoothstep(0.,2.,_time)
		pool.scale.z = pool.scale.x*.573
		for i in tap_drops.size():
			var u := fposmod(_time*2.85+.053*i,1.)
			var phi := i*2.39
			var h := .038+.061*float(i%7)/6.
			tap_drops[i].position = Vector3(SPOUT.x+cos(phi)*u*.124,.927+4.*h*u*(1.-u),SPOUT.z+sin(phi)*u*.114)
	# Le pivot de l'éponge suit la main et le même squelette que le miroir.
	var goal := SPONGE_REST
	var tilt := 0.
	if step == 2:
		goal = SOAP_REST+Vector3(-.10,.131+.023*sin(_time*8.),.091)
		tilt = -.47
	elif step == 3 and held:
		var hand: Transform3D = actor.rig.get_bone_global_pose(actor.os.MainD)
		goal = to_local(actor.rig.to_global(hand.origin+hand.basis*Vector3(0,-.076,-.023)))
		tilt = -.9+.42*sin(_time*13.)
	elif step in [3,4]:
		goal = SPOUT+Vector3(.0,-.086+.023*sin(_time*9.),.05)
		tilt = -.52
	sponge.position = sponge.position.lerp(goal,1.-exp(-dt*17.))
	sponge.rotation.x = lerp_angle(sponge.rotation.x,tilt,1.-exp(-dt*19.))
	soap.position = SOAP_REST + Vector3.UP*(.108*sin(PI*clampf(_age*3.,0.,1.)) if step == 3 else 0.)
	_rinse()
	var froth := 0.
	if step == 3:
		froth = smoothstep(0.,.32,_age)*(.36+.64*_fill)
	elif step == 4:
		froth = 1.-_fill
	for i in foam.size():
		var coverage := clampf((froth-float(i%8)*.076)*4.,0.,1.)
		var b := foam[i]
		b.visible = coverage > .01
		if not b.visible:
			continue
		var phi := i*2.39
		var rad := .021+.02*absf(sin(i*1.7))
		var spot := Vector3(cos(phi)*.186,1.46-.49*float(i%11)/10.,-.236-.041*sin(i*.36))
		if i<8:
			spot = Vector3(cos(phi)*.193,1.421+sin(phi)*.125,-.223)
		b.position = HERO_AT+spot+Vector3.UP*.021*sin(_time*7.+i)
		b.scale = Vector3.ONE*rad*coverage
	for i in bubbles.size():
		var b := bubbles[i]
		b.visible = step >= 2
		if not b.visible:
			continue
		var phi := i*2.39
		var u := fposmod(_time*(.286+.021*(i%3))+.076*i,1.)
		var radius := (.012+.032*absf(sin(phi*.37)))*(.61+.8*froth)*maxf(.04,sin(PI*u))
		if step == 5:
			radius *= maxf(.001,1.-_age*.93)
		b.scale = Vector3.ONE*maxf(radius,.0003)
		b.position = Vector3(.021+cos(phi)*(.41+.4*u)+.061*sin(_time*2.+phi),.957+u*1.22,.357+.248*sin(phi)+.23*u)

func _rinse() -> void:
	# La mousse se dissipe, les miettes du costume tourbillonnent vers la bonde.
	var wetness := .0
	if step == 3:
		wetness = .38*_fill
	elif step == 4:
		wetness = .38+.62*_fill
	elif step == 5:
		wetness = 1.-.52*smoothstep(.22,2.1,_age)
	actor.tissu.set_shader_parameter("humidite",wetness)
	for i in crumbs.size():
		var speck := crumbs[i]
		var phase := fposmod(_time*.91+i*.113,1.)
		var appeared := step==3 and _fill>float(i)/18.
		speck.visible = appeared or step==4
		if not speck.visible:
			continue
		var distance := .26*(1.-phase)
		var size := (.008+.011*absf(sin(i*1.9)))*maxf(.03,sin(phase*PI))
		if step == 4:
			distance *= 1.-_fill
			size *= maxf(.001,1.-_fill)
		var angle := phase*6.4 + i*2.39
		speck.position = Vector3(cos(angle)*distance,.931,.337+sin(angle)*distance*.6)
		speck.scale = Vector3(size,.45*size,.74*size)
	for i in rinse_drops.size():
		var drop := rinse_drops[i]
		drop.visible = step==4 and held or step==5 and _age < .37
		if not drop.visible:
			continue
		# Une gerbe décrit un arc du lavabo vers le visage, les gouttes
		# retombent ensuite le long du costume pendant la célébration.
		var a := i*2.39
		var phase := fposmod(_time*2.06 + i*.073,1.)
		var center := HERO_AT+Vector3(.009+.221*cos(a),1.389+.134*sin(a),-.262)
		var pos := SPOUT+Vector3(.04*sin(i),-.13,.063)
		var sz := .006+.005*absf(cos(i*3.23))
		if step==5:
			drop.position = center+Vector3(.39*cos(a),.28*sin(a)-4.*_age,.27*sin(a)) * _age
			sz *= maxf(.001,1.-_age/.37)
		else:
			drop.position = pos.lerp(center,phase)+Vector3.UP*(.33*4.*phase*(1.-phase))
			drop.rotation.x = .27+phase*1.92
		drop.scale = Vector3(sz,sz*1.85,sz)
