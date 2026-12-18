"""Le pont du Bredin, la passerelle du lavoir et les plages du gué."""
def panneau(x,z,a,rangs):
    # Chaque rang porte une flèche peinte et une destination.
    with local(x,niveau_reel(x,z),z,a,lod="m"):
        h=1.53+.405*(len(rangs)-1)
        # Le shader estompe le mobilier mince qui passe devant le héros.
        B(0,h*.5,0,.139,h+.37,.143,"764632",11)
        cyl(0,h+.269,0,.132,.096,brass,11,.092,k=7)
        for i,(mot,fleche,couleur) in enumerate(rangs):
            y=h-.405*i
            w=max(1.46,min(2.42,len(mot)*.157+.53))
            B(0,y,0,w,.372,.128,couleur,11)
            for s in (-1,1):
                E(s*(w/2-.078),y,.081,.027,.026,.026,brass,11,5,3)
            for reverse in [False,True]:
                f=-fleche if reverse else fleche
                arrow={-1:"← ",1:" →",0:"↓ " if reverse else "↑ "}[f]
                label=arrow+mot if f<1 else mot+arrow
                sign(0,y+.016,(-1 if reverse else 1)*.075,label,min(.208,w*1.35/len(label)),cream,pi if reverse else 0)

def madrier(p,q,w,h,c,col=False):
    # Poutre dans le plan vertical X-Y, en coordonnées locales.
    x,y,z=p;X,Y,Z=q
    B((x+X)*.5,(y+Y)*.5,(z+Z)*.5,hypot(X-x,Y-y),h,w,c,7,col,0,atan2(Y-y,X-x))
def passerelle():
    # Deux rampes jointives, sans ressaut à la jonction physique des tabliers.
    with local(57,0,34,lod="p"):
        for (u,y),(v,h) in [((-8.46,-.85),(0,-.37)),((0,-.37),(8.06,.041))]:
            t=atan2(h-y,v-u)
            solid((u+v)*.5,(y+h)*.5-.071,0,hypot(v-u,h-y)+.045,.14,2.822,0,t)
            for i in range(28):
                f=(i+.5)/28
                B(entre(u,v,f),entre(y,h,f)-.066,0,(v-u)/28-.013,.132,2.857,tint("c1844b",.103),7,False,0,t)
                for side in (-1,1):
                    cyl(entre(u,v,f),entre(y,h,f)+.004,side*1.132,.024,.016,iron,k=5)
            for side in (-1,1):
                madrier((u,y-.185,.986*side),(v,h-.185,.986*side),.194,.229,"6f4132")
                for height in (.488,1.008):
                    madrier((u,y+height,1.349*side),(v,h+height,1.349*side),.134,.124,"93573a")
                solid((u+v)*.5,(y+h)*.5+.482,1.352*side,hypot(v-u,h-y),1.032,.128,0,t)
                for i in range(5 if v>0 else 4):
                    f=i/4;xx=entre(u,v,f);yy=entre(y,h,f)
                    B(xx,yy+.402,side*1.349,.206,1.604,.207,wood,7)
                    B(xx,yy+1.182,side*1.349,.241,.124,.24,jade,11)
                    if i==0 or i==4:
                        B(xx,yy+1.427,side*1.349,.137,.41,.138,iron,11)
                        cyl(xx,yy+1.667,side*1.349,.139,.322,"ffe3a7",11,.163,k=6)
                        cyl(xx,yy+1.891,side*1.349,.228,.119,iron,11,.064,k=6)
                    if i==1 or i==3:
                        B(xx,yy-.748,side*1.17,.23,1.52,.245,"68432e",7)
                for i in range(4):
                    f=i/4;ff=(i+1)/4
                    tube((entre(u,v,f),entre(y,h,f)+.22,1.353*side),(entre(u,v,ff),entre(y,h,ff)+.916,1.353*side),.048,oak,k=5)
        for s in [-1,1]:
            B(s*5.7,-1.91,0,.93,2.22,2.731,"ab967a",1,True)
            for j in range(3):B(s*5.7,-1.519+j*.331,0,1.056,.292,2.887,tint(stone),7)
        for x in [-6,-1.85,3.98]:
            with local(x,-.37+.057*x+.69,1.529):
                flore(0,0,0,1.18)

def pont_de_pierre():
    with local(57,0,0,lod="p"):
        for side in [-1,1]:
            with local(a=pi if side<0 else 0):
                for i in range(23):
                    x=-7.65+i*.695
                    for y in [.216,.624]:
                        B(x,y,3.166,.661,.381,.097,tint("c2ab8d",.125),7)
                for s in [-1,1]:
                    B(4.313*s,-1.942,0,2.476,3.269,6.17,"ac9d89",1,True)
                    for h in range(5):
                        for i in range(3):
                            B(s*(3.448+i*.842),-1.955+h*.357,3.143,.831,.339,.209,tint(stone,.14),7)
                # Arc de pierre surbaissé, claveaux irréguliers et parapet moussu.
                def voussoir(t,r):return (3.14*cos(t)*r,-1.994+1.538*sin(t)*r,3.23)
                for i in range(19):
                    a=i*pi/19+.004;b=(i+1)*pi/19-.004
                    face([voussoir(a,1),voussoir(a,1.228),voussoir(b,1.228),voussoir(b,1)],tint("e3cbac",.12),7)
                    f,g=voussoir(a,1),voussoir(b,1)
                    face([(f[0],f[1],3.23),(g[0],g[1],3.23),(g[0],g[1],-.2),(f[0],f[1],-.2)],"a58d77",7)
                for x in [-7.19,7.19]:
                    B(x,.594,3,.6,1.19,.647,stone,7)
                    B(x,1.226,3,.736,.138,.736,cream)
                    E(x,1.5,3,.218,.221,.218,brass)
                for j in range(12):
                    x=U(-6,6)
                    E(x,.919,3.264,.138,U(.136,.35),.112,tint("698e41"),3,5,3,.16)
        for xx in range(-6,7,3):
            for s in [-1,1]:B(xx,.023,2.513*s,2.986,.024,.197,"a78b6e",7)
    panneau(47.39,-2.262,-pi*.5,[("LE HAMEAU",0,jade),("GUÉ",1,"925239")])
    panneau(46.603,2.272,pi*.5,[("LE BOURG",0,jade),("LE MARCHÉ",-1,"a44f35")])

