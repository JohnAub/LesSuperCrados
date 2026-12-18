extends CanvasLayer
## Montage déterministe au pas de 30 images/seconde pour le mode de capture de Godot.
const FONT=preload("res://interface/Montserrat-BlackItalic.otf")
const LOGO=preload("res://interface/logo.png")
var g
var ink=Color("111b40")

func camera(eye,target,angle=52.):
	g.camera.global_position=eye
	g.camera.look_at(target)
	g.camera.fov=angle

func hold(n):
	for i in n: await get_tree().process_frame

func phrase(word,duration):
	var l=Label.new()
	l.text=word
	l.add_theme_font_override("font",FONT)
	l.add_theme_font_size_override("font_size",51)
	l.add_theme_color_override("font_color",Color("ffde32"))
	l.add_theme_color_override("font_outline_color",ink)
	l.add_theme_constant_override("outline_size",20)
	l.add_theme_color_override("font_shadow_color",ink)
	l.add_theme_constant_override("shadow_offset_y",8)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.size=Vector2(1440,102)
	l.position.y=693
	l.pivot_offset=l.size*.5
	l.rotation=-.035
	l.scale=Vector2.ONE*.32
	add_child(l)
	var tw=create_tween()
	tw.tween_property(l,"scale",Vector2.ONE,.27).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.tween_interval(duration-.51)
	tw.tween_property(l,"modulate:a",0.,.24)
	tw.tween_callback(l.queue_free)

