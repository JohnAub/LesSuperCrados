extends Node3D
## L'entraînement de Zoé et Sami occupe le flanc ouest du stade. Le ballon bleu
## est un accessoire. Le ballon blanc du village garde son action « Tirer au but ».
const ATELIER := preload("res://vie/modeles.gd")
const INTERVAL := 2.64
const HIT := .56
const ARRIVE := 2.18
const TURF := .045
const RADIUS := .144
const BLUE := "2466c7"
const RED := "ed4646"
const WHITE := "fff7dc"
const BLACK := "14233e"
var game
var _model := ATELIER.new()
var _players: Array[Dictionary] = []
var _mat := StandardMaterial3D.new()
var _shadow_mat := ShaderMaterial.new()
var _training: MeshInstance3D
var _spot: MeshInstance3D
var _goal: Dictionary = {}
var _before := false
var _celebrate := 0.
var _time := 0.
var _round := 0
var _t := 0.
var _cheer := false
var _kicked := false

func setup(owner_game) -> void:
	game = owner_game
	position = game.town.zones[1]
	for item in game.town._actions:
		if item.kind=="ballon":
			_goal = item
			break
	_mat.vertex_color_use_as_albedo = true
	_mat.vertex_color_is_srgb = true
	_mat.roughness = .67
	_shadow_mat.shader = preload("res://jeu/contact.gdshader")
	for i in 2:
		_players.append(_kid(i))
	_ball()
	_pose(0.)

func _pivot(parent: Node3D, p: Vector3) -> Node3D:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	pivot.position = p
	return pivot

func _part(parent: Node3D) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = _model._finish()
	part.material_override = _mat
	parent.add_child(part)
	part.visibility_range_end = 48.
	return part

func _blob(x: float, y: float, z: float, a: float, b: float, c: float, col: String, rot := Vector3.ZERO, detail := 10) -> void:
	_model._shell(Vector3(x,y,z),Vector3(a,b,c),col,0,0,rot,detail,maxi(4,detail/2))

func _shadow(parent: Node3D, size: Vector2) -> MeshInstance3D:
	var contact := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	contact.mesh = plane
	contact.material_override = _shadow_mat
	contact.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(contact)
	return contact

