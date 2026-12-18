extends RefCounted
## Les commandes de menu restent fixes même si le joueur échange A, B ou Menu.
const R=preload("res://jeu/regles.gd")
const DIRECTIONS={JOY_BUTTON_DPAD_UP:SIDE_TOP, JOY_BUTTON_DPAD_DOWN:SIDE_BOTTOM,
	JOY_BUTTON_DPAD_LEFT:SIDE_LEFT, JOY_BUTTON_DPAD_RIGHT:SIDE_RIGHT}
var origine="accueil"
var choix=""
var avis=""
var etat_texte
var validation=-1
var axe_menu=-1
var repetition=0.
var attente=0.
var colonnes=R.PAD_DEFAULT.keys()

func quitter_ecran():
	etat_texte=null
	relacher()

func relacher():
	validation=-1
	axe_menu=-1

func etat(m):
	if not is_instance_valid(etat_texte): return
	var appareils=Input.get_connected_joypads()
	etat_texte.text="Manette connectée" if appareils.size() else "Aucune manette détectée"
	etat_texte.add_theme_color_override("font_color",m.MINT if appareils.size() else m.MILK)

func boutons(m):
	m.heading("MANETTE")
	etat_texte=m.headline(795,100,"",18,m.MILK,350,true,m.FIN)
	etat(m)
	m.headline(148,185,"Choisis une action, puis appuie sur le bouton que tu veux utiliser.",20,m.MILK,1050,false,m.FIN)
	for i in colonnes.size():
		var action=colonnes[i]
		var nom=R.PAD_LABELS[action]
		var x=150+(i/7)*539
		var y=235+(i%7)*58
		var b=m.button(x,y,490,47,nom,func():
			choix=action
			m.show_panel("affectation"),0,19)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		var touche=m.game.pad_text(action)
		var pastille=Label.new()
		pastille.text=touche
		pastille.size=Vector2(144,33)
		pastille.position=Vector2(334,7)
		pastille.mouse_filter=Control.MOUSE_FILTER_IGNORE
		pastille.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		pastille.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		pastille.add_theme_font_override("font",m.FORT)
		pastille.add_theme_font_size_override("font_size",17)
		pastille.add_theme_color_override("font_color",m.MINT if m.game.settings.pad_bindings[action]!=R.PAD_DEFAULT[action] else m.MILK)
		var fond=StyleBoxFlat.new()
		fond.bg_color=m.INK
		fond.set_corner_radius_all(8)
		pastille.add_theme_stylebox_override("normal",fond)
		b.add_child(pastille)
	var ligne="Un bouton déjà pris échange sa place avec l’ancien." if avis.is_empty() else avis
	m.headline(150,650,ligne,18,m.MINT,1040,true,m.FORT)
	m.headline(150,684,"Dans les menus, la croix ou le stick gauche déplace le choix. A valide et B revient en arrière.",17,m.MILK,1040,true,m.FIN)
	avis=""
	m.done(733)
	m.button(742,733,421,57,"Rétablir les boutons d’origine",func():m.show_panel("restaurer"),3,20)

func attendre(m):
	m.heading("CHANGER DE BOUTON")
	m.headline(143,254,R.PAD_LABELS[choix],42,m.MINT,1064,true)
	m.headline(143,360,"Appuie sur le bouton ou la gâchette de ton choix.",28,m.MILK,1064,true,m.FORT)
	m.headline(143,441,"Pour annuler, appuie sur "+m.game.pad_text(choix)+" ou sur Échap.",20,m.MILK,1064,true,m.FIN)
	m.headline(143,504,"Si tu changes un bouton déjà pris, les deux actions s’échangent.",18,m.MINT,1064,true,m.FIN)
	m.button(489,650,374,60,"Annuler",m.back,2,22)
	attente=12.

func confirmer(m):
	m.heading("BOUTONS D’ORIGINE")
	m.headline(142,307,"Rétablir les 14 boutons de départ ?",33,m.MILK,1070,true)
	m.headline(142,395,"Tes autres réglages et tes médailles seront conservés.",22,m.MINT,1070,true,m.FIN)
	m.button(260,561,380,62,"Annuler",m.back,2,22)
	m.button(702,561,380,62,"Rétablir les boutons",func():
		R.pad_reset(m.game.settings)
		m.game.save()
		avis="Les boutons d’origine sont rétablis."
		m.show_panel("manette",0),1,22)

