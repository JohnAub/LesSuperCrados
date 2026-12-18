extends Node3D
## Les anneaux et gouttes sont réutilisés pour tous les enfants, même en sprint.
const NIVEAU=-1.55
var eau:=ShaderMaterial.new()
var blanc:=StandardMaterial3D.new()
var anneau:=TorusMesh.new()
var goutte:=SphereMesh.new()
var gerbes:Array=[]
var nombre:=0
var prochaine:=0

func initialiser(grain):
	eau.shader=preload("res://monde/riviere.gdshader")
	eau.set_shader_parameter("grain",grain)
	blanc.albedo_color=Color("c5f8ff")
	blanc.roughness=.1
	blanc.emission_enabled=true
	blanc.emission=Color("436f76")
	anneau.inner_radius=.91
	anneau.outer_radius=1.
	anneau.rings=25
	anneau.ring_segments=5
	anneau.material=blanc
	goutte.radius=.04
	goutte.height=.12
	goutte.radial_segments=7
	goutte.rings=4
	goutte.material=blanc
	set_process(false)

func mouille(p: Vector3) -> bool:
	return absf(p.x-57.)<4.88 and p.y<NIVEAU-.025 and absf(p.z)<200.

func _fabriquer():
	var n=Node3D.new()
	var cercle=MeshInstance3D.new()
	cercle.mesh=anneau
	cercle.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(cercle)
	var lot=MultiMesh.new()
	lot.transform_format=MultiMesh.TRANSFORM_3D
	lot.mesh=goutte
	lot.instance_count=9
	var bulles=MultiMeshInstance3D.new()
	bulles.multimesh=lot
	bulles.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(bulles)
	add_child(n)
	gerbes.append({"node":n,"cercle":cercle,"lot":lot,"age":1.})

func pas(p:Vector3,v:Vector3,grand:bool):
	if gerbes.size()<9: _fabriquer()
	var s=gerbes[prochaine]
	prochaine=(prochaine+1)%9
	nombre+=1
	var avant=v.slide(Vector3.UP).normalized()
	s.node.position=Vector3(p.x,NIVEAU+.024,p.z)+avant.cross(Vector3.UP)*(.107 if nombre%2 else -.107)
	s.node.rotation.y=nombre*2.4
	s.node.scale=Vector3.ONE*(1.36 if grand else .9)
	s.node.visible=true
	s.age=0.
	_animer(s)
	set_process(true)

func _animer(s):
	var t:float=s.age/.48
	s.cercle.scale=Vector3(.09+t*.42,.65,.09+t*.42)
	s.cercle.position.y=-.062*smoothstep(.64,1.,t)
	for i in 9:
		var a=i*TAU/9.
		var r=.082+t*(.24+.17*cos(i*3.62))
		var y=t*(1.1+.71*sin(i*8.34))-2.22*t*t
		var b=Basis(Vector3.UP,a)*Basis(Vector3.RIGHT,t*.87)
		s.lot.set_instance_transform(i,Transform3D(b.scaled(Vector3.ONE*maxf(.001,1.-t)),Vector3(sin(a)*r,y,cos(a)*r)))

func _process(dt):
	var actif=false
	for s in gerbes:
		if not s.node.visible: continue
		s.age+=dt
		if s.age>.48:
			s.node.visible=false
			continue
		actif=true
		_animer(s)
	if not actif: set_process(false)
