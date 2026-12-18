"""Plan de Montcrottin. Coordonnées locales en mètres, Y en hauteur, rue côté +Z.
La géométrie est groupée par distance et par quartier avant import dans Godot.
Les données sont communes au jeu et au projet Blender modifiable."""
from math import *
from random import uniform as U, randint as I, choice as pick, seed
from contextlib import contextmanager
from array import array
from functools import lru_cache
import os,json,struct
from PIL import Image,ImageDraw,ImageFilter,ImageChops

seed(1977)
prefix=os.environ["TMPDIR"]+"/village."
lots={}
plan={key:[] for key in ["signs","boxes","actions","motion","paths","bushes","ladders","cars","lights"]}
sol=array('f')
ox=oy=oz=angle=si=0.
co=1.
lot=None
def chose(key):
    global lot
    if key not in lots: lots[key]=array("f"),array("f"),array("f"),array("I")
    lot=lots[key]

@contextmanager
def local(x=0,y=0,z=0,a=0,lod=None,model=None):
    global ox,oy,oz,angle,si,co,lot
    save=ox,oy,oz,angle,si,co,lot
    ox,oy,oz=W(x,y,z);angle+=a;si,co=sin(angle),cos(angle)
    if model: chose("modele_"+model)
    elif lod:
        step={"d":15,"m":24,"f":80,"p":32}[lod]
        chose(("lot_%s_%d_%d"%(lod,round(ox/step),round(oz/step))).replace("-","s"))
    yield
    ox,oy,oz,angle,si,co,lot=save

def W(x,y,z): return ox+x*co+z*si,oy+y,oz+z*co-x*si
def R(x,y,z): return x*co+z*si,y,z*co-x*si
def sub(a,b):return a[0]-b[0],a[1]-b[1],a[2]-b[2]
def add(a,b):return a[0]+b[0],a[1]+b[1],a[2]+b[2]
def mul(a,t):return a[0]*t,a[1]*t,a[2]*t
def cross(a,b):return a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]
def unit(a):return mul(a,1/max(1e-10,hypot(*a)))
@lru_cache(None)
def rgb(c):return tuple(n/255 for n in bytes.fromhex(c))
def color(c):return rgb(c) if isinstance(c,str) else c
def shade(c,k):return tuple(min(1,v*k) for v in color(c))
def tint(c,variation=.08):return shade(c,U(1-variation,1+variation))
def put(p,n,c,m):
    lot[0].extend(p);lot[1].extend(n);lot[2].extend(color(c));lot[2].append(m/255.)
def face(v,c,m=0,n=None,corners=None,collide=False):
    a,b,d=v[:3]
    normal=R(*(unit(cross(sub(b,a),sub(d,a))) if n is None else n))
    idx=len(lot[0])//3
    for j,p in enumerate(v):put(W(*p),normal,c if corners is None else corners[j],m)
    for i in range(1,len(v)-1):
        lot[3].extend((idx,idx+i+1,idx+i))
        if collide:
            for j in (0,i+1,i):sol.extend(W(*v[j]))
def solid(x,y,z,w,h,d,rx=0,rz=0):
    plan["boxes"].append([W(x,y,z),[w,h,d],[rx,angle,rz]])
def path(x,z,y=0):plan["paths"].append(W(x,y,z))
def sign(x,y,z,text,size,c="fff5cc",a=0):plan["signs"].append([W(x,y,z),angle+a,text,size,c])
def act(x,y,z,model,kind,press=None):plan["actions"].append([W(x,y,z),angle,model,kind,W(*(press or (x,y,z)))])
def motion(x,y,z,model,kind,a=0):plan["motion"].append([W(x,y,z),angle+a,model,kind,U(0,6)])
def B(x,y,z,w,h,d,c,m=0,col=False,rx=0,rz=0):
    if col:solid(x,y,z,w,h,d,rx,rz)
    cx,sx,cz,sz=cos(rx),sin(rx),cos(rz),sin(rz)
    def pt(i,j,k):
        a,b,g=i*w*.5,j*h*.5,k*d*.5
        a,b=a*cz-b*sz,b*cz+a*sz
        return x+a,y+b*cx-g*sx,z+b*sx+g*cx
    pts=[pt(i,j,k) for k in (-1,1) for j in (-1,1) for i in (-1,1)]
    for ids in ((4,5,7,6),(1,0,2,3),(5,1,3,7),(0,4,6,2),(6,7,3,2),(0,1,5,4)):
        v=[pts[i] for i in ids]
        face(v,c,m,corners=[shade(c,.82),shade(c,.82),c,c] if h>2.65 and ids[0] in [4,1,5,0] and ids[-1]!=4 else None)
def tube(p,q,r,c,m=0,r2=None,k=8,caps=True):
    if r2 is None:r2=r
    a=unit(sub(q,p));b=unit(cross(a,(0,1,0) if abs(a[1])<.95 else (1,0,0)));v=cross(a,b)
    idx=len(lot[0])//3
    u0=[];u1=[]
    for j in range(k):
        t=tau*j/k
        norm=add(mul(b,cos(t)),mul(v,sin(t)))
        u0.append(add(p,mul(norm,r)));u1.append(add(q,mul(norm,r2)))
        norm=R(*unit(add(norm,mul(a,(r-r2)/max(.001,hypot(*sub(p,q)))))))
        put(W(*u0[-1]),norm,c,m);put(W(*u1[-1]),norm,c,m)
        l=idx+2*j;o=idx+2*((j+1)%k)
        lot[3].extend((l,o+1,o,l,l+1,o+1))
    if caps:
        face(list(reversed(u0)),c,m,mul(a,-1));face(u1,c,m,a)
def cyl(x,y,z,r,h,c,m=0,r2=None,k=12):tube((x,y-h*.5,z),(x,y+h*.5,z),r,c,m,r2,k)
def E(x,y,z,w,h,d,c,m=0,k=8,rings=5,jitter=0):
    base=len(lot[0])//3
    for i in range(rings+1):
        b=pi*(i/rings-.5);cb,sb=cos(b),sin(b)
        shade1=shade(c,.78+.22*(sb+1)*.5)
        for j in range(k):
            a=(j+.5*(i%2) if jitter else j)*tau/k
            u,v=cos(a)*cb,sin(a)*cb
            t=U(1-jitter,1+jitter) if jitter and i and i<rings else 1
            put(W(x+u*w*t,y+sb*h*t,z+v*d*t),R(*unit((u/w,sb/h,v/d))),shade1,m)
            if i==rings:continue
            f=base+k*i+j;l=base+k*i+(j+1)%k
            if i>0:lot[3].extend((f,l,f+k))
            if i<rings-1:lot[3].extend((l,l+k,f+k))
