extends Node
## Mixer du village. Deux lecteurs de musique se relaient en fondu.
## Les effets brefs sont recyclés pour éviter les allocations pendant les batailles.

const TUNES := {
	"menu": "menu", "balade": "balade", "bataille": "bataille",
	"victoire": "victoire", "défaite": "defaite", "defaite": "defaite"
}
const PHRASES := [
	"BEURK ! ÇA PUE !", "PAS DANS LES CHEVEUX !", "JE VIENS DE ME LAVER !",
	"MAMAN !", "OH ! LA GROSSE CROTTE !", "AH ! C’EST DÉGUEULASSE !", "TU VAS ME LE PAYER !"
]
var derniere_phrase: String = PHRASES[0]
const VOX := ["beurk", "rire", "bavardage"]
const LEVELS := {
	"pas": -8, "herbe": -9, "brise": -10, "eau": -7, "oiseau": -9,
	"bavardage": -3, "rire": -6, "cloche": -4, "atterri": -5,
	"ploc": -2, "frotte": -4, "bulle": -4, "clic": -6, "beurk": -3,
	"chien": -3, "alarme": -10
}
const LIMIT_MS := {
	"herbe": 110, "pas": 110, "frotte": 145, "bulle": 68, "beurk": 620, "rire": 380,
	"eau": 800, "clic": 22, "oiseau": 750, "chien": 1100, "brise": 2100, "cloche": 900
}
const MUSIC_BUS := &"Mélodies"
const SFX_BUS := &"Bruitages"
const VOICE_BUS := &"Voix"
var _streams: Dictionary = {}
var _gates: Dictionary = {}
var _music: Array[AudioStreamPlayer] = []
var _mono: Array[AudioStreamPlayer] = []
var _space: Array[AudioStreamPlayer3D] = []
var _channel := 0
var _score := ""
var _fade: Tween
var _rng := RandomNumberGenerator.new()
var _quiet := DisplayServer.get_name() == "headless"
var _bird := 3.2
var _bell := 23.0
var _wind := 1.7

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in [MUSIC_BUS, SFX_BUS, VOICE_BUS]:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = MUSIC_BUS
		player.volume_db = -65
		add_child(player)
		_music.append(player)
	for i in 12:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_mono.append(player)
	for i in 22:
		var player := AudioStreamPlayer3D.new()
		player.max_distance = 55.0
		player.unit_size = 5.7
		player.max_db = 0.0
		player.attenuation_filter_cutoff_hz = 13000
		add_child(player)
		_space.append(player)
	volumes(.68, .87, .83)

func volumes(music_volume: float, sfx: float, voices: float) -> void:
	_volume(MUSIC_BUS, music_volume)
	_volume(SFX_BUS, sfx)
	_volume(VOICE_BUS, voices)

func _volume(bus: StringName, ratio: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	AudioServer.set_bus_mute(index, ratio <= .001)
	AudioServer.set_bus_volume_db(index, linear_to_db(clampf(ratio, .001, 1.0)))

func music(mode: String) -> void:
	if mode == _score or not TUNES.has(mode):
		return
	_score = mode
	var previous := _music[_channel]
	_channel = 1 - _channel
	var next := _music[_channel]
	var tune: AudioStreamOggVorbis = load("res://son/musiques/%s.ogg" % TUNES[mode])
	tune.loop = true
	next.stream = tune
	next.volume_db = -54
	if not _quiet:
		next.play()
	if _fade and _fade.is_valid():
		_fade.kill()
	_fade = create_tween().set_parallel(true)
	_fade.tween_property(previous, "volume_db", -54.0, .66).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_fade.tween_property(next, "volume_db", -10.0 if mode in ["menu", "victoire", "défaite", "defaite"] else -14.0, .72).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_fade.chain().tween_callback(previous.stop)

func play(key: String, pos: Vector3 = Vector3.INF) -> void:
	var spatial := pos != Vector3.INF
	if spatial:
		var cam := get_viewport().get_camera_3d()
		if cam and cam.global_position.distance_squared_to(pos) > 3025.0:
			return
	var now := Time.get_ticks_msec()
	var gate := key + str(spatial)
	if now < _gates.get(gate, 0):
		return
	_gates[gate] = now + LIMIT_MS.get(key, 25)
	var sample := key
	if key == "beurk":
		var phrase := _rng.randi_range(0, PHRASES.size() - 1)
		derniere_phrase = PHRASES[phrase]
		sample += str(phrase)
	elif key in ["oiseau", "bavardage"]:
		sample += str(_rng.randi_range(0, 2))
	if not _streams.has(sample):
		var path := "res://son/effets/%s.wav" % sample
		if not ResourceLoader.exists(path):
			push_warning("Bruit inconnu : " + sample)
			_streams[sample] = null
		else:
			_streams[sample] = load(path)
	if not _streams[sample]:
		return
	var player
	if spatial:
		for item in _space:
			if not item.playing:
				player = item
				break
		if player:
			player.global_position = pos
	else:
		for item in _mono:
			if not item.playing:
				player = item
				break
	if not player:
		return
	player.bus = VOICE_BUS if key in VOX or key.begins_with("beurk") else SFX_BUS
	player.stream = _streams[sample]
	player.volume_db = -5.0 + float(LEVELS.get(key, -1.0))
	player.pitch_scale = 1.0 if key in ["point", "choix", "cloche"] else _rng.randf_range(.945, 1.075)
	if not _quiet:
		player.play()
	if key == "tir2":
		play("prout", pos)

func silence() -> void:
	if _fade and _fade.is_valid():
		_fade.kill()
	_score = ""
	for channel in get_children():
		channel.stop()
		channel.stream = null
	_streams.clear()

func _exit_tree() -> void:
	silence()

func _process(delta: float) -> void:
	if _score not in ["menu", "balade", "bataille"] or get_tree().paused:
		return
	var cam := get_viewport().get_camera_3d()
	if not cam or cam.global_position.y > 220.0:
		return
	var listener := cam.global_position
	_bird -= delta
	_bell -= delta
	_wind -= delta
	if _bird <= 0.0:
		_bird = _rng.randf_range(3.2, 8.0)
		play("oiseau", listener + Vector3(_rng.randf_range(-10, 10), 3, _rng.randf_range(-9, 8)))
	if _wind <= 0.0:
		_wind = _rng.randf_range(4.0, 9.0)
		play("brise")
	if _bell <= 0.0:
		_bell = _rng.randf_range(65.0, 86.0)
		play("cloche", listener + listener.direction_to(Vector3(0, 9, -18)) * 14.0)
