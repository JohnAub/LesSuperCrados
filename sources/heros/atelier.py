"""L'atelier du mercredi — les six Super-Crados et les lanceurs de Montcrottin.

Blender 5.3, sans module externe. Les coordonnées de construction suivent
Godot (Y en haut, regards vers -Z). Export des armatures et couleurs de sommet.
Les caches pour l'éditeur de jeu sont générés par Godot, jamais par ce fichier.
"""
from pathlib import Path
import bpy, math
from mathutils import Vector, Euler
from math import sin, cos, pi, tau, sqrt
from functools import lru_cache

base = Path(__file__).resolve().parent
dest = base.parent.parent / 'heros'
dest.mkdir(exist_ok=True)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.preferences.filepaths.save_version = 0
bpy.context.preferences.filepaths.use_auto_save_temporary_files = False
V = Vector
X,Y,Z = V((1,0,0)), V((0,1,0)), V((0,0,1))
I = Euler((0,0,0)).to_matrix()
def xyz(v): return (v[0], -v[2], v[1])
def rot(v): return Euler(v, 'XYZ').to_matrix()

@lru_cache(None)
def rgb(c):
    return tuple(((int(c[i:i+2],16)/255+.055)/1.055)**2.4 for i in [0,2,4])

# Le premier canal UV étiquette les matériaux pour le shader en jeu.
# Le second peint les zones où les taches accrochent le tissu.
def surface(nom, glass):
    m = bpy.data.materials.new(nom)
    nodes = m.node_tree.nodes
    vertex = nodes.new('ShaderNodeVertexColor')
    vertex.layer_name = 'Teinture'
    vertex.location = -420,300
    p = nodes.get('Principled BSDF')
    m.node_tree.links.new(vertex.outputs['Color'],p.inputs['Base Color'])
    p.inputs['Roughness'].default_value = .52
    if glass:
        p.inputs['Alpha'].default_value = .16
        p.inputs['Roughness'].default_value = .14
        m.surface_render_method = 'BLENDED'
    return m
fabric = surface('Gouache et feutrine',False)
glass = surface('Bocal en plexiglas',True)

class Model:
    def __init__(self):
        self.pts=[]; self.cols=[]; self.uv=[]; self.group=[]; self.faces=[]; self.mat=[]
        self.bone='Bassin'
    def vert(self, p, color, kind=0, shade=1., bone=None):
        x,y,z = p
        i = len(self.pts)
        self.pts.append((x,-z,y))
        # Très léger dégradé peint dans chaque pièce.
        self.cols.extend([min(1.0, c*shade) for c in rgb(color)]+[1.])
        stain = .47+.2*sin(29*x+6*y+8*sin(z*3))+.16*cos(y*31+2*sin(z*18)+3*x)+.12*sin(35*z+3*sin(24*x)+16*y)+.07*sin(62*x+41*y)
        self.uv.append(((kind+.5)/10,1-stain))
        self.group.append(bone or self.bone)
        return i
    def face(self, inds, kind=0):
        self.faces.append(inds); self.mat.append(1 if kind==3 else 0)
    def finish(self, name, arm=None):
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.pts, [], self.faces)
        me.update()
        assert not me.validate(verbose=True), "Géométrie à corriger : "+name
        ob = bpy.data.objects.new(name,me)
        bpy.context.collection.objects.link(ob)
        me.materials.append(fabric)
        if 1 in self.mat: me.materials.append(glass)
        me.polygons.foreach_set('use_smooth',[True]*len(me.polygons))
        me.polygons.foreach_set('material_index',self.mat)
        col = me.color_attributes.new(name='Teinture',type='FLOAT_COLOR',domain='POINT')
        col.data.foreach_set('color', self.cols)
        me.color_attributes.active_color=col
        uv=me.uv_layers.new(name='Matiere')
        uv.data.foreach_set('uv',[x for f in self.faces for j in f for x in self.uv[j]])
        if arm:
            ob.parent=arm
            mod = ob.modifiers.new('Articulations','ARMATURE')
            mod.object=arm
            groups={}
            for i,b in enumerate(self.group):
                for part,w in (b if type(b)==list else [(b,1.)]):
                    if w>0: groups.setdefault((part,round(w,3)),[]).append(i)
            for (part,w),inds in groups.items():
                group = ob.vertex_groups.get(part) or ob.vertex_groups.new(name=part)
                group.add(inds,w,'REPLACE')
        return ob

def section(p, loops, c, k=0, n=16, r=I, power=1.0, cap=True):
    # Profil irrégulier. Chaque ligne donne hauteur, rayons, décalages et ombre.
    p=V(p)
    rows=[]
    for j,line in enumerate(loops):
        h,rx,rz,*tail=line
        dx,dz,ao = (tail+[0,0,1][len(tail):])[:3]
        row=[]
        for i in range(n):
            angle=i*tau/n
            xx,zz=cos(angle),sin(angle)
            if power!=1:
                xx=math.copysign(abs(xx)**power,xx)
                zz=math.copysign(abs(zz)**power,zz)
            pt=p+r@V((dx+rx*xx,h,dz+rz*zz))
            row.append(m.vert(pt,c,k,ao))
        if rows:
            a=rows[-1]
            for i in range(n): m.face((a[i-1],row[i-1],row[i],a[i]),k)
        rows.append(row)
    if cap:
        m.face(tuple(rows[0]),k)
        m.face(tuple(reversed(rows[-1])),k)

def ball(p, radii, c, k=0, n=12, h=8, r=I, power=1):
    if isinstance(radii,(float,int)): radii=(radii,)*3
    x,y,z=radii
    loops=[]
    for j in range(h+1):
        a=(-.489+.978*j/h)*pi
        loops.append((y*sin(a),x*cos(a),z*cos(a),0,0,.91+.09*sin(a)))
    section(p,loops,c,k,n,r,power)

