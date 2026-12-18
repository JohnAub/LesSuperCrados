"""Aménagement des rues, des quartiers, des champs et des bois.
Exécuté dans le contexte géométrique de atelier.py."""
def foot():
    with local(-31,0,-20,lod="p"):
        for i in range(10):
            paving(0,-10.8+i*2.4,16,2.4,"78ad4b" if i%2 else "8db94b",2,.026)
        for s in [-1,1]:
            paving(7.81*s,0,.107,23.71,cream,0,.037)
            paving(0,s*11.71,15.72,.1,cream,0,.037)
            for x in [-2.27,2.27]:
                B(x,1,11.86*s,.14,2,.14,white,0,True)
                tube((x,2,11.86*s),(x,.08,12.96*s),.046,white)
            B(0,2,11.86*s,4.68,.14,.14,white)
            for i in range(-10,11):
                tube((i*.211,2,11.86*s),(i*.211,.08,12.96*s),.009,"eff1da",k=4,caps=False)
            for j in range(9):B(0,.08+j*.22,(12.96-j*.128)*s,4.53,.022,.021,"d8e6d5")
            for x in [-4.6,4.6]:paving(x,9.81*s,.094,3.84,cream,0,.037)
            paving(0,7.88*s,9.3,.091,cream,0,.037)
            path(0,s*6.2)
        ring(0,.041,0,2.89,3.01,cream,0,36)
        paving(0,0,15.72,.104,cream,0,.037)
        act(2.62,.24,.68,"ballon","ballon")
        podium(-9.77,0,pi/2,"STADE GASTON TIRÔBUT")
        for t in [-8.51,0,8.51]:bench(-9.26,t,pi/2)
        path(0,0)
def podium(x,z,a,text):
    with local(x,0,z,a,lod="m"):
        B(0,2.1,0,4,.83,.11,iron)
        for s in [-1,1]:B(s*1.57,1,0,.087,2,.085,wood)
        sign(0,2.12,.071,text,min(.37,5.51/len(text)))
def market(x,z,a,cc,fruit):
    with local(x,0,z,a,lod="m"):
        B(0,.64,0,3.65,.78,1.31,oak,7,True)
        for i in range(12):
            xx=(i-5.5)*.303
            B(xx,.6,.682,.261,.82,.096,tint(oak,.17))
            c=cc if i%2 else cream
            B(xx,2.44,0,.305,.078,2.27,c,0,False,.23)
            B(xx,2.04,1.091,.304,.286,.07,c)
            E(xx,1.897,1.094,.151,.117,.037,c,0,6,3)
        for s in [-1,1]:
            B(s*1.68,1.37,-.47,.117,2.74,.117,wood)
            B(s*1.68,1.13,.91,.117,2.26,.117,wood)
        for i in range(3):
            xx=(i-1)*1.14
            B(xx,1.08,0,1.103,.23,.96,wood)
            for j in range(4):
                for k in range(3):
                    E(xx+(j-1.5)*.244,1.247+U(-.031,.089),(k-1)*.26,.148,.154,.146,tint(fruit[i]),0,6,4)
            B(xx,.929,.759,.771,.36,.065,iron)
            sign(xx,.936,.801,["2 €","3 €","1 €"][i],.18)
def play():
    with local(28,0,9,lod="p"):
        paving(0,0,12,17,"e3b46d",2,.028)
        for s in [-1,1]:
            with local(1.3,0,-3.96):
                for z in [-1,1]:tube((s*2.21,0,z*.92),(s*2.21,2.78,0),.089,sky)
                motion(s*.96,2.73,0,"balancoire","balançoire")
            solid(1.3+s*2.23,1.29,-3.96,.21,2.58,.85)
        B(1.3,2.76,-3.96,4.83,.166,.167,red)
        with local(-2,0,5.29,pi/2):
            B(0,1.04,0,1.61,.14,1.8,"568d69",0,True)
            for t in [-1,1]:
                for v in [-1,1]:B(.69*t,1.41,.74*v,.16,2.82,.16,red,0,True)
                B(t*.47,.65,2.11,.12,.333,2.89,brass,0,False,.342)
            B(0,.563,2.11,.92,.123,2.89,"d96546",0,True,.342)
            cyl(0,3.186,0,1.52,.83,"499e9a",0,.05,4)
        bench(3.96,2.37,-pi/2)
        tree(4.33,6.31,6.4,2.86)
        path(-1,2)
def bike(x,z,a):
    with local(x,0,z,a,lod="m"):
        for s in [-1,1]:
            for i in range(16):
                t=i*tau/16;tt=t+tau/16
                tube((.56*s+.35*cos(t),.368+.35*sin(t),0),(.56*s+.35*cos(tt),.368+.35*sin(tt),0),.041,iron,k=5,caps=False)
                if i%2==0:tube((.56*s,.369,0),(.56*s+.31*cos(t),.368+.31*sin(t),0),.007,"bbbbac",k=4,caps=False)
            tube((.56*s,.37,0),(.366*s,1.18,0),.031,sky)
            tube((.56*s,.37,0),(-.21,.39,0),.034,sky)
        B(0,.94,0,.85,.063,.071,sky)
        B(-.36,1.17,0,.32,.11,.21,wood)
        B(.36,1.21,0,.058,.06,.65,iron)
        tube((-.21,.39,0),(.39,.94,0),.037,sky)
        solid(0,.5,0,1.71,1,.26)
