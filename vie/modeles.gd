extends RefCounted
## Chaque motif est un maillage à une seule surface. Les UV servent à identifier
## les plumes, les pattes et les ailes, rigides autour de leurs articulations.

var points := PackedVector3Array()
var normals := PackedVector3Array()
var pigments := PackedColorArray()
var tags := PackedVector2Array()
var indices := PackedInt32Array()

func _shell(p: Vector3, r: Vector3, col: String, kind: int = 0, side: int = 0, angles := Vector3.ZERO, sides: int = 8, rings: int = 5) -> void:
	var basis := Basis.from_euler(angles)
	var start := points.size()
	var shade := Color(col)
	for row in rings+1:
		var lat := PI*(float(row)/rings-.5)
		for j in sides:
			var a := TAU*float(j)/sides
			var n := Vector3(cos(lat)*cos(a),sin(lat),cos(lat)*sin(a))
			points.append(p+basis*(n*r))
			normals.append((basis*(n/r)).normalized())
			pigments.append(shade)
			tags.append(Vector2(kind,side))
			if row < rings:
				var k := start+row*sides+j
				var next := start+row*sides+(j+1)%sides
				if row > 0:
					indices.append_array([k,next,k+sides])
				if row < rings-1:
					indices.append_array([k+sides,next,next+sides])

func _finish() -> ArrayMesh:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = points
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = pigments
	data[Mesh.ARRAY_TEX_UV] = tags
	data[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	points = PackedVector3Array()
	normals = PackedVector3Array()
	pigments = PackedColorArray()
	tags = PackedVector2Array()
	indices = PackedInt32Array()
	return mesh

func pigeon() -> ArrayMesh:
	_shell(Vector3(0,.144,.012),Vector3(.095,.106,.167),"8298ab",0,0,Vector3(.19,0,0),12,8)
	_shell(Vector3(0,.145,-.079),Vector3(.079,.093,.092),"a1b3c2",0,0,Vector3.ZERO,10,6)
	_shell(Vector3(0,.223,-.083),Vector3(.073,.098,.077),"296973",1,0,Vector3(.29,0,0),10,6)
	_shell(Vector3(0,.199,-.081),Vector3(.075,.049,.079),"74588c",1)
	_shell(Vector3(0,.294,-.113),Vector3(.077,.076,.08),"445879",1,0,Vector3.ZERO,12,8)
	_shell(Vector3(0,.286,-.194),Vector3(.025,.017,.041),"ffac4a",1,0,Vector3(-.12,0,0))
	_shell(Vector3(0,.302,-.181),Vector3(.022,.012,.024),"e4ead9",1)
	for s in [-1,1]:
		_shell(Vector3(.058*s,.31,-.153),Vector3(.018,.021,.017),"ffae34",1)
		_shell(Vector3(.066*s,.311,-.159),Vector3(.014,.016,.014),"172133",1)
		_shell(Vector3(.073*s,.318,-.166),Vector3.ONE*.0059,"ffffff",1,0,Vector3.ZERO,6,3)
		_shell(Vector3(.041*s,.055,0),Vector3(.009,.051,.009),"d15b47",4,s,Vector3(.13,0,0),6,4)
		for j in [-1,0,1]:
			_shell(Vector3(.041*s+j*.012,.009,-.023),Vector3(.005,.006,.034),"f9865d",4,s,Vector3(0,-.38*j,0),5,3)
		# L'aile s'ouvre en éventail. Les rémiges dépassent la couverture claire.
		for j in 6:
			var a := j*.133-.28
			var r := .134-.008*j
			var x := .237-.012*j
			_shell(Vector3(s*x,.177,-.078+.034*j),Vector3(r,.012,.025),"435676" if j<3 else "5c7291",2,s,Vector3(0,-a*s,0),8,4)
		_shell(Vector3(.159*s,.197,-.024),Vector3(.122,.032,.094),"91a8ba",2,s,Vector3.ZERO,12,6)
		for j in 2:
			_shell(Vector3((.185+j*.035)*s,.226,-.025),Vector3(.011,.005,.069-.012*j),"344965",2,s,Vector3(0,.117*s,.07*s),7,4)
	for j in 5:
		_shell(Vector3((j-2)*.025,.136,.178),Vector3(.022,.013,.112),"4b5872" if j%2 else "637591",3,0,Vector3(-.12,.132*(j-2),0),8,4)
	return _finish()

func _disc(p: Vector3, width: float, length: float, angle: float, color: String, side: int, n: int = 12) -> void:
	var start := points.size()
	for i in n+1:
		var a := (i-1)*TAU/n
		var d := Vector2(cos(a)*width,sin(a)*length).rotated(angle) if i else Vector2.ZERO
		points.append(Vector3(side*(p.x+d.x),p.y,p.z+d.y))
		normals.append(Vector3.UP)
		pigments.append(Color(color))
		tags.append(Vector2(6,side))
		if i>0:
			indices.append_array([start,start+i,start+1+(i%n)])

func papillon() -> ArrayMesh:
	_shell(Vector3.ZERO,Vector3(.006,.006,.035),"1a2243",7,0,Vector3.ZERO,6,4)
	_shell(Vector3(0,0,-.029),Vector3.ONE*.009,"2e3445",7,0,Vector3.ZERO,6,4)
	for s in [-1,1]:
		_shell(Vector3(.011*s,.007,-.048),Vector3(.0018,.0018,.025),"1a193a",7,0,Vector3(.32,-.53*s,0),5,3)
		# Face et revers portent le même motif ocellé.
		for face in [-1,1]:
			_disc(Vector3(.042,face*.0006,-.021),.053,.032,-.53,"211b41",s,16)
			_disc(Vector3(.034,face*.0008,.022),.032,.034,.5,"2a2148",s,14)
			_disc(Vector3(.034,face*.0013,-.017),.039,.021,-.51,"ff9e1d",s,14)
			_disc(Vector3(.031,face*.0016,.024),.023,.022,.13,"ffbb13",s,12)
			_disc(Vector3(.04,face*.0019,.027),.011,.010,0,"313153",s,8)
			_disc(Vector3(.04,face*.0024,.027),.006,.005,0,"fff3bd",s,8)
			for j in 3:
				_disc(Vector3(.073-j*.007,face*.002,-.033-j*.01),.004,.003,0,"fff6ce",s,6)
	return _finish()

func plume() -> ArrayMesh:
	_shell(Vector3(.009,0,0),Vector3(.019,.003,.055),"d6e0e6",5,0,Vector3(0,-.22,0),8,4)
	_shell(Vector3(-.008,0,0),Vector3(.016,.004,.046),"a1b0c1",5,0,Vector3(0,.16,0),8,4)
	_shell(Vector3(0,.002,.006),Vector3(.002,.003,.066),"f5ede3",5,0,Vector3.ZERO,6,3)
	return _finish()