func _kid(i: int) -> Dictionary:
	var root := _pivot(self,Vector3.ZERO)
	root.name = "Zoé" if i==0 else "Sami"
	var torso := _pivot(root,Vector3.UP*.624)
	var head := _pivot(torso,Vector3(0,.587,-.016))
	var skin := "a36043" if i==0 else "f4b07e"
	var hair := "33202a" if i==0 else "7c3522"
	var shirt := BLUE if i==0 else RED
	var shorts := "1c315d" if i==0 else "fff5da"
	# Maillot, col, écusson et short.
	_blob(0,.23,0,.197,.278,.141,shirt,Vector3.ZERO,18)
	_blob(0,.416,0,.148,.077,.124,WHITE)
	_blob(0,.459,0,.101,.121,.094,skin)
	_blob(0,.042,0,.196,.134,.139,shorts)
	_blob(0,.109,0,.184,.023,.132,WHITE)
	_blob(-.086,.301,-.121,.034,.038,.011,WHITE)
	_blob(-.086,.304,-.128,.021,.023,.009,"ffbd21")
	_part(torso)
	for sign_side in [-1,1]:
		var number := Label3D.new()
		number.text = "7" if i==0 else "10"
		number.font = preload("res://interface/Montserrat-BlackItalic.otf")
		number.font_size = 60
		number.pixel_size = .00265 if sign_side==1 else .00184
		number.position = Vector3(0,.257 if sign_side==1 else .219,sign_side*.145)
		number.rotation.y = 0. if sign_side==1 else PI
		number.modulate = Color(WHITE)
		number.outline_size = 0
		number.double_sided = false
		number.shaded = true
		number.visibility_range_end = 24.
		torso.add_child(number)
	# Joues arrondies, cheveux, chouchous et mimiques.
	_blob(0,.053,0,.246,.253,.227,skin,Vector3.ZERO,20)
	_blob(0,.117,.051,.257,.231,.227,hair,Vector3.ZERO,18)
	for s in [-1,1]:
		_blob(.237*s,.032,0,.049,.067,.041,skin)
		_blob(.084*s,.054,-.209,.057,.075,.028,"fffdf4")
		_blob(.079*s,.052,-.228,.034,.052,.022,BLACK)
		_blob(.068*s,.073,-.246,.011,.014,.006,WHITE)
		_blob(.085*s,.139,-.201,.061,.012,.014,hair,Vector3(0,0,.12*s))
		_blob(.143*s,-.013,-.181,.037,.017,.01,"e9735e")
		if i==0:
			_blob(.228*s,.187,.041,.092,.084,.085,"ffa227")
			for j in 6:
				_blob(.291*s+.049*cos(j*2.39),.204+.068*sin(j*2.39),.073+.057*cos(j*1.41),.104,.112,.094,hair)
			_blob(.159*s,.221,-.093,.117,.081,.099,hair)
		else:
			_blob(.207*s,.12,-.043,.044,.094,.069,hair)
	for j in 6:
		_blob((j-2.5)*.064,.249+.023*sin(j),-.133+.015*cos(j*1.7),.074,.095,.073,hair,Vector3(.1,0,.28-.14*i))
	_blob(0,-.013,-.226,.036,.027,.024,skin)
	_blob(0,-.075,-.197,.063,.029,.012,"712f39")
	_blob(0,-.067,-.205,.045,.009,.007,WHITE)
	_part(head)
	var arms := []
	var legs := []
	var knees := []
	for side in [1,-1]:
		var arm := _pivot(torso,Vector3(.18*side,.36,0))
		arms.append(arm)
		_blob(0,-.072,0,.083,.117,.081,shirt)
		_blob(0,-.141,0,.079,.031,.072,WHITE)
		_blob(0,-.194,-.007,.056,.117,.056,skin)
		_blob(0,-.302,-.058,.056,.115,.056,skin,Vector3(.51,0,0))
		_blob(0,-.393,-.115,.063,.079,.068,skin)
		_blob(-side*.045,-.378,-.146,.035,.041,.029,skin)
		_part(arm)
		var upper := _pivot(root,Vector3(side*.103,.626,.0))
		var knee := _pivot(upper,Vector3(0,-.265,0))
		legs.append(upper)
		knees.append(knee)
		_blob(0,-.08,0,.103,.155,.129,shorts)
		_blob(.089*side,-.081,0,.016,.099,.037,WHITE if i==0 else RED)
		_blob(0,-.218,0,.071,.142,.077,skin)
		_part(upper)
		_blob(0,-.109,.003,.071,.159,.079,WHITE)
		_blob(0,-.049,.003,.069,.024,.079,shirt)
		_blob(0,-.087,.003,.072,.013,.081,shirt)
		_blob(0,-.257,-.046,.089,.076,.143,"ffbe19" if i==0 else BLUE)
		_blob(0,-.302,-.05,.092,.034,.149,BLACK)
		for j in 3:
			_blob(0,-.196-.007*j,-.057-j*.029,.048,.009,.008,WHITE,Vector3(.0,.11*j,0))
		_part(knee)
	var shadow := _shadow(self,Vector2(.86,.61))
	return {"root":root,"torso":torso,"head":head,"arms":arms,"legs":legs,"knees":knees,"shadow":shadow}

func _ball() -> void:
	_blob(0.,0.,0.,RADIUS,RADIUS,RADIUS,"39cde3",Vector3.ZERO,20)
	for i in 12:
		var y := 1.-2.*(i+.5)/12.
		var a := i*2.399963
		var axis := Vector3(cos(a)*sqrt(1.-y*y),y,sin(a)*sqrt(1.-y*y))
		var p := axis*(RADIUS-.005)
		var rot := Quaternion(Vector3.UP,axis).get_euler()
		_blob(p.x,p.y,p.z,.054,.009,.054,WHITE if i%3==0 else BLACK,rot,5)
	_training = _part(self)
	_training.name = "Ballon d’entraînement"
	_spot = _shadow(self,Vector2(.46,.46))

func _player_at(i: int, t: float) -> Vector3:
	var side := 1. if i==0 else -1.
	return Vector3(-4.52+.58*sin(.814*t+i*1.78),TURF,side*(3.74+.38*cos(.62*t+i)))

func _ball_at(i: int, t: float) -> Vector3:
	var p := _player_at(i,t)
	var forward := p.direction_to(_player_at(1-i,t))
	return p+forward*.366+forward.cross(Vector3.UP)*.101+Vector3.UP*RADIUS