def line(points, rad, c, k=0, n=8, closed=False, weights=None):
    # Profil tubulaire, pouvant être pondéré sur plusieurs os (tuyau du sac).
    pts=list(map(V,points))
    if type(rad) in (float,int): rad=[rad]*len(pts)
    rows=[]
    for j,p in enumerate(pts):
        d=(pts[(j+1)%len(pts) if closed else min(j+1,len(pts)-1)]-pts[j-1 if closed else max(j-1,0)]).normalized()
        if j==0:
            u=d.cross(Y if abs(d.y)<.8 else X).normalized()
        u=(u-d*d.dot(u)).normalized()
        v=d.cross(u)
        row=[]
        for i in range(n):
            a=i*tau/n
            row.append(m.vert(p+rad[j]*(u*cos(a)+v*sin(a)),c,k,1,weights[j] if weights else None))
        rows.append(row)
    for j,b in enumerate(rows):
        if j==0 and not closed: continue
        a=rows[j-1]
        for i in range(n): m.face((a[i-1],a[i],b[i],b[i-1]),k)
    if not closed:
        m.face(tuple(reversed(rows[0])),k)
        m.face(tuple(rows[-1]),k)

def pipe(a,b,r,c,k=0,n=12):
    a=V(a); b=V(b)
    v=b-a; t=min(.16,.18*r/max(.001,v.length))
    line([a,a+v*t,b-v*t,b],[r*.89,r,r,r*.89],c,k,n)

def ring(p,wx,wy,thick,c,k=0,r=I,n=22):
    line([V(p)+r@V((wx*cos(a*tau/n),wy*sin(a*tau/n),0)) for a in range(n)],thick,c,k,7,True)

def block(p, size, c, k=0, r=I, bevel=.2):
    # Pavé arrondi, avec des normales adoucies près des bords uniquement.
    x,y,z=[i*.5 for i in size]
    b=bevel*min(x,y,z)
    section(p,[(-y,x-b,z-b,0,0,.78),(-y+.32*b,x-.25*b,z-.25*b,0,0,.9),
               (-y+b,x,z), (y-b,x,z),(y-.32*b,x-.25*b,z-.25*b),(y,x-b,z-b)],c,k,12,r,.25)

def disc(p,rx,ry,c,k=0,r=I,n=20):
    ball(p,(rx,ry,.0045),c,k,n,5,r)

def emblem(p, rx, ry,c,k=0,count=5,ang=.28):
    p=V(p)
    origin=m.vert(p,c,k)
    pts=[]
    for i in range(count*2):
        a=i*pi/count+ang
        rr=1 if i%2==0 else .5
        pts.append(m.vert(p+V((cos(a)*rx,sin(a)*ry,0))*rr,c,k))
    for i,v in enumerate(pts):
        m.face((origin,v,pts[i-1]),k)

ink='1A233D'; navy='25355A'; cream='FFF4CF'; chalk='FFFDF1'; red='EF4337'
sun='FFBD25'; brass='ED9925'; aqua='1CD6C1'; cyan='58E1FD'; green='96DA48'
berry='ED4577'; orange='FC652A'; steel='7698AA'; silver='BED6D9'; rubber='323450'
haircolors=['693527','372527','482637','8E4929','2D2035','45212C']
skins=['F9AA70','A35A36','EC8858','FFBB80','D88451','91462F']
lips=['DF7049','883D2B','C95937','E8805A','AD5433','743127']
palettes=[
    ('EE352E','8B1E3A','FFC728','20568D','FBE598'),
    ('F6B51B','D4612D','13D2DE','2057AF','FFF4DF'),
    ('15BCA8','087B84','FFCB36','623883','FFF9E4'),
    ('FC692A','B53226','8BEC69','1E6969','FFDD97'),
    ('874BE4','4728A1','B6EF27','233968','F9F4CC'),
    ('F43A83','A31767','62DAF6','533678','FFE0D7')]
names=['CapitainePassoire','TurboLunettes','MousseTache','SuperCarton','ProutMan','TornadeRose']

def rig(index):
    bpy.ops.object.armature_add(enter_editmode=True)
    obj=bpy.context.object
    obj.name='Squelette'+str(index)
    arm=obj.data; arm.name=names[index]
    for b in list(arm.edit_bones): arm.edit_bones.remove(b)
    def bone(name,position,parent='',length=.04):
        b=arm.edit_bones.new(name); b.head=xyz(position); b.tail=b.head+V((0,0,length))
        if parent: b.parent=arm.edit_bones[parent]
        b.use_connect=False
        b.roll=0
    bone('Bassin',(0,.648,0),'',.12)
    bone('Buste',(0,.69,0),'Bassin',.28)
    bone('Tete',(0,1.077,-.012),'Buste',.36)
    bone('Sac',(0,.942,.193),'Buste',.13)
    bone('Pompe',(0,1.105,.25),'Sac')
    bone('Aiguille',(-.132,.993,.349),'Sac')
    bone('Reserve',(0,.775,.246),'Sac')
    bone('Cape',(0,1.003,.145),'Buste')
    bone('Pan',(0,.749,.306),'Cape')
    bone('Bouche',(0,1.201,-.249),'Tete')
    bone('Degout',(0,1.198,-.195),'Tete')
    for s,suffix in ((1,'D'),(-1,'G')):
        bone('Oeil'+suffix,(.095*s,1.339,-.264),'Tete')
        bone('Sourcil'+suffix,(.096*s,1.429,-.261),'Tete')
        bone('Cheveux'+suffix,(.232*s,1.484,.052),'Tete')
        bone('Cuisse'+suffix,(.11*s,.644,0),'Bassin',.175)
        bone('Mollet'+suffix,(.11*s,.386,0),'Cuisse'+suffix,.15)
        bone('Pied'+suffix,(.11*s,.128,0),'Mollet'+suffix,.06)
        bone('Bras'+suffix,(.219*s,.969,0),'Buste',.16)
        bone('Coude'+suffix,(.249*s,.754,0),'Bras'+suffix,.15)
        bone('Main'+suffix,(.249*s,.555,0),'Coude'+suffix,.039)
    bpy.ops.object.mode_set(mode='OBJECT')
    return obj