def disk(x,y,z,r,c,m=0,k=24):
    face([(x+r*cos(a*tau/k),y,z-r*sin(a*tau/k)) for a in range(k)],c,m)
def ring(x,y,z,r,s,c,m=0,k=24):
    for i in range(k):
        face([(x+cos(t*tau/k)*a,y,z-sin(t*tau/k)*a) for t,a in [(i,r),(i,s),(i+1,s),(i+1,r)]],c,m)
def paving(x,z,w,d,c,m=1,y=.014):
    face([(x-w/2,y,z+d/2),(x+w/2,y,z+d/2),(x+w/2,y,z-d/2),(x-w/2,y,z-d/2)],c,m)
def arc(x,y,z,r,s,c,start=0,end=pi,k=16):
    for i in range(k):
        def pt(t,a): return x+a*cos(start+t*(end-start)/k),y+a*sin(start+t*(end-start)/k),z
        face([pt(i,r),pt(i,s),pt(i+1,s),pt(i+1,r)],c)
def pane(x,y,z,r,c,k=20):
    tube((x,y,z-.03),(x,y,z+.03),r,c,k=k)
def cable(p,q,depth,r,c,nb=12):
    last=p
    for i in range(1,nb+1):
        t=i/nb;at=add(add(mul(p,1-t),mul(q,t)),(0,-sin(pi*t)*depth,0))
        tube(last,at,r,c,k=5,caps=False);last=at

# Palette d'été, tuiles en terre cuite et zinc.
cream="fff2cb";wood="945136";oak="cb8a4c";iron="32444b";brass="f4be55";shadow="423435";jade="287968";red="dd4439";sky="518eac";white="fffbea";stone="ddc9ae";sand="e2c18e"
blooms=["ec4d67","ffcb34","ff785a","faf1e8","e53363","ce6edf"]
def fleur(x,y,z,r=.1,c=None):
    E(x,y,z,r,r*.75,r,c or pick(blooms),3,5,3)
    E(x,y+.04,z+r*.67,r*.34,r*.34,r*.34,brass,0,4,2)
def pot(x,z,y=0,r=.29):
    cyl(x,y+r*.73,z,r*.73,r*1.46,tint("c96540"),0,r)
    cyl(x,y+r*1.33,z,r*1.13,r*.32,"e58052")
    disk(x,y+r*1.51,z,r*.87,shadow)
    for j in range(6):
        a=tau*j/6
        E(x+cos(a)*r*.69,y+r*1.92,z+sin(a)*r*.69,r*.51,r*U(.48,.92),r*.45,pick(["73ac45","3e8945","a7c44b"]),3,6,3,.14)
        fleur(x+cos(a)*r,y+r*2.56,z+sin(a)*r,r*.38)
def flore(x,y,z,w):
    B(x,y,z,w,.22,.29,"a35338")
    B(x,y+.1,z,w+.07,.06,.34,"d97950")
    pet=pick(blooms)
    for j in range(int(w*7)):
        xx=x-w*.44+j/7
        E(xx,y+.18,z+.05,.19,.16,.17,pick(["408644","659333","8cbe43"]),3,5,3,.17)
        fleur(xx,y+U(.16,.33),z+.16,.094,pet if j%3 else pick(blooms))
def window(x,y,z,shutter,w=1.13,h=1.55,detail=True,box=False):
    B(x,y,z+.03,w+.27,h+.23,.13,cream)
    B(x,y,z+.103,w+.08,h+.07,.06,"5f4a42")
    B(x,y,z+.146,w-.07,h-.07,.035,pick(["425867","577782","688995","36556a"]),6)
    for s in (-1,1):
        xx=x+s*(w*.75+.13)
        B(xx,y,z+.12,w*.48,h+.05,.105,shutter)
        if detail:
            for j in range(5): B(xx,y+(j-2)*h*.167,z+.188,w*.38,.038,.03,shade(shutter,.7))
            for j in (-1,1): B(xx,y+j*h*.348,z+.201,w*.44,.068,.035,shade(shutter,1.14))
            face([(x+s*w*.44,y-h*.42,z+.173),(x+s*w*.44,y+h*.44,z+.173),(x+s*w*.14,y+h*.44,z+.173),(x+s*w*.345,y-.10,z+.173)][::s],"f8dab7")
    B(x,y,z+.197,.063,h,.044,cream)
    B(x,y+.14,z+.193,w,.067,.053,cream)
    B(x,y-h*.5-.11,z+.124,w+.48,.13,.41,stone)
    if box:flore(x,y-h*.5,z+.343,w+.12)
def roof(w,d,h,rise,detail=True,c="be5b40"):
    # Deux versants, tuiles canal arrondies, rives et faîtage.
    for s in (-1,1):
        x=s*w/2
        face([(x,h,-d/2),(x,h,d/2),(x,h+rise,0)][::-s],"dfb48e",7)
        slope=atan2(rise,d/2)
        depth=hypot(rise,d/2)+.46
        col=shade(c,1 if s==1 else .92)
        B(0,h+rise*.5-.08,d*.25*s,w+.64,.20,depth,col,7,True,s*slope)
        if detail:
            with local(lod="d"):
                n=int(w/.30)
                for i in range(n+1):
                    xx=(i/n-.5)*(w+.50)
                    tube((xx,h+rise+.045,0),(xx,h-.029,s*(d/2+.24)),.073,tint("d97049"),7,k=5,caps=False)
                for i in range(int(depth/.36)):
                    p=(i+.48)*.36
                    B(0,h+rise+.026-sin(slope)*p,s*p*cos(slope),w+.57,.035,.038,"963d31",7,False,s*slope)
        B(0,h-.23,s*(d/2+.13),w+.82,.18,.27,wood)
        tube((-w*.5-.31,h-.265,s*(d/2+.311)),(w*.5+.31,h-.265,s*(d/2+.311)),.08,"59616a",k=7)
    tube((-w*.5-.40,h+rise+.08,0),(w*.5+.40,h+rise+.08,0),.146,"d36947")
    B(w*.31,h+rise+.2,-.63,.65,1.74,.65,"bf9171")
    B(w*.31,h+rise+1.03,-.63,.81,.19,.82,"8a4639")
    for s in [-.16,.16]:cyl(w*.31+s,h+rise+1.25,-.63,.124,.31,"a7553c")

