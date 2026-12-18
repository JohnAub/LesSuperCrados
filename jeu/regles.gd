extends RefCounted

const HEROES = ["Capitaine Passoire","Turbo-Lunettes","Mousse-Tache","Super-Carton","Prout-Man","Tornade Rose"]
const QUIPS = ["J’ai une idée qui décoiffe !","Même pas peur du savon !","Une douche ? Quelle douche ?","Étanche. Enfin, je crois.","Attention, vent de face !","Je sens venir la victoire !"]
const COLORS = [0xff4a43, 0xffc42b, 0x18dcc6, 0xff852b, 0xae77ff, 0xff619b]
const NAMES = ["Nino la Frousse","Zoé Zigzag","Roi des Toits","Lili Fusée","Tom Ramasse","L’As du plan","Lulu la Gaffe","Mina Malice","Gus Turbo","P’tit Bouchon"]
const EXCLAIM = ["BEURK ! ÇA PUE !","MAMAN !","PAS DANS LES CHEVEUX !","JE VIENS DE ME LAVER !","AU SECOURS, ÇA COLLE !","AAAAH ! C’EST DÉGUEULASSE !"]
const MODES = ["La grande bataille", "La guerre des quartiers", "Promenade libre"]
const OBJECTIVES = ["Touche 10 adversaires avant les autres !","Garde les fanions avec les Bleus. Premier à 100 points !","Explore le village, grimpe sur les toits et entraîne-toi."]
# Les trois premiers indices sont ceux des sauvegardes de la première version.
const TRES_FACILE = 3
const DIFF = ["Petit héros","Super-héros","Légende du caca","Très facile"]
const LIGHT = ["Matin ensoleillé", "Après-midi d’été", "Heure dorée", "Coucher du soleil"]
const GRAPHICS = ["Performance", "Équilibré", "Haute qualité", "Ultra"]
const COSTUMES = ["Fait maison","Sirop de menthe","Mandarine","Cosmique"]
const BADGES = ["Premier plouf","Roi de l’aspi","Propre comme un sou","Sur les tuiles","Champion du quartier","Tour des toutous","Dans le mille","Aux quatre vents"]
const BADGE_TEXT = ["Touche un autre héros","Aspire une crotte","Passe au lavabo","Monte sur un toit","Gagne une partie","Visite les trois parcs","Touche de plus de 18 m","Trouve le moulin derrière l’école"]
const MAX_RESERVE = 48
# Chargeur, coût par tir, secondes entre tirs, rechargement, vitesse, gravité, portée, imprécision, rayon d’éclaboussure
const GUNS = [
	{"name":"Cacaboum","cap":8,"cost":1,"rate":0.41,"load":1.1,"v":30.0,"g":6.0,"range":34.0,"spread":0.009,"radius":0.0},
	{"name":"Crotto-Matic","cap":12,"cost":1,"rate":0.14,"load":1.45,"v":27.0,"g":6.0,"range":24.0,"spread":0.067,"radius":0.0},
	{"name":"Méga-Prout","cap":6,"cost":3,"rate":0.88,"load":1.7,"v":23.0,"g":9.0,"range":12.0,"spread":0.04,"radius":2.5},
	{"name":"Crott’Express","cap":6,"cost":2,"rate":0.91,"load":1.3,"v":58.0,"g":3.0,"range":74.0,"spread":0.002,"radius":0.0},
	{"name":"Catapulte à caca","cap":8,"cost":4,"rate":1.22,"load":1.92,"v":20.0,"g":15.0,"range":42.0,"spread":0.012,"radius":3.5}
]
# Les gâchettes sont des axes. Leurs codes de sauvegarde sont distincts des boutons.
const PAD_LT = 100
const PAD_RT = 101
const PAD_DEFAULT = {
	"tir":PAD_RT, "vise":PAD_LT, "saut":JOY_BUTTON_A, "agir":JOY_BUTTON_Y,
	"recharge":JOY_BUTTON_X, "arme":JOY_BUTTON_LEFT_SHOULDER, "sprint":JOY_BUTTON_LEFT_STICK,
	"baisse":JOY_BUTTON_B, "roulade":JOY_BUTTON_RIGHT_SHOULDER, "centre":JOY_BUTTON_DPAD_DOWN,
	"epaule":JOY_BUTTON_DPAD_UP, "camera":JOY_BUTTON_RIGHT_STICK, "carte":JOY_BUTTON_BACK, "pause":JOY_BUTTON_START
}
const PAD_LABELS = {
	"tir":"Tirer", "vise":"Viser", "saut":"Sauter", "agir":"Agir et aspirer",
	"recharge":"Recharger", "arme":"Changer de lanceur", "sprint":"Sprinter",
	"baisse":"Se baisser et ramper", "roulade":"Faire une roulade", "centre":"Recentrer la vue",
	"epaule":"Changer d’épaule", "camera":"Changer de vue", "carte":"Agrandir la carte", "pause":"Pause"
}
const PAD_NAMES = {
	JOY_BUTTON_A:"A", JOY_BUTTON_B:"B", JOY_BUTTON_X:"X", JOY_BUTTON_Y:"Y",
	JOY_BUTTON_LEFT_SHOULDER:"LB", JOY_BUTTON_RIGHT_SHOULDER:"RB", PAD_LT:"LT", PAD_RT:"RT",
	JOY_BUTTON_LEFT_STICK:"Stick G", JOY_BUTTON_RIGHT_STICK:"Stick D",
	JOY_BUTTON_BACK:"Retour", JOY_BUTTON_START:"Menu", JOY_BUTTON_DPAD_UP:"Croix haut",
	JOY_BUTTON_DPAD_DOWN:"Croix bas", JOY_BUTTON_DPAD_LEFT:"Croix gauche", JOY_BUTTON_DPAD_RIGHT:"Croix droite"
}
const DEFAULT = {"hero":0,"variant":0,"mode":0,"difficulty":TRES_FACILE,"light":1,"quality":2,"scale":0.90,"cap":60,
	"music":0.5,"sounds":0.72,"voice":0.85,"help":true,"sensitivity":1.0,"fullscreen":false,"badges":[],"wins":0,"total":0,"intro":true,
	"pad_bindings":PAD_DEFAULT}