def costume(i):
    main,shade,trim,denim,hem=palettes[i]
    skin=skins[i]
    m.bone='Bassin'
    # Culotte bouffante et ceinture de bricolage.
    section((0,0,0),[(.58,.15,.1,0,.01,.73),(.612,.20,.139),(.66,.213,.143),(.714,.177,.125)],denim,n=22,power=.85)
    section((0,0,0),[(.665,.201,.14),(.677,.213,.145),(.744,.208,.142),(.751,.20,.137)],ink,n=24,power=.83)
    block((0,.711,-.148),(.111,.078,.025),trim,0)
    block((0,.711,-.163),(.073,.051,.012),shade,0)
    emblem((0,.713,-.171),.027,.023,cream)
    for s,t in ((1,'D'),(-1,'G')):
        m.bone='Bassin'
        block((.153*s,.7,-.097),(.087,.096,.065),'A25732',r=rot((0,-.52*s,0)))
        block((.163*s,.725,-.12),(.093,.047,.046),'BC7342',r=rot((0,-.52*s,0)))
        ball((.174*s,.722,-.141),.012,sun,2,8,4)
        # Jambes emboîtées dans les bottines.
        m.bone='Cuisse'+t
        section((.11*s,0,0),[(.437,.072,.077),(.464,.082,.084),(.561,.096,.1),(.62,.094,.114),(.675,.073,.085)],denim,n=14)
        section((.11*s,0,0),[(.517,.097,.101),(.521,.099,.103),(.54,.099,.103),(.544,.097,.101)],hem,n=18)
        ball((.11*s,.406,0),(.069,.103,.071),skin)
        m.bone='Mollet'+t
        ball((.11*s,.366,0),(.069,.087,.07),skin)
        pipe((.11*s,.215,0),(.11*s,.335,0),.071,hem)
        pipe((.11*s,.307,0),(.11*s,.322,0),.073,trim)
        section((.11*s,0,0),[(.104,.081,.09),(.15,.077,.081),(.252,.087,.089),(.27,.094,.095)],main,1)
        pipe((.11*s,.242,0),(.11*s,.274,0),.095,shade)
        block((.11*s,.227,.091),(.036,.065,.016),trim)
        m.bone='Pied'+t
        section((.11*s,0,0),[(.009,.095,.15,0,-.041,.72),(.017,.108,.161,0,-.042),(.053,.108,.164,0,-.043),(.073,.097,.159,0,-.04)],cream,n=18,power=.69)
        section((.11*s,0,0),[(.05,.104,.161,0,-.042),(.089,.107,.166,0,-.043),(.122,.102,.151,0,-.037),(.157,.088,.106,0,-.003),(.19,.08,.079)],main,1,n=18,power=.76)
        ball((.11*s,.094,-.149),(.104,.052,.065),hem,0,14,7)
        for j in (0,1):
            line([(.11*s+side*.065,.153-j*.012-(.012 if side else 0),-.081-j*.033) for side in (-1,0,1)],.009,cream,0,6)
        ball((.201*s,.097,-.026),(.019,.032,.031),trim)
    m.bone='Buste'
    # Sweat-shirt en forme de poire, coutures et insigne cousu.
    section((0,0,0),[(.69,.184,.128,0,0,.8),(.744,.204,.138),(.78,.203,.143),(.827,.186,.139),(.955,.221,.15),(.986,.219,.146), (1.025,.167,.117),(1.054,.083,.086)],main,1,n=24,power=.92)
    pipe((0,1.01,0),(0,1.129,0),.094,skin)
    for s,t in ((1,'D'),(-1,'G')):
        m.bone='Buste'
        line([(.165*s,.727,-.087),(.168*s,.86,-.11),(.168*s,.952,-.108),(.174*s,1.009,-.075),(.165*s,1.014,.06),(.143*s,.963,.136)],.025,ink,0,8)
        block((.168*s,.859,-.129),(.052,.042,.022),silver,2,r=rot((0,-.34*s,0)))
        m.bone='Bras'+t
        ball((.228*s,.927,0),(.094,.112,.1),main,1,14,9)
        pipe((.239*s,.852,0),(.239*s,.887,0),.089,shade)
        pipe((.238*s,.747,0),(.239*s,.865,0),.057,skin)
        ball((.249*s,.754,0),(.057,.062,.059),skin)
        m.bone='Coude'+t
        pipe((.249*s,.593,0),(.249*s,.754,0),.059,skin)
        section((.249*s,0,0),[(.531,.067,.067),(.567,.064,.065),(.676,.081,.084),(.695,.082,.087)],trim)
        pipe((.249*s,.65,0),(.249*s,.673,0),.084,shade)
        block((.33*s,.631,0),(.017,.045,.054),silver,2)
        m.bone='Main'+t
        ball((.249*s,.522,-.006),(.069,.073,.076),trim)
        for j in range(4):
            z=-.05+j*.031
            # Les doigts en deux phalanges replient la paume autour de la poignée.
            line([(.286*s,.53,z),(.298*s,.489,z),(.278*s,.457+abs(j-1)*.005,z),(.247*s,.451+abs(j-1)*.005,z)], [.022,.022,.021,.015],trim,n=7)
            ball((.248*s,.451+abs(j-1)*.005,z),.015,trim,0,8,5)
        ball((.201*s,.514,-.049),(.029,.049,.029),trim,0,10,6,rot((.63,0,-.24*s)))
    m.bone='Buste'
    if i==3:
        block((0,.893,-.128),(.304,.227,.071),'CA843C')
        for s in (-1,1):
            block((.126*s,.915,-.169),(.035,.087,.008),'FFE5A1',r=rot((0,0,-.46*s)))
    z=-.175 if i==3 else -.157
    disc((0,.903,z),.108,.099,shade)
    disc((0,.903,z-.005),.094,.088,cream)
    emblem((0,.903,z-.012),.089,.081,main,1,5 if i!=4 else 7,pi*.5)
    disc((0,.903,z-.014),.022,.022,trim)
    # Foulard.
    section((0,0,0),[(.96,.104,.139,0,0,.77),(.993,.193,.159),(1.04,.183,.139),(1.077,.128,.116)],shade,n=20)
    ring((0,1.038,0),.17,.132,.02,trim,0,rot((pi/2,0,0)))
    ball((-.12,1.,-.132),(.048,.046,.039),trim)