def room(w,d,h,name,shutter):
    paving(0,0,w-.2,d-.2,"dea064",7,.031)
    for i in range(1,int(d/.31) if name!="Boulangerie" else 1):
        B(0,.036,-d/2+i*.31,w-.28,.008,.012,wood)
    for j in [-1,1]:
        B(j*(w/2-.16),.14,0,.12,.28,d-.32,wood)
        B(j*(w/2-.16),2.85,0,.14,.12,d-.32,wood)
    door=issue_arriere(name,angle)
    if name=="Boulangerie":
        with local(lod="d"):comptoir_lulu()
    elif name=="Grange":
        for j in range(3):
            for i in range(4-j):
                B(-w/2+1.24,.42+.82*j,-d/2+1.2+i*1.27+j*.46,1.78,.78,1.22,tint("e4b85c"),7,True)
        for j in range(4): B(2.4,.39,-2+j*1.26,.9,.79,.92,oak,7,True)
    elif name=="Garage":
        for j in range(4):cyl(2,.18+j*.32,-2,.49,.28,iron)
        B(-2.688,.52,-d/2+.77,3.126,.98,.92,iron,0,True)
        for i in range(6):
            B(-3.941+i*.503,1.21,-d/2+.7,.35,.45,.36,pick(blooms))
    else:
        with local(lod="d"):salon(w,d,name,shutter,door)
    # Mezzanine et escalier à limon plein. La collision est une pente continue.
    if h>5.8:
        rise=3.11; run=5.28;xx=w*.5-1.05
        B(-.99,rise-.1,0,w-2.02,.18,d-.16,oak,7,True)
        landing=d*.5-2.59
        B(xx,rise-.1,-2.61-landing*.5,1.96,.18,landing,oak,7,True)
        for i in range(17):
            t=(i+1)/17
            B(xx,t*rise-.094,2.64-(i+.5)*run/17,1.57,.188,run/17+.016,oak)
        solid(xx,rise*.5-.04,0,1.57,.12,hypot(rise,run),atan2(rise,run))
        for j in range(5):B(.58+xx,1.33+j*rise/5,1.91-j*run/5,.1,1.49,.1,wood)
        B(.58+xx,2.54,0,.14,.13,hypot(rise,run),wood,0,False,atan2(rise,run))
        with local(lod="d"):ameublement_etage(w,d,name,shutter)
    cyl(0,2.92,0,.033,.42,iron)
    cyl(0,2.68,0,.43,.27,brass,0,.17)
    E(0,2.51,0,.135,.11,.135,"ffe8aa",8)
def house(x,z,a,w,d,h,plaster,shutter,name="",inside=False,ladder=False,rich=True,y=0):
    with local(x-sin(a)*d/2,y,z-cos(a)*d/2,a,lod="p"):
        with local(z=-d/2):
            door=issue_arriere(name,a)
            if inside:mur_de_cour(w,h,plaster,shutter,name,door)
            else:B(0,h/2,-.08,w,h,.29,plaster,7,True)
            for s in (-1,1):
                if inside and s==-1:home_window(w,d,h,plaster)
                else:B(s*(w/2-.14),h/2,d*.5,.28,h,d-.15,plaster,7,True)
            if inside:
                facade_ouverte(w,d,h,plaster,name)
                with local(z=d/2):
                    room(w,d,h,name,shutter)
                    interior_details(w,d,name)
                act(-.65,.03,d-.04,"porte"+str(door_colors.index(shutter)%3 if shutter in door_colors else 0),"porte",(0,.4,d+.13))
                act(1.23,1.29,d+.23,"bouton","sonnette",(1.42,.51,d+.51))
                path(0,d+1.6);path(0,d-1.37)
            else:
                B(0,h/2,d-.13,w,h,.26,plaster,7,True)
                B(0,1.15,d+.05,1.38,2.31,.16,shutter)
                B(0,1.65,d+.152,.91,.68,.052,"43555b")
                B(0,1.65,d+.18,.04,.68,.04,cream)
                B(0,.65,d+.143,.97,.74,.08,shade(shutter,.76))
                E(.44,1,d+.23,.07,.07,.08,brass)
            B(0,2.42,d+.072,1.93,.19,.28,cream)
            for side in (-1,1):
                B(side*.79,1.17,d+.07,.19,2.34,.26,cream)
                B(side*(w*.25+.24),.23,d+.016,w*.5-.79,.46,.115,shade(plaster,.78))
                B(side*(w*.5-.15),h*.5,d+.01,.33,h,.15,stone)
            if name in ["Boulangerie","Café des Amis","Épicerie","Le p’tit vélo","Les Lucioles"]:
                trim=shutter
                for s in [-1,1]:
                    xx=w*.295*s
                    if inside and name=="Boulangerie":vitrine_lulu(xx,w,d,trim)
                    else:
                        B(xx,1.51,d+.082,w*.345,3.02,.16,trim)
                        B(xx,1.46,d+.181,w*.29,1.72,.085,shade(trim,.53))
                        B(xx,1.56,d+.237,w*.274,1.52,.052,"618495",6)
                    for i in [-1,0,1]:
                        B(xx+i*w*.083,1.54,d+.314,.053,1.72,.067,cream)
                        B(xx+i*w*.087,.332,d+.184,w*.074,.39,.09,shade(trim,1.19))

                    B(xx,1.95,d+.313,w*.29,.057,.086,cream)
                    B(xx,.697,d+.275,w*.328,.11,.41,oak)
                B(0,3.11,d+.14,w-.39,.76,.35,trim)
                B(0,3.51,d+.17,w-.27,.093,.436,cream)
                B(0,2.71,d+.17,w-.27,.093,.436,cream)
                sign(0,3.132,d+.331,name.upper(),.485 if len(name)<=12 else .405)
                for i in range(19):
                    xx=(i-9)*(w-.61)/19
                    cc=cream if i%2 else red if name=="Boulangerie" else trim
                    B(xx,2.49,d+.81,(w-.61)/19+.003,.063,1.23,cc,0,False,.313)
                    B(xx,2.246,d+1.391,(w-.61)/19+.003,.19,.067,cc)
                    E(xx,2.16,d+1.391,(w-.61)/38,.083,.045,cc,0,8,3)
            else:
                if name:
                    B(0,2.91,d+.154,min(w-.57,5),.72,.25,shutter)
                    sign(0,2.92,d+.293,name.upper(),min(.46,6.65/len(name)))
                for s in [-1,1]:
                    if inside and name=="Chez nous":fenetre_foyer(s*w*.306,d,shutter)
                    elif w>5.85:window(s*w*.306,1.46,d,shutter,1.07,1.49,rich,rich and s==1)
            for f in range(1,1+max(0,floor((h-2.65)/2.94))):
                for i in range(3 if w>=7.0 else 2):
                    xx=(i-1)*w*.316 if w>=7.0 else (i-.5)*w*.48
                    window(xx,1.86+f*2.88,d,shutter,1.02,1.48,rich,rich and (i+f)%2==1)
                B(0,f*2.97+.54,d+.036,w+.24,.15,.23,shade(cream,.88))
            if rich:
                with local(lod="d"):
                    for i in range(int(h/.38)):
                        for s in [-1,1]:
                            B(s*(w*.5-.184),.19+.38*i,d+.108,.361 if i%2 else .482,.356,.128,tint(stone,.09))
                    for s in [-1,1]:
                        tube((s*(w*.5-.16),.14,d+.28),(s*(w*.5-.16),h-.29,d+.28),.066,"667077",k=7)
                        for j in range(3):cyl(s*(w*.5-.16),.26+j*2.39,d+.28,.08,.063,iron,k=7)
                    pot(-w*.5+.64,d+.56,0,.33)
                    B(-1.06,1.18,d+.18,.39,.31,.23,red)
                    B(-1.06,1.26,d+.31,.28,.044,.03,iron)
                    for j in range(19):
                        y1=U(.3,h-.72);xx=w*.5-.5-(sin(y1*2)*.3)
                        E(xx,y1,d+.186,U(.14,.29),U(.18,.31),.15,tint("628e36",.21),3,5,3,.18)
            if name=="Mairie":
                for j in [-1,1]:
                    with local(j*1.63,3.49,d+.21,j*.43):
                        tube((0,0,0),(0,1.26,1.19),.039,iron)
                        for i,c in enumerate(["215395",white,red]):
                            B((i+.5)*.34,1.033,1.204,.34,.69,.031,c,4,False,-.24)
            if ladder:
                xx=-w*.5+.68
                for s in [-1,1]:cyl(xx+s*.35,h*.5+.26,d+.44,.051,h+.6,iron,k=6)
                for i in range(int((h+.43)/.33)):B(xx,.22+i*.33,d+.44,.76,.056,.079,brass if i%5==1 else oak)
                plan["ladders"].append([W(xx,0,d+.98),W(xx,h+.56,d-.61)])
                path(xx,d+1.3);path(xx,d-.61,h+.55)
            for s in [-1,1]:
                with local(s*(w/2),0,d*.5,s*pi*.5,lod="m"):
                    for xx in [-d*.24,d*.24]:
                        if not inside or s==1 or xx<0:window(xx,1.56,0,shutter,1.1,1.48,False)
                        if h>5.71:window(xx,4.52,0,shutter,1.1,1.46,False)
            with local(0,0,-.24,pi,lod="m"):
                for xx in [-w*.25,w*.25]:
                    if inside and abs(-xx-door)<1.972:continue
                    window(xx,1.52,0,shutter,1.04,1.39,False)
                    if h>5.71:window(xx,4.48,0,shutter,1.04,1.47,False)
        roof(w,d,h,min(2.07,d*.229),rich)
        if rich:
            with local(lod="d"):
                tube((-w*.3,h+1.4,-.17),(-w*.3,h+3.46,-.17),.029,iron)
                for i in range(3):B(-w*.3,h+3.44-i*.22,-.17,1.17-i*.18,.026,.043,iron)

