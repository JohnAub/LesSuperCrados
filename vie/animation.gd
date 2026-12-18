extends Node3D
## Les rencontres de la place sont purement visuelles, sans volumes physiques.
## Un seul lot par espèce et deux lots pour plumes et ombres de contact.

const WORKSHOP := preload("res://vie/modeles.gd")
const GROUND := .026
const FLOCK := [
	Vector3(-.2,GROUND,-5.54), Vector3(-5.09,GROUND,1.51),
	Vector3(3.21,GROUND,3.98), Vector3(3.82,GROUND,-2.62)
]
const GARDENS := [
	Vector2(-8.36,-7.12),Vector2(8.81,-7.71),Vector2(-8.3,6.78),Vector2(8.58,8.33),
	Vector2(32.33,15.31),Vector2(-14.,38.94),Vector2(36.,-37.32),
	Vector2(-16.12,12.2),Vector2(-19.27,21.64),Vector2(12.47,12.91),Vector2(16.74,14.68),
	Vector2(24.12,3.63),Vector2(11.44,-24.94),Vector2(-8.05,-24.84),Vector2(-17,-22.33),
	Vector2(-22.43,-22.89),Vector2(30.64,-18.48),Vector2(24.54,17.78),Vector2(16.37,32.43)
]
const WORDS := [
	"Oh, mes chaussures !", "Ça sent le champion !", "Pas sur le linge !",
	"Quel parfum…", "Ouille, mon nez !", "C’est du propre !", "Une douche, vite !"
]
const BAKER := ["Pas sur mes miches !", "Ce n’est pas du chocolat !", "Loin des croissants !"]
const COUNT := 11
const MAX_FEATHERS := 36

class Bird:
	var position: Vector3
	var nest: Vector3
	var from: Vector3
	var to: Vector3
	var leave: Vector3
	var turn: Vector3
	var phase: float
	var yaw: float
	var scale: float
	var tone: float
	var flying := false
	var age := 0.
	var duration := 4.
	var group: int

var game
var _rng := RandomNumberGenerator.new()
var _time := 0.
var _birds: Array[Bird] = []
var _trees: Array[Vector3] = []
var _pigeons: MultiMesh
var _shadows: MultiMesh
var _butterflies: MultiMesh
var _plumes: MultiMesh
var _feathers: Array[Vector4] = []
var _material := ShaderMaterial.new()
var _talker: Node3D
var _bubble: Node3D
var _plate: MeshInstance3D
var _text: Label3D
var _timer := 0.
var _timeout := 0.
var _last_shots := 0
var _flap_sound := 0.
var _last_phrase := ""

func setup(owner_game) -> void:
	game = owner_game
	_rng.seed = 373
	_material.shader = preload("res://vie/plumage.gdshader")
	var model := WORKSHOP.new()
	_pigeons = _batch(model.pigeon(),COUNT,_material,true)
	_plumes = _batch(model.plume(),MAX_FEATHERS,_material,false)
	_plumes.visible_instance_count = 0
	var plane := PlaneMesh.new()
	plane.size = Vector2(.42,.54)
	var contact := ShaderMaterial.new()
	contact.shader = preload("res://jeu/contact.gdshader")
	_shadows = _batch(plane,COUNT,contact,false)
	for p in GARDENS:
		_trees.append(Vector3(p.x,1.,p.y))
	_butterflies = _batch(model.papillon(),_trees.size()*2,_material,false)
	_butterflies.visible_instance_count = 0
	for i in COUNT:
		var b := Bird.new()
		b.phase = _rng.randf_range(0.,TAU)
		b.group = i%4
		b.nest = _spot(i,b.group)
		b.position = b.nest
		b.yaw = b.phase
		b.scale = _rng.randf_range(.91,1.15)
		b.tone = _rng.randf()
		_birds.append(b)
	_dialogue()
	_draw_pigeons(0.,Vector3.INF,false)

func _batch(mesh: Mesh, count: int, mat: Material, shadows: bool) -> MultiMesh:
	var lot := MultiMesh.new()
	lot.transform_format = MultiMesh.TRANSFORM_3D
	lot.use_custom_data = true
	lot.mesh = mesh
	lot.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.multimesh = lot
	node.material_override = mat
	node.extra_cull_margin = .38
	if not shadows:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return lot

func _spot(i: int, k: int) -> Vector3:
	var a := i*2.39+k*1.1
	var radius := .39+.43*float(i%3)/2.
	return FLOCK[k]+Vector3(cos(a),0,sin(a))*radius

