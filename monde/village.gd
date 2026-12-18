extends Node3D
## Décors de Montcrottin. Positions mondiales en mètres. Les lots immobiles
## sont préparés hors ligne pour ne pas construire des milliers de nœuds.

var parks := [Vector3(-27,0,9),Vector3(24,0,-28),Vector3(32,0,28)]
var homes := [Vector3(2,0,9),Vector3(-11,0,6),Vector3(11,0,-4),Vector3(-6,0,-10),Vector3(6,0,-10),Vector3(-11,0,-4),Vector3(11,0,6),Vector3(-6,0,11),Vector3(7,0,11),Vector3(0,0,-9)]
var zones := [Vector3(0,0,2),Vector3(-31,0,-20),Vector3(27,0,11)]
var paths: Array = []
var _bushes: Array = []
var _ladders: Array = []
# Gouttières en zinc de la boulangerie, de la mairie et de la maison du joueur.
const PIPES = [
	[Vector3(-12.63,0,-23.68),Vector3(-12.22,7.02,-21.95)],
	[Vector3(-4.73,0,-13.31),Vector3(-5.43,6.99,-14.97)],
	[Vector3(13.91,0,-13.93),Vector3(13.19,7.36,-15.58)],
	[Vector3(-.54,0,14.54),Vector3(.21,7.18,16.22)]]

var _actions: Array = []
var _dynamic := {}
var _dancers: Array = []
var _cars: Array = []
var _buddies: Array = []
var _time := 0.0
var _material: ShaderMaterial
var _lointain: ShaderMaterial
var _lots: Array[MeshInstance3D]=[]
var _emprises: Array[AABB]=[]
var _dernier_tri:=Vector3(0,-800,0)
var _font: Font
var _rng := RandomNumberGenerator.new()
var _boxes := {}
var _field: StaticBody3D
var _camera: Vector3
var _panneaux:Array[Label3D]=[]
var riviere=preload("res://monde/riviere.gd").new()

func degager(oeil: Vector3, cible: Vector3, visee: Vector3, retard: Vector3, ancien: Vector3) -> void:
	_material.set_shader_parameter("oeil",oeil)
	_material.set_shader_parameter("heros",cible)
	_material.set_shader_parameter("visee",visee)
	_material.set_shader_parameter("oeil_precedent",retard)
	_material.set_shader_parameter("visee_precedente",ancien)
	for plaque in _panneaux:
		var distance:=oeil.distance_to(plaque.position)
		var transparence:=1.-smoothstep(2.35,3.54,distance)
		if absf(plaque.transparency-transparence)>.002: plaque.transparency=transparence

func retablir() -> void:
	_material.set_shader_parameter("oeil",Vector3(0,-800,0))
	for plaque in _panneaux: plaque.transparency=0.

