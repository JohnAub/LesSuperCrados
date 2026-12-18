extends RefCounted
## Plan topographique dessiné une fois, découpé en disque dans le HUD.
var tex
const ORIGINE=Vector2(768,768)
const M=4.
var image:Image
func rect(x,z,w,d,c):
	var origin=ORIGINE+Vector2(x-w/2.,z-d/2.)*M
	image.fill_rect(Rect2i(Vector2i(origin),Vector2i(Vector2(w,d)*M)),Color(c))
func chemin(points,largeur,c):
	for i in range(1,points.size()):
		var a=Vector2(points[i-1][0],points[i-1][1])
		var b=Vector2(points[i][0],points[i][1])
		var n=ceili(a.distance_to(b)*1.5)
		for j in n+1:
			var q=a.lerp(b,float(j)/n)
			rect(q.x,q.y,largeur,largeur,c)
func build(town):
	image=Image.create(1536,1536,false,Image.FORMAT_RGBA8)
	image.fill(Color("508965"))
	for j in 17:
		for i in 17:
			if sin(j*1.7-i*4.)>.08: rect(i*22-176,j*22-176,22,22,"599766")
	rect(57,0,10,384,"3d95b7")
	for r in [[0,0,32,34],[-12,0,66,6],[26,0,50,5.75],[0,-18,6,60],[0,26,6,39],[-8.1,-11.3,60,5.45],[9,12.6,57,4.44],[-12.2,0,5,58],[12.47,1,4.6,68],[26.87,0,5,33],[0,28.6,46,5.1],[-6,-28,39,5.2],[57,0,17,6.1]]:
		rect(r[0],r[1],r[2],r[3],"d2bc93")
	for i in 45:
		var t=i/44.
		rect(-21.-17.*t,-42.-t*42.,3.2,2.75,"cbb582")
	rect(-38,-84,6,6,"a75648")
	rect(-31,-20,16,24,"76ad53")
	rect(-31,-20,16,.5,"fff5cf")
	rect(23.56,-11.19,12,12.5,"8b9488")
	rect(-2,26.75,22.5,7.33,"f7cc85")
	chemin([[9,28],[13,35],[17,38],[35,38],[43,38],[47,34],[51,34]],3.2,"e6ce9e")
	chemin([[12,35],[15,48],[38,48],[48,44],[48,34],[49,18],[49,2]],1.9,"c9b688")
	chemin([[38,28],[42,28],[44,21],[49,18],[52,18]],2.6,"e6ce9e")
	rect(86,24,23,11,"729d3d")
	for i in 4:
		for j in 2: rect(77+i*5,21+j*5.5,2.2,2.2,"365f3e")
	chemin([[62,0],[84,0]],4.25,"dfc79e")
	chemin([[62,18],[95.47,18],[97.72,16.76],[97.72,1.63],[96.12,0]],2.5,"dfc79e")
	chemin([[62,34],[68.72,34],[74.79,28.84],[97.68,28.82]],1.9,"d6c48f")
	chemin([[73.73,0],[74.65,8.96],[74.65,18],[74.8,29.03]],2.2,"dfc79e")
	chemin([[74.65,8.96],[97.71,8.96]],2.25,"dfc79e")
	chemin([[87,8.88],[87,28.84]],2.1,"dfc79e")
	chemin([[74.8,24.27],[97.68,24.27]],1.45,"d6c48f")
	chemin([[97.68,16.76],[97.68,28.82]],1.45,"d6c48f")
	rect(57,18,9.5,5.3,"76cfc4")
	for i in 6: rect(53+i*1.52,18+sin(i)*1.1,.84,.83,"ffe4aa")
	rect(57,34,13.3,2.7,"ac7951")
	rect(57,34,13.3,1.8,"ffe4ba")
	rect(46.7,40.5,6.6,4.6,"6fd6e2")
	for k in town.parks:
		rect(k.x,k.z,13,13,"96c56a")
	for box in town._field.get_children():
		if not box.shape is BoxShape3D or box.position.y>15.: continue
		var sz=box.shape.size
		var a=box.rotation.y
		var w=absf(sz.x*cos(a))+absf(sz.z*sin(a))
		var d=absf(sz.x*sin(a))+absf(sz.z*cos(a))
		if maxf(w,d)>32. or box.position.y<.34 or box.position.y+sz.y*.5<2.: continue
		if w<1.1 and d<1.1: continue
		var x=box.position.x
		var z=box.position.z
		rect(x,z,w+.5,d+.5,"743e36")
		rect(x,z,w,d,"c9694e")
	rect(0,-18,9,10,"b05845")
	rect(-3,-2,4,4,"5aadb6")
	image.generate_mipmaps()
	tex=ImageTexture.create_from_image(image)
	image=null
func draw(control,c,radius,origin,scale,angle):
	var pts=PackedVector2Array()
	var uvs=PackedVector2Array()
	var loc=Vector2(origin.x,origin.z)
	for i in 72:
		var offset=Vector2.UP.rotated(TAU*i/72.)*radius
		pts.append(c+offset)
		uvs.append((ORIGINE+(loc+offset.rotated(-angle)/scale)*M)/1536.)
	control.draw_polygon(pts,PackedColorArray([Color.WHITE]),uvs,tex)
