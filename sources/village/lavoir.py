"""Le passage des Halles, la rue basse et les lavandières.
Un seul plan pour les silhouettes, les collisions et les points de navigation."""
from random import getstate, setstate
etat_rue=getstate()
seed(1959)
annexe("rives.py")

def pierres(x,y,z,w,h,cc="c7ad88",long=.603):
    # Joints irréguliers posés contre la maçonnerie, pas de collisions par pierre.
    r=max(1,round(h/.316))
    for j in range(r):
        n=max(1,round(w/long)+j%2)
        last=x-w*.5
        for i in range(n):
            right=x+w*.5 if i==n-1 else x-w*.5+w*(i+1)/n+U(-.091,.091)
            B((last+right)*.5,y+(j+.5)*h/r,z+U(0,.026),right-last-.023,h/r-.021,.093,tint(cc,.125),7)
            last=right

def linge(p,q,n=7):
    cable(p,q,.43,.015,iron,14)
    for i in range(n):
        pos=(i+.5)/n
        x,y,z=add(mul(p,1-pos),mul(q,pos));y-=sin(pos*pi)*.43
        with local(x,y,z,atan2(-(q[2]-p[2]),q[0]-p[0])):
            c=pick(["f0d998","fffbe1","93d5c9","ec917e","80a8ce","f9f1d8"])
            w=hypot(*sub(p,q))/n*.396;h=U(.79,1.34)
            for k in range(5):
                def pt(j,b):
                    return (-w+w*2*j/5,-h*b+cos(j*1.6)*b*.039,b*(.123+.091*sin(j*2.6)))
                vv=[pt(k,0),pt(k+1,0),pt(k+1,1),pt(k,1)]
                face(vv,c,7);face(vv[::-1],c,7)
            for s in [-1,1]:B(s*w*.82,.013,0,.043,.152,.064,oak)