func _ready() -> void:
	if ResourceLoader.exists("res://interface/Montserrat-ExtraBold.otf"): _font = load("res://interface/Montserrat-ExtraBold.otf")
	_rng.seed = 1893
	_field = StaticBody3D.new()
	_field.name = "SolEtFaçades"
	add_child(_field)
	_material = ShaderMaterial.new()
	_material.shader = preload("res://monde/matieres.gdshader")
	var data := load("res://monde/lotissement.res")
	var meta: Dictionary = data.get_meta("plan")
	_material.set_shader_parameter("grain",data.get_meta("grain"))
	_material.set_shader_parameter("paves",data.get_meta("paves"))
	_lointain=ShaderMaterial.new()
	_lointain.shader=preload("res://monde/lointain.gdshader")
	_lointain.set_shader_parameter("grain",data.get_meta("grain"))
	_lointain.set_shader_parameter("paves",data.get_meta("paves"))
	add_child(riviere)
	riviere.initialiser(data.get_meta("grain"))
	for key in data.get_meta_list():
		if key.begins_with("modele"):
			_dynamic[key.trim_prefix("modele_")] = data.get_meta(key)
		if key.begins_with("lot"):
			var lot := _mesh(self,data.get_meta(key))
			if key.begins_with("lot_e_riviere"):
				lot.material_override=riviere.eau
				lot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				continue
			# Passé 9 m, aucun fragment ne peut se trouver entre la caméra et le
			# héros. Sans discard le GPU peut écarter les surfaces masquées tôt.
			_lots.append(lot)
			_emprises.append(lot.get_aabb().grow(12.))
			if key.begins_with("lot_d"):
				lot.visibility_range_end = 48.0
				lot.visibility_range_end_margin = 3.0
			elif key.begins_with("lot_m"):
				lot.visibility_range_end = 101.0
				lot.visibility_range_end_margin = 8.0
			elif key.begins_with("lot_f"):
				lot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for record in meta.boxes:
		_box(_field,_vec(record[0]),_vec(record[1]),_vec(record[2]))
	var surface := CollisionShape3D.new()
	surface.shape = data.get_meta("sol")
	_field.add_child(surface)
	for p in meta.bushes:
		_bushes.append(_vec(p))
	for l in meta.ladders:
		_ladders.append([_vec(l[0]),_vec(l[1])])
	for p in meta.paths:
		paths.append(_vec(p))
	for s in meta.signs:
		_sign(s)
	for a in meta.actions:
		_action(a)
	for a in meta.motion:
		_motion(a)
	for l in meta.lights:
		var light := OmniLight3D.new()
		light.position = _vec(l[0])
		light.light_color = Color(l[1])
		light.light_energy = l[2]
		light.omni_range = 4.77
		light.omni_attenuation = 0.77
		light.distance_fade_enabled = true
		light.distance_fade_begin = 9.0
		light.distance_fade_length = 4.0
		add_child(light)
	for v in meta.cars:
		var auto := _mesh(self,_dynamic[v[2]])
		auto.position = _vec(v[0])
		auto.rotation.y = v[1]
		auto.visibility_range_end = 107.0
		_cars.append(auto)
	for i in parks.size():
		if _dynamic.has("chien0"):
			_dog(i,0)
			_dog(i,1)

func _vec(p: Array) -> Vector3:
	return Vector3(p[0],p[1],p[2])

