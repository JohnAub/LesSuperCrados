extends RefCounted

const Rules = preload("res://jeu/regles.gd")
const ORDER = [3, 0, 1, 2]
const LEVELS = ["Petit héros", "Super-héros", "Légende du caca", "Très facile"]
const MODES = ["La grande bataille", "La guerre des quartiers", "Promenade libre"]
const SENTENCES = [
	"Les adversaires vont plus vite et visent mieux qu’en Très facile.",
	"Les adversaires vont plus vite et visent mieux qu’en Petit héros.",
	"Les adversaires sont les plus rapides et visent le mieux.",
	"Les adversaires sont les plus lents et visent le moins bien.",
]
const ACTIVE = "L’aide à la visée est activée."
const INACTIVE = "L’aide à la visée est coupée."
const MARKER = "SÉLECTIONNÉ"
const PLAY = "JOUER !"

var game
var menu
var suite
var errors: Array[String] = []

func run(runner):
	suite = runner
	game = runner.g
	menu = game.menu
	var original = game.settings
	var pad = game.pad
	var device = game.manette_active
	game.settings = original.duplicate(true)
	for scenario in [ac1_battle_copy, ac2_aim_assist, ac3_mouse_and_pad,
			ac4_free_walk, ac5_saved_profiles, ac6_layout]:
		errors.clear()
		await scenario.call()
		var result = str(scenario.get_method())
		if errors:
			result += " (%d mismatches) %s" % [errors.size(), errors[0]]
		suite.check(errors.is_empty(), result)
	game.settings = original
	game.pad = pad
	game.manette_active = device
	menu.show_panel("accueil")

func expected(mode, level, assisted) -> String:
	var battle = SENTENCES[level] + " " + (ACTIVE if assisted else INACTIVE)
	if mode == 2:
		return "En Promenade libre, tu joues sans adversaires.\nEn bataille, l" + battle.substr(1)
	return battle

func configure(mode, level, assisted):
	game.settings.mode = mode
	game.settings.difficulty = level
	game.settings.help = assisted
	menu.show_panel("modes")

func button(title) -> Button:
	for item in menu.buttons:
		if item.text == title and item.is_visible_in_tree():
			return item
	errors.append("Missing button " + title)
	return null

func choose(title):
	var target = button(title)
	if target:
		target.pressed.emit()

func labels(marker: bool) -> Array[Label]:
	var matches: Array[Label] = []
	for item in menu.find_children("*", "Label", true, false):
		if not item.is_visible_in_tree(): continue
		if marker and item.text == MARKER:
			matches.append(item)
		elif not marker and item.text != MARKER and item.get_global_rect().position.y >= 539:
			matches.append(item)
	matches.sort_custom(func(a, b): return a.global_position.y < b.global_position.y)
	return matches

func description() -> String:
	var lines = PackedStringArray()
	for item in labels(false):
		lines.append(item.text)
	return "\n".join(lines)

func verify_state(mode, level, assisted, action):
	var context = "%s mode=%d level=%d help=%s" % [action, mode, level, assisted]
	if [game.settings.mode, game.settings.difficulty, game.settings.help] != [mode, level, assisted]:
		errors.append(context + " wrong settings")
	var markers = labels(true)
	var target = button(LEVELS[level])
	if markers.size() != 1 or not target:
		errors.append(context + " missing or duplicate marker")
	else:
		var rect = target.get_global_rect()
		var mark = markers[0].get_global_rect()
		if mark.position.y < rect.end.y or absf(mark.get_center().x - rect.get_center().x) > rect.size.x / 2:
			errors.append(context + " misplaced marker")
	var actual = description()
	if actual != expected(mode, level, assisted):
		errors.append(context + " got " + actual.c_escape())

func ac1_battle_copy():
	for mode in [0, 1]:
		for level in ORDER:
			for assisted in [false, true]:
				configure(mode, level, assisted)
				await suite.frames(1)
				if description() != expected(mode, level, assisted):
					errors.append("%s / %s got %s" % [MODES[mode], LEVELS[level], description()])

func ac2_aim_assist():
	for level in ORDER:
		for assisted in [false, true]:
			for previous in [level, (level + 1) % 4]:
				configure(0, previous, assisted)
				await suite.frames(1)
				check_help(assisted, "open")
				choose(LEVELS[level])
				await suite.frames(1)
				check_help(level == 3 or assisted, "confirm")

func check_help(assisted, action):
	if game.settings.help != assisted:
		errors.append(action + " wrong help setting")
	if not description().ends_with(ACTIVE if assisted else INACTIVE):
		errors.append(action + " wrong help suffix: " + description())

