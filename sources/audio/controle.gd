extends Node
## Lancer après l'import avec Godot --headless --fixed-fps 60 res://sources/audio/controle.tscn
var room
var tick := 0
var completed := 0
var before := 1.
var event_order: Array = []
var failures := PackedStringArray()

func verify(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func _ready() -> void:
	for mode in ["menu","balade","bataille","victoire","défaite"]:
		Son.music(mode)
		verify(Son._music[Son._channel].stream.get_length() > 5.,"Musique absente : "+mode)
	for f in DirAccess.get_files_at("res://son/effets"):
		if f.ends_with(".wav"):
			var stream := load("res://son/effets/"+f) as AudioStreamWAV
			verify(stream != null and stream.get_length() > .025,"Échantillon absent : "+f)
	begin()

func begin() -> void:
	tick = 0
	event_order.clear()
	before = 1.
	room = load("res://bain/salle.gd").new()
	add_child(room)
	room.start(completed,completed%4,completed%5)
	verify(room.mirror.world_3d == room.camera.get_world_3d(),"Le miroir ne partage pas la pièce")
	verify(room.reflection.current and room.camera.current,"Une caméra est inactive")
	room.finished.connect(done)
	room.step_changed.connect(func(i): event_order.append(i))

func send(pressed: bool) -> void:
	var e
	match completed%3:
		0:
			e = InputEventKey.new()
			e.keycode = KEY_E
		1:
			e = InputEventMouseButton.new()
			e.button_index = MOUSE_BUTTON_LEFT
		2:
			e = InputEventJoypadButton.new()
			e.button_index = JOY_BUTTON_A
	e.pressed = pressed
	room._input(e)

func _process(_dt: float) -> void:
	if room == null:
		return
	tick += 1
	verify(room.dirt <= before and room.dirt >= 0.,"Taches incohérentes")
	before = room.dirt
	if tick in [20,48,75,120,280]:
		send(true)
	if tick in [22,52,77,260]:
		send(false)
	if tick == 70:
		verify(room.step == 2 and room.water.visible,"Robinet ou éponge inactifs")
	if tick == 99:
		verify(room.step == 3 and room.dirt > .96,"Lavage involontaire")
	if tick == 240:
		verify(room.dirt > 0. and room.dirt < .5,"Nettoyage progressif")
	if tick == 371:
		verify(room.step == 5 and not room.water.visible,"Rinçage incomplet")
	if tick > 580:
		verify(false,"Sortie jamais déclenchée")
		get_tree().quit(1)

func done() -> void:
	verify(room.dirt == 0.,"Pas tout à fait propre")
	verify(event_order == [1,2,3,4,5],"Étape manquante ou répétée")
	print("Lavage ",completed," validé en ",tick," images, étapes ",event_order)
	room.queue_free()
	room = null
	completed += 1
	if completed == 6:
		print("Contrôle des 6 héros, 3 commandes et 5 musiques : ",failures.size()," échec(s)")
		get_tree().quit(int(not failures.is_empty()))
	else:
		begin.call_deferred()