func _pose(dt: float) -> void:
	var turn := _round%2
	var cycle := _round*INTERVAL
	var u := clampf((_t-HIT)/(ARRIVE-HIT),0.,1.)
	var ball: Vector3
	if _t < HIT:
		ball = _ball_at(turn,cycle+_t)
	elif _t >= ARRIVE:
		ball = _ball_at(1-turn,cycle+_t)
	else:
		var launch := _ball_at(turn,cycle+HIT)
		var receive := _ball_at(1-turn,cycle+ARRIVE)
		ball = launch.lerp(receive,u*(1.12-.12*u))
		# Trois rebonds paraboliques, avec perte de hauteur à chaque impact.
		var j := 0 if u<.56 else (1 if u<.85 else 2)
		var arc: float = (u-[0.,.56,.85][j])/[.56,.29,.15][j]
		ball.y += 4.*arc*(1.-arc)*[.64,.173,.044][j]
	if dt>0.:
		var travel := ball-_training.position
		var axis := Vector3.UP.cross(travel)
		if axis.length_squared()>.000001:
			_training.rotate(axis.normalized(),axis.length()/RADIUS)
	_training.position = ball
	_spot.position = Vector3(ball.x,TURF+.003,ball.z)
	_spot.scale = Vector3.ONE*maxf(.27,1.-(ball.y-TURF-RADIUS))
	var cheering := smoothstep(.0,.24,_celebrate)*smoothstep(.0,.33,1.98-_celebrate) if _celebrate>0. else 0.
	for i in 2:
		var kid: Dictionary = _players[i]
		var at := _player_at(i,cycle+_t)
		var dir := at.direction_to(_player_at(1-i,cycle+_t))
		var yaw := atan2(-dir.x,-dir.z)
		var bounce := absf(sin(_time*7.9+i*.74))
		var kick := 0.
		var pull := 0.
		if i==turn:
			kick = smoothstep(.38,.57,_t)*(1.-smoothstep(.603,.94,_t))
			pull = sin(PI*clampf((_t-.036)/.427,0.,1.))
		var look_at_goal := 0.
		if _celebrate>0. and not _goal.is_empty():
			var target: Vector3 = to_local(_goal.node.global_position)-at
			var desired := atan2(-target.x,-target.z)
			look_at_goal = angle_difference(yaw,desired)*smoothstep(.0,.28,_celebrate)*smoothstep(.0,.38,3.35-_celebrate)
		var wobble := .011*absf(sin(_time*6.2))
		kid.root.position = at+Vector3.UP*(wobble+cheering*.267*bounce)
		kid.root.rotation.y = yaw+look_at_goal*.39
		kid.torso.rotation = Vector3(.133*kick-.073*pull,0,.106*kick+.038*sin(_time*4.))
		kid.head.rotation = Vector3(-.177+.214*sin(PI*u)+cheering*.34,clampf(look_at_goal*.61,-1.23,1.23),.046*sin(_time*3.1+i))
		kid.shadow.position = at+Vector3.UP*.002
		kid.shadow.scale = Vector3.ONE*(1.-cheering*.24*bounce)
		for leg in 2:
			var s := 1. if leg==0 else -1.
			var shuffle := .098*sin((cycle+_t)*6.13+i)*s
			kid.legs[leg].rotation.x = .132+shuffle+(1.026*kick-.57*pull if leg==0 else -.097*kick)+cheering*.22*bounce
			kid.knees[leg].rotation.x = -.208-.62*pull*float(leg==0)-cheering*.47*bounce
			kid.arms[leg].rotation = Vector3(.165-shuffle-.49*kick*s+cheering*(2.43+.27*sin(_time*9.)),0.,s*(.23+.46*kick+.54*cheering))

func _process(dt: float) -> void:
	if not game or game.state not in ["play","menu","panic"]: return
	visible = game.camera.global_position.distance_squared_to(global_position)<48.*48.
	if not visible: return
	var busy: bool = not _goal.is_empty() and _goal.busy
	if busy and not _before:
		_celebrate = 3.35
		_cheer = false
	_before = busy
	_time += dt
	_celebrate = maxf(0.,_celebrate-dt)
	if _celebrate > 0. and _celebrate<1.88 and not _cheer:
		_cheer = true
		Son.play("rire",global_position+Vector3(-4.,1.,0.))
	# Les enfants finissent la passe en cours avant de lever les bras.
	if _celebrate<=0. or (_t>HIT and _t<ARRIVE):
		_t += dt
	if _t>=INTERVAL:
		_t -= INTERVAL
		_round += 1
		_kicked = false
	if not _kicked and _t>=HIT:
		_kicked = true
		Son.play("pas",_training.global_position)
	_pose(dt)
