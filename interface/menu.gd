extends Control
## Interface en unités logiques 1440 × 900. Chaque choix est un Button accessible au clavier.
const R=preload("res://jeu/regles.gd")
const GROS=preload("res://interface/Montserrat-BlackItalic.otf")
const FORT=preload("res://interface/Montserrat-ExtraBold.otf")
const FIN=preload("res://interface/Montserrat-Bold.otf")
const LOGO=preload("res://interface/logo.png")
const INK=Color("111b40")
const NIGHT=Color("101c3bf5")
const BLUE=Color("0a92d9")
const MINT=Color("60f4dd")
const YELLOW=Color("ffdf35")
const MILK=Color("fffbee")
const RED=Color("ec3542")
var game
var panel=""
var buttons=[]
var logo
var time=0.
var previous=""
var meter=[]
var focus_index=0
var reglages_pad=preload("res://interface/commandes.gd").new()

func _ready():
	size=Vector2(1440,900)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func clear():
	reglages_pad.quitter_ecran()
	hide()
	for c in get_children():
		remove_child(c)
		c.queue_free()
	buttons.clear()
	meter.clear()
	logo=null
	panel=""

func _process(dt):
	if not visible or not game: return
	time+=dt
	reglages_pad.actualiser(self,dt)
	if logo: logo.rotation=sin(time*1.35)*.019-.035
	queue_redraw()

func headline(x,y,word,s,colour=MILK,width=1190,center=false,f=GROS):
	var l=Label.new()
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.text=word
	l.position=Vector2(x,y)
	l.size=Vector2(width,s*1.36)
	l.add_theme_font_override("font",f)
	l.add_theme_font_size_override("font_size",s)
	l.add_theme_color_override("font_color",colour)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER if center else HORIZONTAL_ALIGNMENT_LEFT
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	add_child(l)
	return l

func card(c:Color,outline=INK,shadow=true,r=13):
	var st=StyleBoxFlat.new()
	st.bg_color=c
	st.border_color=outline
	st.set_border_width_all(3)
	st.set_corner_radius_all(r)
	st.shadow_color=Color(INK,.78)
	st.shadow_size=1 if shadow else 0
	st.shadow_offset=Vector2(2,4 if shadow else 0)
	st.skew=Vector2(.095,0.)
	st.content_margin_left=22.
	st.content_margin_right=22.
	return st

func button(x,y,w,h,word,cb,kind=0,s=22):
	var b=Button.new()
	b.position=Vector2(x,y)
	b.custom_minimum_size=Vector2(w,h)
	b.size=Vector2(w,h)
	b.text=word
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",GROS if kind==1 else FORT)
	b.add_theme_font_size_override("font_size",s)
	var normal=[MILK,YELLOW,BLUE,INK,RED,MINT][kind]
	var active=[YELLOW,MINT,MINT,BLUE,YELLOW,YELLOW][kind]
	b.add_theme_stylebox_override("normal",card(normal,INK if kind!=3 else MILK))
	b.add_theme_stylebox_override("focus",card(active,MILK,true))
	b.add_theme_stylebox_override("hover",card(active,MILK,true))
	b.add_theme_stylebox_override("pressed",card(MINT,INK,false))
	b.add_theme_color_override("font_color",INK if kind in [0,1,5] else MILK)
	for key in ["hover","pressed","focus","hover_pressed"]:
		b.add_theme_color_override("font_"+key+"_color",MILK if kind==3 else INK)
	b.pivot_offset=Vector2(w,h)*.5
	var index=buttons.size()
	var period=panel
	b.mouse_entered.connect(func():
		if b.is_inside_tree() and panel==period and not game.pad: b.grab_focus())
	b.focus_entered.connect(func():
		focus_index=index
		if time>.23: Son.play("clic")
		b.create_tween().tween_property(b,"scale",Vector2(1.038,1.038),.12).set_trans(Tween.TRANS_BACK))
	b.focus_exited.connect(func():
		if b.is_inside_tree(): b.create_tween().tween_property(b,"scale",Vector2.ONE,.09))
	b.pressed.connect(func():
		Son.play("choix")
		cb.call())
	add_child(b)
	buttons.append(b)
	return b

