extends SceneTree
# Convertit les lots créés par atelier.py en ressources natives Godot.
func _init() -> void:
	var path := OS.get_environment("TMPDIR") + "/village."
	var f := FileAccess.open(path+"raw",FileAccess.READ)
	var plan: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(path+"json"))
	var data := Resource.new()
	var count := 0
	for key in plan.lots:
		var ar := []
		ar.resize(Mesh.ARRAY_MAX)
		var nv := f.get_32()
		var ni := f.get_32()
		count += ni / 3
		ar[Mesh.ARRAY_VERTEX] = f.get_buffer(nv*12).to_vector3_array()
		ar[Mesh.ARRAY_NORMAL] = f.get_buffer(nv*12).to_vector3_array()
		ar[Mesh.ARRAY_COLOR] = f.get_buffer(nv*16).to_color_array()
		ar[Mesh.ARRAY_INDEX] = f.get_buffer(ni*4).to_int32_array()
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,ar)
		data.set_meta(key,mesh)
	var shape := ConcavePolygonShape3D.new()
	shape.set_faces(f.get_buffer(f.get_length()-f.get_position()).to_vector3_array())
	data.set_meta("sol", shape)
	for key in ["paves","grain"]:
		var im := Image.load_from_file(path+key+".png")
		im.generate_mipmaps()
		data.set_meta(key, ImageTexture.create_from_image(im))
	plan.erase("lots")
	data.set_meta("plan",plan)
	print("Décor de Montcrottin : ",count," triangles, ",plan.boxes.size()," collisions")
	var err := ResourceSaver.save(data,path+"res",ResourceSaver.FLAG_COMPRESS)
	quit(err)
