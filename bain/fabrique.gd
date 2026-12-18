extends Node3D
## Outils de modelage à l'échelle du lavabo, en mètres. Les maillages identiques
## et les émaux sont partagés entre les objets.

const IVORY := "fff4db"
const CORAL := "ff5663"
const YELLOW := "ffb71c"
const OCEAN := "184354"
const LAGOON := "18bcb5"
const HONEY := "c17c42"
const GOLD := "d9a14f"
const CHROME := "a0bacc"
const DARK := "142c4c"
const GLASS := "c1ffff"
const CREAM := "fffaf1"
const BLUSH := "ffaaa6"
const MIRROR_LAYER := 1 << 17
var _colors: Dictionary = {}
var _geos: Dictionary = {}

func colored(tint: String, rough: float = .46, metal: float = 0., glow: float = 0.) -> StandardMaterial3D:
	var key := [tint,rough,metal,glow]
	if _colors.has(key):
		return _colors[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(tint)
	m.roughness = rough
	m.metallic = metal
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = glow
	_colors[key] = m
	return m

func place(owner_node: Node3D, p: Vector3, mesh: Mesh, tint) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.mesh = mesh
	item.material_override = colored(tint) if tint is String else tint
	owner_node.add_child(item)
	item.position = p
	return item

func ball(parent: Node3D, p: Vector3, radii: Vector3, tint, detail: int = 18) -> MeshInstance3D:
	if not _geos.has(detail):
		var sphere := SphereMesh.new()
		sphere.radial_segments = detail
		sphere.rings = maxi(detail / 2,4)
		sphere.radius = 1.
		sphere.height = 2.
		_geos[detail] = sphere
	var item := place(parent, p, _geos[detail], tint)
	item.scale = radii
	return item

func bar(parent: Node3D, a: Vector3, b: Vector3, radius: float, tint, end_radius: float = -1.) -> MeshInstance3D:
	var distance := a.distance_to(b)
	var radius2 := end_radius if end_radius >= 0. else radius
	var key := Vector3(radius, radius2, distance)
	if not _geos.has(key):
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = radius
		mesh.top_radius = radius2
		mesh.height = distance
		mesh.radial_segments = 24
		mesh.rings = 1
		_geos[key] = mesh
	var item := place(parent, (a+b)*.5, _geos[key], tint)
	item.quaternion = Quaternion(Vector3.UP, a.direction_to(b))
	return item

func block(parent: Node3D, p: Vector3, size: Vector3, tint, bevel: float = .0) -> MeshInstance3D:
	var key := [size,bevel]
	if not _geos.has(key):
		if bevel < .0001:
			var cube := BoxMesh.new()
			cube.size = size
			_geos[key] = cube
		else:
			_geos[key] = _rounded_box(size,minf(bevel,minf(size.x,minf(size.y,size.z))*.499))
	return place(parent,p,_geos[key],tint)

func quad(parent: Node3D, p: Vector3, size: Vector2, tint) -> MeshInstance3D:
	var plane := QuadMesh.new()
	plane.size = size
	return place(parent,p,plane,tint)

func _rounded_box(size: Vector3, bevel: float) -> ArrayMesh:
	# Projection d'une grille sur les quarts de cylindres et les coins de la boîte.
	var core := size*.5 - Vector3.ONE*bevel
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var ids := PackedInt32Array()
	for axis in 3:
		var u := (axis+1)%3
		var v := (axis+2)%3
		for side in [-1,1]:
			var grid := points.size()
			for row in 6:
				for col in 6:
					var scaled := Vector3.ZERO
					scaled[axis] = side * size[axis] * .5
					scaled[u] = ((-1. if col < 3 else 1.) * core[u] + [-1.,-.43,0.,0.,.43,1.][col]*bevel)*side
					scaled[v] = (-1. if row < 3 else 1.) * core[v] + [-1.,-.43,0.,0.,.43,1.][row]*bevel
					var inner := scaled.clamp(-core,core)
					var normal := inner.direction_to(scaled)
					points.append(inner+normal*bevel)
					normals.append(normal)
					if row < 5 and col < 5:
						var k := grid+row*6+col
						ids.append_array([k,k+6,k+1,k+1,k+6,k+7])
	return _surface(points,normals,ids)

func _surface(points: PackedVector3Array, normals: PackedVector3Array, ids: PackedInt32Array) -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = ids
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

func turned(parent: Node3D, p: Vector3, profile: Array, tint, oval: float = 1.) -> MeshInstance3D:
	# Profil tourné de bas en haut à l'extérieur, puis de haut en bas dans la vasque.
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var ids := PackedInt32Array()
	const N := 56
	for j in profile.size():
		var pair: Vector2 = profile[j]
		var tangent: Vector2 = profile[mini(j+1,profile.size()-1)] - profile[maxi(j-1,0)]
		for i in N:
			var a := TAU*float(i)/N
			points.append(Vector3(cos(a)*pair.x,pair.y,sin(a)*pair.x*oval))
			normals.append(Vector3(cos(a)*tangent.y,-tangent.x,sin(a)*tangent.y/oval).normalized())
			if j < profile.size()-1:
				var k := j*N+i
				var next := j*N+(i+1)%N
				ids.append_array([k,next,k+N,k+N,next,next+N])
	return place(parent,p,_surface(points,normals,ids),tint)

func group(parent: Node3D,p: Vector3) -> Node3D:
	var pivot := Node3D.new()
	parent.add_child(pivot)
	pivot.position = p
	return pivot

func writing(parent: Node3D,p: Vector3,words: String,scale_units: float,tint: String, reverse: bool = false) -> Label3D:
	var label := Label3D.new()
	label.text = words
	label.font = load("res://interface/Montserrat-BlackItalic.otf")
	label.font_size = 60
	label.pixel_size = scale_units/60.
	label.modulate = Color(tint)
	label.outline_size = 0
	label.shaded = true
	label.double_sided = true
	if reverse:
		label.rotation.y = PI
		label.scale.x = -1.
	parent.add_child(label)
	label.position = p
	return label