func show_panel(which,focus=0):
	previous=panel
	if which=="manette" and panel in ["accueil","options","pause"]:
		reglages_pad.origine=panel
	clear()
	panel=which
	time=0.
	show()
	match which:
		"accueil": homepage()
		"pause": paused()
		"heros": choose()
		"costumes": costumes()
		"modes": modes()
		"options": options()
		"aide": help_book()
		"resultat": endgame()
		"medailles": trophies()
		"manette": reglages_pad.boutons(self)
		"affectation": reglages_pad.attendre(self)
		"restaurer": reglages_pad.confirmer(self)
	if buttons:
		for i in buttons.size():
			var b=buttons[i]
			b.focus_neighbor_top=buttons[posmod(i-1,buttons.size())].get_path()
			b.focus_neighbor_bottom=buttons[(i+1)%buttons.size()].get_path()
		reglages_pad.voisins(self)
		buttons[clampi(focus,0,buttons.size()-1)].grab_focus()
	modulate.a=0.
	create_tween().tween_property(self,"modulate:a",1.,.15)

func entree_manette(e):
	return reglages_pad.entree(self,e)

func etat_manette():
	reglages_pad.etat(self)

func _draw():
	if not game or not visible: return
	if panel=="accueil":
		for x in range(0,796,4):
			draw_rect(Rect2(x,0,4,900),Color(INK,.68*pow(1.-x/800.,1.6)))
		for i in 45:
			for j in 17:
				draw_circle(Vector2(5+j*18+(i%2)*8,i*21),3.*(1.-j/17.),Color(MILK,.17))
		draw_colored_polygon(PackedVector2Array([Vector2(942,832),Vector2(1440,804),Vector2(1440,900),Vector2(905,900)]),INK)
		draw_line(Vector2(942,832),Vector2(1440,804),YELLOW,5,true)
	else:
		draw_rect(Rect2(0,0,1440,900),Color(.018,.04,.14,.12 if panel in ["heros","resultat","costumes"] else .42))
		var w=694 if panel in ["heros","costumes","pause","resultat"] else 1190
		draw_style_box(card(NIGHT,MILK,true,31),Rect2(82,60,w,770))
		draw_line(Vector2(136,169),Vector2(52+w,169),Color("43739d"),2.)
		for i in 13:
			draw_circle(Vector2(w-94+i*11,97),4.-i*.22,Color("3fafcf"))
	if panel=="resultat" and game.won:
		for i in 120:
			var p=Vector2(fmod(i*193.,1440.),fmod(i*81.+time*(57.+i%10*5.),900.))
			draw_line(p,p+Vector2(sin(time*6.+i)*8,6),[YELLOW,MINT,RED,Color.WHITE][i%4],4,true)

func homepage():
	logo=TextureRect.new()
	logo.texture=LOGO
	logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.size=Vector2(538,359)
	logo.position=Vector2(36,14)
	logo.pivot_offset=logo.size*.5
	logo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(logo)
	button(108,383,378,74,"JOUER !",func(): game.start(),1,39)
	var pages=["heros","costumes","modes","manette","aide","options"]
	var words=["Choisir mon héros","Personnalisation","Modes et difficulté","Manette","Comment jouer","Options"]
	for i in pages.size():
		var page=pages[i]
		button(112-i*3,470+i*53,364,44,words[i],func():show_panel(page),0,21)
	button(94,794,364,45,"Quitter",func():get_tree().quit(),3,21)
	headline(968,841,R.MODES[game.settings.mode].to_upper(),23,YELLOW,452,true)
	var niveau=R.DIFF[game.settings.difficulty]
	if game.settings.difficulty==R.TRES_FACILE and game.settings.help: niveau+="  ·  Visée assistée"
	headline(968,871,niveau,17,MILK,452,true,FIN)

func back():
	match panel:
		"accueil": buttons[-1].grab_focus()
		"pause": game.resume()
		"resultat": game.title()
		"medailles": show_panel("costumes")
		"affectation","restaurer": reglages_pad.annuler(self)
		"manette":
			var page=reglages_pad.origine
			show_panel(page,{"options":21,"accueil":4,"pause":2}[page])
		_:
			game.save()
			show_panel("pause" if game.state=="pause" else "accueil")

func heading(t):
	headline(151,87,t,45,YELLOW)

func done(y=729):
	button(151,y,256,57,"Retour",back,2,23)