def church():
    with local(.12,0,-14.85,0,lod="p"):
        wall="e5cfa5";trim="fff1d2"
        B(0,3.63,-6.5,8,7.26,13,wall,7,True)
        for s in [-1,1]:
            for i in range(4):
                B(s*4.09,3.09,-.48-i*4.01,.71,6.19,.86,stone,7,True)
                B(s*4.09,6.31,-.48-i*4.01,.81,.24,.93,cream)
            with local(s*4.03,0,-6.52,s*pi*.5):
                for x in [-4,0,4]:
                    B(x,3.7,0,1.23,3.4,.15,"384957")
                    pane(x,5.4,.05,.611,"384957")
                    arc(x,5.4,.16,.61,.8,cream)
                    for t in [-.31,.31]:B(x+t,3.91,.121,.46,3.42,.073,"5b8d9f",6)
                    for t in [-1,1]:B(x+t*.71,3.7,.1,.165,3.41,.2,cream)
        face([(-4,7.25,0),(4,7.25,0),(0,10.36,0)],wall,7)
        for s in [-1,1]:
            B(s*2.15,8.67,-6.5,5.49,.32,13.8,"bc6242",7,True,0,-s*.648)
            B(s*2.14,8.56,.36,5.58,.26,.27,cream,0,False,0,-s*.648)
            B(s*3.48,3.34,.22,.71,6.69,.75,stone,7)
            B(s*3.48,6.79,.22,.91,.23,.91,cream)
            B(s*3.48,.63,.22,.93,1.24,.91,shade(stone,.84))
            for i in range(13):
                B(s*3.48,1.46+i*.394,.61,.72,.367,.11,tint(stone))
        B(0,1.48,.07,2.74,2.96,.21,"593c35")
        pane(0,2.92,.1,1.373,"714232")
        for j in range(14):B((j-6.5)*.184,1.47,.182,.172,2.86,.078,tint("965735"))
        for j in [-1,1]:
            for n in range(7):B(j*1.66,.214+n*.42,.23,.54,.394,.43,tint(trim))
            for y in [.65,2.3]:B(j*.85,y,.264,.81,.13,.076,iron)
            pane(j*.22,1.28,.306,.098,brass)
        for i in range(17):arc(0,2.92,.37,1.387,1.913,tint(trim),pi*i/17+.007,pi*(i+1)/17-.007,1)
        pane(0,6.58,.129,1.28,"405574")
        for i in range(10):
            t=i*tau/10
            pane(.76*cos(t),6.58+.76*sin(t),.163,.226,["69b8c2","cd635f","ffc672"][i%3],12)
            tube((0,6.58,.218),(1.2*cos(t+.314),6.58+1.2*sin(t+.314),.218),.035,cream,k=5)
        pane(0,6.58,.25,.32,brass)
        arc(0,6.58,.277,1.18,1.47,trim,0,tau,32)
        with local(-2.87,0,-5.15):
            B(0,7.7,0,3.66,15.4,3.55,"d9b780",7,True)
            for y in [8.4,11.44,14.96,15.39]:B(0,y,0,4.01,.26,3.94,trim)
            for i in range(4):
                with local(a=i*pi/2):
                    for j in [-1,1]:
                        B(j*1.64,11.78,1.806,.34,6.72,.23,stone)
                        B(j*.58,12.99,1.842,.8,1.69,.095,"433737")
                        pane(j*.58,13.838,1.89,.4,"433737")
                        arc(j*.58,13.838,1.94,.39,.55,trim)
                        for n in range(4):B(j*.58,12.44+n*.30,1.939,.79,.096,.112,wood)
                    pane(0,9.99,1.861,1.224,iron,32)
                    pane(0,9.99,1.919,1.045,cream,32)
                    for j in range(12):
                        a=j*pi/6
                        B(sin(a)*.871,9.99+cos(a)*.871,1.984,.076,.21,.062,iron,0,False,0,-a)
                    tube((0,9.99,2),(.55,10.29,2),.056,iron,k=5)
                    tube((0,9.99,2),(-.22,10.75,2),.038,iron,k=5)
                    pane(0,9.99,2.036,.1,brass)
                    face([(-2.18,15.48,2.18),(2.18,15.48,2.18),(0,21,0)],"486073",7)
                    tube((2.18,15.47,2.18),(0,21,0),.052,"719098")
            E(0,21,0,.244,.25,.244,brass)
            B(0,21.73,0,.107,1.44,.107,iron)
            B(0,21.99,0,.93,.113,.113,iron)
