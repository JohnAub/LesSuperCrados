extends SceneTree
# Cette scène de mesure s'exécute aussi sur le jalon de départ sans toucher à son code.
const VUES=[
	["Fontaine", Vector3(2,2.4,10), Vector3(-2,1.35,-8)],
	["Marché", Vector3(-6,2.05,29.4), Vector3(7,1.48,27)],
	["Arche", Vector3(13,2.2,38), Vector3(30,1.4,39)],
	["Lavoir", Vector3(39,1.85,35), Vector3(49,.6,40)],
	["Passerelle", Vector3(53,2.4,34), Vector3(70,2.1,34)],
	["Hameau", Vector3(68,4,12), Vector3(83,4.7,15)],
	["Gué", Vector3(63,1.7,18), Vector3(51,-1.02,18)],
	["Parc", Vector3(39,2.4,28), Vector3(29,1.2,28)],
	["Pont", Vector3(56,2,0), Vector3(5,2,-3)],
	["Place et clocher", Vector3(6,7,10), Vector3(-2,4,-12)]]
func _initialize():
	call_deferred("mesurer")
func mesurer():
	var phase="avant" if "--avant" in OS.get_cmdline_user_args() else "apres"
	var g=load("res://montcrottin.tscn").instantiate()
	root.add_child(g)
	g.inspect_mode=true
	g.settings.quality=2
	g.settings.scale=.9
	g.settings.difficulty=1
	g.settings.mode=0
	g.settings.cap=0
	g.apply_options()
	seed(16871)
	g.start()
	g.player.immune=INF
	g.spectator=true
	g.camera.fov=61.
	await process_frame
	var taille=root.get_texture().get_image().get_size()
	var file=FileAccess.open("res://preuves/phase15/"+phase+".csv",FileAccess.WRITE)
	file.store_line("vue,carte,largeur,hauteur,qualite,echelle,adversaires,images,duree_s,moyenne_ips,mediane_ms,p95_ms,p99_ms,appels_dessin,triangles")
	for vue in VUES:
		g.camera.position=vue[1]
		g.camera.look_at(vue[2])
		for i in 45: await process_frame
		var durees=[]
		var initial=Time.get_ticks_usec()
		var last=initial
		var appels=0.
		var tris=0.
		while last-initial<3000000:
			var u=(last-initial)/3000000.
			g.camera.position=vue[1].lerp(vue[2],.085*u)
			g.camera.look_at(vue[2])
			g.camera.rotate_y(.24*sin(u*TAU))
			await process_frame
			var stamp=Time.get_ticks_usec()
			durees.append((stamp-last)*.001)
			last=stamp
			appels+=Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
			tris+=Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)
		durees.sort()
		var n=durees.size()
		var sec=(last-initial)*.000001
		var line="%s,%s,%d,%d,Haute qualité,0.90,%d,%d,%.3f,%.2f,%.3f,%.3f,%.3f,%d,%d"%[vue[0],RenderingServer.get_video_adapter_name(),taille.x,taille.y,g.kids.size()-1,n,sec,n/sec,durees[int(n*.5)],durees[int(n*.95)],durees[int(n*.99)],appels/n,tris/n]
		file.store_line(line)
		file.flush()
		print(line)
		if g.state!="play" or g.kids.size()!=10:
			quit(3)
			return
	file.close()
	g.live=false
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	var son=root.get_node("Son")
	son.set_process(false)
	son.silence()
	await create_timer(.48).timeout
	quit(0)
