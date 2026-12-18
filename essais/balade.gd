extends "res://essais/sentiers.gd"
# Une seule prise avec le contrôleur, le HUD, la caméra et les neuf adversaires de la partie.
func begin(game):
	g=game
	cinema=true
	var nom="prise-fournil" if OS.get_cmdline_user_args().has("--fournil") else "prise"
	fichier=FileAccess.open("res://preuves/phase15/"+nom+".txt",FileAccess.WRITE)
	demarrer.call_deferred()

func demarrer():
	if OS.get_cmdline_user_args().has("--fournil"):
		await delai(14)
		await fournil()
	else:
		await delai(45)
		await boucle()
	stop()
	await delai(75)
	note("Fin de prise · "+("retour sur la place" if arrivee else "trajet interrompu"))
	fichier.close()
	g.live=false
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	await delai(23)
	get_tree().quit(0 if arrivee and erreurs==0 else 1)