func paused():
	heading("PETITE PAUSE")
	headline(146,199,R.MODES[game.mode],26,MINT)
	button(143,274,490,71,"REPRENDRE",game.resume,1,32)
	button(143,361,490,54,"Options",func():show_panel("options"))
	button(143,428,490,54,"Manette",func():show_panel("manette"))
	button(143,495,490,54,"Comment jouer",func():show_panel("aide"))
	button(143,562,490,54,"Revenir sur la place",game.rescue)
	button(143,629,490,54,"Recommencer",func():game.start(game.tutorial>=0))
	button(143,707,490,54,"Menu principal",game.title,3)

func choose():
	heading("MON HÉROS")
	for i in 6:
		button(147,201+i*70,488,55,R.HEROES[i],func():
			game.settings.hero=i
			change_look()
			show_panel("heros",i),5 if game.settings.hero==i else 0,23)
	headline(144,639,"« "+R.QUIPS[game.settings.hero]+" »",21,MILK,499,true,FIN)
	done()

func change_look():
	game.player.skin.setup(game.settings.hero,game.settings.variant)
	game.player.hero=game.settings.hero
	game.save()

func costumes():
	heading("MON DÉGUISEMENT")
	headline(145,198,"Tes trois premières médailles donnent une couleur.",19,MINT,520,false,FIN)
	for i in 4:
		var opened=i<=game.settings.badges.size()
		var txt=R.COSTUMES[i] if opened else "%d médaille%s à gagner" % [i-game.settings.badges.size(),"s" if i-game.settings.badges.size()>1 else ""]
		button(148,264+i*76,486,58,txt,func():
			if i>game.settings.badges.size(): show_panel("medailles")
			else:
				game.settings.variant=i
				change_look()
				show_panel("costumes",i),1 if game.settings.variant==i else (0 if opened else 3),23)
	button(147,605,487,60,"Mes médailles   %d / 8" % game.settings.badges.size(),func():show_panel("medailles"),5)
	done()

func trophies():
	heading("MES MÉDAILLES")
	for i in R.BADGES.size():
		var have=i in game.settings.badges
		headline(151,190+i*60,("★   " if have else "–   ")+R.BADGES[i],23,YELLOW if have else MILK,433,false,FORT)
		headline(595,192+i*60,R.BADGE_TEXT[i],21,MINT if have else Color("baccdf"),560,false,FIN)
	done()

func modes():
	heading("MODES ET DIFFICULTÉ")
	for i in 3:
		button(151,193+i*98,446,68,R.MODES[i],func():
			game.settings.mode=i
			game.save()
			show_panel("modes",i),1 if game.settings.mode==i else 0,25)
		var desc=headline(637,193+i*98,R.OBJECTIVES[i],20,MILK,537,false,FIN)
		desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
		desc.size.y=68
	headline(151,487,"Difficulté",25,MINT)
	var ordre=[R.TRES_FACILE,0,1,2]
	for i in ordre.size():
		var niveau=ordre[i]
		var actif=game.settings.difficulty==niveau
		button(151+i*264,539,244,56,R.DIFF[niveau],func():
			game.settings.difficulty=niveau
			if niveau==R.TRES_FACILE: game.settings.help=true
			game.save()
			show_panel("modes",i+3),5 if actif else 0,19)
		if actif: headline(151+i*264,602,"SÉLECTIONNÉ",14,MINT,244,true,FORT)
	# Même ordre que R.DIFF dans le profil.
	const COMPORTEMENTS=[
		"vont plus vite et visent mieux qu’en Très facile.",
		"vont plus vite et visent mieux qu’en Petit héros.",
		"sont les plus rapides et visent le mieux.",
		"sont les plus lents et visent le moins bien.",
	]
	var promenade=game.settings.mode==2
	var description="En Promenade libre, tu joues sans adversaires.\nEn bataille, les adversaires " if promenade else "Les adversaires "
	description+=COMPORTEMENTS[game.settings.difficulty]
	description+=" L’aide à la visée est activée." if game.settings.help else " L’aide à la visée est coupée."
	headline(145,635,description,17 if promenade else 19,MILK,1055,true,FIN).size.y=62
	done()
	button(855,715,314,71,"JOUER !",func():game.start(),1,31)