def garden(x,z):
    with local(x,0,z,lod="m"):
        for i in range(3):
            xx=(i-1)*2.34
            B(xx,.11,0,1.69,.22,6.4,wood)
            B(xx,.23,0,1.53,.07,6.21,"74523e")
            for k in range(8):
                for j in [-1,1]:
                    E(xx+.36*j,.434,(k-3.5)*.75,.34,.23,.31,tint("749e3f",.21),3,6,4,.17)
                    if i!=0:E(xx+.36*j,.604,(k-3.5)*.75,.142,.156,.141,tint(red if i==1 else brass),0,6,4)
        motion(4,.05,0,"jardinier","passant")
def plot():
    with local(38,0,-9,lod="p"):
        paving(0,0,14.4,14.4,"d4b37e",2,.026)
        for i in range(4):
            for j in range(2):
                B(-5+i*3.13,2.22,4-j*8,.32,4.44,.32,oak,0,True)
                B(-5+i*3.13,3.99,4-j*8,.42,.49,.42,brass)
        for j in [-1,1]:
            B(-.46,4.33,j*4,10.43,.24,.34,wood)
            B(-.46,3.09,j*4,10.23,.23,1.28,oak,0,True)
            for i in range(2):B(2.4+i*1.91,.73,j*1.65,1.83,1.46,2.72,tint("cba072"),7,True)
        for i in range(4):
            cyl(-4+i*2.42,.39,6.97,.28,.74,"e96630",0,.047)
            cyl(-4+i*2.42,.41,6.97,.173,.13,white,0,.117)
        for i in range(6):B(-3.2,.11+i*.224,-.83,2.69,.21,3.18,tint(stone),0,True)
        for i in range(2):act(2.42+i*.82,0,5.46,"carton","carton")
        podium(-1,4,0,"ICI, ON BÂTIT DU COSTAUD")
        path(0,6)
def countryside():
    # Chemins creux sur les pentes et sillons courbes de cultures.
    # Les quatre routes rejoignent désormais les chemins de ronde dans lisieres.py.
    for x,z,w,d,cc in [(-79,54,39,42,"d1b963"),(104,-54,41,38,"dfc968"),(106,55,43,37,"97ae42"),(-82,-54,45,58,"e1bd63")]:
        chose("lot_f_champ%s%s"%("e" if x>0 else "o","s" if z>0 else "n"))
        for j in range(0,w,2):
            for i in range(0,d,3):
                xx=x+j-w/2;zz=z+i-d/2
                def vp(a,b):return a,altitude(a,b)+.14,b
                face([vp(xx,zz+3),vp(xx+1.86,zz+3),vp(xx+1.86,zz),vp(xx,zz)],tint(cc,.058),2)
                for k in range(3):
                    u=xx+U(0,1);v=zz+U(0,2.4)
                    stalk=vp(u,v)
                    face([stalk,add(stalk,(.3,0,.07)),add(stalk,(.14,.52,.11))],tint(cc),3)
    for i in range(350):
        x,z=U(-189,189),U(-189,189)
        if (64<x<103 and -17<z<38) or 43<x<68 or max(abs(x),abs(z))<53 or min(abs(x),abs(z))<15:continue
        if abs(abs(x)-94)<33 and abs(abs(z)-51)<39:continue
        tree(x,z,U(5,9),U(1.86,3.35),False,altitude(x,z))
    for j in range(88):
        x,z=U(-77,-41),U(18,97)
        if z>36 and x<-55:continue
        tree(x,z,U(5,8),U(1.43,2.43),False,altitude(x,z))
    for i in range(32):
        x,z=U(30,46),U(-42,43)
        if abs(z)<5 or (x<42 and z>-19) or z>12:continue
        tree(x,z,U(4,8),U(1.49,2.33),False,altitude(x,z))
    for z in [-27,-19,-7,8,24,46]:
        for x in [48,65]:
            if x==65 and z>=-14:continue
            tree(x,z,U(4.5,6.2),1.88,True,niveau_reel(x,z))
    for i in range(7):
        x,z=[(-81,23),(-56,-46),(81,12),(74,-33),(-35,79),(32,-78),(-25,-85)][i]
        if x==81 and z==12: continue
        with local(x,altitude(x,z),z,U(-.23,.23),lod="p"):
            B(0,1.17,0,8.6,6.66,6.82,pick(["d6aa7f","fae5bc","e3bc71"]),7,True)
            roof(8.61,6.87,4.55,1.69,False)
            for xx in [-2.76,2.76]:
                window(xx,2.38,3.41,pick([jade,sky]),detail=False)
            B(0,1.05,3.44,1.86,2.85,.26,wood)