func shoot(game):
	g=game
	layer=31
	g.settings.light=1
	g.settings.quality=3
	g.settings.scale=1.
	g.settings.cap=0
	g.settings.sounds=.67
	g.settings.voice=.74
	g.settings.music=.94
	g.apply_options()
	g.start()
	g.hud.hide()
	g.spectator=true
	g.player.immune=60.
	g.last_type="bataille"
	g.combat_time=45.
	Son.music("bataille")
	Son.play("cloche")
	for i in 95:
		var t=float(i)/94.
		camera(Vector3(7.5-6.1*t,12.1-9.*t,11.3-3.5*t),Vector3(-2,2.4,-5.7),54.-4.*t)
		if i==10: phrase("CET ÉTÉ À MONTCROTTIN…",2.63)
		await hold(1)
	# Six tenues filmées sur la place. Les personnages utilisent les poses du jeu.
	g.live=false
	for k in g.kids:
		k.visible=k.id<6
		k.dirty=0.
		k.skin.visible=true
		k.skin.setup(k.id%6,0)
		k.skin.rotation.y=PI
		k.action="run"
		k.velocity=Vector3(0,0,3.8)
	g.fx.reset(g)
	phrase("SIX HÉROS FAITS MAISON",2.58)
	for i in 85:
		var t=i/84.
		for j in 6:
			var k=g.kids[j]
			k.position=Vector3((j-2.5)*1.31,.035,1.2+5.25*t-absf(j-2.5)*.37)
			k.skin.rotation.y=PI+sin(j*3.2+i*.043)*.16
			k.animate(1./30.)
		camera(Vector3(1.58-2.1*t,1.55-.65*t,6.6+5.75*t),Vector3(.1,1.02,1.12+5.25*t),49.)
		await hold(1)
	g.live=true
	g.start()
	g.player.immune=6.
	g.combat_time=15.
	g.announce_clock=0.
	Input.action_press("avant")
	Input.action_press("sprint")
	for i in 89:
		if i==12: Input.action_press("saut")
		if i==16: Input.action_release("saut")
		if i==32: Input.action_release("sprint")
		if i==43: Input.action_release("avant")
		if i==45: Input.action_press("vise")
		if i==49: Input.action_press("tir")
		await hold(1)
	Input.action_release("tir")
	Input.action_release("vise")
	# Sentier des chiens et aspiration au premier plan.
	g.settings.mode=2
	g.settings.hero=2
	g.start()
	g.spectator=true
	g.hud.hide()
	var park=g.town.parks[0]
	g.player.position=park+Vector3(.42,.04,1.84)
	g.player.reserve=0
	g.player.chamber=0
	for i in 89:
		var t=i/88.
		camera(park+Vector3(4.29-1.6*t,2.05-.97*t,4.14+.48*t),park+Vector3(0,.8,1.2),56.-9.*t)
		if i==6: Son.play("chien",park)
		if i==7: phrase("DES MUNITIONS TRÈS FRAÎCHES",2.42)
		if i==15: Input.action_press("agir")
		if i==79: Input.action_release("agir")
		await hold(1)
	g.settings.mode=1
	g.settings.hero=1
	g.start()
	g.announce_clock=0.
	g.first=true
	g.player.change_gun(1)
	g.cam_pitch=-.055
	g.player.immune=4.
	Input.action_press("vise")
	for i in 76:
		if i==7: Input.action_press("tir")
		if i==58: Input.action_release("tir")
		g.cam_yaw=.02+.21*sin(i*.091)
		await hold(1)
	Input.action_release("vise")
	g.settings.mode=0
	g.settings.hero=0
	g.start()
	g.hud.hide()
	g.spectator=true
	g.player.immune=8.
	g.player.position=Vector3(.1,.04,-8.25)
	g.player.change_gun(2)
	g.player.reload_time=0.
	g.player.chamber=6
	g.combat_time=20.
	for i in 75:
		var t=i/74.
		camera(Vector3(2.98-1.35*t,1.59-.32*t,-7.2-2.33*t),Vector3(0,1.39,-13.7),45.-7.*t)
		if i in [13,46]: g.player.fire(Vector3(.18 if i<20 else -1.6,1.59,-14.85))
		await hold(1)
	var enemy=g.kids[1]
	enemy.clean()
	enemy.position=Vector3(.1,.03,-13.2)
	enemy.look=PI
	enemy.yaw=PI
	enemy.skin.rotation.y=PI
	enemy.weapon=0
	enemy.chamber=8
	enemy.recovery=0.
	g.player.immune=0.
	g.player.position=Vector3(.1,.03,-8.5)
	g.player.look=0.
	g.player.yaw=0.
	g.player.skin.rotation.y=0.
	g.player.velocity=Vector3.ZERO
	g.player.protected_home=Vector3(.1,.03,8.)
	enemy.fire(g.player.position+Vector3.UP)
	for i in 52:
		if i==10 and g.state=="play": g.mark(enemy,g.player)
		var pos=g.player.position
		camera(pos+Vector3(1.34-.022*i,.92,2.45),pos+Vector3.UP*1.03,44.)
		await hold(1)
	while g.state=="panic": await hold(1)
	if g.state!="bath": g.wash()
	await hold(24)
	for i in 3:
		g.bath.advance()
		await hold(10)
	g.bath.held=true
	while g.bath and g.bath.step<5:
		await hold(1)
	await hold(29)
	if g.bath: g.back_from_bath()
	g.settings.light=2
	g.apply_options()
	g.start()
	g.hud.hide()
	g.spectator=true
	g.player.immune=8.
	g.player.look=PI+.13
	g.player.yaw=PI+.13
	g.player.skin.rotation.y=PI+.13
	g.player.position=Vector3(2,.035,6.95)
	Son.music("victoire")
	g.last_type="balade"
	var logo=TextureRect.new()
	logo.texture=LOGO
	logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	logo.size=Vector2(795,530)
	logo.position=Vector2(45,170)
	logo.pivot_offset=logo.size*.5
	logo.scale=Vector2.ONE*.05
	add_child(logo)
	create_tween().tween_property(logo,"scale",Vector2.ONE,.47).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	for i in 108:
		g.player.action="win"
		g.player.skin.animate(1./30.,0.,"win",0.,.77,0.,0)
		camera(Vector3(2.61+i*.003,1.14,10.03-i*.003),Vector3(.89,1.,7.),48.)
		logo.rotation=-.04+sin(i*.068)*.022
		await hold(1)
	var black=ColorRect.new()
	black.size=Vector2(1440,900)
	black.color=Color.BLACK
	black.modulate.a=0.
	add_child(black)
	create_tween().tween_property(black,"modulate:a",1.,.32)
	await hold(11)
