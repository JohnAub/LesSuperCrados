extends Control
const R=preload("res://jeu/regles.gd")
const F=preload("res://interface/Montserrat-ExtraBold.otf")
const H=preload("res://interface/Montserrat-BlackItalic.otf")
const INK=Color("111c42")
const CREAM=Color("fffbee")
const MINT=Color("6dffdb")
const SUN=Color("ffdc2f")
const RED=Color("ff5548")
const SKY=Color("2cc9ff")
const C=Vector2(720,450)
var game
var p
var plan=preload("res://interface/plan.gd").new()
var panel=StyleBoxFlat.new()

func _ready():
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	size=Vector2(1440,900)
	panel.set_corner_radius_all(15)
	panel.border_color=CREAM
	panel.set_border_width_all(3)
	panel.shadow_size=3
	panel.shadow_color=Color(INK,.64)
	panel.shadow_offset=Vector2(2,4)
	panel.skew=Vector2(.065,0.)

func box(x,y,w,h,col=Color("111c42ef")):
	panel.bg_color=col
	draw_style_box(panel,Rect2(x,y,w,h))

func words(at,t,s=20,color=CREAM,font=F,outline=0):
	var origin=at-Vector2(font.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,s).x*.5,-s*.35)
	if outline: draw_string_outline(font,origin,t,HORIZONTAL_ALIGNMENT_LEFT,-1,s,outline,INK)
	draw_string(font,origin,t,HORIZONTAL_ALIGNMENT_LEFT,-1,s,color)

func paw(center,r,col):
	draw_circle(center+Vector2.DOWN*r*.27,r*.59,col,true,-1,true)
	for a in [-1.17,-.41,.41,1.17]:
		draw_circle(center+Vector2.UP.rotated(a)*r*.85,r*.26,col,true,-1,true)

func tache(at:Vector2,r:float,phase:float):
	var contour=PackedVector2Array()
	for i in 84:
		var a=i*TAU/84.
		var taille=.77+.13*sin(3.*a+phase)+.08*cos(4.*a)+.22*pow(maxf(0.,cos(7.*a+phase)),5.)
		contour.append(at+Vector2(cos(a)*1.12,sin(a)*.89)*r*taille)
	var brun=Color("89401fef")
	var bord=Color("53264a")
	draw_colored_polygon(contour,brun)
	contour.append(contour[0])
	draw_polyline(contour,bord,4.,true)
	for s in [-.42,.19]:
		var haut=at+Vector2(s,.28)*r
		var bas=haut+Vector2.DOWN*r*(.61+.28*sin(s*13.+phase)+.17*clampf(1.48-game.crisis,0.,1.))
		var ep=r*(.062 if s<0. else .087)
		draw_line(haut,bas,bord,ep*2.+4.,true)
		draw_circle(bas,ep+3.,bord,true,-1,true)
		draw_line(haut,bas,brun,ep*2.,true)
		draw_circle(bas,ep+1.,brun,true,-1,true)
		draw_circle(bas+Vector2(-1,1)*ep*.36,ep*.38,Color("f7ad69"),true,-1,true)
	draw_arc(at+Vector2(-.09,-.09)*r,.47*r,3.54,4.35,12,Color("e79850"),r*.085,true)
	for i in 3:
		var d=Vector2.RIGHT.rotated(phase+.67*i)*r*(1.14+i*.14)
		draw_circle(at+d,4.+i*2.,brun,true,-1,true)

func place_nom(pos:Vector2,texte:String,taille:int,occupees:Array) -> Vector2:
	var demi=Vector2(F.get_string_size(texte,HORIZONTAL_ALIGNMENT_LEFT,-1,taille).x*.5+7.,taille*.64+4.)
	var candidat=pos
	# Réserver un couloir autour du réticule même pendant la visée à l'épaule.
	if absf(pos.x-C.x)<demi.x+57. and absf(pos.y-C.y)<demi.y+50.:
		candidat.y=C.y-demi.y-51.
	for j in 4:
		var limites=Rect2(candidat-demi,demi*2.)
		if limites.position.y<68. or limites.end.y>862.: break
		var libre=true
		for autre in occupees:
			if limites.intersects(autre): libre=false
		if libre:
			occupees.append(limites)
			return candidat
		candidat.y-=demi.y*2.+2.
	return Vector2.INF

