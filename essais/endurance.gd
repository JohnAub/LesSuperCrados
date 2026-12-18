extends Node
## Aucune touche simulée ni résultat forcé. Le joueur observe la bataille depuis un toit.
var g
var report
func begin(game):
	g=game
	report=FileAccess.open("res://preuves/endurance.txt",FileAccess.WRITE)
	run.call_deferred()

func note(value):
	report.store_line(value)
	report.flush()
	print(value)

func run():
	var fails=0
	for mode in [0,1]:
		seed(8515)
		g.settings.difficulty=1
		g.settings.mode=mode
		g.start()
		g.player.position=Vector3(-3.2,15.1,-19.5)
		g.player.immune=INF
		g.center_camera()
		var plays=0
		var cleaned={}
		var parks={}
		var caps={}
		var maxheight=0.
		var fired=0
		while plays<60*200 and g.state=="play":
			await get_tree().physics_frame
			plays+=1
			if plays%15: continue
			for k in g.kids:
				if not k.id: continue
				maxheight=maxf(maxheight,k.position.y)
				if k.washes>0 and k.dirty==0.: cleaned[k.id]=true
				if k.collected>0: parks[k.id]=true
			if mode==1:
				for i in 3:
					if g.owners[i]!=-1: caps[i]=true
		for k in g.kids: fired+=k.shots
		note("%s, graine 8515, Super-héros. Durée simulée %.1f s. Tirs %d. Reprises après lavage %d/9. Collecteurs %d/9. Hauteur maximale des adversaires %.2f m." % [g.R.MODES[mode],plays/60.,fired,cleaned.size(),parks.size(),maxheight])
		note("Vainqueur : "+g.winner+". Points de conquête visités : "+str(caps.keys())+". Scores : "+str(g.scores if mode==1 else g.kids.map(func(k):return k.score)))
		if g.state!="result" or fired<10 or cleaned.is_empty() or (mode==1 and caps.size()!=3):
			fails+=1
	note("Échecs : "+str(fails))
	report.close()
	Son.silence()
	get_tree().quit(fails)