def iris(x,z):
    y=niveau_reel(x,z)
    with local(x,y,z,U(-.9,.9),lod="d"):
        for j in range(7):
            a=U(0,tau);r=U(.104,.344);h=U(.419,.991);dx=r*cos(a);dz=r*sin(a)
            verts=[(dx*.56-.051,0,dz*.59),(dx*.56+.051,0,dz*.59),(dx*1.13+.037,h*.72,dz*1.07),(dx*1.38,h,dz*1.22),(dx*1.13-.037,h*.72,dz*1.07)]
            c=tint(pick(["5b8745","6f993f","99a548"]))
            face(verts,c,3);face(verts[::-1],c,3)
        if I(0,2)==0:
            cyl(.07,.438,.07,.017,.892,"53924e",3,k=5)
            E(.07,.976,.07,.041,.201,.042,"7b4031",3,6,3)
        else:
            c=pick(["f8d84d","8768c0","a779d5"])
            for i in range(3):
                a=tau*i/3
                E(.09*cos(a),.586,.09*sin(a),.089,.134,.092,c,3,6,4)
            E(0,.655,0,.043,.066,.042,brass,3,5,3)

def berge():
    for s in (-1,1):
        for j in range(-74,79):
            z=j*1.14+U(-.23,.23)
            if abs(z)<4 or abs(z-18)<3.15 or abs(z-34)<2.06:continue
            x=57+s*U(4.33,5.201)
            y=niveau_reel(x,z)
            with local(x,y,z,U(-.7,.7),lod="m"):
                if I(0,4)==0:
                    E(0,.097,0,U(.319,.628),U(.31,.603),U(.371,.671),tint("a09a82",.183),7,7,4,.149)
                else:
                    for k in range(3):
                        r=U(.079,.237);E(U(-.126,.126),.034,U(-.35,.35),r,r*.62,r*1.2,tint("bda17d",.167),7,6,3,.13)
            if I(0,2)!=1:iris(x,z)
    # Les repères du gué encadrent une bande de graviers sans obstacle.
    for s in [-1,1]:
        for i in range(10):
            x=51.2+1.29*i+U(-.173,.173);z=18+s*U(2.45,3.164);y=niveau_reel(x,z)
            with local(x,y,z,U(0,pi),lod="m"):
                E(0,.064,0,U(.34,.61),U(.33,.51),U(.367,.543),tint("a9997c",.15),7,8,4,.128)
        for x in [51.83,62.17]:
            z=18+s*2.08;y=niveau_reel(x,z)
            with local(x,y,z,lod="m"):
                cyl(0,.52,0,.093,1.33,"7f5237",7,.072,k=7)
                for j,c in enumerate([cream,red,cream]):cyl(0,.881+j*.106,0,.087,.107,c,k=7)
                cyl(0,1.194,0,.098,.082,brass,k=7)
    with local(lod="m"):
        for i in range(123):
            x=U(51.5,62.5);z=U(16.16,19.84);y=niveau_reel(x,z)
            E(x,y+.008,z,.111,.048,.077,tint("d1b798",.187),7,5,3,.13)
    panneau(49.109,16.524,-pi*.5,[("LE GUÉ",0,"347f84"),("LA FERME",0,"9f583d")])
    panneau(49.107,19.712,pi*.5,[("PARC CANIN",-1,"926334"),("CENTRE",0,jade)])
    panneau(47.743,31.929,-pi*.5,[("LA FERME",0,jade),("LAVOIR",1,"915038")])
    panneau(45.012,21.749,.72,[("LE GUÉ",1,jade),("LE PARC",-1,"976548")])
    with local(lod="m"):
        piste([(39.24,28),(41.6,28),(45.98,23.28),(48.621,18.16),(52.51,18)],2.694,"c9b191",1)
        piste([(46.33,33.97),(45.39,29.3),(46.112,23.46),(46.619,18.0),(46.34,6.0),(44.436,2.34)],2.67,"cfb283",2,.026)
        piste([(50.88,18),(55,18),(62.16,18),(65,18)],4.048,"d8bf99",2,.019)
    for x,z in [(41.37,28),(45.4,28),(46.3,34),(46.4,19),(49,18),(53,18),(57,18),(61,18),(65,18),(46.36,8),(47,0),(57,0),(65,0),(49,34),(57,34),(65,34)]:
        path(x,z,0 if z==0 else -.37 if (x==57 and z==34) else niveau_reel(x,z))
    for x,z in [(42.5,23.11),(44.81,30.34),(45.4,13.41),(42.6,33.39),(47.0,28.13),(46.09,43.04)]:
        with local(0,niveau_reel(x,z),0):bush(x,z,.835)
passerelle()
pont_de_pierre()
berge()
