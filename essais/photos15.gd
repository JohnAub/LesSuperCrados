extends Node
var g
var p
var echecs=0
var dossier="res://preuves/phase15/"
func begin(game):
	g=game
	run.call_deferred()

func attendre(n):
	for i in n: await get_tree().process_frame

func vue(n):
	await RenderingServer.frame_post_draw
	var fichier=dossier+n+".jpg"
	var image=get_viewport().get_texture().get_image()
	var err=image.save_jpg(fichier,.95)
	if err!=OK: echecs+=1
	print(n," · ",p.position," · caméra ",g.camera.position," · ",err)

func poser(position: Vector3,direction: Vector3,angle=-.15):
	p.position=position
	p.velocity=Vector3.ZERO
	g.cam_yaw=atan2(-direction.x,-direction.z)
	p.yaw=g.cam_yaw
	p.look=p.yaw
	p.skin.rotation.y=p.look
	g.cam_pitch=angle
	g.center_camera()
	await attendre(26)

func run():
	await attendre(12)
	g.settings.mode=2
	g.start()
	p=g.player
	await attendre(176)
	await poser(Vector3(-7.12,.08,4.14),Vector3(.51,0,-1),-.71)
	g.live=false
	g.town.retablir()
	await attendre(5)
	await vue("feuilles-sans-filtre")
	g.follow(.016)
	await attendre(5)
	await vue("feuilles-avec-filtre")
	g.live=true
	await poser(Vector3(4.5,.04,9.3),Vector3(-.2,0,-1))
	g.wash()
	await attendre(50)
	await vue("miroir")
	g.back_from_bath()
	await attendre(181)
	if not OS.get_cmdline_user_args().has("--feuilles"):
		await quartiers()
	g.live=false
	g.world.process_mode=Node.PROCESS_MODE_DISABLED
	Son.set_process(false)
	Son.silence()
	await attendre(30)
	get_tree().quit(1 if echecs else 0)

func quartiers():
	var decors=[
		["01-halles",14.29,.04,38.15,1.,0.,.079],
		["02-livraison",26.55,-.18,37.12,.66,1.,-.082],
		["03-lavoir",39.2,-.69,38.66,1.,.02,.054],
		["04-bassin",44.16,-.84,38.21,1.,.40,-.22],
		["05-passerelle",54.68,-.47,34,1.,0.,-.13],
		["06-ferme",75.25,2.95,.1,1.,0.,-.095],
		["07-fenil",86.41,6.16,-4,-1.,-.103,-.24],
		["08-pommiers",87,3.06,28.8,0.,-1.,-.16],
		["09-boulangerie",-7.91,.07,-17.5,-.91,-1.,-.09],
		["10-maison",3.68,.07,17.92,.49,1.,-.07],
		["11-toit",31.60,4.41,43.72,.1,-1.,-.34],
		["12-grange",88.08,3.05,.34,1.,-.10,-.1],
		["13-clocher",74.34,2.59,0,-1.,-.097,-.072],
		["14-gravier",62.41,-1.16,18,-1.,0.,-.25]]
	for d in decors:
		await poser(Vector3(d[1],d[2],d[3]),Vector3(d[4],0,d[5]),d[6])
		await vue(d[0])
	Input.action_press("avant")
	await attendre(71)
	await vue("15-gue")
	Input.action_release("avant")
	await attendre(20)
	Input.action_press("carte")
	await attendre(5)
	await vue("16-plan")
	Input.action_release("carte")
	g.settings.mode=0
	g.start()
	await attendre(25)
	p=g.player
	p.immune=0.
	g.mark(g.kids[2],p)
	await attendre(28)
	await vue("17-beurk")