func _mesh(parent: Node3D,asset: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = asset
	node.material_override = _material
	parent.add_child(node)
	return node

func _box(body: PhysicsBody3D, at: Vector3, size: Vector3, rot: Vector3) -> void:
	var node := CollisionShape3D.new()
	if not _boxes.has(size):
		var shape := BoxShape3D.new()
		shape.size = size
		_boxes[size] = shape
	node.shape = _boxes[size]
	node.position = at
	node.rotation = rot
	body.add_child(node)

func _sign(s: Array) -> void:
	var label := Label3D.new()
	label.position = _vec(s[0])
	label.rotation.y = s[1]
	label.text = s[2]
	if "↑" in label.text or "↓" in label.text or "→" in label.text or "←" in label.text:
		_panneaux.append(label)
	label.font_size = 76
	if _font:
		label.font = _font
	label.pixel_size = s[3] / 76.0
	label.outline_size = 0
	label.modulate = Color(s[4])
	label.double_sided = false
	label.visibility_range_end = 48
	label.visibility_range_end_margin = 4
	add_child(label)

func _action(a: Array) -> void:
	var at := _vec(a[0])
	var n := StaticBody3D.new()
	n.position = at
	n.rotation.y = a[1]
	add_child(n)
	if not a[2].is_empty():
		_mesh(n,_dynamic[a[2]])
	if a[3] == "banc":
		for side in [-1,1]:
			var pigeon := _mesh(n,_dynamic["pigeon"])
			pigeon.position = Vector3(.56*side,.356,-.34)
			pigeon.rotation.y = side*.37
			pigeon.visibility_range_end = 42.0
	elif a[3] == "fenetre":
		_box(n,Vector3(.56,0,0),Vector3(1.12,1.34,.14),Vector3.ZERO)
	elif a[3] == "porte":
		# La navigation, préparée à l'entrée de la scène, conserve le passage.
		# Le battant physique est actif dès la première étape de simulation.
		n.collision_layer = 0
		n.set_deferred("collision_layer",1)
		_box(n,Vector3(0.65,1.15,0),Vector3(1.3,2.3,0.12),Vector3.ZERO)
	elif a[3] == "carton":
		_box(n,Vector3(0,0.34,0),Vector3(0.8,0.68,0.68),Vector3.ZERO)
	_actions.append({"pos":_vec(a[4]),"node":n,"yaw":a[1],"kind":a[3],"on":false,"id":a[2],"busy":false})

func _motion(a: Array) -> void:
	var n := _mesh(self,_dynamic[a[2]])
	n.position = _vec(a[0])
	n.rotation.y = a[1]
	n.visibility_range_end = 240.0 if a[3] == "moulin" else 65.0
	_dancers.append([n,a[3],n.position,a[4],a[1]])

func _dog(i: int, k: int) -> void:
	var dog := _mesh(self,_dynamic["chien%d" % ((i+k)%3)])
	var legs := []
	for side in [-1,1]:
		for z in [-1,1]:
			var leg := _mesh(dog,_dynamic["patte"])
			leg.position = Vector3(0.119*side,0.28,0.22*z)
			legs.append(leg)
	var tail := _mesh(dog,_dynamic["queue"])
	tail.position = Vector3(0,0.45,-0.35)
	var ball := _mesh(self,_dynamic["jouet"])
	_buddies.append([dog,legs,tail,ball,parks[i],k,i])

func near_bush(pos: Vector3) -> bool:
	for p in _bushes:
		if p.distance_squared_to(pos) < 1.8: return true
	return false

func climb(pos: Vector3) -> Variant:
	for pair in PIPES:
		if pos.distance_squared_to(pair[0])<1.46: return pair[1]
	for ladder in _ladders:
		if pos.distance_squared_to(ladder[0]) < 2.8:
			return ladder[1]
	return null

func _near(pos: Vector3) -> Dictionary:
	var closest := 3.8
	var found := {}
	for action in _actions:
		if action.busy: continue
		var d: float = action.pos.distance_squared_to(pos)
		# En face de la baie, ouvrir reste prioritaire sur la sonnette latérale.
		if action.kind=="porte" and d<3.8:
			var droite=Vector3.RIGHT.rotated(Vector3.UP,action.yaw)
			if absf((pos-action.pos).dot(droite))<.79: return action
		if d < closest:
			closest = d
			found = action
	return found

func prompt(pos: Vector3) -> String:
	var a := _near(pos)
	if a.is_empty(): return ""
	match a.kind:
		"porte": return "Fermer la porte" if a.on else "Ouvrir la porte"
		"sonnette": return "Sonner"
		"poubelle": return "Refermer le couvercle" if a.on else "Ouvrir la poubelle"
		"carton": return "Écraser le carton"
		"ballon": return "Tirer au but"
		"banc": return "Faire envoler les pigeons"
		"fenetre": return "Fermer la fenêtre" if a.on else "Ouvrir la fenêtre"
	return ""

func impact_cardboard(body: Object) -> bool:
	for a in _actions:
		if a.kind=="carton" and a.node==body and not a.busy:
			interact(a.pos)
			return true
	return false

func ouvrir_passage(corps: Object) -> bool:
	if corps==_field: return false
	for a in _actions:
		if a.node==corps and a.kind=="porte" and not a.on:
			_actionner(a)
			return true
	return false

func interact(pos: Vector3) -> String:
	return _actionner(_near(pos),pos)

func _actionner(a: Dictionary,pos:=Vector3.ZERO) -> String:
	if a.is_empty(): return ""
	var node: Node3D = a.node
	var tw := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	a.on = not a.on
	match a.kind:
		"porte","fenetre":
			tw.tween_property(node,"rotation:y",a.yaw + (1.47 if a.on else 0.0),0.38)
			if a.kind == "fenetre": return "Un peu d’air !" if a.on else "Au chaud !"
			return "Bienvenue !" if a.on else "Porte fermée"
		"sonnette":
			tw.tween_property(node,"scale",Vector3.ONE * 1.35,0.1)
			tw.tween_property(node,"scale",Vector3.ONE,0.15)
			return ["Ding dong ! C’est pour le goûter ?","Ding dong ! Qui a encore sonné ?","Ding dong ! C’est fermé pour cause de sieste !"][_rng.randi_range(0,2)]
		"poubelle":
			tw.tween_property(node,"rotation:x",-1.92 if a.on else 0.0,0.3)
			return "Ouh là, ça fouette !" if a.on else "Ouf, on respire !"
		"carton":
			a.busy = true
			node.collision_layer = 0
			tw.tween_property(node,"scale:y",0.06,0.15)
			return "Tout raplapla !"
		"ballon":
			a.busy = true
			var start: Vector3 = node.position
			var end := Vector3(-31,0.24,-20 + (11.8 if pos.z < start.z else -11.8))
			tw.tween_method(func(t:float):
				node.position = start.lerp(end,t)+Vector3.UP*absf(sin(t*TAU))*1.6*(1.0-t)
				node.rotation.x = t*TAU*8.0,0.0,1.0,1.45)
			tw.tween_interval(2.0)
			tw.tween_callback(func():
				node.position = start
				a.busy = false)
			return "Et buuuut !"
		"banc":
			a.busy = true
			tw.tween_method(func(t:float):
				for j in 2:
					var bird: Node3D = node.get_child(j)
					var side := 1.0 if j==1 else -1.0
					var height := sin(PI*t)
					bird.position = Vector3(side*(0.56+sin(TAU*t)*1.3),0.356+height*(3.25+j*0.56),-0.34+height*(2.0+j))
					bird.rotation = Vector3(-height*cos(PI*t)*.46,.37*side+t*TAU,sin(t*109.)*.19*height),0.0,1.0,3.8)
			tw.tween_callback(func(): a.busy = false)
			return "Envolée de pigeons !"
	tw.tween_interval(0.01)
	return ""

func rebond(pos: Vector3) -> bool:
	for auto in _cars:
		var p: Vector3 = auto.to_local(pos)
		if absf(p.x) < 1.02 and absf(p.z) < 2.13 and p.y > 0.62 and p.y < 2.25:
			var tw := create_tween().set_trans(Tween.TRANS_SINE)
			tw.tween_property(auto,"position:y",-0.095,0.093)
			tw.tween_property(auto,"position:y",0.0,0.39).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
			return _rng.randf() < 0.43
	return false

func _process(delta: float) -> void:
	_time += delta
	var cam := get_viewport().get_camera_3d()
	if cam: _camera = cam.global_position
	if _camera.distance_squared_to(_dernier_tri)>3.24:
		_dernier_tri=_camera
		for i in _lots.size():
			var mat:=_material if _emprises[i].has_point(_camera) else _lointain
			if _lots[i].material_override!=mat: _lots[i].material_override=mat
	for a in _dancers:
		var n: Node3D = a[0]
		var at: Vector3 = a[2]
		if a[1] != "moulin" and at.distance_squared_to(_camera)>4500.0: continue
		var t: float = _time + a[3]
		match a[1]:
			"balançoire": n.rotation.x = sin(t*2.7)*0.46
			"jet": n.scale.y = 0.99+sin(t*6.4)*0.036
			"papillon":
				n.position = at + Vector3(sin(t*1.53)*1.28,cos(t*3.4)*.3,sin(t*2.9)*.58)
				n.rotation = Vector3(sin(t*4.2)*.38,t,cos(t*5.1)*.43)
				n.scale.x = .33+absf(cos(t*18.))*.81
			"oiseau":
				n.position = at + Vector3(cos(t)*6,sin(t*2),sin(t)*6)
				n.rotation = Vector3(sin(t*11)*0.16,-t,cos(t*3)*0.2)
			"chat","passant":
				var d := sin(t*0.42)*3.2
				n.position = at + Vector3(sin(a[4])*d,absf(sin(t*7))*0.048,cos(a[4])*d)
				n.rotation.y = a[4] + (PI if cos(t*0.42)<0.0 else 0.0)
				n.rotation.z = sin(t*7)*0.05
			"boulanger":
				n.rotation.x = sin(t*2.7)*0.07
				n.rotation.y = sin(t*1.93)*0.32
			"moulin": n.rotation.z = t * 0.43
	for b in _buddies:
		var center: Vector3 = b[4]
		var dog: Node3D = b[0]
		if center.distance_squared_to(_camera) > 3700.0:
			dog.visible = false
			b[3].visible = false
			continue
		dog.visible = true
		b[3].visible = true
		var k: int = b[5]
		var t: float = _time*(0.84+0.07*b[6])+k*PI
		var phase := t+sin(t)*0.45
		var radius := 2.5+k*1.35
		var step := sin(phase*12.0)
		dog.position = center+Vector3(cos(phase)*radius,0.042+0.063*absf(step),sin(phase)*radius*0.8)
		dog.rotation = Vector3(step*0.08,-phase,sin(t)*0.065)
		b[2].rotation.z = sin(_time*16.0)*0.76
		for j in 4:
			b[1][j].rotation.x = step * (0.53 if j == 0 or j == 3 else -0.53)
		b[3].position = center+Vector3(cos(phase+0.31)*radius,0.16+0.12*absf(sin(t*6)),sin(phase+0.31)*radius*0.8)
