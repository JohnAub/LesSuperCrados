"""Le clos des Pépettes, à l'est du pont. Appelé après lavoir.py.
La circulation du rez-de-chaussée est axée sur Z = 0, celle du fenil sur Z = −4.
Les pentes suivent exactement les triangles du terrain, sans ajouter de dalle.
"""
def clos_des_pepettes():
    from random import getstate, setstate
    sauvegarde=getstate()
    seed(31875)
    miel="e9ae43"; froment="ffda72"; argile="bc573a"; ferme="ae4132"
    poutre="76432f"; chaux="ffe8bb"; pin="437b65"; zinc="719791"
    fenil=3.12
    def planches(x,y,z,largeur,hauteur,n,teinte,clair=False):
        for j in range(n):
            B(x+((j+.5)/n-.5)*largeur,y,z,largeur/n-.009,hauteur,.056,
              tint(teinte,.094 if clair else .067),7)
    def mur(x,z,largeur,haut=1.19,a=0):
        with local(x,0,z,a,lod="m"):
            # Une seule boîte pour toute la maçonnerie. Les joints ne gênent pas les pas.
            B(0,haut*.48,0,largeur,haut*.96,.415,"a58b73",7)
            solid(0,haut*.5,0,largeur,haut,.51)
            n=max(1,round(largeur/.72))
            rangs=max(1,round(haut/.28))
            for j in range(rangs):
                largeur_pierre=largeur/(n+j%2*.5)
                for k in range(n+j%2):
                    debut=k*largeur_pierre
                    fin=min(largeur,debut+largeur_pierre)
                    B((debut+fin-largeur)*.5,(j+.5)*(haut-.147)/rangs,0,
                      fin-debut-.022,(haut-.147)/rangs-.023,U(.427,.496),tint("d9b795",.134),7)
            for k in range(n):
                B(((k+.5)/n-.5)*largeur,haut-.074,0,largeur/n-.018,.153,.553,tint("f1d7ad"),7)
    def lice(x,z,longueur,a=0):
        with local(x,0,z,a,lod="m"):
            n=max(1,round(longueur/2.5))
            for i in range(n+1):
                xx=(i/n-.5)*longueur
                B(xx,.54,0,.137,1.08,.15,wood,7)
                B(xx,1.085,0,.172,.074,.183,oak,7)
            for y in (.369,.864):B(0,y,-.04,longueur,.134,.117,oak,7)
            solid(0,.468,0,longueur+.11,.943,.184)
    def botte(x,y,z,w=1.74,d=1.32,h=.745,collision=True):
        # Liage en deux tours, stries sur la tranche et brins débordants.
        with local(x,y,z,lod="m"):
            if collision:solid(0,h/2,0,w,h,d)
            B(0,h*.5,0,w-.041,h-.022,d-.04,tint("cc8e38"),7)
            for j in range(4):
                B(0,h*(j+.5)/4,0,w-U(.0,.032),h*.241,d-U(.0,.036),tint(miel,.105),7)
            for u in (-.295,.295):
                for s in (-1,1):
                    B(u*w,h/2,s*d*.503,.036,h,.024,"866337")
                B(u*w,h+.009,0,.032,.016,d+.034,"a77e49")
            with local(lod="d"):
                for j in range(11):
                    xx=U(-w*.421,w*.421);zz=U(-d*.37,d*.37)
                    tube((xx,h,zz),(xx+U(-.107,.11),h+U(.015,.083),zz+.071),.009,
                         pick([froment,"ffe491","f9c04d"]),0,.002,3,False)
                for s in [-1,1]:
                    for j in range(6):
                        B(s*w*.501,U(.07,h-.064),U(-d*.286,d*.286),.017,.021,U(.164,.405),
                          tint(froment),0,False,U(-.135,.145))
    def tonneau(x,y,z,fruit=False):
        with local(x,y,z,lod="m"):
            cyl(0,.224,0,.353,.448,oak,7,.407,12)
            cyl(0,.666,0,.407,.447,oak,7,.356,12)
            for h,r in ((.066,.368),(.38,.413),(.821,.376)):
                cyl(0,h,0,r,.067,iron,k=12)
            if fruit:
                disk(0,.892,0,.342,"84482e",0,12)
                for j in range(8):
                    a=tau*j/8
                    E(.237*cos(a),.918,.237*sin(a),.105,.089,.092,tint(red,.22),0,7,5)
                for j in range(4):
                    E(U(-.12,.12),1.01,U(-.11,.11),.105,.102,.107,tint("f59a31"),0,7,4)
            else:
                disk(0,.89,0,.301,tint(oak),7,12)
    def cageot(x,y,z,a=0,fruit=True):
        with local(x,y,z,a,lod="d"):
            B(0,.024,0,.88,.055,.621,wood,7)
            for s in (-1,1):
                for t in (-1,1):B(.396*s,.205,.26*t,.07,.421,.074,wood)
                for j in range(2):
                    B(0,.113+.181*j,s*.304,.88,.129,.048,tint(oak),7)
                    B(s*.418,.113+.181*j,0,.054,.129,.59,tint(oak),7)
            if fruit:
                for j in range(10):
                    E(-.303+(j%4)*.194,.326+.015*j,(j//4-1)*.178,.113,.108,.107,
                      tint(pick([red,"eca73a","c13822"])),0,7,4)
    def charrette():
        # Roues anciennes à rayons, châssis peint et timons côté cour.
        with local(79,0,-4,lod="m"):
            solid(0,.407,0,1.97,.814,2.095)
            B(0,.574,0,1.96,.204,2.06,wood,7)
            for i in range(8):
                B((i-3.5)*.245,.746,0,.234,.131,2.09,tint("d79d57"),7)
            for s in [-1,1]:
                tube((s*.621,.399,-1.15),(s*.621,.399,1.15),.053,iron)
                for zz in [-1.045,1.045]:
                    with local(s*.621,.389,zz):
                        tube((0,0,-.093),(0,0,.093),.119,brass,k=11)
                        for j in range(8):
                            a=tau*j/8
                            tube((0,0,0),(.33*cos(a),.33*sin(a),0),.024,ferme,k=5,caps=False)
                        for j in range(14):
                            a=tau*j/14;b=a+tau/14
                            tube((.333*cos(a),.333*sin(a),0),(.333*cos(b),.333*sin(b),0),.05,ferme,k=6,caps=False)
                            tube((.376*cos(a),.376*sin(a),0),(.376*cos(b),.376*sin(b),0),.028,iron,k=6,caps=False)
                B(0,.658,s*1.07,2.01,.196,.085,ferme)
                for i in range(3):B((i-1)*.86,.871,s*1.038,.073,.545,.076,wood)
                B(0,1.021,s*1.034,1.954,.157,.068,pin)
                B(-1.032,.479,s*.756,1.99,.117,.099,oak,7,False,0,.279)
                B(-1.87,.246,s*.756,.423,.127,.104,ferme,0,False,0,.279)
            with local(-.99,.466,0,-pi/2):
                B(0,.073,0,1.543,.411,.069,pin)
                sign(0,.082,.046,"AU FENIL !",.205)
            # Petit chevron peint. La trajectoire reste évidente depuis la pente.
            for s in [-1,1]:
                with local(0,.819,s*.169,s*.686):
                    B(0,0,0,.607,.011,.106,cream)
        for j,x in enumerate((81.02,83.04)):
            n=2+j
            for k in range(n):
                botte(x,.78*k,-4,1.988,2.17,.78,False)
            solid(x,n*.39,-4,1.99,.78*n,2.17)
        for s in (-1,1):
            botte(82.57,0,-4+s*1.593,1.67,.975,.78)
        for j in range(51):
            x=U(77.9,84.1);z=pick([-1,1])*U(1.05,2.18)-4
            B(x,.058,z,U(.08,.27),.012,.025,tint(miel),7,False,0,.018)
    def outils():
        # Une desserte avec un sécateur, des pots de peinture et une scie.
        with local(89.45,0,-6.86,lod="m"):
            solid(0,.483,0,3.83,.966,.951)
            for s in (-1,1):
                for t in (-1,1):B(1.68*s,.45,.318*t,.147,.891,.149,wood)
            B(0,.912,0,3.84,.137,.95,oak,7)
            B(0,.269,0,3.64,.1,.699,wood,7)
            for i in range(10):
                B(-1.53+i*.342,1.771,-.369,.335,1.47,.117,tint("9a633d"),7)
            for yy in (1.139,2.287):B(0,yy,-.256,3.51,.086,.092,poutre)
            for i in range(4):
                x=-1.38+i*.48
                B(x,1.65,-.158,.065,.813,.078,"ebc182",0,False,0,.068*i)
                if i%2:B(x-.065,2.011,-.163,.347,.141,.15,iron)
                else:
                    B(x,2.012,-.163,.377,.074,.117,zinc)
                    for n in range(5):B(x-.151+n*.076,1.943,-.105,.019,.179,.046,iron)
                cyl(x,.445,0,.168,.251,["d35833",jade,brass,sky][i],7,.162,10)
                cyl(x,.581,0,.177,.043,cream,k=10)
            B(1.017,2.062,-.14,.919,.247,.067,"9fb9b8",0,False,0,-.176)
            for j in range(8):
                B(.667+j*.102,2.006-j*.018,-.141,.089,.094,.069,"93abab",0,False,0,.78)
            B(1.511,1.968,-.135,.196,.331,.077,ferme,0,False,0,-.26)
            for x in (.46,.895,1.32):
                cyl(x,1.148,.067,.153,.373,tint(pin),0,.182)
                cyl(x,1.33,.067,.189,.044,cream)
                for j in range(3):
                    tube((x,1.283,.071),(x+U(-.18,.18),U(1.548,1.761),.081),.021,oak,k=5)
            pot(-1.28,.108,.989,.234)
        # Grosses fourches piquées dans le foin, posées contre le mur.
        with local(85.57,0,-6.91,lod="m"):
            for k in range(2):
                with local(.67*k,0,.063*k):
                    tube((0,.24,.051),(.196,2.287,-.166),.039,oak,k=7)
                    B(.023,.401,.023,.383,.064,.076,iron)
                    for s in range(-1,2):B(.023+.161*s,.208,.039,.037,.426,.027,zinc)
    def fenetre_ouverte(x,z,y,a,w=2.57,h=1.93):
        with local(x,y,z,a,lod="m"):
            for s in (-1,1):
                B(s*(w+.13)*.5,0,0,.17,h+.246,.32,wood,7)
                B(0,s*h*.5,0,w+.46,.17,.409,oak,7)
                B((w*.5+.56)*s,0,.237,.838,h+.01,.106,pin)
                for j in (-1,1):B((w*.5+.56)*s,j*h*.337,.312,.794,.082,.065,chaux)
    def pignon(x,s):
        # Façade percée, un portail au sol et une large baie de chargement à l'étage.
        with local(x,0,0,s*pi/2,lod="p"):
            s=-s  # Le côté du fenil est au nord sur les deux façades.
            B(-4.83,1.53,0,5.34,3.06,.273,"ce9965",7,True)
            B(4.83,1.53,0,5.34,3.06,.273,"ce9965",7,True)
            B(0,5.158,0,4.32,3.516,.287,ferme,7,True)
            B(4.83*s,4.989,0,5.34,3.853,.275,ferme,7,True)
            # Partie opposée au fenil.
            B(-6.66*s,4.988,0,1.68,3.856,.276,ferme,7,True)
            B(-3.99*s,6.609,0,3.70,.615,.276,ferme,7,True)
            B(-2.272*s,4.655,0,.224,3.24,.281,ferme,7,True)
            for t in (-1,1):
                B(2.158*t,1.697,.047,.246,3.393,.395,poutre,7,True)
                B(t*7.323,3.4,0,.283,6.8,.47,poutre,7)
            B(0,3.421,.096,4.621,.276,.374,poutre,7,True)
            face([(-7.48,6.894,.049),(7.48,6.894,.049),(0,9.21,.049)],ferme,7)
            face([(0,9.21,-.105),(7.48,6.894,-.105),(-7.48,6.894,-.105)],wood,7)
            # Coulisse apparente et deux battants bloqués ouverts de part et d'autre.
            with local(lod="m"):
                for t in (-1,1):
                    B(t*3.336,1.538,.241,2.091,3.07,.126,ferme,7)
                    planches(t*3.336,1.544,.311,2.097,3.01,8,"bd4936",True)
                    for h in (.197,2.816):
                        B(t*3.336,h,.393,2.109,.145,.096,chaux)
                        B(t*3.928,h,.453,.648,.089,.038,iron)
                    B(t*3.33,1.531,.394,.153,3.316,.11,chaux,0,False,0,t*.628)
                    B(t*2.412,1.527,.412,.092,.424,.129,iron)
                    for xx in (5.193,6.398):
                        for j in range(8):
                            B(t*xx,.173+j*.369,.144,1.157,.341,.144,tint("e3b783",.147),7)
                for x1,x2 in ((-7.37,-5.88),(-2.21,7.37)):
                    planches((x1+x2)*.5*s,4.911,.168,x2-x1,3.491,round((x2-x1)/.26),ferme,True)
                for h in (3.119,6.797):
                    B(0,h,.197,15.18,.16,.29,poutre,7)
                for t in (-1,1):
                    B(-4.09*s+1.754*t,4.732,.191,.157,3.205,.287,chaux)
                    B(t*3.712,8.011,.125,7.97,.157,.187,chaux,7,False,0,-t*.30)
                    B(t*1.844,7.958,.113,.112,2.23,.131,oak,7,False,0,-t*.833)
                B(0,7.978,.155,.14,2.259,.142,chaux)
                B(-4.12*s,3.082,.182,3.608,.11,.44,oak,7)
                B(-4.09*s,6.34,.191,3.762,.15,.351,chaux)
                B(0,4.43,.284,4.963,1.078,.168,pin)
                B(0,4.431,.388,4.572,.817,.05,"2d5a4e")
                sign(0,4.641,.428,"LE CLOS",.351)
                sign(0,4.235,.428,"DES PÉPETTES",.335)
                pane(0,5.873,.253,.693,poutre)
                pane(0,5.873,.31,.527,"49676b")
                for a in range(4):
                    B(0,5.873,.348,1.136,.056,.073,chaux,0,False,0,pi*a/4.)
                pane(0,5.873,.39,.112,brass)
    def charpente():
        with local(90,0,0,lod="p"):
            # Toit à tuiles canal, faîtage et chevrons vus du grenier.
            pente=atan2(2.42,7.88)
            for s in (-1,1):
                B(0,7.982,3.94*s,13.119,.235,8.25,"bd5737",7,True,s*pente)
                B(0,6.724,7.647*s,13.19,.224,.301,poutre,7)
                tube((-6.659,6.643,s*7.902),(6.659,6.643,s*7.902),.085,zinc)
                with local(lod="m"):
                    for i in range(44):
                        xx=-6.435+i*.299
                        tube((xx,9.34,0),(xx,6.913,s*7.898),.075,tint("dd6940",.066),7,k=5,caps=False)
                    for j in range(21):
                        z=(j+.37)*.367
                        B(0,9.317-z*2.42/7.88,s*z,13.167,.052,.045,"a04632",7,False,s*pente)
                    for j in range(17):
                        xx=-6.22+j*.778
                        B(xx,7.753,s*3.921,.136,.213,8.36,wood,7,False,s*pente)
                for x in (-5.691,-2.698,.419,3.187,5.749):
                    B(x,7.687,s*3.568,.231,.327,7.552,poutre,7,False,s*pente)
                    B(x,6.648,s*4.963,.24,.188,4.494,poutre,7,False,s*.46)
            for x in (-5.691,-2.698,.419,3.187,5.749):
                B(x,6.299,0,.261,.304,14.918,wood,7)
                B(x,7.66,0,.266,2.52,.23,poutre)
            tube((-6.682,9.353,0),(6.682,9.353,0),.166,"d46842",k=12)
            # Girouette en forme de poule.
            with local(-4.878,9.329,0,pi/2,lod="m"):
                cyl(0,.733,0,.046,1.66,iron)
                B(0,.866,0,1.94,.075,.061,iron)
                face([(.95,.676,0),(1.29,.89,0),(.95,1.11,0)],brass)
                face([(.95,1.11,0),(1.29,.89,0),(.95,.676,0)],brass)
                E(0,1.369,0,.398,.295,.118,brass,0,12,7)
                E(.292,1.682,0,.187,.219,.119,brass)
                for j in range(3):
                    E(.19+j*.109,1.856+.041*sin(pi*j/2),0,.072,.089,.056,red)
                    E(-.367-j*.062,1.41+.101*j,0,.236,.109,.062,tint("e59d33"))
                for s in (-1,1):
                    pane(.353,1.689,s*.114,.031,iron,7)
        for z,s in [(7.41,1),(-7.41,-1)]:
            # Deux vraies ouvertures latérales avec allège en pierre et châssis.
            with local(90,0,z,0 if s==1 else pi,lod="p"):
                B(0,.621,0,12.02,1.242,.288,"d9af84",7,True)
                B(0,3.094,0,12.02,.394,.288,wood,7,True)
                B(0,6.206,0,12.02,1.295,.288,ferme,7,True)
                for h,hh,c in ((2.069,1.66,"d9af84"),(4.427,2.269,ferme)):
                    for xx,w in [(-5.235,1.53),(0,3.001),(5.235,1.53)]:
                        B(xx,h,0,w,hh,.288,c,7,True)
                    for xx in (-2.982,2.982):
                        fenetre_ouverte(xx,.089,h,0,2.95,hh-.059)
                for xx in (-5.875,-1.414,1.414,5.875):
                    B(xx,3.398,-.042,.206,6.797,.438,poutre,7)
                B(0,3.139,.165,12.13,.221,.226,poutre,7)
                for i in range(5):
                    with local(-5.879+2.911*i,0,0,lod="d"):
                        for j in range(4): B(0,.142+j*.317,.151,.451,.298,.117,tint(stone),7)
        pignon(84,-1); pignon(96,1)
    def plate_forme(x,z,w,d):
        B(x,fenil-.097,z,w,.194,d,"996239",7,True)
        with local(x,fenil,z,lod="m"):
            count=max(1,round(w/.282))
            for j in range(count):
                xx=((j+.5)/count-.5)*w
                B(xx,-.01,0,w/count-.012,.041,d,tint("c8874e",.117),7)
    def plancher():
        with local():
            chose("lot_p_fenil")
            # Le plateau nord dessert les deux grandes baies. Le retour est en L
            # pour préserver près de sept mètres de hauteur au milieu de l'allée.
            plate_forme(90,-4.665,12.036,5.36)
            plate_forme(94.461,2.667,2.803,9.328)
            for x in (85.17,89.41,93.174):
                B(x,1.396,-2.146,.23,2.792,.249,poutre,7,True)
                B(x,2.829,-4.655,.22,.216,5.375,wood,7)
                B(x,2.368,-2.614,.148,.168,1.21,wood,7,False,.68)
            B(90,2.848,-2.143,11.917,.196,.269,poutre,7)
            for x in (93.166,95.646):
                B(x,2.839,2.658,.185,.179,9.276,poutre,7)
            # Accès doux depuis le sol. La pente physique correspond au nez des marches.
            x0,x1=86.9,93.06
            run=x1-x0
            centre=(x1+x0)*.5
            z=5.015
            pente=atan2(fenil,run)
            diag=hypot(fenil,run)
            solid(centre,fenil*.5-.059,z,diag,.113,2.34,0,pente)
            for j in range(18):
                x=x0+(j+.5)*run/18
                y=(j+1)*fenil/18
                B(x,y-.102,z,run/18+.018,.2,2.32,wood,7)
                B(x-.025,y-.016,z,run/18+.039,.05,2.379,tint(oak),7)
                for t in (-1,1):B(x-.128,y+.01,z+t*1.042,.075,.013,.162,brass)
            for s in (-1,1):
                B(centre,fenil*.5-.144,z+s*1.071,diag,.215,.119,poutre,7,False,0,pente)
                B(centre,fenil*.5+.819,z+s*1.183,diag,.116,.127,oak,7,False,0,pente)
                for j in range(6):
                    t=(j+.27)/6.
                    B(x0+t*run,fenil*t+.376,z+s*1.165,.122,.982,.126,wood,7)
                # Empêcher de passer au travers d'une rampe pleine sur le côté.
                solid(centre,fenil*.5+.354,z+s*1.167,diag,.84,.105,0,pente)
            # Un tablier masque le bas de l'escalier. Aucun cul-de-sac de 60 cm.
            for j in range(6):
                x=x0+(j+.5)*run/6
                h=(j+.44)*fenil/6
                B(x,h*.5,z,run/6+.01,h,2.033,tint(poutre,.1),7)
                # La collision s'arrête sous la pente, sans contremarche invisible.
                base=j*fenil/6
                if base>0:solid(x,base*.5,z,run/6,base,2.29)
            # Rambarde basse au-dessus de l'atelier. Deux baies libres de 3,4 m.
            for xx in (84.4,87.29,90.13,92.88):
                B(xx,3.586,-2.14,.136,.946,.127,wood,7)
            for yy in (3.51,3.972):B(88.509,yy,-2.14,8.78,.086,.093,oak,7)
            solid(88.509,3.56,-2.14,8.78,.884,.1)
            for zz in (-1.883,.16,2.16,3.689):
                B(93.147,3.584,zz,.128,.939,.127,wood,7)
            for yy in (3.514,3.979):B(93.147,yy,.914,.096,.091,5.74,oak,7)
            solid(93.147,3.555,.914,.103,.872,5.74)
    def atelier_grange():
        with local():
            chose("lot_m_grange")
            paving(90,0,12.257,14.761,"c49562",7,.057)
            paving(90,0,12.263,3.894,"d7b783",2,.061)
            for s in (-1,1):
                paving(90,.962*s,12.275,.091,"aa8158",2,.064)
            outils()
            for p in [(85.245,-3.117),(87.182,-4.291),(93.888,-6.226)]:
                botte(p[0],0,p[1],1.558,1.231)
            botte(93.888,.745,-6.226,1.556,1.235)
            for i in range(3):
                tonneau(95.257,0,-2.97-i*.978,i==0)
            for j in range(3):
                botte(88.55+1.85*j,fenil,-6.482,1.783,1.396)
                if j!=0:botte(88.55+1.85*j,fenil+.745,-6.482,1.783,1.396)
            for j in range(2):cageot(85.643+j,fenil,-6.596,.013*j,False)
            with local(84.795,0,4.136,lod="m"):
                B(0,.497,0,.928,.994,2.785,oak,7,True)
                B(0,1.011,0,1.063,.11,2.878,poutre,7)
                for j in range(3):
                    cageot(0,1.066,-.94+.966*j,pi/2,True)
            for xx in (87.335,91.575):
                # Lampes anciennes et réflecteurs au-dessus de l'allée.
                cyl(xx,5.404,.031,.023,1.77,iron,k=6)
                cyl(xx,4.394,.031,.408,.257,pin,0,.119,12)
                E(xx,4.213,.031,.166,.171,.171,"ffe6a4",8,8,5)
            plan["lights"].append([W(89.07,2.19,-1.39),"ffe3ad",1.56])
            plan["lights"].append([W(91.396,4.687,-3.783),"ffe1a3",1.12])
            # Le chat arpente 6,4 m de plancher devant les meules.
            motion(90.289,fenil+.011,-5.282,"chat","chat",pi*.5)
            with local(95.817,0,3.151,-pi*.5):
                B(0,1.94,0,1.753,.58,.087,pin,7)
                sign(0,1.951,.057,"VERGER →",.263)
                for s in (-1,1):
                    pane(s*.791,1.934,.052,.031,brass,7)
                B(0,1.22,0,1.583,.127,.106,oak,7)
                # Deux balais suspendus sous le fléchage.
                for xx in (-.486,-.057):
                    B(xx,1.254,.111,.089,.092,.146,iron)
                    B(xx,.881,.14,.052,1.201,.055,wood)
                    B(xx,.388,.14,.354,.109,.173,pin)
                    for j in range(7):
                        B(xx+(j-3)*.048,.257,.142,.047,.18,.124,tint(miel))
                cyl(.502,.278,.317,.204,.486,zinc,0,.259,10)
                cyl(.502,.527,.317,.264,.049,"bad0ce",k=10)
                disk(.502,.554,.317,.218,"4e7878",0,10)
            # Serviettes à carreaux à sécher sur la rampe du grenier.
            for z,c in ((.89,ferme),(1.803,pin)):
                B(93.147,4.031,z,.208,.052,.637,c)
                B(93.067,3.691,z,.033,.69,.633,c)
                for s in (-1,1):
                    B(93.063,3.693,z+s*.24,.048,.686,.029,chaux)
                    B(93.062,3.484+s*.037,z,.055,.028,.634,chaux)
                    B(93.146,4.074,z+s*.201,.243,.059,.047,oak)
            for j in range(98):
                a=U(84.36,95.59);b=U(-6.919,6.934)
                if abs(b)>.656: B(a,.066,b,U(.068,.237),.007,.019,tint(miel),7)
            # Sortie haute à l'est sur deux bottes, puis piste vers le verger.
            botte(97.135,0,-4,1.926,2.156,.895,False)
            botte(97.135,.895,-4,1.926,2.156,.895,False)
            solid(97.135,.895,-4,1.926,1.79,2.156)
            botte(97.135,0,-2.048,1.919,1.711,.853)
            for x,z,y in [(86,0,0),(90,0,0),(94,0,0),(87,5.02,0),(94.5,5.02,fenil),(94.49,-4,fenil),(87,-4,fenil)]:
                path(x,z,y)
    def pressoir():
        # Au bord du verger, les pommes du matin passent sous la vis du pressoir.
        with local(93.885,0,20.631,-2.61,lod="m"):
            solid(0,.554,0,2.403,1.108,1.53)
            for s in (-1,1):
                B(s*.985,1.312,0,.207,2.624,.302,poutre,7)
                for t in (-1,1):B(s*.981,.194,t*.566,.189,.39,.2,wood)
                B(s*.978,.358,0,.237,.186,1.496,poutre,7)
            B(0,.465,0,2.263,.187,1.553,oak,7)
            B(0,2.536,0,2.403,.273,.324,wood,7)
            for i in range(19):
                a=tau*i/19
                with local(.667*sin(a),.988,.667*cos(a),a):
                    B(0,0,0,.186,.855,.075,tint(oak,.114),7)
            for j in range(2):cyl(0,.675+j*.63,0,.732,.095,iron,0,None,20)
            cyl(0,1.427,0,.633,.118,wood,k=16)
            cyl(0,2.271,0,.095,1.713,iron)
            for j in range(9):cyl(0,1.548+j*.095,0,.122,.043,zinc)
            B(0,2.937,0,1.55,.091,.102,iron)
            for j in (-1,1):B(j*.758,2.938,0,.333,.172,.177,ferme)
            for j in range(3):cageot(1.878+.958*(j%2),.42*(j//2),.27-.112*j,.075*j)
            tonneau(-1.722,0,-.196,True)
            solid(-1.722,.436,-.196,.684,.872,.682)
            for i in range(16):
                E(U(1.225,2.98),.094,U(.64,1.25),.092,.084,.093,tint(red,.19),0,6,3)
    def cour():
        house(81,11,pi,7.79,5.15,5.96,"f3ce91","416f68","",False,False,True)
        garden(91.97,13.43)
        garland((84.384,5.14,7.537),(82.987,5.462,10.935),.56,9)
        garland((84.169,5.553,7.3),(77.562,5.294,10.976),1.179,16)
        with local(78.178,0,10.38,pi,lod="m"):
            tonneau(0,0,0,True); tonneau(-.824,0,0)
            solid(-.411,.435,0,1.572,.87,.681)
            pot(-5.522,-.071,0,.381)
            pot(-4.874,.037,0,.273)
        mur(77.317,5.75,1.666,1.392)
        mur(81.284,5.75,2.868,1.392)
        with local(79,0,5.75,lod="m"):
            B(0,1.166,0,1.708,.452,.526,"ac8056",7,True)
            for s in (-1,1):
                B(0,1.18,.282*s,1.609,.374,.071,pin)
                sign(0,1.18,.331*s,"RAMPER",.23,cream,pi if s<0 else 0)
                B(s*.817,.47,0,.093,.94,.52,wood,7)
                for y in [.151,.702]:B(s*.817,y,0,.134,.093,.559,iron)
            B(0,1.384,0,1.696,.084,.584,tint(stone),7)
        bench(81.516,6.417)
        mur(79.724,-8.84,6.44,1.193)
        mur(92.644,19.386,6.845,1.244)
        mur(81.077,19.386,5.987,1.211)
        lice(98.72,13.847,6.827,pi/2)
        lice(98.72,24.126,6.692,pi/2)
        lice(98.72,31.378,4.496,pi/2)
        lice(94.344,33.521,8.739)
        lice(81.485,33.521,6.854)
        lice(76.728,21.464,3.126,pi/2)
        lice(76.728,26.747,2.662,pi/2)
        lice(76.728,31.336,3.465,pi/2)
        for x,z,r in [(81.891,4.934,.82),(84.266,7.994,.777),(78.073,-7.927,1.037),
                      (96.583,25.9,1.262),(92.251,32.694,.846),(78.682,30.765,1.039),
                      (83.157,20.378,.889),(96.955,14.511,1.124),(80.26,32.722,.718)]:
            bush(x,z,r)
        pressoir()
        with local(91.223,0,15.954,-1.682,lod="d"):
            # Épouvantail au foulard rouge et chapeau trop grand.
            B(0,1.02,0,.108,2.04,.11,wood)
            B(0,1.42,0,1.774,.105,.106,oak,7,False,0,.113)
            B(0,1.217,0,.62,.859,.334,sky)
            for s in (-1,1):
                B(.496*s,1.413+.05*s,0,.547,.28,.218,sky,0,False,0,.113)
                B(s*.687,1.41+.082*s,0,.068,.297,.237,chaux)
                for j in range(5):tube((s*.78,1.41+.078*s,0),(s*U(.887,1.02),U(1.307,1.599),.013),.018,miel,k=4)
            E(0,1.944,0,.348,.347,.31,"ffc787",0,10,7)
            for s in (-1,1):pane(.137*s,1.965,.297,.042,iron,7)
            E(0,1.865,.294,.092,.057,.091,argile)
            cyl(0,2.149,0,.518,.063,miel,k=13)
            cyl(0,2.293,0,.316,.257,froment,7,.263,12)
            cyl(0,2.225,0,.331,.089,ferme,k=12)
            cyl(0,1.639,0,.28,.132,red)
            B(.327,1.594,.125,.432,.123,.068,red,0,False,0,-.35)
    def chemins():
        # Les trois itinéraires de la berge se rejoignent dans la cour et au verger.
        with local():
            chose("lot_p_chemins_est")
            piste([(65,0),(76,0),(84.106,0)],4.271,"d7b783",2,.032)
            pave_terrain(80.097,-1.481,8.13,12.161,"cca76c",2,.026)
            piste([(65,18),(75.225,18),(87.1,18),(95.472,18),(97.719,16.765),(97.719,1.628),(96.116,0)],2.48,"d2b380",2,.034)
            piste([(65,34),(68.715,34),(74.786,28.843),(87,28.837),(97.68,28.82)],1.86,"d9b677",2,.026)
            piste([(73.733,0),(74.654,8.914),(74.654,18),(74.802,29.027)],2.198,"d5af75",2,.036)
            piste([(74.65,8.961),(87.041,8.961),(97.707,8.961)],2.257,"e1bd81",2,.041)
            piste([(87.041,8.884),(87.041,18),(87.041,28.837)],2.082,"e3c28a",2,.048)
            piste([(74.802,24.274),(87.041,24.274),(97.68,24.274),(97.68,28.82)],1.402,"dcb980",2,.044)
            piste([(97.68,24.274),(97.68,16.765)],1.422,"dcbd87",2,.04)
            for s in (-1,1):
                piste([(65,.94*s),(76,.94*s),(84,.94*s)],.087,"b58d5b",2,.046)
            for x,z in [(69,0),(74,0),(78,0),(82,0),(97.68,0),(97.68,5.04),
                        (97.68,9),(97.68,13.43),(97.68,18),(93,18),(87,18),(81,18),
                        (75,18),(70,18),(74.7,13.85),(74.65,9),(74.1,4.91),(78.4,8.93),
                        (82.4,8.93),(87,8.93),(87,13.49),(92.19,8.96),(74.74,24.27),
                        (81.495,24.27),(87,24.27),(93,24.27),(97.68,24.27),(97.68,28.84),
                        (93,28.84),(87,28.84),(81.5,28.84),(74.8,28.84),(69.07,33.71)]:
                path(x,z,niveau_reel(x,z))
        panneau(73.056,-2.613,-.36,[("LE PONT",-1,jade),("LA GRANGE",1,ferme)])
        panneau(76.215,16.471,0,[("LE GUÉ",-1,sky),("LE VERGER",1,pin)])
        panneau(73.395,28.011,0,[("LE LAVOIR",-1,jade),("LE VERGER",1,pin)])
        panneau(85.914,10.294,0,[("LE PONT",-1,jade),("LA GRANGE",1,ferme)])
        for z in (21.511,26.419,31.053):
            for x in (79.003,84.173,90.372,95.624):
                if z<22 and x>90:continue
                pommier(x+U(-.19,.19),z+U(-.27,.27),pick(["80a842","739d3a","629740"]))
        for z in (-3.263,3.491,15.321,20.219):
            for i in range(14):
                x=U(66.212,72.948);zz=z+U(-.565,.583)
                with local(x,niveau_reel(x,zz),zz,lod="d"):
                    tuft(0,0,0,.224,.368)
                    if i%2==0:fleur(.082,.237,-.019,.067)
        for x,z in [(70.142,-4.76),(68.704,4.33),(71.229,14.499),(72.82,21.403),(68.699,29.77)]:
            with local(0,niveau_reel(x,z),0):bush(x,z,.92)
    try:
        chemins()
        with local(0,3,0):
            chose("lot_m_cour_est")
            charpente()
            plancher()
            atelier_grange()
            charrette()
            cour()
    finally:
        setstate(sauvegarde)

clos_des_pepettes()