const SAVE = "user://montcrottin.cfg"
static func read_profile(path=SAVE):
	var data = DEFAULT.duplicate(true)
	var file = ConfigFile.new()
	if file.load(path)==OK:
		for key in data:
			var v = file.get_value("profil",key,data[key])
			if typeof(v)==typeof(data[key]): data[key]=v
	var limits={"hero":HEROES.size(),"variant":COSTUMES.size(),"mode":MODES.size(),"difficulty":DIFF.size(),"light":LIGHT.size(),"quality":GRAPHICS.size()}
	for key in limits:
		data[key] = clampi(data[key],0,limits[key]-1)
	data.pad_bindings = _validated_pad(data.pad_bindings)
	return data

static func save_profile(data,path=SAVE):
	var file = ConfigFile.new()
	for key in data: file.set_value("profil",key,data[key])
	return file.save(path)

static func pad_name(code):
	return PAD_NAMES.get(code,"?")

static func pad_trigger(axis):
	if axis==JOY_AXIS_TRIGGER_LEFT: return PAD_LT
	if axis==JOY_AXIS_TRIGGER_RIGHT: return PAD_RT
	return -1

static func pad_code(event):
	if event is InputEventJoypadButton and event.pressed and PAD_NAMES.has(event.button_index):
		return event.button_index
	if event is InputEventJoypadMotion and event.axis_value>.6:
		return pad_trigger(event.axis)
	return -1

static func _validated_pad(saved):
	# Une touche inconnue ou en double ne doit jamais rendre une action inaccessible.
	var bindings=PAD_DEFAULT.duplicate()
	if not saved is Dictionary: return bindings
	var used={}
	for action in PAD_DEFAULT:
		var code=saved.get(action)
		if typeof(code)!=TYPE_INT or not PAD_NAMES.has(code) or used.has(code):
			return PAD_DEFAULT.duplicate()
		used[code]=true
		bindings[action]=code
	return bindings

static func pad_bind(settings,action,code):
	if not PAD_DEFAULT.has(action) or typeof(code)!=TYPE_INT or not PAD_NAMES.has(code): return false
	var bindings=_validated_pad(settings.get("pad_bindings"))
	var previous=bindings.find_key(code)
	if previous!=null: bindings[previous]=bindings[action]
	bindings[action]=code
	settings.pad_bindings=bindings
	controls(bindings)
	return true

static func pad_reset(settings):
	settings.pad_bindings=PAD_DEFAULT.duplicate()
	controls(settings.pad_bindings)

static func _axis_event(axis,value):
	var event=InputEventJoypadMotion.new()
	event.device=-1
	event.axis=axis
	event.axis_value=value
	return event

static func controls(saved=PAD_DEFAULT):
	var bindings=_validated_pad(saved)
	var keys={
		"marche":[KEY_X], "epaule":[KEY_B], "avant":[KEY_Z,KEY_W,KEY_UP], "arriere":[KEY_S,KEY_DOWN],
		"gauche":[KEY_Q,KEY_A,KEY_LEFT], "droite":[KEY_D,KEY_RIGHT], "saut":[KEY_SPACE], "sprint":[KEY_SHIFT],
		"recharge":[KEY_R], "baisse":[KEY_CTRL,KEY_C], "roulade":[KEY_ALT,KEY_F], "agir":[KEY_E], "camera":[KEY_V],
		"centre":[KEY_T], "arme":[KEY_TAB], "pause":[KEY_ESCAPE,KEY_P], "tir":[], "vise":[], "carte":[KEY_M]
	}
	var axes={"avant":[JOY_AXIS_LEFT_Y,-1],"arriere":[JOY_AXIS_LEFT_Y,1],"gauche":[JOY_AXIS_LEFT_X,-1],"droite":[JOY_AXIS_LEFT_X,1]}
	# Ne toucher qu'aux actions de jeu. Les commandes de navigation ui_* restent fixes.
	for action in keys:
		if InputMap.has_action(action):
			if Input.is_action_pressed(action): Input.action_release(action)
			InputMap.action_erase_events(action)
		else:
			InputMap.add_action(action,.22)
		for key in keys[action]:
			var event=InputEventKey.new()
			event.keycode=key
			InputMap.action_add_event(action,event)
		if axes.has(action):
			InputMap.action_add_event(action,_axis_event(axes[action][0],axes[action][1]))
		if action in ["tir","vise"]:
			var mouse=InputEventMouseButton.new()
			mouse.button_index=MOUSE_BUTTON_LEFT if action=="tir" else MOUSE_BUTTON_RIGHT
			InputMap.action_add_event(action,mouse)
		if not bindings.has(action): continue
		var code=bindings[action]
		if code in [PAD_LT,PAD_RT]:
			InputMap.action_add_event(action,_axis_event(JOY_AXIS_TRIGGER_LEFT if code==PAD_LT else JOY_AXIS_TRIGGER_RIGHT,1.))
		else:
			var button=InputEventJoypadButton.new()
			button.device=-1
			button.button_index=code
			InputMap.action_add_event(action,button)