def tree(x,z,h=6,r=2.1,detailed=True,y=0,hue=None):
    with local(x,y,z,U(0,tau),lod="p" if detailed else "f"):
        if detailed:
            solid(0,h*.22,0,.47,h*.44,.47)
            tube((0,-.1,0),(.09,h*.32,-.1),.29,"75503c",0,.19)
            for j in range(4):
                a=tau*j/4+.2
                tube((.04,h*.27,0),(cos(a)*r*.52,h*.62,sin(a)*r*.57),.17,"76523d",10,.078,k=6)
                tube((0,.63,0),(cos(a)*.55,.036,sin(a)*.55),.14,"78523b",0,.065,k=5)
        else:
            tube((0,-.76,0),(0,h*.64,0),.3,wood,10,.16,k=5)
        hue=hue or pick(["78a343","84aa3f","588e49","89ac46","74a554","749939"])
        for j in range(7 if detailed else 2):
            a=tau*j/6
            off=r*.57 if detailed and j<6 else 0
            rad=r*U(.56,.78) if detailed else r
            height=h*(U(.55,.78) if off else .817 if detailed or j==0 else .54)
            E(cos(a)*off,height,sin(a)*off,rad,rad*U(.94,1.06),rad,tint(hue,.094),3,13 if detailed else 7,8 if detailed else 4,.077)
            if detailed:
                with local(lod="d"):feuilles(r,h,hue,off,height,rad,a)
        if detailed:
            with local(lod="d"):
                for i in range(29):
                    a=U(0,tau);offset=r*U(.74,1.14);rho=U(.33,.51)
                    E(cos(a)*offset,U(.51,.89)*h,sin(a)*offset,rho,rho*.75,rho,tint(hue,.18),3,8,5,.11)
def bush(x,z,r=1.1):
    with local(x,0,z,0,lod="m"):
        plan["bushes"].append(W(0,0,0))
        for i in range(4):
            E(cos(i*pi/2)*r*.53,U(.49,.74),sin(i*pi/2)*r*.53,r*.72,U(.71,.91),r*.59,tint("639337",.19),3,7,5,.18)
        for i in range(7):
            a=U(0,tau)
            fleur(cos(a)*r*.92,U(.83,1.32),sin(a)*r*.92,.082)
def bench(x,z,a=0):
    with local(x,0,z,a,lod="m"):
        solid(0,.39,0,2.04,.78,.62)
        for xx in [-.76,.76]:
            for zz in [-.23,.23]:B(xx,.247,zz,.11,.49,.11,iron)
            B(xx,.728,-.28,.087,.76,.088,iron)
        for zz in [-.21,0,.21]:B(0,.5,zz,2.05,.092,.183,tint(oak))
        for yy in [.77,1.01]:B(0,yy,-.28,2.05,.196,.081,tint(oak))
        act(0,.2,.39,"","banc")
def lamp(x,z):
    with local(x,0,z,lod="m"):
        solid(0,1.5,0,.22,3,.22)
        for y,r,h,r2 in [(.17,.22,.34,.19),(.52,.144,.42,.092),(1.76,.076,2.27,.063),(2.94,.18,.23,.22),(3.36,.196,.68,.25),(3.71,.36,.15,.13)]:
            cyl(0,y,0,r,h,"ffe19a" if y==3.36 else iron,8 if y==3.36 else 0,r2,6)
        for i in range(6):
            a=tau*i/6
            tube((cos(a)*.189,3.06,sin(a)*.189),(cos(a)*.25,3.66,sin(a)*.25),.025,iron,k=5)
        E(0,3.87,0,.09,.13,.09,iron)
def fountain():
    with local(-3,0,-2,lod="p"):
        ring(0,.029,0,2.47,2.82,"dfaa75",1,40)
        ring(0,.034,0,2.89,3.01,"a89380",0,40)
        cyl(0,.15,0,2.12,.28,"b7a48a",7,k=32)
        cyl(0,.35,0,1.98,.31,stone,7,k=32)
        cyl(0,.51,0,1.85,.09,"55c9c1",5,k=32)
        for i in range(24):
            with local(a=tau*i/24):
                B(0,.55,1.93,.49,.23,.34,tint(cream),7)
        for i in range(12):
            with local(a=tau*i/12):solid(0,.32,1.91,1.07,.64,.36)
        for y,r,h,r2,c in [(.84,.71,.67,.44,stone),(1.16,.52,.11,.52,cream),(1.51,.27,.68,.34,stone),(1.86,.45,.28,.98,stone),(2.02,.99,.125,1.01,cream),(2.09,.92,.058,.92,"66cfd3"),(2.37,.23,.63,.2,stone)]:
            cyl(0,y,0,r,h,c,5 if r==.92 else 7,r2,22)
        solid(0,1.35,0,.91,2.71,.91)
        E(0,2.86,0,.33,.32,.33,brass)
        for j in range(8):
            a=tau*j/8
            motion(0,.5,0,"jet","jet",a)
def garland(p,q,sag,n):
    cable(p,q,sag,.013,"53463d",n)
    for i in range(n):
        pos=(i+.5)/n;x,y,z=add(mul(p,1-pos),mul(q,pos));y-=sin(pos*pi)*sag
        with local(x,y,z,atan2(-(q[2]-p[2]),q[0]-p[0])):
            pp=[(-.237,0,0),(.237,0,0),(U(-.1,.1),-.51,U(-.1,.1))]
            c=[red,brass,"2e9da5","fff3c4","eb6571","5682ba"][i%6]
            face(pp,c,4);face(pp[::-1],c,4)