def details(i):
    main,shade,trim,denim,hem=palettes[i]
    m.bone='Bassin'
    if i==2:
        # Volant froncé cousu sur le short.
        for j in range(14):
            a=2*pi*j/14
            r=rot((.11,-a,.0))
            ball((.19*sin(a),.578,-.152*cos(a)),(.066,.099,.036), shade if j%2==0 else main,1 if j%2 else 0,10,7,r)
            ball((.195*sin(a),.504,-.16*cos(a)),(.032,.026,.032),hem,0,8,5)
    if i==5:
        for j in range(3):
            block(((j-1)*.067,.65,-.142),(.051,.055,.022),berry if j!=1 else trim,r=rot((0,(1-j)*.22,.12*(j-1))))
    for s,t in ((1,'D'),(-1,'G')):
        m.bone='Bras'+t
        if i==3:
            block((.237*s,.954,0),(.204,.143,.238),'D8A15C',r=rot((0,0,-.28*s)))
            block((.237*s,.912,0),(.205,.033,.24),'AA6831',r=rot((0,0,-.28*s)))
            block((.233*s,.965,-.119),(.073,.135,.014),'FBE1A1',r=rot((0,0,-.28*s)))
        elif i==4:
            ball((.238*s,.958,0),(.126,.116,.122),denim,0,14,9)
            ring((.238*s,.946,0),.124,.122,.013,trim,0,rot((pi*.5,0,.17*s)))
            for j in range(3):
                x=.244+.051*j
                line([(x*s,1.015,.0),((x+.067)*s,1.118-.027*j,.0)],[.034,.002],trim,0,9)
        elif i==1:
            for j in range(3):
                a=(j-1)*.37
                block((.254*s,.942+.076*sin(a),-.094*cos(a)),(.096,.015,.013),denim,r=rot((a,0,-s*.2)))
        elif i==5:
            for j in range(3):
                ball(((.286+.046*j)*s,.937+.041*j,-.027),(.067,.029,.039),hem if j%2 else trim,0,10,6,rot((0,.05,.62*s)))
        m.bone='Mollet'+t
        if i in (1,3,4):
            R=rot((0,-.14*s,0))
            c=['',denim,'','BE7D3E',shade][i]
            block((.11*s,.369,-.048),(.152,.136,.089),c,r=R,bevel=.37)
            block((.11*s,.372,-.097),(.104,.086,.029),trim if i!=3 else 'FCDC92',r=R,bevel=.45)
            block((.11*s,.373,-.113),(.064,.021,.009),c,r=R)
        elif i==5:
            for j in range(3):
                pipe((.11*s,.325+.026*j,0),(.11*s,.35+.026*j,0),.072,hem if j%2 else main)
        m.bone='Pied'+t
        if i==1:
            block((.11*s,.042,-.193),(.212,.064,.148),trim,r=rot((-.11,-s*.116,0)))
            for j in range(3): block((.11*s+(j-1)*.055,.078,-.219),(.015,.021,.087),denim)
        elif i==3:
            block((.11*s,.116,-.151),(.204,.081,.149),'CE904E',r=rot((-.2,0,0)))
            block((.11*s,.127,-.149),(.058,.093,.162),'F8D38D',r=rot((-.2,0,.1*s)))
        elif i==5:
            for j in range(2):
                ball(((.202+.021*j)*s,.147+.05*j,.043),(.022,.032,.069),trim if j==0 else cream,0,10,6,rot((-.42,0,-.15*s)))

def cape(i):
    main,shade,trim,denim,hem=palettes[i]
    # Deux épaisseurs de drap, bords ourlés et empiècements.
    prev=None
    for j in range(15):
        t=j/14
        J=[]
        for l in range(17):
            u=l/8-1
            hemline=.028*cos(3*u*pi+.36)+.012*sin(6*u)
            x=(.22+.151*t)*u
            y=1.012-.628*t+t**3*hemline
            z=.144+.323*t+(.017+.011*t)*cos(3.1*u*pi+.13)+.03*sin(t*pi)-.051*u*u
            b=min(1.,max(0.,(t-.23)/.51))
            group=[('Cape',1-b),('Pan',b)]
            c=(trim if (abs(u)==1 or j==14) else (shade if j==13 else main))
            pt=V((x,y,z))
            J.append([m.vert(pt+Z*dz,c if dz>0 else shade, 1 if c==main else 0,.71+.25*(.5+.5*cos(3.1*u*pi+.13)),group) for dz in (.003,-.003)])
        if prev:
            for a in range(1,len(J)):
                for q in [0,1]:
                    face=[prev[a-1][q],J[a-1][q],J[a][q],prev[a][q]]
                    m.face(face[::-1] if q else face)
            for a in (0,16):
                m.face([prev[a][0],J[a][0],J[a][1],prev[a][1]])
        prev=J

