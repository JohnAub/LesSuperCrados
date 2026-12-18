"""Le vallon du Bredin. La surface n'a pas de collision.
La géométrie physique se confond avec le fond et les deux berges.
Le même calcul de hauteur sert au maillage, aux chemins et aux plantations."""
from bisect import bisect_right
from functools import lru_cache

NIVEAU_EAU=-1.55
GX=sorted(set(list(range(-204,205,6))+list(range(46,70,2))+[-47,47,13,16,19,21,24,27,30,33,35,36,37,38,39,39.6,40,41,43.5,45,49,50,51,52.3,53,54,55,57,59,61,61.7,62,63,64,65,66,72,76,99,105,117]))
GZ=sorted(set(list(range(-204,205,6))+list(range(46,70,2))+[-47,47,-39,-25,-13,-5,4,10,13,15,17,18,19,21,23,26,29,31,34,35,35.6,36,37,38,39,41,43,45,46,48,50,53,56]))
def sat(t):return min(1.,max(0.,t))
def entre(a,b,t):return a+(b-a)*sat(t)
def lisse(t):
    q=sat(t)
    return q*q*(3-2*q)

def ancien_relief(x,z):
    r=max(abs(x),abs(z))
    t=sat((r-47)/42)
    return .072*max(0,r-47)+t*(6.2*sin(x*.047)*cos(z*.026)+3.9*sin(z*.072)+3.1*cos(x*.061+z*.051))

@lru_cache(maxsize=18000)
def altitude(x,z):
    ancien=ancien_relief(x,z)
    if x<12 or x>119:return ancien
    # Palier du hameau, glacis de la ferme et raccord progressif aux champs.
    if x>=65:
        plateau=3.*sat((x-65)/11)
        influence=max(sat((118-x)/19)*min(lisse((z+34)/21),lisse((57-z)/22)),sat((83-x)/18))
        return entre(ancien,plateau,influence)
    # Trois profils distincts pour le lit, la plage de graviers et le bief.
    if 49<x<65:
        # Variation latérale amortie à proximité des ouvrages et du gué.
        onde=.442*sin(z*.213)+.241*cos(z*.492+.29)
        onde*=min(lisse((abs(z)-3)/5),lisse((abs(z-18)-3)/5),lisse((abs(z-34)-2)/4))
        x-=onde*sat((x-49)/2.8)*sat((65-x)/2.8)
    if x>=52.3:
        t=abs(x-57)
        gue=lisse((6-abs(z-18))/3)
        if t>=4.7: return entre(NIVEAU_EAU,0,(t-4.7)/3.3)
        profondeur=entre(.65,.28,gue)
        return NIVEAU_EAU-profondeur*sat((4.7-t)/1.44)
    # Lavoir posé sur une terrasse peu profonde. Le parc reste à sa hauteur.
    if x>=49:
        rive=-.9*lisse((z-5)/12)*lisse((58-z)/13)
        return entre(rive,NIVEAU_EAU,(x-49)/3.3)
    riviere=entre(ancien,0,(x-33)/16)
    if z<5 or z>62:return riviere
    pente=-.9*sat((x-43.5)/5.5)*lisse((z-5)/12)
    terrasse=-.2*sat((x-21)/5)-.7*sat((x-35)/6)
    y=entre(pente,terrasse,lisse((z-35.6)/2.4))
    y=entre(y,-.9*sat((x-39.6)/4.4),lisse((z-17)/12)*lisse((38-z)/2.4))
    return entre(riviere,y,lisse((62-z)/12))

def niveau_reel(x,z):
    i=bisect_right(GX,x);j=bisect_right(GZ,z)
    a,b=GX[i-1:i+1];c,d=GZ[j-1:j+1]
    u=(x-a)/(b-a);v=(z-c)/(d-c)
    if u+v<=1:return altitude(a,c)*(1-u-v)+altitude(b,c)*u+altitude(a,d)*v
    return altitude(b,d)*(u+v-1)+altitude(b,c)*(1-v)+altitude(a,d)*(1-u)
def sol_pigment(p):
    x,y,z=p
    c=shade("9abb57",.93+.055*cos(x*.15)+.061*sin(z*.173))
    if abs(x-57)>8:return c
    # Galets, sable des berges, végétation rase puis lit de la rivière.
    roche=shade("b4a277",.885+.135*cos(z*.51+x*.29))
    humide=shade("8e8f74",1+.095*sin(x*.24+z*.42))
    melange=lambda a,b,k:tuple(entre(m,n,k) for m,n in zip(a,b))
    return melange(melange(c,roche,(7.7-abs(x-57))/2.7),humide,(-y-1.42)*2.1)

def vallee():
    for x,X in zip(GX,GX[1:]):
        for z,Z in zip(GZ,GZ[1:]):
            chose("lot_f_sol_%s_%s"%(int((x+220)//64),int((z+220)//64)))
            v=[(a,altitude(a,b),b) for a,b in [(x,Z),(X,Z),(X,z),(x,z)]]
            cols=[sol_pigment(p) for p in v]
            for ids in [(0,1,2),(0,2,3)]:
                face([v[i] for i in ids],cols[0],2,corners=[cols[i] for i in ids],collide=True)
    for s in [-1,1]:
        solid(197*s,10,0,1,82,397);solid(0,10,197*s,397,82,1)
    # L'eau seule reçoit le shader translucide. Les berges découpent son contour.
    for i in range(-202,202):
        chose("lot_e_riviere_%02d"%((i+202)//44))
        for j in range(12):
            x=51+j
            face([(x,NIVEAU_EAU,i+1),(x+1,NIVEAU_EAU,i+1),(x+1,NIVEAU_EAU,i),(x,NIVEAU_EAU,i)],"60c9bc",9)

def pave_terrain(x,z,w,d,c,m=1,y=.033,pas=.69):
    # Tessellation de surface. Les petits raccords de hauteur restent sur le sol physique.
    nx=ceil(w/pas);nz=ceil(d/pas)
    def pt(i,j):
        X=x+w*(i/nx-.5);Z=z+d*(j/nz-.5)
        return X,niveau_reel(X,Z)+y,Z
    for i in range(nx):
        for j in range(nz):
            face([pt(i,j+1),pt(i+1,j+1),pt(i+1,j),pt(i,j)],c,m)

def piste(pts,largeur,c,m=2,haut=.042,pas=.62):
    # Bords continus y compris dans les coudes. L'orientation des normales reste verticale.
    points=[]
    for a,b in zip(pts,pts[1:]):
        d=hypot(b[0]-a[0],b[1]-a[1]);n=ceil(d/pas)
        points.extend([(entre(a[0],b[0],i/n),entre(a[1],b[1],i/n)) for i in range(n)])
    points.append(pts[-1])
    last=None
    for i,(x,z) in enumerate(points):
        u,v=points[max(0,i-1)];U1,V1=points[min(len(points)-1,i+1)]
        a=atan2(V1-v,U1-u);row=[]
        for j in range(5):
            w=(j/4-.5)*largeur
            xx=x-w*sin(a);zz=z+w*cos(a)
            row.append((xx,niveau_reel(xx,zz)+haut,zz))
        if last:
            for n in range(4):
                face([last[n],last[n+1],row[n+1],row[n]],c,m)
        last=row