def cafe(x,z,col):
    with local(x,0,z,lod="m"):
        solid(0,.43,0,1.21,.86,1.21)
        cyl(0,.42,0,.077,.79,iron)
        cyl(0,.86,0,.706,.08,cream,k=20)
        cyl(0,1.33,0,.037,2.61,wood)
        for i in range(16):
            with local(a=tau*i/16):
                c=col if i%2 else cream
                pts=[(-.28,2.31,1.39),(.28,2.31,1.39),(0,2.84,0)]
                face(pts,c);face(pts[::-1],c)
                B(0,2.23,1.39,.556,.157,.045,c)
        for i in [-1,1]:
            with local(0,0,i*1.07,pi if i>0 else 0):
                B(0,.51,0,.47,.093,.43,col);B(0,.84,-.23,.48,.42,.08,col)
                for s in [-1,1]:B(s*.19,.282,0,.046,.56,.34,iron)
                cyl(.13,.974,-.61,.086,.165,white,0,.107)
def parc(i,x,z):
    with local(x,0,z,0,lod="p"):
        cc=["419ba4","d8663e","7965ac"][i]
        paving(0,0,14.8,14.8,["9cbd56","adc15c","82b459"][i],2,.027)
        ring(0,.037,0,4.31,5.34,"d3ba7e",2,36)
        for t in range(4):
            with local(a=t*pi*.5):
                for s in [-1,1]:
                    # La maison aux volets bruns ouvre désormais directement sur le parc ouest.
                    tranches=[(1.38,2.273),(4.987,7.3)] if i==0 and t==1 and s==1 else [(1.38,7.3)]
                    for debut,fin in tranches:
                        milieu=s*(debut+fin)*.5
                        solid(milieu,.48,7.29,fin-debut,.94,.18)
                        n=max(1,round((fin-debut)/.831))
                        for j in range(n+1):
                            xx=s*(debut+.08+(fin-debut-.16)*j/n)
                            B(xx,.53,7.29,.123,1.06,.163,wood)
                            B(xx,1.086,7.29,.142,.065,.185,cc)
                        for hh in [.31,.79]:B(milieu,hh,7.29,fin-debut-.025,.136,.092,oak)
                path(0,8.6);path(0,5.9)
        path(0,0)
        B(0,2.53,7.29,4.52,.79,.214,cc)
        for s in (-1,1):B(s*1.71,1.24,7.29,.16,2.48,.21,wood)
        sign(0,2.55,7.425,["PARC DES TOUTOUS","LE PRÉ DES CABOTS","LE CLOS DES CHIOTS"][i],.305)
        sign(0,2.54,7.154,"RAMASSE TON CACA",.287,cream,pi)
        for s in [-1,1]:
            tree(s*5.61,5.44,5.65+i*.3,1.76)
            bench(s*5.96,-1.09 if i==0 and s==1 else -2.36,-s*pi/2)
            z_bol=-4.89 if i==0 and s==1 else -3.78
            cyl(s*5.52,.121,z_bol,.37,.21,cc,0,.31)
            disk(s*5.52,.23,z_bol,.27,"5fcbd8",5)
            if i==1:
                for j in range(4):cyl(4.7+s*.13,.43,-5.99+j*.65,.074,.87,cc if j%2 else white)
            else:B(s*4.71,.52,-5.13,.13,1.046,.13,cc)
        if i!=1:B(0,.61,-5.13,9.42,.09,.1,cc)
        for j in [-1,1]:
            with local(-4.3,0,j*.9-4.1):
                B(0,.52,0,1.24,.133,2.17,cc,0,True,j*.42)
                for k in range(5):B(0,.628-j*(k-2)*.157,(k-2)*.355,1.07,.046,.082,cream)
        for j in range(5):
            E(4.8+.28*cos(j),.13,3.44+sin(j),.16,.126,.14,pick(blooms),0,6,4)
        for j in range(3):motion(-4.3+j*4.3,1.2,-4+j,"papillon","papillon")
        for i in range(410):
            xx=U(-7,7);zz=U(-7,7)
            if hypot(xx,zz)>5.49:
                tuft(xx,.029,zz,.072,U(.1,.286))
                if i%7==0:petal(xx,.186,zz)