def face(i):
    main,shade,trim,denim,hem=palettes[i]
    skin=skins[i]; mouth=lips[i]; hair=haircolors[i]
    m.bone='Tete'
    section((0,0,0),[
        (1.078,.068,.084,0,-.061,.61),(1.095,.128,.139,0,-.059,.78),
        (1.124,.18,.177,0,-.047,.89),(1.17,.23,.214,0,-.029),
        (1.219,.261,.232,0,-.021),(1.266,.267,.24,0,-.012),
        (1.317,.263,.248,0,-.006),(1.389,.266,.253,0,-.004),
        (1.448,.263,.253),(1.511,.244,.232),(1.564,.206,.206),
        (1.609,.142,.144),(1.634,.08,.08),(1.64,.015,.015)
    ],skin,n=34,power=.93)
    ball((0,1.38,.078),(.281,.273,.221),hair,0,20,12)
    if i in (2,4,5):
        # Une calotte continue sous les mèches évite les trous au sommet du crâne.
        section((0,0,0),[(1.472,.269,.253),(1.53,.252,.242),(1.585,.221,.214),
                 (1.629,.159,.162),(1.656,.099,.094),(1.663,.033,.036)],hair,n=24)
    for s,t in ((1,'D'),(-1,'G')):
        ball((.258*s,1.277,-.022),(.055,.078,.052),skin)
        ball((.276*s,1.28,-.056),(.031,.048,.022),mouth)
        ball((.269*s,1.266,-.073),(.018,.021,.01),skin)
        if i in (2,5): ball((.281*s,1.221,-.051),.021,trim,2)
        ball((.243*s,1.391,.012),(.053,.133,.127),hair,0,12,8,rot((-.4,0,0)))
        # Masque découpé en feutre, tirant sur les tempes.
        line([(.15*s,1.353,-.208),(.227*s,1.354,-.153),(.266*s,1.365,-.059),(.282*s,1.374,.033),(.25*s,1.367,.166)],.025,shade)
        R=rot((0,-.24*s,.13*s))
        ball((.101*s,1.343,-.227),(.128,.107,.041),denim if i==1 else shade,0,20,10,R,.82)
        if i==1:
            ring((.101*s,1.34,-.262),.102,.089,.012,cyan,0,R)
        if i==4:
            line([(.145*s,1.372,-.246),(.20*s,1.407,-.196),(.24*s,1.462,-.18)],[.032,.024,.002],trim)
        # Pommettes, taches de rousseur et petit rebord d'oreille.
        ball((.178*s,1.236,-.199),(.047,.021,.011),mouth,0,12,6,rot((0,-.77*s,0)))
        for j in range(3):
            ball(((.147+.023*j)*s,1.239+.009*(j%2),-.231+.019*j),.005,'923F2C',0,7,4)
        m.bone='Oeil'+t
        ball((.097*s,1.338,-.251),(.083,.081,.043),'271E34',4,28,13,R)
        ball((.097*s,1.335,-.255),(.08,.079,.043),chalk,4,28,13,R)
        iris=['2B7E91','743727','407643','356A8B','984726','365B73'][i]
        disc((.087*s,1.335,-.299),.044,.056,'241926',4,R,26)
        disc((.087*s,1.333,-.303),.04,.051,iris,4,R,26)
        disc((.085*s,1.341,-.308),.032,.041,'16152D',4,R,26)
        ball((.085*s-.013,1.366,-.313),(.015,.017,.007),chalk,5,10,6)
        ball((.085*s+.016,1.316,-.314),.006,cream,5,8,4)
        if i in (2,5):
            for j in range(2):
                line([((.157+.005*j)*s,1.38-.015*j,-.267),((.18+.009*j)*s,1.404-.017*j,-.251)],[.009,.002],ink,4)
        m.bone='Sourcil'+t
        line([(.026*s,1.432,-.266),(.068*s,1.446,-.267),(.107*s,1.45,-.258),(.149*s,1.445,-.236),(.172*s,1.431,-.217)], [.009,.015,.016,.012,.004],hair,4)
        m.bone='Tete'
    # Nez, commissures, quenottes et langue.
    ball((0,1.277,-.262),(.044,.035,.04),skin,0,16,8)
    ball((-.009,1.289,-.3),(.013,.005,.002),hem)
    m.bone='Bouche'
    R=rot((-.16,0,.085))
    ball((0,1.188,-.245),(.087,.043,.013),'461C2B',4,20,8,R,.8)
    block((-.008,1.208,-.259),(.127,.023,.009),chalk,4,R)
    ball((.018,1.169,-.255),(.046,.014,.006),'FB6871',4,14,6,R)
    for s in (-1,1):
        line([(.054*s,1.198+.004*s,-.253),(.081*s,1.207+.006*s,-.244),(.096*s,1.216+.007*s,-.236)],[.012,.008,.003],'54212B',4)
    # La seconde bouche est rangée sous la peau, puis avancée par le contrôleur.
    m.bone='Degout'
    ball((0,1.19,-.195),(.065,.049,.015),'341522',4,18,8,rot((-.125,0,-.045)),.84)
    ball((.003,1.169,-.206),(.039,.015,.006),'E86970',4,12,6)
    block((-.008,1.218,-.21),(.083,.017,.007),chalk,4,rot((-.15,0,-.045)))
    m.bone='Tete'
    # Boucles et mèches effilées de la nuque au front.
    for j in range(11):
        a=j*pi/10
        x=.243*cos(a); z=.214*sin(a)+.045
        ball((x,1.297+.035*cos(7*a),z),(.07,.091,.068),hair,0,10,6,rot((.31,0,-.15*cos(a))))
    premier_sommet_cheveux=len(m.pts)
    for j in range(6):
        x=(j-2.5)*.069
        z=-sqrt(.26**2-x*x)+.035
        ball((x,1.522-.042*abs(x)*4,z),(.078,.098,.064),hair,0,12,7,rot((.24,0,-.55)))
    if i==0:
        # Plaquer la frange à l'intérieur du casque sans toucher aux sourcils.
        for j in range(premier_sommet_cheveux,len(m.pts)):
            x,z,y=m.pts[j]
            rayon=math.hypot(x,z)
            limite=.286-max(0.,y-1.482)*.56
            if rayon>limite:
                m.pts[j]=(x*limite/rayon,z*limite/rayon,y)
        # Vieille passoire émaillée, deux anses, trous sertis et autocollants.
        section((0,0,0),[(1.459,.305,.302,0,0,.65),(1.49,.304,.302),(1.553,.293,.287),(1.613,.262,.256),(1.667,.213,.205),(1.697,.147,.145),(1.706,.088,.085)],silver,2,30)
        ring((0,1.476,0),.304,.302,.017,'48668C',2,rot((pi/2,0,0)),36)
        ring((0,1.699,0),.12,.12,.014,steel,2,rot((pi/2,0,0)))
        for s in (-1,1):
            line([(.278*s,1.483,-.087),(.361*s,1.499,-.083),(.393*s,1.52,-.059),(.402*s,1.523,0),(.393*s,1.52,.059),(.361*s,1.499,.083),(.278*s,1.483,.087)],.018,red)
        for j,(radius,height,tilt,count) in enumerate(((.303,1.522,.17,18),(.283,1.589,.5,16),(.236,1.646,.8,14))):
            for l in range(count):
                a=tau*(l+.5*(j%2))/count
                if cos(a)>.94: continue
                R=rot((tilt,-a,0))
                disc((radius*sin(a),height,-radius*cos(a)),.015,.015,'263856',0,R,8)
        disc((0,1.564,-.294),.069,.065,red,0,rot((.36,0,0)))
        emblem((0,1.564,-.312),.051,.045,cream)
        ball((0,1.731,0),(.056,.04,.055),red)
    if i==1:
        # Vieux bonnet de bain et mini-tuba.
        section((0,0,0),[(1.48,.278,.269),(1.535,.274,.261),(1.595,.239,.23),(1.642,.176,.173),(1.671,.095,.092),(1.679,.016,.016)],denim,n=22)
        ring((0,1.503,0),.272,.26,.024,trim,0,rot((pi/2,0,0)))
        for a in range(-2,3):
            line([(.051*a,1.509,-.262+.005*a*a),(.039*a,1.62,-.21),(.03*a,1.674,-.067),(.03*a,1.673,.083),(.039*a,1.62,.206),(.051*a,1.509,.261-.005*a*a)],.007,cyan)
        line([(-.222,1.356,-.13),(-.319,1.39,-.086),(-.33,1.48,-.012),(-.339,1.712,.035),(-.377,1.744,.04)],.027,sun)
        pipe((-.336,1.647,.021),(-.34,1.708,.034),.034,orange)
    if i==2:
        for s,t in ((1,'D'),(-1,'G')):
            m.bone='Cheveux'+t
            ball((.256*s,1.515,.078),.067,trim)
            for k in range(6):
                a=.25*k
                ball(((.312+.118*sin(a*1.53))*s,1.552-.495*(1-cos(a)),.088+.021*k),(.083-.006*k,.085-.003*k,.081-.005*k),hair,0,12,8,rot((0,.1,.3*s)))
            ball((.415*s,1.147,.205),(.053,.038,.053),trim)
            ball((.412*s,1.108,.211),(.044,.045,.045),hair)
            m.bone='Tete'
        ring((0,1.52,.026),.267,.257,.027,main,1,rot((pi/2,0,0)))
        for z in range(6):
            a=z*tau/6
            ball((-.163+.05*cos(a),1.532+.05*sin(a),-.206),(.032,.032,.019),cream)
        ball((-.163,1.532,-.226),.031,sun)
    if i==3:
        # Couronne de carton cannelé et ruban de masquage.
        block((0,1.56,0),(.604,.2,.564),'C48A52')
        block((0,1.47,0),(.615,.036,.574),'9C5C34')
        for s in (-1,1):
            block((.242*s,1.581,-.259),(.087,.224,.036),'F3CA81',r=rot((0,0,-.2*s)))
            block((.302*s,1.391,.016),(.042,.269,.318),'CE904E')
            disc((.323*s,1.378,.015),.079,.077,trim,0,rot((0,pi/2,0)))
        for j in range(-2,3):
            block((j*.097,1.681+.014*(j%2),-.221),(.062,.111,.032),'D79547',r=rot((0,0,j*.102)))
        emblem((0,1.559,-.291),.075,.069,cream,0,6)
        ball((0,1.558,-.295),.019,red)
    if i==4:
        for j in range(-3,4):
            a=j*.33
            y=1.36+.263*cos(a); z=.261*sin(a)
            line([(0,y,z),(.014,y+.062*cos(a),z+.066*sin(a)),(.02,y+.136*cos(a),z+.128*sin(a)+.048)],[.076,.054,.003],trim if j%2==0 else '55C65D',0,10)
        for s in (-1,1):
            ball((.26*s,1.342,0),(.057,.104,.099),main,1)
            ball((.293*s,1.339,.005),(.037,.081,.08),trim)
    if i==5:
        for s,t in ((1,'D'),(-1,'G')):
            m.bone='Cheveux'+t
            for j in range(9):
                a=tau*j/9
                ball((.252*s+.079*cos(a),1.562+.091*sin(a),.12+.043*cos(3*a)),(.098,.096,.117), hair if j%2 else '592B35',0,12,8)
            ball((.233*s,1.553,.142),.14,hair)
            m.bone='Tete'
        for j in range(9):
            a=(j-4)*.295
            ball((.233*sin(a),1.535+.046*cos(3*a),-.19*cos(a)),.088,hair)
        ring((0,1.499,0),.277,.265,.022,trim,0,rot((pi/2,0,0)))
        for s in (-1,1):
            ball((-.136+.084*s,1.577,-.234),(.094,.067,.041),main,1,12,7,rot((0,0,.36*s)))
        ball((-.136,1.573,-.26),.05,trim)