func _flee(b: Bird,i: int,threat: Vector3) -> void:
	if b.flying:
		return
	b.from = b.position
	b.age = -_rng.randf_range(.0,.151)
	b.duration = _rng.randf_range(3.48,4.78)
	b.flying = true
	var d := b.position-threat
	d.y = 0.
	if d.length_squared()<.001:
		d = Vector3.RIGHT.rotated(Vector3.UP,b.phase)
	d = d.normalized().rotated(Vector3.UP,_rng.randf_range(-.53,.53))
	b.group = (b.group+1+int(i%2))%FLOCK.size()
	if FLOCK[b.group].distance_squared_to(threat)<8.:
		b.group = (b.group+1)%FLOCK.size()
	b.to = _spot(i,b.group)
	var offset := d*3.13
	var height := _rng.randf_range(4.5,6.9)
	b.leave = (b.from+offset).clamp(Vector3(-7.,0.,-7.),Vector3(7.,0.,7.))
	b.leave.y = height*.78
	b.turn = Vector3(-d.z*5.48,height,d.x*5.48)
	for j in 3:
		if _feathers.size()<MAX_FEATHERS:
			_feathers.append(Vector4(b.from.x,.21,b.from.z,_time-b.age+j*.065))
	if _time >= _flap_sound:
		_flap_sound = _time+1.79
		Son.play("oiseau",b.position)

func _draw_pigeons(dt: float, hero: Vector3, shot: bool) -> void:
	for i in _birds.size():
		var b := _birds[i]
		var phase := b.phase
		var speed := _time*(.79+.31*float(i%4)/3.)+phase
		var flying := 0.
		var peck := 0.
		var lean := 0.
		var bank := 0.
		var wing := sin(speed*8.)
		if not b.flying and b.position.distance_squared_to(hero) < (160. if shot else 5.19):
			_flee(b,i,hero)
		if b.flying:
			b.age += dt
		if b.flying and b.age >= 0.:
			var u := clampf(b.age/b.duration,0.,1.)
			var old := b.position
			b.position = b.from.bezier_interpolate(b.leave,b.turn,b.to,u)
			var forward := b.position-old
			var quick := 1.-smoothstep(.09,.4,u)+smoothstep(.75,.97,u)
			if forward.length_squared()>.000001:
				b.yaw = lerp_angle(b.yaw,atan2(-forward.x,-forward.z),1.-exp(-dt*12.))
			flying = smoothstep(0.,.052,u)*(1.-smoothstep(.929,1.,u))
			wing = (.47+.65*quick)*sin(32.*b.age+phase)+.22
			lean = clampf(forward.normalized().y*.59,-.34,.43)*flying
			bank = .36*sin(u*TAU+phase)*flying
			if u >= 1.:
				b.flying = false
				b.nest = b.to
		else:
			var walk := Vector3(.169*cos(speed),0,.193*sin(speed*.91))
			b.position = b.nest+walk
			peck = smoothstep(.19,.97,sin(speed*5.7))*smoothstep(-.8,.12,cos(speed*1.41))
			b.yaw = lerp_angle(b.yaw,atan2(sin(speed),-cos(speed*.91)),1.-exp(-dt*4.4))
			var bob := absf(sin(speed*8.))
			b.position.y += .008*bob
			lean = -.082*peck+.023*bob
		var basis := Basis.from_euler(Vector3(lean,b.yaw,bank)).scaled(Vector3.ONE*b.scale)
		_pigeons.set_instance_transform(i,Transform3D(basis,b.position))
		_pigeons.set_instance_custom_data(i,Color(wing,peck,flying,b.tone))
		var shadow := maxf(.001,1.-b.position.y*1.4)
		_shadows.set_instance_transform(i,Transform3D(Basis(Vector3.UP,b.yaw).scaled(Vector3.ONE*shadow),Vector3(b.position.x,.033,b.position.z)))

func _draw_feathers() -> void:
	var visible_count := 0
	for j in range(_feathers.size()-1,-1,-1):
		var origin := _feathers[j]
		var age := _time-origin.w
		if age>1.82:
			_feathers.remove_at(j)
			continue
		if age<=0.: continue
		var phi := 27.*origin.w
		var u := age/1.82
		var p := Vector3(origin.x+.64*age*sin(phi)+.067*cos(7.*age),.07+.19*(1.-u)+.81*sin(PI*u),origin.z+.41*age*cos(phi))
		var b := Basis.from_euler(Vector3(sin(9.*age+phi),age*3.2+phi,age*4.5))
		b = b.scaled(Vector3.ONE*(1.-smoothstep(.76,1.,u)))
		_plumes.set_instance_transform(visible_count,Transform3D(b,p))
		visible_count += 1
	_plumes.visible_instance_count = visible_count