func ac3_mouse_and_pad():
	var viewport = menu.get_viewport()
	for mode in 3:
		configure(mode, 2, false)
		await suite.frames(1)
		var previous = 2
		var assisted = false
		game.pad = false
		for controller in [false, true]:
			for level in ([2, 1, 0, 3] if controller else ORDER):
				var target = button(LEVELS[level])
				if not target: continue
				var point = target.get_global_rect().get_center()
				if controller:
					target.grab_focus()
				else:
					var motion = InputEventMouseMotion.new()
					motion.position = point
					viewport.push_input(motion, true)
				await suite.frames(1)
				if not controller and not target.is_hovered():
					errors.append("Mouse missed " + target.text)
				verify_state(mode, previous, assisted, "focus" if controller else "hover")
				for down in [true, false]:
					if controller:
						var pad = InputEventJoypadButton.new()
						pad.button_index = JOY_BUTTON_A
						pad.pressed = down
						viewport.push_input(pad, true)
					else:
						var click = InputEventMouseButton.new()
						click.position = point
						click.button_index = MOUSE_BUTTON_LEFT
						click.pressed = down
						viewport.push_input(click, true)
				await suite.frames(1)
				verify_state(mode, level, true, "pad" if controller else "click")
				previous = level
				assisted = true # The first click selects Très facile.

func ac4_free_walk():
	for battle in [0, 1]:
		for level in ORDER:
			for assisted in [false, true]:
				configure(battle, level, assisted)
				choose(MODES[2])
				await suite.frames(1)
				verify_state(2, level, assisted, "enter")
				var next = (level + 1) % 4
				choose(LEVELS[next])
				await suite.frames(1)
				verify_state(2, next, assisted or next == 3, "change")
				choose(MODES[battle])
				await suite.frames(1)
				verify_state(battle, next, assisted or next == 3, "return")

func ac5_saved_profiles():
	var path = "user://difficulty-%s.cfg" % OS.get_process_id()
	for mode in 3:
		for level in ORDER:
			for assisted in [false, true]:
				configure(mode, level, assisted)
				if level == 3 and not assisted:
					game.settings.help = true
					menu.show_panel("options")
					menu.buttons[18].pressed.emit() # Aim assist minus
				if Rules.save_profile(game.settings, path) != OK:
					errors.append("Cannot save test profile")
					return
				for reload in [false, true]:
					choose("Retour")
					if reload:
						game.settings = Rules.read_profile(path)
						menu.show_panel("accueil")
					choose("Modes et difficulté")
					await suite.frames(1)
					verify_state(mode, level, assisted, "reload" if reload else "reopen")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

# AC7 requires separate visual inspection of Vulkan captures for both focus positions.
func ac6_layout():
	for mode in 3:
		for level in ORDER:
			for assisted in [false, true]:
				configure(mode, level, assisted)
				await suite.frames(12)
				check_layout()

func check_layout():
	var markers = labels(true)
	var copy = labels(false)
	var play = button(PLAY)
	var back = button("Retour")
	if markers.size() != 1 or copy.is_empty() or not play or not back:
		errors.append("Incomplete layout")
		return
	var marker = markers[0]
	var mark = marker.get_global_rect()
	var controls = [marker, play, back] + copy
	for title in LEVELS:
		var target = button(title)
		if not target: continue
		controls.append(target)
		if target.get_global_rect().end.y > mark.position.y:
			errors.append(title + " extends below marker top")
	for item in copy:
		var rect = item.get_global_rect()
		if rect.position.y < mark.end.y or rect.end.y > 715:
			errors.append("Description outside vertical bounds")
	var occupied = {}
	for item in controls:
		var rect = item.get_global_rect()
		if not rect.has_area() or not Rect2(0, 0, 1440, 900).encloses(rect):
			errors.append(item.text + " outside window")
		for other in occupied:
			if rect.intersects(other):
				errors.append(item.text + " overlaps " + occupied[other])
		occupied[rect] = item.text
		if item != back:
			check_text_fit(item)

func check_text_fit(item: Control):
	var font = item.get_theme_font("font")
	var size = item.get_theme_font_size("font_size")
	var spacing = 0
	if item is Label:
		spacing = item.get_theme_constant("line_spacing")
		if item.label_settings:
			font = item.label_settings.font if item.label_settings.font else font
			size = item.label_settings.font_size
			spacing = item.label_settings.line_spacing
	var lines = item.text.split("\n")
	var height = font.get_height(size) * lines.size()
	var styles = ["normal"]
	if item is Label:
		height += spacing * (lines.size() - 1)
		if item.visible_characters >= 0 and item.visible_characters < item.text.length():
			errors.append("Hidden characters in " + item.text)
		if item.lines_skipped or (item.max_lines_visible >= 0 and item.max_lines_visible < lines.size()):
			errors.append("Hidden lines in " + item.text)
	else:
		styles.append("focus")
	for style in styles:
		var available = item.size - item.get_theme_stylebox(style).get_minimum_size()
		if height > available.y:
			errors.append("Too tall: " + item.text)
		for line in lines:
			if font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > available.x:
				errors.append("Too wide: " + line)