def backpack(i):
    main,shade,trim,denim,hem=palettes[i]
    m.bone='Sac'
    block((0,.909,.191),(.405,.445,.152),ink,bevel=.46)
    block((0,.94,.229),(.419,.373,.112),main,1,bevel=.4)
    # Bocal : les anneaux laissent paraître le niveau de la réserve et la mousse.
    section((0,0,.289),[(.781,.125,.113),(.821,.131,.118),(1.061,.131,.118),(1.091,.12,.108)],'9EE5ED',3,20,cap=False)
    m.bone='Reserve'
    section((0,.775,.289),[(0,.11,.104),(.034,.12,.107),(.228,.118,.106),(.247,.105,.093),(.262,.069,.061)],'804120',n=20)
    for j in range(5):
        a=j*tau/5
        ball((.064*cos(a),1.021+.014*sin(a),.285+.064*sin(a)),(.052,.031,.042),'A75728',0,9,5)
    m.bone='Sac'
    for j,y in enumerate((.778,1.087)):
        pipe((0,y-.029,.286),(0,y+.034,.286),.148,steel,2,22)
        pipe((0,y-.015,.286),(0,y+.016,.286),.153,trim,0,22)
        for s in (-1,1):
            ball((.096*s,y,.404),.015,ink,2,8,5)
    # Côté moteur et soufflets.
    block((.157,.913,.304),(.092,.293,.118),shade)
    for j in range(5):
        block((.16,.84+j*.023,.366),(.062,.011,.014),ink)
    for j in range(3):
        ball((.161,.968+.033*j,.368),(.019,.015,.014),[green,sun,red][j],5,12,7)
    for j in range(5):
        block((-.076,.835+j*.047,.389),(.041 if j%2==0 else .024,.007,.012),cream)
    # Autocollant "attention, prout".
    disc((.048,.891,.406),.042,.045,cream)
    disc((.048,.891,.41),.035,.037,sun)
    block((.048,.902,.416),(.009,.031,.006),ink)
    ball((.048,.878,.416),.005,ink)
    pipe((-.154,.773,.268),(-.154,1.07,.268),.063,steel,2)
    pipe((-.154,.819,.268),(-.154,.944,.268),.067,main,1)
    for j in range(3):
        pipe((-.154,.835+.023*j,.268),(-.154,.845+.023*j,.268),.069,ink)
    pipe((-.132,.993,.283),(-.132,.993,.349),.078,ink,0,18)
    disc((-.132,.993,.349),.062,.062,cream)
    for j in range(11):
        a=j*.39-.38
        disc((-.132+.05*cos(a),.993+.05*sin(a),.355),.005,.006,red if j<3 else navy,0,I,7)
    m.bone='Aiguille'
    line([(-.132,.993,.358),(-.132,1.038,.358)],[.008,.003],red)
    ball((-.132,.993,.359),.013,navy)
    m.bone='Pompe'
    pipe((0,1.103,.275),(0,1.167,.275),.047,ink)
    pipe((0,1.14,.275),(0,1.175,.275),.079,red,0,16)
    m.bone='Sac'
    line([(-.029,1.118,.274),(-.077,1.16,.26),(-.149,1.175,.24),(-.228,1.137,.225),(-.223,.985,.221),(-.199,.97,.244)],.019,trim)
    # Tuyau souple : groupage pondéré entre le sac et le gant.
    pts=[(.165,.843,.268),(.238,.788,.248),(.306,.703,.231),(.362,.594,.192),(.385,.513,.129),(.367,.465,.079),(.321,.457,.035),(.271,.483,.008)]
    weights=[[('Sac',1-f),('MainD',f)] for f in (0.,.05,.26,.50,.73,.92,1.,1.)]
    line(pts,.021,ink,6,9,weights=weights)
    for j in range(1,len(pts)-1):
        p=V(pts[j]); d=(V(pts[j+1])-V(pts[j-1])).normalized()
        line((p-.011*d,p+.011*d),.024,trim,6,8,weights=[weights[j]]*2)

