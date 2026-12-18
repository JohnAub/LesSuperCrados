extends SceneTree
# Test isolé des armatures et de la liaison des accessoires, sans affichage.

func _initialize():
	call_deferred("controle")

func controle():
	var poses=["idle","run","jump","roll","slide","crouch","crawl","climb","aim","fire","reload","panic","wash","win","vacuum","land"]
	var rapports := []
	for i in 6:
		var acteur=preload("res://heros/acteur.gd").new()
		root.add_child(acteur)
		acteur.setup(i,i%4)
		assert(acteur.rig.get_bone_count()==29)
		assert(acteur.armes.size()==6)
		for p in poses:
			for n in 30:
				acteur.animate(1./60.,4.7 if p in ["run","panic"] else (1.3 if p in ["crawl","crouch"] else 0.),p,.1,float(n)/29.,(1. if p=="panic" else float(29-n)/29.),i%5)
				var bout: Vector3 = acteur.muzzle()
				assert(bout.is_finite() and bout.length()<3.)
				var frame := 12 if p=="roll" else (5 if p=="fire" else 26)
				if n==frame and i==poses.find(p)%6:
					rapports.append(instantane(acteur,p,i))
			if p=="aim":
				print("Tir %s à "%i,acteur.muzzle())
				assert(acteur.muzzle().z<-.29)
		var camera := Camera3D.new()
		root.add_child(camera)
		var vue = preload("res://heros/vue.gd").new()
		camera.add_child(vue)
		var sujet = {"skin":acteur,"hero":i,"weapon":i%5,"chamber":4,"shots":0,"shoot":0,
			"aiming":false,"action":"run","velocity":Vector3(0.,0.,4.),"suction":0.,"reload_time":0.,"shot_time":0.}
		acteur.visible=false
		for j in 90:
			sujet.shots=int(j>=12)
			sujet.shot_time=.18 if j==12 else 0.
			sujet.aiming=j>15 and j<25
			sujet.suction=.23 if j>70 else 0.
			sujet.reload_time=float(70-j)/60. if j>25 and j<70 else 0.
			vue.update_view(1./60.,sujet)
			assert(acteur.muzzle().is_equal_approx(vue.muzzle()) and vue.muzzle().z<-.1)
		assert(vue.modele==5)
		camera.free()
		acteur.free()
	var fichier := FileAccess.open("res://poses.json", FileAccess.WRITE)
	fichier.store_string(JSON.stringify(rapports))
	fichier.close()
	print("Vérification terminée : six squelettes, seize poses, variantes et accessoires.")
	quit()


func instantane(acteur,action,numero):
	var rig=acteur.rig
	var os={}
	for i in rig.get_bone_count():
		var q=rig.get_bone_pose_rotation(i)
		var p=rig.get_bone_pose_position(i)-rig.get_bone_rest(i).origin
		var s=rig.get_bone_pose_scale(i)
		os[rig.get_bone_name(i)]=[[q.w,q.x,q.y,q.z],[p.x,p.y,p.z],[s.x,s.y,s.z]]
	var tq=acteur.jouets.quaternion
	var tp=acteur.jouets.position
	return {"os":os,"i":numero,"pose":action,
		"arme":acteur.arme if acteur.jouets.visible else -1,
		"point":[tp.x,-tp.z,tp.y],"orientation":[tq.w,tq.x,-tq.z,tq.y]}