def halles():
    with local(19,0,38,-pi/2,lod="p"):
        # Passage piéton voûté. Portée 5,20 m et clef à 4,75 m.
        for s in [-1,1]:
            B(s*3.857,2.414,0,2.51,4.82,4.66,"b89c7a",7,True)
            B(s*3.857,.412,0,2.61,.829,4.82,"998976",7)
            B(s*2.55,1.064,0,.273,2.11,4.87,stone,7,True)
            for i in range(7):
                B(s*2.56,.156+i*.314,0,.342,.296,4.97,tint("ead4ac"),7)
            for z in [-2.4,2.4]:
                B(s*2.56,2.131,z,.593,.238,.73,cream,7)
        B(0,5.92,0,10.19,2.41,4.612,"efc379",7,True)
        B(0,4.814,0,10.431,.249,4.85,cream)
        roof(10.21,4.805,7.44,1.24,True)
        for a in [0,pi]:
            with local(a=a):
                # Archivolte et claveaux sculptés de la porte des Halles.
                for s in [-1,1]:
                    pierres(3.976*s,.792,2.314,2.184,3.913,"cfb187",.712)
                    B(s*4.85,2.39,2.37,.37,4.722,.34,"b89b72",7)
                for j in range(22):
                    t=j*pi/22;u=(j+1)*pi/22
                    def point(a,r,z):return r*cos(a),2.105+r*sin(a),z
                    v=[point(t,2.462,2.37),point(u,2.462,2.37),(2.462*cos(u),4.841,2.37),(2.462*cos(t),4.841,2.37)]
                    face(v,"c5ad84",7);face(v[::-1],"c5ad84",7)
                    arc(0,2.105,2.568,2.347,2.79,tint("f8dfaf",.066),t+.004,u-.004,2)
                    v=[point(t,2.359,2.576),point(u,2.359,2.576),point(u,2.359,-.02),point(t,2.359,-.02)]
                    face(v,tint("b79b7c"),7);face(v[::-1],tint("baa184"),7)
                for xx in [-3.47,3.47]:
                    window(xx,5.991,2.303,"256e74",1.01,1.401,True,True)
                B(0,5.834,2.391,4.02,.764,.26,"236565")
                for yy in [5.489,6.179]:B(0,yy,2.536,4.066,.043,.047,brass)
                sign(0,5.88,2.562,"PORTE DES HALLES",.292)
                sign(0,5.632,2.561,"•  1 8 7 4  •",.139)
                for xx in [-4.33,4.31]:pot(xx,2.932,0,.346)
        cyl(0,4.204,0,.036,.89,iron,k=6)
        cyl(0,3.63,0,.24,.574,"ffe49c",8,.29,6)
        cyl(0,3.967,0,.385,.161,iron,0,.126,6)
        cyl(0,3.307,0,.224,.082,iron,k=6)
        plan["lights"].append([W(0,3.263,0),"ffda94",1.24])
    panneau(16.014,34.997,-pi*.5,[("LE LAVOIR",0,jade),("PARC CANIN",0,"9f6239")])
    panneau(21.782,40.986,pi*.5,[("MARCHÉ",0,jade),("LA PLACE",0,"a04d38")])
    with local(lod="m"):
        garland((9.62,5.69,32.973),(16.711,5.512,35.35),1.25,12)
        piste([(8.1,28.31),(11.568,29.385),(12.133,33.92),(13.839,36.771),(16,38),(23.63,38),(35.111,38)],4.066,"cfb394",1,.033)
        piste([(12.149,33.56),(11.67,41.46),(17.96,47.26),(24.4,48.149),(36,48.192),(43.48,45.46),(46.84,42)],2.811,"c7a375",2,.026)
        piste([(24,38.04),(24.32,43.04),(24.34,48.13)],1.661,"bca68d",1,.029)
        piste([(32,35.14),(32,38.09)],2.65,"cdaf84",1,.039)
        piste([(41.11,38.4),(42.19,32.06),(41.65,28)],2.61,"c7a575",2,.038)
        for x,z in [(12,31),(13,35),(16,38),(19,38),(22.7,38),(29,38),(32,36.87),(35,38),(40.71,38),(43.64,38),(43.815,34.4),(49,34),(11.83,41),(17.94,47.2),(24.4,48.26),(34.31,48.19),(42.7,45.6)]:
            path(x,z,niveau_reel(x,z))
    for x,z in [(14.82,42.96),(16.17,44.31),(38.33,47.74),(42.25,43.36)]:
        with local(0,niveau_reel(x,z),0):bush(x,z,.94)
    for x,z in [(12.23,39.67),(19.06,45.293),(30.19,50.928),(40.122,45.24)]:
        tree(x,z,5.18,1.785,True,niveau_reel(x,z))

def caisse(x,base,z,hauteur,largeur,prof):
    with local(x,base,z,lod="m"):
        B(0,hauteur*.5,0,largeur-.044,hauteur-.027,prof-.036,"9a5c35",7)
        solid(0,hauteur*.5,0,largeur,hauteur,prof)
        for s in [-1,1]:
            for a in [0,pi/2]:
                with local(a=a):
                    w=largeur if not a else prof;d=prof if not a else largeur
                    for j in range(4):B((j-1.5)*w/4,hauteur*.5,s*(d/2-.022),w/4-.025,hauteur-.062,.072,tint("c78346"),7)
                    for y in [.084,hauteur-.076]:B(0,y,s*d*.5,w,.116,.067,oak)
                    B(0,hauteur*.5,s*(d/2+.043),hypot(w*.82,hauteur*.68),.086,.072,"e6a862",7,False,0,s*atan2(hauteur*.68,w*.82))
            B(s*(largeur*.5-.064),hauteur*.5,0,.105,hauteur,prof+.07,"e6aa66")
        for i in range(4):B((i-1.5)*largeur/4,hauteur-.023,0,largeur/4-.012,.048,prof,tint("cf9051"))