door_colors=[jade,"346486","9c4431"]
def models():
    for i,c in enumerate(door_colors):
        with local(model="porte%d"%i):
            B(.65,1.15,0,1.3,2.3,.114,c)
            for s in [-1,1]:
                B(.65,1.56,s*.082,1.04,.93,.062,shade(c,.62))
                for j in [-1,1]:
                    for k in [-1,1]:
                        B(.65+.226*j,1.56+k*.204,s*.12,.391,.35,.04,"6c8c8d",6)
                        B(.65+.246*j,.57,s*.08,.411,.78,.073,shade(c,1.18))
                B(1.09,1,s*.122,.121,.32,.053,brass)
                E(1.09,1.034,s*.18,.081,.082,.08,brass)
    with local(model="bouton"):
        B(0,0,0,.151,.22,.07,iron);pane(0,0,.061,.054,brass)
    with local(model="volet"):
        B(.56,0,0,1.12,1.34,.12,cream)
        for i in [-1,1]:
            for j in [-1,1]:B(.56+i*.257,j*.305,0,.425,.528,.18,"7fa2ae",6)
    with local(model="jet"):
        last=(0,1.52,.83)
        for j in range(1,14):
            t=j/13
            p=(0,1.52+.22*t-1.7*t*t,.83+t*.73)
            tube(last,p,.035,"8ee9dc",5,.039,k=6,caps=False)
            last=p
        E(0,.068,1.56,.127,.066,.132,"c1f5ea",5)
    with local(model="carton"):
        B(0,.34,0,.78,.68,.67,"da9b59",7)
        B(0,.345,0,.164,.696,.688,"fae0aa")
        for i in [-1,1]:B(.21,.36,.35*i,.168,.126,.024,"8a5848")
    with local(model="couvercle"):
        B(0,0,.35,.91,.12,.76,jade)
        B(0,.133,.55,.31,.16,.085,iron)
    with local(model="jouet"):
        E(0,0,0,.139,.139,.139,red)
        E(0,0,0,.145,.041,.145,cream)
    with local(model="ballon"):
        E(0,0,0,.231,.231,.231,white,0,12,8)
        for j in range(8):
            a=tau*j/8
            E(.198*cos(a),.068*(-1 if j%2 else 1),.198*sin(a),.065,.066,.065,iron,0,6,3)
        E(0,.212,0,.105,.05,.105,iron,0,6,3)
    with local(model="balancoire"):
        for i in [-1,1]:cyl(i*.312,-1,0,.025,2.01,iron,k=6)
        B(0,-2.047,0,.73,.11,.41,red)
    for i,c in enumerate(["ce7b42","f7e6bf","4f4444"]):
        with local(model="chien%d"%i):
            E(0,.365,0,.202,.215,.421,c,0,12,8)
            E(0,.492,.268,.181,.206,.214,cream)
            cyl(0,.521,.31,.201,.088,[red,sky,brass][i])
            E(0,.682,.351,.246,.235,.226,c,0,12,7)
            E(0,.61,.535,.161,.125,.129,cream)
            E(0,.677,.645,.075,.05,.054,"241e27")
            E(0,.505,.597,.063,.078,.044,"e2686a")
            for s in [-1,1]:
                E(.211*s,.684,.314,.095,.197,.133,shade(c,.65))
                E(.094*s,.746,.531,.04,.051,.041,"221c25")
                E(.086*s,.76,.565,.016,.018,.016,white,0,5,3)
                E(.103*s,.819,.498,.054,.023,.023,cream)
    with local(model="patte"):
        cyl(0,-.091,0,.066,.197,"c58255",0,.068,k=7)
        E(0,-.2,.027,.077,.064,.111,cream)
    with local(model="queue"):
        tube((0,0,0),(0,.204,-.249),.054,wood,r2=.043)
        E(0,.217,-.252,.064,.066,.063,cream)
    with local(model="chat"):
        E(0,.253,0,.126,.137,.258,"e8924e")
        E(0,.389,.211,.152,.151,.141,"f1954e")
        for i in [-1,1]:
            cyl(.09*i,.539,.211,.071,.149,"ea8243",0,.01,k=5)
            E(i*.062,.41,.335,.021,.027,.033,iron)
            for z in [-.144,.139]:cyl(i*.068,.119,z,.038,.236,"ef9852",k=6)
        cable((0,.28,-.19),(0,.62,-.51),.111,.034,"ce682f",6)
    with local(model="oiseau"):
        E(0,0,0,.093,.092,.183,"556979",0,6,4)
        E(0,.073,.136,.083,.086,.091,"425769",0,6,4)
        for s in [-1,1]:
            E(s*.196,.076,0,.225,.037,.113,"8092a1",0,6,3)
    with local(model="pigeon"):
        E(0,.14,0,.112,.127,.211,"54677c",0,10,6)
        E(0,.267,.126,.112,.115,.118,"32475e")
        E(0,.239,.226,.041,.039,.096,"e8a244")
        for t in [-1,1]:
            E(t*.083,.307,.183,.022,.023,.021,"17232e")
            E(t*.1,.164,-.043,.044,.087,.163,"7c8e9d")
            E(t*.058,.021,.063,.029,.028,.082,"c47b36")
    with local(model="papillon"):
        E(0,0,0,.017,.021,.077,iron)
        for t in [-1,1]:
            E(t*.069,.042,.032,.072,.036,.092,"ffaf38",0,7,4)
            E(t*.046,.035,-.054,.054,.03,.052,"ff8553",0,7,4)
    for j,c in enumerate(["e59167","276597","874690","417b52"]):
        with local(model=["boulanger","facteur","voisine","jardinier"][j]):
            skin=["e59c73","b57050","efc19c","c98762"][j]
            E(0,1.03,0,.287,.411,.221,c)
            E(0,1.525,0,.23,.26,.226,skin,0,12,7)
            E(0,1.653,-.059,.248,.195,.213,"5e3931")
            E(0,1.477,.232,.057,.044,.058,skin)
            for s in [-1,1]:
                E(s*.281,1.124,.045,.099,.216,.119,c)
                tube((s*.286,.966,.072),(s*.235,.919,.304),.078,skin)
                E(s*.231,.937,.311,.09,.089,.104,skin)
                E(s*.081,1.554,.207,.026,.037,.025,shadow)
                tube((.134*s,.82,0),(.14*s,.11,.023),.117,iron,r2=.096)
                E(.14*s,.107,.099,.119,.086,.169,wood)
            if j==0:
                cyl(0,1.801,0,.215,.294,white,0,.24)
                for i in range(6):
                    a=tau*i/6
                    E(.197*cos(a),1.978,.197*sin(a),.129,.146,.119,white)
                B(0,1.04,.231,.355,.52,.044,cream)
                E(0,1.096,.339,.354,.112,.12,brass)
            else:
                cyl(0,1.774,0,.273,.069,c if j==1 else brass)
                E(0,1.791,-.017,.222,.098,.21,c if j==1 else brass)
                if j==1:B(.013,.963,.282,.52,.34,.19,oak)
                if j==3:
                    cyl(0,.87,.36,.185,.338,jade)
                    tube((.08,.89,.417),(.482,1.02,.52),.06,jade)
    for i,c in enumerate(["e75946","f1bb48","479cac","f3ede0"]):
        with local(model="auto%d"%i):
            carrosserie(i,c)
def car(x,z,a,i):
    with local(x,0,z,a,lod="p"):
        plan["cars"].append([W(0,0,0),angle,"auto%d"%i])
        solid(0,.558,0,1.84,.87,3.97)
        solid(0,1.297,-.33,1.66,.786,2.57)
        if i==3:solid(0,1.49,-.935,1.812,1.13,1.974)
def annexe(nom):
    chemin=os.path.join(os.path.dirname(__file__),nom)
    with open(chemin,encoding="utf-8") as fichier:
        exec(compile(fichier.read(),nom,"exec"),globals())
annexe("relief.py")

def terrain():
    vallee()
    with local(lod="f"):
        for i in range(41):
            a=tau*i/41
            E(264*sin(a),-5,264*cos(a),U(41,81),U(23,51),U(42,72),tint("7d9c7d",.12),2,11,7,.13)
    with local(57,0,0,0,lod="p"):
        B(0,-.23,0,17,.47,6.11,"ccb492",1,True)
        for s in [-1,1]:
            B(0,.47,s*3,16,.91,.33,"c2ad92",1,True)
            for j in range(17): B((j-8)*.94,.991,s*3,.91,.164,.44,tint(stone))
    with local(lod="p"):
        for x,z,w,d in [(0,0,32,34),(-12,0,66,6),(26,0,50,5.75),(0,-18,6,60),(0,26,6,39),(-8.1,-11.3,60,5.45),(9,12.6,57,4.44),(-12.2,0,5,58),(12.47,1,4.6,68),(26.87,0,5,33),(0,28.6,46,5.1),(-6,-28,39,5.2)]:
            # Segments de route légèrement étagés pour protéger les croisements.
            paving(x,z,w,d,"b6a894",1,.005+U(.0004,.005))
        paving(0,0,28,28,"dfc8a9",1,.016)
        for s in [-1,1]:
            for i in range(28):
                B(s*12.97,.029,i-13.5,.36,.044,.966,tint(cream,.1))
                B(i-13.5,.029,s*12.97,.963,.044,.36,tint(cream,.1))
        ring(-3,.022,-2,5.96,6.24,"b1967f",1,80)
        ring(-3,.024,-2,6.28,6.39,"f3ddba",1,80)