func annuler(m):
	var retour=colonnes.size()+1 if m.panel=="restaurer" else colonnes.find(choix)
	avis="Aucun changement."
	m.show_panel("manette",retour)

func affecter(m,code):
	var d=m.game.settings
	if d.pad_bindings[choix]==code:
		annuler(m)
		return
	var autre=d.pad_bindings.find_key(code)
	if not R.pad_bind(d,choix,code): return
	m.game.save()
	avis=R.PAD_LABELS[choix]+"  ·  "+m.game.pad_text(choix)
	if autre!=null: avis+="       /       "+R.PAD_LABELS[autre]+"  ·  "+m.game.pad_text(autre)
	m.show_panel("manette",colonnes.find(choix))

# Les quatre directions suivent les lignes visibles, y compris les boutons du bas.
func voisins(m):
	var lignes=[]
	match m.panel:
		"manette":
			for i in 7: lignes.append([i,i+7])
			lignes.append([14,15])
		"modes": lignes=[[0],[1],[2],[3,4,5,6],[7,8]]
		"options": lignes=[[0,1,10,11],[2,3,12,13],[4,5,14,15],[6,7,16,17],[8,9,18,19],[20,21]]
		"restaurer","aide":
			if m.buttons.size()==2: lignes=[[0,1]]
	if lignes.is_empty(): return
	for y in lignes.size():
		var l=lignes[y]
		for x in l.size():
			var b=m.buttons[l[x]]
			b.focus_neighbor_left=m.buttons[l[posmod(x-1,l.size())]].get_path()
			b.focus_neighbor_right=m.buttons[l[(x+1)%l.size()]].get_path()
			for delta in [-1,1]:
				var vers=lignes[posmod(y+delta,lignes.size())]
				var col=mini(floori((x+.5)*vers.size()/l.size()),vers.size()-1)
				if vers.size()==4 and l.size()==1: col=0
				b.set_focus_neighbor(SIDE_TOP if delta<0 else SIDE_BOTTOM,m.buttons[vers[col]].get_path())

func deplacer(m,sens):
	if m.buttons.is_empty(): return
	var b=m.buttons[clampi(m.focus_index,0,m.buttons.size()-1)]
	var chemin=b.get_focus_neighbor(sens)
	if not chemin.is_empty(): b.get_node(chemin).grab_focus()

func actualiser(m,dt):
	if m.panel=="affectation":
		attente-=dt
		if attente<=0.: annuler(m)
	elif axe_menu!=-1:
		repetition-=dt
		if repetition<=0.:
			deplacer(m,axe_menu)
			repetition=.18

func entree(m,e):
	var bouton=e is InputEventJoypadButton
	var axe=e is InputEventJoypadMotion
	if m.panel=="affectation":
		if (e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE) or (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_RIGHT):
			annuler(m)
			return true
		var code=R.pad_code(e)
		if code>=0: affecter(m,code)
		return bouton or axe
	if bouton:
		if e.button_index in DIRECTIONS and e.pressed: deplacer(m,DIRECTIONS[e.button_index])
		elif e.button_index in [JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START]:
			if e.pressed:
				validation=e.button_index
			elif validation==e.button_index:
				validation=-1
				if e.button_index==JOY_BUTTON_A:
					var b=m.buttons[m.focus_index]
					if not b.disabled: b.pressed.emit()
				else: m.back()
		return true
	if axe:
		if e.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
			var horizontal=e.axis==JOY_AXIS_LEFT_X
			if absf(e.axis_value)>.62:
				var sens=(SIDE_LEFT if e.axis_value<0. else SIDE_RIGHT) if horizontal else (SIDE_TOP if e.axis_value<0. else SIDE_BOTTOM)
				if axe_menu!=sens:
					axe_menu=sens
					repetition=.41
					deplacer(m,sens)
			elif absf(e.axis_value)<.35 and horizontal==(axe_menu in [SIDE_LEFT,SIDE_RIGHT]):
				axe_menu=-1
		return true
	return false