func options():
	heading("OPTIONS")
	var d=game.settings
	var keys=["quality","light","cap","scale","fullscreen","music","sounds","voice","sensitivity","help"]
	var words=["Graphismes","Lumière","Images par seconde","Résolution 3D","Plein écran","Musique","Bruitages","Voix","Sensibilité","Aide à la visée"]
	for i in keys.size():
		var key=keys[i]
		var x=154+(i/5)*544
		var y=192+i%5*99
		headline(x,y,words[i],18,MINT,420,false,FIN)
		var val=str(roundi(float(d[key])*100.))+" %"
		if key=="quality": val=R.GRAPHICS[d.quality]
		if key=="light": val=R.LIGHT[d.light]
		if key in ["fullscreen","help"]: val="Oui" if d[key] else "Non"
		if key=="cap": val=str(d.cap) if d.cap else "Sans limite"
		var w=buttons.size()
		button(x,y+34,66,46,"−",func():adjust(key,-1,w),2,23)
		headline(x+69,y+38,val,21,MILK,323,true,FORT)
		button(x+397,y+34,66,46,"+",func():adjust(key,1,w+1),2,23)
	done()
	button(742,724,421,61,"Configurer la manette",func():show_panel("manette"),1,23)

func adjust(key,direction,index):
	var d=game.settings
	match key:
		"quality","light":
			d[key]=posmod(d[key]+direction,4)
			if key=="quality": d.scale=[.65,.8,.9,1.][d.quality]
		"fullscreen","help": d[key]=not d[key]
		"cap": d.cap=[30,60,0][posmod([30,60,0].find(d.cap)+direction,3)]
		"scale":d.scale=clampf(d.scale+direction*.05,.5,1.)
		"sensitivity":d.sensitivity=clampf(d.sensitivity+direction*.1,.2,2.)
		_: d[key]=clampf(d[key]+direction*.1,0.,1.)
	game.apply_options()
	game.save()
	show_panel("options",index)

func help_book():
	heading("COMMENT JOUER")
	var t={}
	for action in R.PAD_DEFAULT: t[action]=game.pad_text(action)
	var rows=[
		["Bouger et regarder","Z Q S D  +  souris","Sticks gauche et droit"],
		["Sprinter et sauter","Maj  /  Espace",t.sprint+"  /  "+t.saut],
		["Viser et tirer","Clic droit  /  clic gauche",t.vise+"  /  "+t.tir],
		["Recharger et changer","R  /  molette ou 1 à 5",t.recharge+"  /  "+t.arme],
		["Grimper, agir, aspirer","E  ·  maintenir pour aspirer",t.agir],
		["Se baisser et ramper","Maintenir Ctrl ou C","Maintenir "+t.baisse],
		["Glisser et rouler","Ctrl en sprint  /  F",t.baisse+" en sprint  /  "+t.roulade],
		["Vue et recentrage","V  /  T",t.camera+"  /  "+t.centre],
		["Carte et pause","M  /  Échap",t.carte+"  /  "+t.pause],
		["Marcher et changer de côté","X  /  B","Stick doux  /  "+t.epaule]]
	for i in rows.size():
		for j in 3:
			var txt=rows[i][j]
			var taille=19 if FIN.get_string_size(txt,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x<350 else 16
			headline([153,493,846][j],194+i*44,txt,taille,MINT if j==0 else MILK,370,false,FIN)
	headline(153,654,"À sec ? Cherche une patte sur la carte. Au lavabo, suis les gestes à l’écran.",19,YELLOW,1060,false,FORT)
	done()
	if game.state=="menu": button(759,721,410,67,"ESSAYER LE TUTORIEL",func():game.start(true),1,24)

func endgame():
	heading("VICTOIRE !" if game.won else "AÏE, ÇA COLLE !")
	headline(142,196,game.winner+(" remportent la partie !" if game.mode==1 else " remporte la partie !"),22,MINT,550,false,FIN)
	if not game.won: headline(143,246,"La prochaine fois, prends un parapluie.",19,MILK,525,false,FIN)
	var k=game.player
	for i in 4:
		headline(148,323+58*i,["Touches réussies","Passages au lavabo","Tirs","Billes aspirées"][i],21,MILK,347,false,FIN)
		headline(522,316+58*i,str([k.score,k.washes,k.shots,k.collected][i]),30,YELLOW,100,true)
	button(147,593,482,71,"REJOUER",func():game.start(),1,34)
	button(147,705,482,59,"Menu principal",game.title,0)