def quartier():
    foot();play();plot()
    house(-30,-36.7,0,11.7,7.4,6.5,"ecc982","417b79","École des Érables",False,True)
    house(-14.6,-30.88,.11,9.8,7.31,6.6,"eabe9f","8e434c","Garage",True,True)
    house(-2.87,-34.96,-.09,9.52,8.72,6.58,"e6ce9d","66545b","Grange",True)
    house(9.54,-36.27,-.11,9.63,7.52,6.18,"f1c99a","4d777f","La ferme",True)
    house(35.9,-28.43,-pi/2,9.21,7.87,6.4,"dc9e72","3b8292","")
    house(34.56,11.56,-pi/2,10.51,8.66,6.32,"f4dfb1","377960","Épicerie")
    house(15.15,24.5,-pi/2,8.75,7.91,6.95,"e59f77","4f6e8a","",False,True)
    house(-15.27,22.58,pi/2,8.76,6.13,6.21,"f3ddac","964b35","")
    house(-28.26,22.71,pi,9.1,6.74,5.98,"e6b778","40836b","")
    house(-9.81,31.28,pi,8.08,7.4,6.28,"efba9e","36816e","",False,True)
    house(3.82,32.97,pi,8.5,7.66,8.84,"ddbc87","396979","")
    house(-37.92,8.81,pi/2,8.48,7.22,6.15,"e39676","447891","")
    with local(lod="m"):
        # Marché des Tilleuls et stationnement municipal.
        paving(-2,26.75,22.5,7.33,"d9b795",1,.019)
        for i,cc in enumerate(["419789","e95243","f2be46"]):
            market(-7.3+i*5.22,25.84,0,cc,[[red,"f18f38","aac453"],["6f4177","db5b41","538b47"],[brass,"ed6047","f59f38"]][i])
        motion(3.7,.03,27.53,"voisine","passant",pi/2)
        garland((-11,4.86,28.44),(11,4.58,28.44),1.58,28)
        for s in [-1,1]:lamp(10.9*s,28.4)
        paving(23.56,-11.19,12,12.5,"83868a",7,.021)
        for i in range(5):paving(23.51,-16.71+i*2.68,5.93,.11,white,0,.045)
        for i in [0,2,3]:car(23.53,-15.27+i*2.67,pi*.5,i)
        podium(26.63,-15.59,0,"P • MAIRIE")
        for x,z in [(-23,-4),(-32,-4),(22,-2),(24,10),(24,19),(23,-19),(-17,-25),(3,-28),(13,-26),(-1,28),(42,0),(10,28),(-13,29),(-16,11),(-11,14),(-37,18),(-27,19),(-41,1),(32,0)]:
            path(x,z)
        garden(-14,38.94);garden(36,-37.32)
        bike(-5.96,-13.18,.18);bike(12.54,-.54,-1.34);bike(1.11,14.72,pi)
        for x,z in [(-21,-.51),(-36,-4.3),(-19.28,12.23),(-19.27,21.64),(12.47,12.91),(16.74,14.68),(24.12,3.63),(12.33,-26.91),(-8.05,-27.13),(-17,-24.53),(-22.43,-22.89),(30.64,-18.48),(24.54,17.78),(-13.31,28.89),(16.37,32.43)]:
            tree(x,z,U(4.76,7.26),U(1.85,2.36))
        for x,z in [(-17,11.87),(-15,-12.51),(-10,14.1),(8.64,-13.21),(12.56,-11.92),(11.31,13.4),(-20,-2),(21,-6),(23,19),(-4,-30),(3,30)]:
            bush(x,z)
        # Affiches, craie et feuilles mortes.
        for x,z,a,text in [(-12.82,2.57,pi/2,"FÊTE DU\nBOUDIN"),(13.45,-2.67,-pi/2,"BAL DU\n14 JUILLET")]:
            with local(x,0,z,a):
                B(0,1.66,0,.694,.96,.04,"fce596")
                sign(0,1.67,.031,text,.142,"a83633")
        for j in range(8):
            x=-7.64+.62*(j%2);z=8.61-j*.58
            for s in [-1,1]:
                paving(x+s*.28,z,.027,.56,white,0,.039)
                paving(x,z+s*.28,.56,.027,white,0,.039)
            ring(x,.041,z,.102,.136,pick(blooms),0,12)
        for k in range(88):
            a=U(0,tau);r=U(1.15,3.17)
            with local(pick([-8.1,8.46])+r*cos(a),.045,pick([-7.35,7.62])+r*sin(a),a):
                face([(-.087,0,0),(0,0,.049),(.081,0,.011),(0,.023,-.038)],pick(["bc9b41","ab984c","c99853","938a46"]))
        # Rails d'évacuation et passages piétons.
        for s in [-1,1]:
            with local(11.62*s,.044,9.53):
                B(0,0,0,.66,.033,.49,iron)
                for j in range(7):B((j-3)*.084,.018,0,.041,.014,.47,"989281")
            for i in range(5):paving(25.44+s*4.32,(i-2)*.86,1.58,.43,cream,0,.041)
    countryside()
quartier()