def centre():
    church()
    house(-8.83,-14.2,0,8.52,8.52,6.38,"ffcc83","2c7775","Boulangerie",True)
    house(9.68,-14.8,0,8.78,8.29,6.72,"f5dbad","376389","Mairie",False,True)
    house(-13.36,-4.75,pi/2,8.26,6.42,8.67,"db8c6a","386e77","Le p’tit vélo")
    house(-12.95,5.37,pi/2,8.62,6.37,6.31,"efd8aa","966045","",True,True)
    house(13.71,5.45,-pi/2,8.32,7.71,6.64,"e6bb76","aa4337","Café des Amis")
    house(13.64,-4.75,-pi/2,8.35,7.88,8.96,"f1c59e","508066","Les Lucioles",False,True)
    house(3.86,15.42,pi,9.12,8,6.52,"f1b58a",jade,"Chez nous",True,True)
    house(-6.34,15.88,pi,8.74,7.87,6.46,"ecdaaa","376d95","",True)
    fountain()
    for x,z in [(-8.36,-7.12),(8.81,-7.71),(-8.3,6.78),(8.58,8.33)]:
        tree(x,z,6.7,2.27)
        ring(x,.054,z,.46,1.11,"c39969",2,18)
        ring(x,.061,z,1.11,1.23,stone,0,18)
        bed(x,z,1.139)
    for x,z in [(-10.25,-8.24),(10,-8.17),(-10,9.36),(10.42,9.61),(6.21,-.67),(-7.23,1.4)]:lamp(x,z)
    bench(-8.43,3.86,pi/2);bench(6.52,-6.29,-.52)
    cafe(9.27,2.89,red);cafe(9.46,7.18,"268b85")
    with local(lod="m"):
        garland((-14.4,6.8,-8),(14.3,7.1,-7.33),1.86,35)
        garland((-14.41,7.87,8.84),(-1.81,7.04,-14.49),1.49,29)
        garland((14.62,7.65,7.69),(4.71,6.21,-14.62),1.18,26)
        cable((-14.68,6.16,9.4),(-10,5.94,15.69),1.13,.027,iron)
        for i in range(3):motion(-4+i*4,9+i*1.5,-2+i,"oiseau","oiseau")
        motion(-8.83,6.78,-14.83,"chat","chat",pi/2)
        motion(4,.02,-7.91,"facteur","passant",pi/2)
        motion(-11.92,.02,3.3,"voisine","passant")
        act(-12.12,.031,-8.84,"carton","carton")
        act(-11.71,.031,-8.14,"carton","carton")
        B(12,.53,8.51,.83,1,.65,jade,0,True)
        act(12,1.06,8.19,"couvercle","poubelle",(12,.56,8.76))
    for x,z in [(-6,-9),(-10,-5),(9,-5),(-8,1),(3,-5),(3,3),(-4,5),(-3,10),(5,9),(-11,10),(10,10),(10,-10),(-11,-10),(0,-10),(-10,0),(10,0),(0,11)]:path(x,z)
    for x,z in [(-10.3,7.87),(-9.85,-5.27),(7.143,-8.59),(6.29,10.64)]:bush(x,z,.94)
def materials():
    size=512
    # Hauteur des pavés et dérivées centrées. Quatre échelles de grain périodique.
    p=Image.new("L",(size,size),29);d=ImageDraw.Draw(p)
    for i in range(12):
        top=round(i*size/12);bottom=round((i+1)*size/12)
        for j in range(-1,9):
            x=j*64+i%2*32
            d.rounded_rectangle((x+1,top+1,x+63,bottom-1),radius=I(4,8),fill=I(144,212))
    p=p.filter(ImageFilter.GaussianBlur(1.45))
    diff=lambda x,y: ImageChops.subtract(ImageChops.offset(p,x,y),ImageChops.offset(p,-x,-y),1.3,128)
    Image.merge("RGB",(p,diff(1,0),diff(0,1))).save(prefix+"paves.png")
    def layer(width):
        raw=Image.frombytes("L",(width,width),bytes(I(0,255) for _ in range(width*width)))
        return raw.resize((size,size),Image.Resampling.BICUBIC)
    coarse=Image.blend(layer(24),layer(9),.43)
    fine=Image.blend(layer(51),layer(183),.3)
    Image.merge("RGB",(layer(256),Image.blend(coarse,fine,.36),fine)).save(prefix+"grain.png")
def save():
    plan["lots"]=list(lots.keys())
    with open(prefix+"json","w") as j:json.dump(plan,j)
    with open(prefix+"raw","wb") as f:
        for verts,norms,colors,idx in lots.values():
            assert len(verts)>0 and len(idx)>0
            f.write(struct.pack("<II",len(verts)//3,len(idx)))
            for data in (verts,norms,colors,idx):data.tofile(f)
        sol.tofile(f)
    print("Géométrie préparée :",len(lots),"lots,",sum(len(v[3])//3 for v in lots.values()),"triangles")
if __name__=="__main__":
    exec(compile(open(os.path.join(os.path.dirname(__file__),"finition.py")).read(),"finition.py","exec"))
    models();terrain();chose("lot_p_place");centre()
    for i,p in enumerate([(-27,9),(24,-28),(32,28)]):parc(i,*p)
    for i,(x,z,a) in enumerate([(-9.5,-2.7,.1),(9.67,-2.46,-.03),(7.2,12.8,1.5),(-16,11.66,1.66)]):car(x,z,a,i)
    exec(compile(open(os.path.join(os.path.dirname(__file__),"quartiers.py")).read(),"quartiers.py","exec"))
    exec(compile(open(os.path.join(os.path.dirname(__file__),"coteaux.py")).read(),"coteaux.py","exec"))
    niveau=niveau_reel
    annexe("lavoir.py")
    annexe("hameau.py")
    annexe("lisieres.py")
    materials();save()
