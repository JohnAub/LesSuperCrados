extends Control
## Carte d'action au bord du cadre. La flèche désigne l'objet dans la pièce,
## les cinq cases reprennent l'état réel du robinet, du savon et du rinçage.
const INK := Color("102645")
const GOLD := Color("ffce32")
const AQUA := Color("49efc6")
const WHITE := Color("fffbec")
const STEPS := [
	"Ouvre le robinet", "Prends l’éponge", "Ajoute du savon",
	"Frotte ton costume !", "Rince la mousse", "Propre comme un sou !"
]
var title: Font
var body: Font
var step := 0
var fraction := 0.0
var age := 0.0
var arrival := 0.0
var point := Vector2.ZERO
var pad := false
var boutons := "A ou Y"

func _ready() -> void:
	title = load("res://interface/Montserrat-BlackItalic.otf")
	body = load("res://interface/Montserrat-ExtraBold.otf")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func banner(p: Vector2, width: float, height: float, col: Color, slant: float) -> void:
	draw_colored_polygon(PackedVector2Array([
		p + Vector2(slant,0),p+Vector2(width,0),
		p+Vector2(width-slant,height),p+Vector2(0,height)
	]), col)

func say(font: Font, text: String, p: Vector2, length: float, sz: int, tint: Color) -> void:
	draw_string(font,p,text,HORIZONTAL_ALIGNMENT_CENTER,length,sz,tint)

func _draw() -> void:
	var cx := size.x*.5
	var y := size.y-137.0 + 34.*pow(clampf(1.-age*3.5,0.,1.),2)
	var effect := sin(minf(1.,arrival*4.5)*PI)
	var edge := cx-352.-effect*6.
	var w := (cx-edge)*2.
	var instruction := "Appuie sur "+boutons if pad else "Appuie sur E ou clique"
	if step in [3,4]:
		instruction = "Maintiens "+boutons if pad else "Maintiens E ou le clic"
	if step == 5:
		instruction = "Retour à Montcrottin…"
	banner(Vector2(edge+5,y+7),w,107,Color("39163266"),18)
	banner(Vector2(edge-4,y-4),w+8,115,WHITE,18)
	banner(Vector2(edge,y),w,107,INK,18)
	var badges := 5 if step == 5 else step+1
	banner(Vector2(edge+26,y+16),113,73,GOLD if step < 5 else AQUA,14)
	say(title,"%d/5"%badges,Vector2(edge+24,y+63),117,34,INK)
	say(title,STEPS[step],Vector2(cx-224,y+44),521,32,WHITE)
	say(body,instruction,Vector2(cx-224,y+73),521,20,AQUA if step in [3,4,5] else GOLD)
	for i in 5:
		var px := cx-181+i*87.
		banner(Vector2(px,y+85),82,7,Color("375375"),3)
		var fill := 1.0 if i < step else (fraction if i==step else 0.0)
		if fill > .02:
			banner(Vector2(px,y+85),82*fill,7,AQUA if i < step else GOLD,3)
	if step < 3 or step == 4:
		var focus := point + Vector2(0,-39.+sin(age*6.)*6.)
		var tri := PackedVector2Array([focus+Vector2(-16,-11),focus+Vector2(16,-11),focus+Vector2(0,10)])
		draw_colored_polygon(tri,GOLD)
		tri.append(tri[0])
		draw_polyline(tri,INK,4.,true)
		draw_arc(point,27.+5.*sin(age*4.2),0.,TAU,36,Color(1.,1.,1.,.8),2.5,true)
	if step == 5:
		for i in 30:
			var u := float(i)
			var pos := Vector2(fposmod(i*47.+sin(3.*age+u)*18.,size.x),fposmod((i*138.)+arrival*282.,size.y))
			draw_set_transform(pos,3.*age+i)
			draw_rect(Rect2(-4,-7,8,14),[AQUA,GOLD,WHITE,Color("ff5663")][i%4],true)
		draw_set_transform(Vector2.ZERO)