def launcher(i):
    base_c=[aqua,'5385F1','F46532','AF52E0','B16A32','46CFE1'][i]
    accent=[orange,sun,green,aqua,sun,red][i]
    # Origine au centre du gant. Les jouets pointent vers -Z.
    def barrel(z0,z1,r,c,k=0,y=.103,x=0):
        pipe((x,y,z0),(x,y,z1),r,c,k,16)
    block((0,.002,0),(.071,.192,.086),ink,r=rot((.153,0,0)))
    block((0,-.078,-.01),(.091,.036,.103),accent)
    block((0,.102,-.019),(.148,.141,.233),base_c,bevel=.43)
    block((0,.114,.087),(.124,.116,.058),accent)
    barrel(.104,.133,.042,ink)
    barrel(.135,.14,.026,green,5)
    for s in (-1,1):
        block((.071*s,.107,.002),(.02,.079,.094),cream)
        ball((.083*s,.11,.004),(.008,.028,.029),accent)
        for j in range(3):
            block((.076*s,.106,-.074-.013*j),(.012,.061,.006),ink)
    if i==0:
        barrel(-.116,-.285,.074,ink)
        for j in range(4): barrel(-.135-.037*j,-.162-.037*j,.081,base_c)
        barrel(-.262,-.326,.092,accent)
        barrel(-.319,-.33,.073,sun)
        barrel(-.33,-.335,.053,ink)
        block((0,.181,-.234),(.022,.049,.048),red)
        ball((0,.196,-.042),(.048,.051,.056),red)
    if i==1:
        barrel(-.11,-.195,.106,navy)
        for j in range(4):
            a=pi*.5*j
            x=.062*cos(a); y=.103+.062*sin(a)
            barrel(-.192,-.406,.047,steel,2,y,x)
            barrel(-.39,-.449,.049,accent,0,y,x)
            barrel(-.448,-.453,.033,ink,0,y,x)
        barrel(-.24,-.31,.119,base_c)
        barrel(-.297,-.323,.121,accent)
        pipe((0,.148,-.093),(0,.283,-.093),.048,ink)
        block((0,.288,-.093),(.112,.129,.143),accent)
        for j in range(3): block((0,.258+.023*j,-.094),(.115,.011,.094),orange)
    if i==2:
        section((0,.103,0),[(.11,.082,.082),(.18,.099,.098),(.239,.127,.126),(.345,.172,.172),(.415,.183,.183)],base_c,n=22,r=rot((-pi/2,0,0)))
        barrel(-.221,-.267,.14,cream)
        barrel(-.371,-.435,.189,accent)
        barrel(-.431,-.44,.162,navy)
        barrel(-.44,-.444,.103,ink)
        line([(-.085,.211,-.301),(-.116,.293,-.216),(-.033,.32,-.132),(.051,.244,-.125),(.085,.17,-.178)],.018,accent)
    if i==3:
        barrel(-.098,-.586,.043,steel,2)
        barrel(-.122,-.322,.064,base_c)
        for j in range(5): barrel(-.153-.03*j,-.165-.03*j,.071,accent)
        barrel(-.494,-.619,.058,base_c)
        barrel(-.589,-.653,.063,accent)
        barrel(-.65,-.657,.043,ink)
        block((0,.193,-.095),(.06,.099,.105),navy)
        barrel(.052,-.257,.047,accent,0,.256)
        barrel(.087,.009,.056,ink,0,.256)
        barrel(.093,.085,.043,cyan,5,.256)
        barrel(-.242,-.295,.062,navy,0,.256)
        barrel(-.294,-.298,.047,cyan,5,.256)
        block((0,.078,.164),(.091,.114,.134),base_c,0,rot((-.23,0,0)))
    if i==4:
        block((0,.088,-.212),(.173,.113,.292),base_c)
        for s in (-1,1):
            line([(.051*s,.093,-.206),(.135*s,.159,-.24),(.177*s,.322,-.301)],[.056,.045,.04],base_c)
            ball((.177*s,.322,-.301),.054,accent)
            line([(.177*s,.322,-.301),(.081*s,.248,-.103),(.04*s,.228,-.086)],.014,red)
        ball((0,.225,-.09),(.085,.054,.072),cream)
        for j in range(3):
            ball((0,.258+.042*j,-.093),(.078-.02*j,.044,.069-.018*j),'85482D')
    if i==5:
        barrel(-.114,-.294,.047,steel,2)
        for j in range(6): barrel(-.119-.023*j,-.129-.023*j,.052,accent)
        block((0,.102,-.321),(.294,.094,.102),base_c)
        block((0,.104,-.372),(.282,.076,.026),ink)
        block((0,.101,-.386),(.223,.018,.009),cyan,5)
        pipe((0,.172,.018),(0,.208,.018),.049,accent)