func _draw_butterflies(eye: Vector3) -> void:
	var count := 0
	for i in _trees.size():
		var at := _trees[i]
		if at.distance_squared_to(eye)>676.: continue
		for j in 2:
			var t := _time*(.89+.12*sin(i+j*3.7))+i*1.97+j*PI
			var radius := 1.05+.28*sin(.79*t)
			var p := at+Vector3(cos(t)*radius,.36*sin(t*2.19)+.13*cos(3.28*t)+.18*j,sin(t)*radius)
			var rot := Vector3(.24*sin(2.19*t),PI-t,.39*sin(2.*t))
			var basis := Basis.from_euler(rot).scaled(Vector3.ONE*(.93+.26*sin(t*.4)))
			_butterflies.set_instance_transform(count,Transform3D(basis,p))
			_butterflies.set_instance_custom_data(count,Color(sin(t*31.),0.,0.,float((i+j)%3)*.5))
			count += 1
	_butterflies.visible_instance_count = count

func _dialogue() -> void:
	_bubble = Node3D.new()
	add_child(_bubble)
	_bubble.visible = false
	_plate = MeshInstance3D.new()
	_plate.mesh = QuadMesh.new()
	_plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var art := ShaderMaterial.new()
	art.shader = preload("res://vie/bulle.gdshader")
	_plate.material_override = art
	_bubble.add_child(_plate)
	_text = Label3D.new()
	_text.font = preload("res://interface/Montserrat-ExtraBold.otf")
	_text.font_size = 56
	_text.pixel_size = .00348
	_text.outline_size = 0
	_text.modulate = Color("102645")
	_text.position = Vector3(0,.067,.012)
	_bubble.add_child(_text)

func react(point: Vector3) -> void:
	if not game or game.state!="play": return
	for i in _birds.size():
		var b := _birds[i]
		if b.position.distance_squared_to(point)<17.64:
			_flee(b,i,point)
	if _time<_timeout: return
	var best := 16.
	var baker := false
	var nearest: Node3D
	for mover in game.town._dancers:
		if mover[1] not in ["passant","boulanger"]: continue
		var person: Node3D = mover[0]
		var chest := person.global_position+Vector3.UP
		var d := point.distance_squared_to(chest)
		if d>=best or game.camera.global_position.distance_squared_to(chest)>361.: continue
		if game.camera.is_position_behind(chest): continue
		best = d
		nearest = person
		baker = mover[1]=="boulanger"
	if not nearest: return
	_talker = nearest
	var lines: Array = BAKER if baker else WORDS
	var index := _rng.randi_range(0,lines.size()-1)
	if _last_phrase == lines[index]:
		index = (index+1)%lines.size()
	_last_phrase = lines[index]
	_text.text = _last_phrase
	var width := _text.font.get_string_size(_last_phrase,HORIZONTAL_ALIGNMENT_LEFT,-1,_text.font_size).x*_text.pixel_size+.29
	_plate.mesh.size = Vector2(width,.51)
	_plate.material_override.set_shader_parameter("largeur",width)
	_timer = 2.44
	_timeout = _time+7.86
	Son.play("bavardage",nearest.global_position+Vector3.UP*1.6)
	_update_bubble(0.)

func _update_bubble(dt: float) -> void:
	_timer = maxf(0.,_timer-dt)
	_bubble.visible = _timer>0. and is_instance_valid(_talker) and game.state=="play"
	if not _bubble.visible: return
	var eye: Vector3 = game.camera.global_position
	var pos := _talker.global_position
	var factor := clampf(eye.distance_to(pos)*.129,.66,1.76)
	var grow := smoothstep(.0,.18,_timer)*smoothstep(0.,.154,2.44-_timer)
	_bubble.global_position = pos+Vector3.UP*(2.18+.32*factor+.025*sin(9.*_timer))
	_bubble.look_at(eye,Vector3.UP,true)
	_bubble.scale = Vector3.ONE*maxf(.001,grow*factor)

func _process(dt: float) -> void:
	if not game or not is_instance_valid(game.player) or game.state not in ["menu","play","panic"]: return
	_time += dt
	var eye: Vector3 = game.camera.global_position
	var hero: Vector3 = game.player.global_position
	var fired: bool = game.player.shots>_last_shots
	_last_shots = game.player.shots
	_draw_pigeons(dt,hero,fired)
	_draw_butterflies(eye)
	if not _feathers.is_empty() or _plumes.visible_instance_count>0:
		_draw_feathers()
	if _timer>0. or _bubble.visible:
		_update_bubble(dt)