func cible_accrochee() -> bool:
	if game.difficulty!=R.TRES_FACILE or not game.settings.help: return false
	var rival=game.gunner
	if not is_instance_valid(rival) or not rival.visible or rival.dirty or rival.immune>0.: return false
	var centre=rival.position+Vector3.UP*rival.stance*.60
	# Même si la caméra tourne entre deux pas de physique, ne pas signaler de cible masquée.
	return game.enemy(game.player,rival) and game.camera.is_position_in_frustum(centre) and game.trace(game.camera.position,centre,1).is_empty()

func consigne_tutoriel() -> String:
	var lecons=["Déplace-toi avec Z, Q, S et D","Saute avec Espace","Vise avec le clic droit","Tire avec le clic gauche","Recharge avec R","Suis la patte et maintiens E pour aspirer"]
	if not game.pad: return lecons[game.tutorial]
	if game.tutorial==0: return "Déplace le stick gauche"
	var action=["saut","vise","tir","recharge","agir"][game.tutorial-1]
	var messages=["Saute avec %s","Vise avec %s","Tire avec %s","Recharge avec %s","Suis la patte et maintiens %s pour aspirer"]
	return messages[game.tutorial-1] % game.pad_text(action)

func _draw():
	if not game or not is_instance_valid(game.player): return
	p=game.player
	if game.state=="panic":
		tache(Vector2(15,342),78.,.1)
		tache(Vector2(289,15),70.,1.2)
		tache(Vector2(1418,235),94.,2.15)
		tache(Vector2(1360,615),46.,3.1)
		tache(Vector2(55,819),69.,4.7)
	if game.state=="play":
		var panneaux=[Rect2(C-Vector2(57,50),Vector2(114,100))]
		for k in game.kids:
			if p==k or not k.visible or game.camera.is_position_behind(k.position): continue
			var d=k.position.distance_to(p.position)
			if d>17. or game.trace(game.camera.position,k.position+Vector3.UP*1.35,1): continue
			var pos=game.camera.unproject_position(k.position+Vector3.UP*1.94)
			if pos.x<215 or pos.x>1380 or pos.y<92: continue
			var col=SKY if game.mode==1 and k.team==0 else CREAM if game.mode!=1 else RED
			if k.dirty: col=SUN
			var texte=k.nick if k.dirty==0. else "BEURK !"
			var taille=clampi(int(21.-d*.42),13,18)
			pos=place_nom(pos,texte,taille,panneaux)
			if pos!=Vector2.INF: words(pos,texte,taille,col,F,6)
		var accroche=cible_accrochee() and game.flash<=0.
		var ret=SUN if game.flash>0. else (MINT if accroche else CREAM)
		var radius=7. if p.aiming else 11.
		if p.shot_time>0.: radius+=p.shot_time*35.
		for i in 4:
			var dir=Vector2.RIGHT.rotated(PI*.5*i+(.785 if game.flash>0 else 0.))
			var debut=C+dir*radius
			var fin=debut+dir*9.
			if accroche:
				var cote=dir.orthogonal()*6.
				var chevron=PackedVector2Array([fin-cote,debut,fin+cote])
				draw_polyline(chevron,INK,7.,true)
				draw_polyline(chevron,ret,3.8,true)
			else:
				draw_line(debut,fin,INK,5.6,true)
				draw_line(debut,fin,ret,3.,true)
		draw_circle(C,3.8,INK,true,-1,true)
		draw_circle(C,2.1,ret,true,-1,true)
	map_view(Input.is_action_pressed("carte"))
	ammo()
	points()
	if p.immune>0. and game.mode!=2:
		words(Vector2(1300,123),"Bouclier  %d s" % ceili(p.immune),17,MINT,F,6)
	if game.announce_clock>0.:
		var s=game.announce
		var w=maxf(315.,F.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+58.)
		var h=117-150.*(1.-smoothstep(0.,.26,minf(game.announce_clock,2.7-game.announce_clock)))
		box(720-w*.5,h-25,w,49,INK)
		words(Vector2(720,h),s,20,SUN)
	if game.tutorial>=0:
		var lecon="%d / 6    %s" % [game.tutorial+1,consigne_tutoriel()]
		var largeur=maxf(576.,F.get_string_size(lecon,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+52.)
		box(C.x-largeur*.5,179,largeur,54)
		words(Vector2(C.x,205),lecon,21,MINT)
	var tip=""
	var key=game.pad_text("agir") if game.pad else "E"
	if game.difficulty==R.TRES_FACILE and game.mode!=2 and game.state=="play" and game.elapsed<12. and p.shots==0:
		tip="Maintiens %s pour tirer" % (game.pad_text("tir") if game.pad else "le clic gauche")
	if p.sneaky: tip="Bien caché !"
	if game.town.prompt(p.position)!="": tip=key+"   "+game.town.prompt(p.position)
	if game.town.climb(p.position)!=null: tip=key+"   Grimper sur le toit"
	if game.fx.closest_dung(p.position):
		tip=key+"   Maintenir pour aspirer" if p.reserve<R.MAX_RESERVE else "Sac plein !"
	if p.reload_time>0.: tip="Ça recharge…"
	elif p.chamber<R.GUNS[p.weapon].cost and p.reserve+p.adapter>0: tip=(game.pad_text("recharge") if game.pad else "R")+"   Recharger"
	if not tip.is_empty():
		var largeur=maxf(386.,F.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+46.)
		box(C.x-largeur*.5,758,largeur,53)
		words(Vector2(720,784),tip,21,SUN)
	if p.reserve+p.adapter<=6 or game.tutorial==5:
		var to=game.nearest_park(p.position)-p.position
		var d=Vector2(to.x,to.z).rotated(game.cam_yaw).normalized()
		var pos=C+d*180.
		draw_circle(pos,26,INK,true,-1,true)
		paw(pos,14,MINT)
		draw_colored_polygon(PackedVector2Array([pos+d*38.,pos+d*21.+d.orthogonal()*8.,pos+d*21.-d.orthogonal()*8.]),MINT)
		words(pos+Vector2.DOWN*40,"%d m" % ceili(to.length()),16,CREAM,F,5)

func points():
	if game.mode==0:
		box(1181,28,224,70)
		words(Vector2(1242,62),"TOUCHES",16,CREAM,H)
		words(Vector2(1343,62),"%d / 10" % p.score,27,SUN,H)
		var best=p
		for k in game.kids:
			if k.score>best.score: best=k
		if best.score>0: words(Vector2(1288,154),"%s   %d" % [best.nick,best.score],16,CREAM,F,5)
	elif game.mode==1:
		box(459,25,522,62)
		for i in 2: words(Vector2(525+390*i,55),str(int(game.scores[i]))+" / 100",21,[SKY,RED][i],H)
		for i in 3:
			var pos=Vector2(646+i*74,56)
			draw_circle(pos,20,[SKY,RED,SUN][game.owners[i]],true,-1,true)
			draw_arc(pos,23.,-PI*.5,-PI*.5+TAU*absf(game.control[i]),36,CREAM,3,true)
			words(pos,["A","B","C"][i],21,INK,H)
	else:
		box(1168,28,236,54)
		words(Vector2(1285,54),"Promenade libre",20,SUN,H)

func ammo():
	var gun=R.GUNS[p.weapon]
	box(1061,739,342,125)
	words(Vector2(1190,771),gun.name,23,CREAM,H)
	words(Vector2(1344,772),"%d/%d" % [p.chamber,gun.cap],26,SUN,H)
	for i in gun.cap:
		var w=296./gun.cap
		var a=Vector2(1088+i*w,801)
		draw_line(a,a+Vector2(w-4.,0),SUN if i<p.chamber else Color("4a587b"),10.,true)
	var ratio=float(p.reserve)/R.MAX_RESERVE
	words(Vector2(1106,834),"SAC",16,CREAM)
	draw_line(Vector2(1137,834),Vector2(1284,834),Color("4a587b"),11.,true)
	draw_line(Vector2(1137,834),Vector2(1137+147*ratio,834),MINT if ratio>.15 else RED,11.,true)
	words(Vector2(1338,833),"%d / %d" % [p.reserve,R.MAX_RESERVE],18,MINT)
	if p.adapter>0: words(Vector2(1230,884),"%d en attente dans le tuyau" % p.adapter,15,MINT,F,4)
	if p.reload_time>0.:
		draw_arc(C,31.,-PI*.5,TAU*(1.-p.reload_time/gun.load)-PI*.5,44,MINT,5.,true)
	for i in 5:
		var pt=Vector2(1138+i*48,714)
		draw_circle(pt,18,INK,true,-1,true)
		draw_circle(pt,15,SUN if i==p.weapon else CREAM,true,-1,true)
		words(pt,str(i+1),16,INK,H)

func map_view(big):
	var center=Vector2(135,133) if not big else C
	var rad=96. if not big else 312.
	var factor=rad/(49. if not big else 120.)
	draw_circle(center+Vector2(1,4),rad+8,INK,true,-1,true)
	draw_circle(center,rad+5,CREAM,true,-1,true)
	draw_circle(center,rad,Color("214863"),true,-1,true)
	if not plan.tex: plan.build(game.town)
	plan.draw(self,center,rad,p.position,factor,game.cam_yaw)
	if big:
		var etiquettes=[Rect2(center-Vector2(15,15),Vector2(30,30))]
		for parc in game.town.parks:
			var pion=Vector2(parc.x-p.position.x,parc.z-p.position.z).rotated(game.cam_yaw)*factor
			etiquettes.append(Rect2(center+pion-Vector2(14,14),Vector2(28,28)))
		for place in [[0,-19,"Église"],[46,40,"Lavoir"],[88,2,"Hameau"],[57,18,"Gué"],[0,28,"Marché"],[56,0,"Pont"],[-38,-84,"Moulin"],[3,17,"Maison"],[-31,-20,"Stade"],[35,11,"Épicerie"],[7,-39,"Ferme"],[88,25,"Verger"]]:
			var loc=Vector2(place[0]-p.position.x,place[1]-p.position.z).rotated(game.cam_yaw)*factor
			if loc.length()<rad-36.:
				var mesure=Vector2(F.get_string_size(place[2],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x*.5+5,11)
				for n in [0,-1,1]:
					var endroit=center+loc+Vector2.DOWN*n*18.
					var zone=Rect2(endroit-mesure,mesure*2.)
					if etiquettes.any(func(panneau): return panneau.intersects(zone)): continue
					etiquettes.append(zone)
					words(endroit,place[2],14,CREAM,F,5)
					break
	for i in 3:
		var a=game.town.parks[i]
		var delta=Vector2(a.x-p.position.x,a.z-p.position.z).rotated(game.cam_yaw)*factor
		var pos=center+delta.limit_length(rad-14.)
		var cherche=p.reserve+p.adapter<=6 or game.tutorial==5
		var proche=cherche and a==game.nearest_park(p.position)
		if proche: draw_circle(pos,16.,SUN,true,-1,true)
		draw_circle(pos,13.,INK,true,-1,true)
		paw(pos,9.,SUN if proche else MINT)
		if game.mode==1:
			var z=game.town.zones[i]
			var off=Vector2(z.x-p.position.x,z.z-p.position.z).rotated(game.cam_yaw)*factor
			if off.length()<rad-5:
				words(center+off,["A","B","C"][i],18,[SKY,RED,SUN][game.owners[i]],H,4)
	for k in game.kids:
		if k==p or k.dirty or k.position.distance_to(p.position)>16.: continue
		var d=k.position-p.position
		if not game.trace(p.position+Vector3.UP,k.position+Vector3.UP,1):
			draw_circle(center+Vector2(d.x,d.z).rotated(game.cam_yaw)*factor,4.,SKY if game.mode==1 and k.team==0 else RED)
	draw_circle(center,14,INK,true,-1,true)
	draw_colored_polygon(PackedVector2Array([center+Vector2(0,-12),center+Vector2(9,10),center+Vector2(0,5),center+Vector2(-9,10)]),SUN)
	words(center+Vector2.UP.rotated(game.cam_yaw)*rad,"N",15,CREAM,H,5)
	if not big:
		words(Vector2(135,259),"Carte  ·  "+(game.pad_text("carte") if game.pad else "M"),15,CREAM,F,5)
	else: words(Vector2(720,797),"Les pattes indiquent les parcs à chiens",20,MINT,F,6)