def livraison():
    with local(lod="p"):
        # Dépôt de fruits. Des caisses au toit en suivant les fanions jaunes.
        pave_terrain(28.54,39.605,12.67,4.712,"d9bb95",1,.048)
        with local(30.614,-.2,44.2,pi):
            B(0,2.149,0,10.931,4.282,4.927,"ebb684",7,True)
            B(0,4.399,0,11.154,.28,5.149,"bd6448",7,True)
            B(0,.36,2.507,10.944,.721,.26,"b48f68",7)
            for z in [-2.62,2.62]:
                B(0,4.266,z,11.32,.161,.172,cream)
                B(0,4.469,z,11.31,.148,.148,"d87a4f")
            for x in [-4.851,4.861]:
                B(x,2.114,2.486,.413,4.22,.202,stone)
                pierres(x,.114,2.603,.439,4.169,stone)
            for x in [-3.427,-.367,2.949]:
                B(x,1.174,2.549,1.971,2.321,.186,"845634")
                for j in range(8):B(x+.225*(j-3.5),1.164,2.663,.202,2.124,.083,tint("40867d"))
                for y in [.506,1.831]:B(x,y,2.71,1.839,.132,.093,"37655e")
                B(x,2.411,2.57,2.263,.211,.342,"734533")
            for xx in [-1.745,1.682,4.362]:
                window(xx,3.154,2.469,"33696e",.721,1.06,False)
            for a in [-pi*.5,pi*.5]:
                with local(a=a):
                    window(0,2.67,5.46,"337c74",1.011,1.41,True,True)
                    pierres(0,0,5.493,4.761,.76,"bda884")
            with local(a=pi):
                for xx in [-3.22,.0,3.247]:window(xx,2.76,2.462,"377671",1.021,1.364,True,True)
                B(0,1.232,2.523,5.28,.721,.205,"954633")
                sign(0,1.231,2.642,"LES FRUITS DE LÉON",.35)
            # Petit toit terrasse avec appentis vers la campagne.
            B(0,4.538,-1.882,10.851,.132,1.362,"c06341",7,False,-.17)
            for j in range(37):
                x=(j-18)*.296
                tube((x,4.639,-2.548),(x,4.453,-1.185),.083,tint("dc774c"),7,k=5,caps=False)
            B(-4.077,5.171,-1.663,.638,1.47,.592,"9f6849",7,True)
            B(-4.077,5.877,-1.663,.824,.211,.83,stone)
            cyl(-4.077,6.153,-1.663,.149,.346,wood)
        # Auvent de la cour. Largeurs de réception supérieures au diamètre du héros.
        caisse(25.90,-.20,40.65,.74,1.134,1.64)
        caisse(27.16,-.20,40.65,.75,1.143,1.65)
        caisse(27.16,.55,40.65,.75,1.142,1.65)
        B(29.384,1.976,40.65,3.241,.208,1.996,"975739",7,True)
        for i in range(11):B(27.917+i*.292,2.066,40.65,.277,.033,1.954,tint("d79d61"),7)
        for xx in [28.18,30.643]:
            B(xx,.913,41.211,.159,2.129,.151,wood,7,True)
            tube((xx,.899,41.201),(xx,1.918,39.83),.09,wood,k=6)
        for xx in [28.27,29.33,30.397]:
            B(xx,2.505,39.717,.091,.865,.09,wood)
        B(29.334,2.911,39.717,2.207,.11,.128,oak)
        B(29.334,2.567,39.713,2.195,.524,.116,"275f62")
        sign(29.337,2.567,39.627,"CHEZ LÉON",.231,cream,pi)
        solid(29.334,2.49,39.724,2.21,.859,.137)
        B(31.829,1.005,40.65,1.448,2.41,1.844,"964d38",7,True)
        caisse(31.83,2.21,40.65,.66,1.417,1.831)
        B(33.38,3.526,40.65,1.623,.228,1.985,"be6146",7,True)
        for i in range(6):B(32.715+i*.267,3.603,40.65,.261,.074,2.002,cream if i%2 else red)
        for xx in [32.761,34.03]:
            B(xx,1.613,41.319,.15,3.623,.155,wood,7,True)
        for xx,yy in [(25.9,.54),(27.16,1.30),(29.9,2.08),(31.83,2.87),(33.15,3.64)]:
            # Empreintes du chemin de parkour à fleur de bois.
            for k in [-1,1]:
                E(xx+.036*k,yy+.013,40.65+.121*k,.124,.014,.056,"ffdf58",0,7,3)
        # Le couloir sous l'ancien séchoir donne sur la ruelle de service.
        B(23.219,.783,44.621,.655,2.21,4.24,"c0a27a",7,True)
        B(24.07,1.386,44.621,2.142,1.109,4.24,"a07248",7,True)
        for i in range(7):B(24.056,1.975,42.821+i*.593,2.31,.142,.57,tint("e59d5a"))
        B(24.067,1.4,42.477,1.966,.622,.073,"336865")
        sign(24.06,1.418,42.409,"À PLAT VENTRE",.175,cream,pi)
        for xx in [23.49,24.93]:
            for j in range(4):B(xx,.006+j*.232,42.474,.136,.201,.102,brass if j%2==0 else iron)
        B(24.11,1.433,46.782,2.036,.531,.114,jade)
        sign(24.11,1.43,46.859,"LE RACCOURCI",.181)
        for j in range(3):
            cyl(23.41+j*.73,2.331,44.31,.267,.586,"b07644",7,.309)
            for t in [-.193,.183]:cyl(23.41+j*.73,2.331+t,44.31,.314,.048,iron)
        panneau(34.842,35.87,-pi*.5,[("LAVOIR",0,jade),("LE PARC",-1,"99603d")])
        panneau(41.689,41.041,pi*.5,[("MARCHÉ",0,jade),("CENTRE",0,"954932")])
        # Marches larges. Le terrain incliné assure le roulement sans accrocs.
        for i in range(7):
            xx=35.428+i*6/7;hh=-.2-i*.1
            B(xx,hh-.021,38.462,.858,.108,3.821,tint("e0c8a9",.059),7)
            B(xx+.41,hh+.01,38.462,.068,.048,3.827,"efe0c4",7)
        for s in [-1,1]:
            madrier((35.11,.07,38.47+s*2.07),(40.96,-.603,38.47+s*2.07),.381,.642,"b19678",True)
            madrier((35.11,.426,38.47+s*2.07),(40.96,-.246,38.47+s*2.07),.47,.101,stone)
        for xx in [42.13,44.05]:
            with local(0,niveau_reel(xx,42.28),0):pot(xx,42.28,0,.426)
        linge((21.301,5.244,41.77),(30.411,5.79,46.546),8)
        garland((21.272,5.312,35.353),(34.134,5.341,41.77),1.19,15)

