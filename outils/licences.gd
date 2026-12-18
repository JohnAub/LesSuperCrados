extends SceneTree
# Mentions complètes de la version de Godot réellement utilisée.
func _init():
	var f=FileAccess.open("res://licences/Godot.txt",FileAccess.WRITE)
	f.store_line(Engine.get_license_text())
	f.store_line("\nComposants du moteur\n")
	for item in Engine.get_copyright_info():
		f.store_line(item.name)
		for p in item.parts:
			f.store_line("   "+", ".join(p.files))
			f.store_line("   "+"\n   ".join(p.copyright))
			f.store_line("   "+p.license)
	var rights=Engine.get_license_info()
	for key in rights:
		f.store_line("\n"+key+"\n"+rights[key])
	f.close()
	quit()