def glove(right):
    # Gants de vaisselle en vue subjective. La main droite étreint la poignée,
    # la gauche porte le canon et se déplace pendant le remplissage.
    if right:
        w=V((.061,-.023,.047))
        tip=V((.31,-.246,.324))
        ball((.046,-.007,.002),(.061,.077,.07),sun,7,18,11,rot((-.28,.0,-.17)))
        for j in range(4):
            y=.033-j*.027
            z=-.043+.008*j
            line([(.063,y,z),(.028,y-.003,z-.011),(-.019,y-.004,z-.006),(-.037,y-.007,z+.029)], [.018,.017,.016,.014],sun,7,10)
            ball((-.037,y-.007,z+.029),.014,sun,7,10,6)
        line([(.071,-.011,.036),(.039,.015,.063),(-.002,.027,.059),(-.044,.027,.044)], [.029,.026,.023,.02],sun,7,12)
        ball((-.044,.027,.044),.020,sun,7)
        line([(.077,-.051,.004),(.153,-.049,.024),(.24,-.115,.09),(.286,-.227,.153)],.017,ink)
        pipe((.133,-.049,.021),(.147,-.049,.024),.021,red,8)
    else:
        w=V((-.072,-.009,-.15))
        tip=V((-.398,-.271,.244))
        ball((-.039,.008,-.172),(.077,.046,.078),sun,7,18,10,rot((0,.079,-.26)))
        for j in range(4):
            z=-.215+j*.03
            line([(-.036,.0,z),(.011,.005,z),(.048,.026,z),(.055,.058,z)], [.022,.018,.016,.013],sun,7,9)
            ball((.055,.058,z),.014,sun,7,9,6)
        line([(-.072,.002,-.142),(-.092,.036,-.142),(-.094,.069,-.183),(-.091,.081,-.208)], [.028,.023,.022,.018],sun,7,12)
        ball((-.091,.081,-.208),.019,sun,7)
    d=tip-w
    line([w,w+d*.22,w+d*.33,w+d*.43,tip],[.047,.062,.07,.068,.094],sun,7,16)
    pipe(w+d*.26,w+d*.39,.078,red,8,20)
    pipe(w+d*.26,w+d*.29,.08,cream,0,20)
    pipe(w+d*.39,w+d*.44,.081,ink,0,20)
    pipe(w+d*.51,w+d*.87,.094,red,8,18)
    if not right:
        p=w+d*.31+Y*.062
        ball(p,(.062,.026,.055),ink,0,16,8)
        ball(p+Y*.012,(.051,.023,.047),cream,0,16,8)
        pipe(p+Y*.037,p+Y*.038+V((.024,.0,.015)),.005,red)
        ball(p+Y*.034,.007,ink)

def export(objects, name):
    bpy.ops.object.select_all(action='DESELECT')
    for ob in objects: ob.select_set(True)
    bpy.context.view_layer.objects.active=objects[0]
    bpy.context.view_layer.update()
    result=bpy.ops.export_scene.gltf(
        filepath=str(dest/(name+'.glb')),export_format='GLB',use_selection=True,
        export_yup=True,export_animations=False,export_skins=True,
        export_rest_position_armature=True,export_vertex_color='ACTIVE',
        export_all_vertex_colors=False,export_cameras=False,export_lights=False,
        export_normals=True,export_texcoords=True, export_materials='EXPORT')
    assert result=={'FINISHED'}

for i,name in enumerate(names):
    arm=rig(i)
    m=Model()
    costume(i); details(i); cape(i); face(i); backpack(i)
    child=m.finish(name,arm)
    print(name,len(m.pts),'sommets,',len(m.faces),'faces')
    export([arm,child],'hero_%s'%i)
    arm.location.x=(i-2.5)*1.3

toys=[]
for i in range(6):
    m=Model()
    launcher(i)
    toys.append(m.finish('Jouet'+str(i)))
export(toys,'jouets')
for i,ob in enumerate(toys):
    ob.location=(1.3*(i-2.5),-.89,.71)
    ob.rotation_euler.z=-1.24
gloves=[]
for side in ('D','G'):
    m=Model()
    glove(side=='D')
    gloves.append(m.finish('Gant'+side))
export(gloves,'gants')
for ob in gloves:
    ob.location=(0,-1.62,.68)
bpy.ops.object.select_all(action='DESELECT')
# Blender conserve les octets après la fin du chemin dans le fichier .blend.
# Écraser le chemin entier avant de choisir le dossier relatif du projet.
for screen in bpy.data.screens:
    for area in screen.areas:
        for space in area.spaces:
            if space.type == "FILE_BROWSER" and space.params:
                space.params.directory = b"/" * len(space.params.directory)
                space.params.directory = b"//"
bpy.ops.wm.save_as_mainfile(filepath=str(base/'L_atelier_du_mercredi.blend'),compress=True)