def lavoir():
    with local(46.921,-.9,38.704,lod="p"):
        # Lavoir communal ouvert sur ses quatre côtés, entouré de dalles de grès.
        B(0,-.074,0,8.805,.188,8.146,"d2b88e",1)
        for x in [-3.82,3.82]:
            for z in [-3.43,3.43]:
                B(x,.411,z,.654,.815,.633,stone,7,True)
                B(x,.821,z,.723,.158,.697,cream)
                B(x,2.244,z,.373,2.891,.379,"774730",7,True)
                for s in [-1,1]:
                    B(x,1.15+s*.165,z,.401,.071,.397,iron)
                tube((x,2.489,z),(x-copysign(1.02,x),3.619,z),.124,wood,k=6)
                tube((x,2.489,z),(x,3.59,z-copysign(1.04,z)),.115,wood,k=6)
        for s in [-1,1]:
            B(0,3.598,s*3.431,8.086,.286,.259,wood)
            B(s*3.818,3.611,0,.266,.261,7.281,wood)
            for n in range(9):B(-3.621+n*.894,3.733,s*3.89,.113,.144,1.027,oak,7,False,s*.42)
            # Tuiles et pannes du toit sans cheminée.
            pente=atan2(1.724,4.031)
            B(0,4.472,s*2.019,9.12,.18,4.497,"ab5036",7,True,s*pente)
            for i in range(31):
                xx=(i-15)*.299
                tube((xx,5.44,0),(xx,3.672,s*4.133),.087,tint("cf6c47",.096),7,k=6,caps=False)
            for k in range(11):B(0,5.376-k*.161,s*(.092+k*.373),9.16,.047,.061,"8f4735",7,False,s*pente)
            for x in [-4.426,0,4.426]:
                B(x,4.346,s*2,.193,.173,4.491,"693f31",7,False,s*pente)
        tube((-4.669,5.466,0),(4.669,5.466,0),.146,"b35940",7,k=10)
        for s in [-1,1]:
            with local(4.127*s,0,0,s*pi*.5):
                B(0,3.777,0,7.441,.248,.239,wood)
                B(0,4.432,0,.196,1.535,.189,wood)
                B(0,3.686,.257,3.81,.622,.149,"226762")
                sign(0,3.716,.347,"LE VIEUX LAVOIR",.305)
                for yy in [3.409,3.974]:B(0,yy,.356,3.788,.044,.036,brass)
        # Bassin en pierre, bec en cuivre et linges rincés.
        B(.21,.247,.552,4.56,.469,3.005,"9c997e",7,True)
        B(.21,.507,.552,4.096,.037,2.602,"53c4ba",5)
        for s in [-1,1]:
            B(.21,.327,.55+1.516*s,4.78,.642,.414,"aa9379",7,True)
            B(.21+2.172*s,.343,.55,.416,.671,2.93,"af9476",7,True)
            for i in range(8):B(-1.862+i*.592,.668,.55+1.469*s,.569,.154,.62,tint(stone),7,False,-.15*s)
            for i in range(5):B(.21+2.181*s,.672,-.586+i*.556,.561,.148,.53,tint(stone),7,False,0,.149*s)
        B(2.498,.995,.51,.73,1.941,1.123,stone,7,True)
        B(2.495,2.026,.51,.92,.213,1.267,cream)
        E(2.471,2.299,.512,.227,.232,.221,brass)
        tube((2.169,1.529,.535),(1.666,1.521,.535),.087,brass,k=10)
        for j in range(9):
            def jet(k):return (1.666-.411*k/9,1.527-(k/9)**2,.535)
            tube(jet(j),jet(j+1),.039,"a7f0e2",5,k=7,caps=False)
        E(1.232,.549,.535,.226,.059,.173,"d4f7f0",5)
        for j in range(3):
            xx=-1.24+j*.67
            B(xx,.765,2.076,.512,.026,.577,[cream,sky,"e98467"][j],7,False,-.133)
            B(xx,.566,2.356,.51,.461,.031,[cream,sky,"e98467"][j],7)
        cyl(-2.486,.244,2.586,.36,.462,oak,7,.512,k=13)
        for j in range(5):cyl(-2.486,.064+.091*j,2.586,.402+j*.031,.035,wood,0,k=13)
        for j in range(3):E(-2.774+.252*j,.503,2.591,.172,.158,.249,[red,cream,sky][j])
        linge((-3.671,3.076,3.433),(3.619,3.037,3.433),7)
        plan['lights'].append([W(-1.664,2.834,-.642),"ffe0ad",.842])
    with local(lod="m"):
        pave_terrain(42.566,38.141,3.121,3.841,"d5bba0",1,.036)
        pave_terrain(46.039,34.082,6.131,2.762,"d6bc92",1,.059)
        for x,z in [(42.5,35.144),(50.93,42.388),(43.177,41.169)]:
            with local(0,niveau_reel(x,z),0):pot(x,z,0,.317)
        panneau(42.659,35.674,-pi*.5,[("LAVOIR",0,jade),("LA FERME",-1,"99422e")])
halles()
livraison()
lavoir()
setstate(etat_rue)
