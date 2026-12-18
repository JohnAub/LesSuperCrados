"""Chemin creux des Quatre-Vents, vergers et bouquets de chênes.
Exécution après le bourg, avec une graine isolée. Aucun changement dans le centre."""
from bisect import bisect_right
from random import getstate, setstate
etat=getstate()
seed(1642)
niveau=niveau_reel
def aile():
    with local(model='ailes'):
        # Toiles tendues sur cadres courbes, deux bandes corail aux extrémités.
        for j in range(4):
            a=pi*.25+j*pi*.5
            def point(u,v,w=0):return (u*cos(a)-v*sin(a),u*sin(a)+v*cos(a),w)
            for x in [-.11,1.08]:
                tube(point(x,.25 if x<0 else 1.65),point(x,6.52),.084 if x<0 else .051,"663927",k=7)
            for i in range(10):
                length=1.62+i*.529
                tube(point(-.28,length,.038),point(1.16,length,.038),.043,oak,k=5)
                if i==9:break
                for l in range(3):
                    def pt(k,y):return point(-.04+k*.35,y,.105+sin(pi*k/3)*.116)
                    v=[pt(l,length),pt(l+1,length),pt(l+1,length+.521),pt(l,length+.521)]
                    c="c44a35" if i in (0,7) else tint("fff0c7",.028)
                    face(v,c);face(v[::-1],c)
            tube(point(-.11,6.5),point(-.11,6.78),.083,brass,k=7)
        pane(0,0,.089,.549,wood,24);pane(0,0,.16,.421,red,24)
        E(0,0,.21,.23,.23,.163,brass,0,12,6)
        for i in range(8):
            a=tau*i/8
            E(.341*cos(a),.341*sin(a),.226,.042,.042,.037,cream,0,6,4)
def moulin():
    with local(-38,9,-84,0,lod="p"):
        # Passage traversant sous le moulin. Le diamètre des murs rétrécit vers le haut.
        for i in range(24):
            with local(a=tau*(i+.5)/24):
                if i not in (0,1,10,11,12,13,22,23):
                    B(0,.61,2.733,.77,4.34,.42,tint("cabb99"),7,True)
                    for j in range(7):
                        B(0,-.63+j*.441,2.946,.763,.403,.118,tint("d9b891",.147),7)
        cyl(0,5.458,0,2.976,5.56,"eddbb6",7,2.184,32)
        # Collision de l'étage sous le chapeau, accès au RDC par les deux arches.
        solid(0,5.39,0,4.73,5.24,4.73)
        cyl(0,2.86,0,3.126,.31,wood,7,3.11,32)
        cyl(0,3.061,0,3.15,.137,cream,7,3.08,32)
        cyl(0,7.99,0,2.39,.33,wood,7,2.49,32)
        cyl(0,8.21,0,2.656,.17,"8e372e",7,2.62,36)
        for i in range(10):
            cyl(0,8.43+i*.34,0,2.76-i*.252,.42,tint("c45337",.081),7,2.465-i*.25,28)
        cyl(0,11.86,0,.33,.31,wood,7,.14,14)
        cyl(0,12.41,0,.044,1.12,iron,k=7)
        E(0,13.07,0,.141,.161,.14,brass)
        tube((0,8.036,1.927),(0,8.036,3.63),.28,wood,k=12)
        motion(0,8.036,3.737,"ailes","moulin")
        for a in [0,pi]:
            with local(a=a):
                # Deux battants en bois maintenus ouverts.
                for side in (-1,1):
                    B(1.452*side,1.23,2.516,.25,3.03,.473,wood)
                    B(1.452*side,1.42,2.773,.331,2.817,.117,cream)
                    for i in range(7):B(1.446*side,.15+i*.381,2.857,.323,.35,.146,tint("ebc99a"))
                    with local(side*1.52,0,2.64,side*.541):
                        B(side*.48,1.18,0,.895,2.39,.166,"3e776d")
                        for n in range(4):B(side*(.153+n*.215),1.18,.094,.186,2.311,.038,tint("518e81"))
                        for h in [.39,1.87]:B(side*.481,h,.138,.81,.106,.064,iron)
                B(0,2.57,2.68,3.21,.244,.44,wood)
                B(0,2.701,2.919,3.38,.594,.17,"2e635d")
                sign(0,2.73,3.021,"LES QUATRE-VENTS",.253)
                B(0,4.69,2.591,1.173,1.669,.26,"5a3d32")
                B(0,4.75,2.739,.974,1.38,.106,"4b6873",6)
                B(0,4.721,2.814,.094,1.49,.119,cream)
                B(0,4.84,2.812,1.02,.087,.119,cream)
                B(0,3.969,2.871,1.411,.157,.43,stone)
                for side in [-1,1]:B(.825*side,4.721,2.626,.449,1.57,.156,"3d8874")
                flore(0,4.004,3.07,1.25)
        for a in [pi/2,-pi/2]:
            with local(a=a):
                window(0,5.3,2.595,"3b746c",.96,1.22,True,True)
                for j in range(3):
                    with local(-.83+j*.7,.28,1.68):
                        E(0,.394,0,.337,.43,.331,"d8b27e")
                        tube((0,.698,0),(0,.86,0),.078,wood,r2=.136,k=7)
                        cyl(0,.431,0,.338,.11,"a85b42",k=11)
        B(0,2.41,.03,4.8,.29,.26,wood)
        for i in range(3):B(0,2.58,-1.3+i*1.3,5.11,.16,.21,wood)
        plan['lights'].append([W(0,1.97,0),"ffda96",.83])
        # Petit fanion du meunier.
        v=[(.026,12.22,0),(1.54,12.416,.09),(.026,12.786,.01)]
        face(v,red,4);face(v[::-1],red,4)
        for s in [-1,1]:
            for i in range(4):
                with local(s*(3.46+i*.514),-.33,2.596+i*.356):
                    E(0,.277,0,.372,.43,.427,tint("88a948",.23),3,9,5,.138)
                    for j in range(4):fleur(U(-.31,.31),U(.317,.624),.319,U(.071,.117))
def sentier():
    def axe(z):
        u=max(0,min(1,(-z-43)/37))
        return -21-17*u+sin(u*tau)*1.69
    # Ruban de limon en deux bandes, plaqué sur la triangulation de la colline.
    for i in range(76):
        z=-43-.5*i
        chose("lot_m_chemin%d"%(i//29))
        for t in range(5):
            def vp(k,zz):
                x=axe(zz)+((k/5)-.5)*(3.06+.321*sin(zz*.4))
                return (x,niveau(x,zz)+.033,zz)
            face([vp(t,z),vp(t+1,z),vp(t+1,z-.5),vp(t,z-.5)],"d5b17d" if t in (0,4) else "e5c28a",7)
        for s in [-1,1]:
            x=axe(z)+s*U(1.55,2.12)
            y=niveau(x,z)
            if i%4==0:E(x,y+.017,z,.12,.08,.134,tint("b79b70"),7,6,3)
            if i%3==0:tuft(x,y,z,.16,U(.154,.38))
    for z in [-44.3,-56.6,-71.14]:
        x=axe(z)-2.15
        with local(x,niveau(x,z),z,-.26,lod="m"):
            B(0,.93,0,.126,1.89,.121,wood)
            B(0,1.581,0,2.143,.494,.132,"326e68")
            sign(0,1.61,.086,"↑  MOULIN",.259)
            B(0,1.147,0,1.49,.329,.096,oak)
            sign(0,1.15,.069,"DES VENTS",.171,"513721")
    # Une cache sous la haie. Le couloir traverse la butte à flanc, en dehors du sentier.
    for s in [-1,1]:
        for j in range(7):
            x=-29.97+j*.923;z=-66+s*1.17
            y=niveau(x,z)
            with local(x,y,z,lod="m"):
                B(0,.73,0,.994,1.51,.682,"497037",3,True)
                E(0,1.03,0,.796,1.174,.61,tint("628c3a",.13),3,8,5,.192)
                E(0,1.797,-s*.55,.72,.414,.864,tint("8fac42",.12),3,7,4,.13)
                if j%2==0:fleur(-.116,1.583,s*.518,.12)
    for j in range(4):
        x=-29.72+j*1.745;y=niveau(x,-66)
        with local(x,y,-66,0,lod="m"):
            B(0,1.29,0,.174,.179,2.59,wood,7,True)
            for s in [-1,1]:B(0,.57,s*1.034,.137,1.27,.14,wood)
            plan['bushes'].append(W(0,0,0))
            plan['bushes'].append(W(.87,0,0))
            for s in [-.63,0,.63]:E(s,1.625,0,.69,.454,.78,tint("609536"),3,8,4,.132)
    with local(-22.54,niveau(-22.54,-66),-66,.17,lod="m"):
        B(2.17,1.03,0,.146,2.109,.164,wood)
        B(2.17,1.71,0,2.67,.88,.126,"256e65")
        sign(2.17,1.76,.086,"CABANE SECRÈTE",.199)
        sign(2.17,1.482,.086,"Adultes interdits",.14)
        B(2.17,.617,.34,1.67,.135,1.13,oak,0,True)
        for xx in [1.57,2.77]:
            B(xx,.292,.34,.154,.63,.876,wood)
            cyl(xx,.884,.34,.13,.384,"ee6651",0,.159)
            cyl(xx,1.071,.34,.134,.015,"f8c64b")
        E(2.17,.754,.311,.316,.101,.294,cream)
        for i in range(4):E(2.16+.135*cos(i*pi*.5),.838,.31+.121*sin(i*pi*.5),.139,.081,.121,tint("bf6e36"))
        motion(2.11,1.21,.42,"papillon","papillon")
def pommier(x,z,hue,fruits=True):
    with local(x,niveau(x,z),z,U(0,tau),lod="m"):
        hh=U(1.69,2.13)
        solid(0,hh*.51,0,.352,hh*1.16,.362)
        tube((0,-.249,0),(.14,hh-.38,0),.19,"755039",0,.129,k=7)
        for i in range(3):
            a=i*tau/3;x1=.9*cos(a);z1=.9*sin(a)
            tube((.113,hh-.766,0),(x1,hh+.319,z1),.115,"76503a",10,.066,k=6)
            E(x1,hh+.695,z1,1.171,1.089,1.121,tint(hue,.109),3,9,6,.108)
        E(0,hh+1.37,0,1.349,1.127,1.392,tint(hue),3,10,5,.13)
        if fruits:
            with local(lod="d"):
                for i in range(22):
                    t=i*tau/22
                    a=tau*round(i*3/22)/3
                    y=U(hh-.057,hh+.826);xx=.827*cos(a)+cos(t);zz=.827*sin(a)+sin(t)
                    E(xx,y,zz,.113,.121,.113,tint(pick(["da4731","ff9743","ef5238"])),0,6,4)
                for j in range(5):
                    a=tau*j/5
                    E(.695*cos(a),.103,.695*sin(a),.108,.109,.106,red,0,6,3)
                tuft(0,0,0,.33,.364)
def bosquets():
    for xx,zz in [(-52,-70),(25,68)]:
        for i in [-1,0,1]:
            for j in [-2,-1,0,1,2]:
                x=xx+i*5.13+U(-.23,.23);z=zz+j*4.86+U(-.33,.33)
                pommier(x,z,pick(["639643","80a242","759743"]))
        with local(xx+2,niveau(xx+2,zz+12.4),zz+12.4,lod="m"):
            B(0,.67,0,.113,1.38,.113,wood)
            B(0,1.46,0,2.32,.68,.132,"ae4d35")
            sign(0,1.46,.08,"LES POMMIERS",.218)
            for i in range(3):
                with local(1.04+i*.87,.01,.46):
                    B(0,.186,0,.811,.42,.71,oak)
                    for k in range(2):B(0,.16+k*.18,.371,.833,.112,.058,wood)
                    for k in range(7):E(U(-.3,.3),U(.416,.551),U(-.24,.24),.108,.119,.114,tint(red,.16),0,6,4)
    for xx,zz in [(-107,3),(-68,-110),(81,-95),(86,77),(-22,102),(115,13),(-124,51)]:
        for i in range(12):
            t=tau*i/12
            x=xx+cos(t)*U(5,13);z=zz+sin(t)*U(4,11)
            with local(x,niveau(x,z),z,lod="m"):
                h=U(4.5,8.1)
                solid(0,h*.22,0,.56,h*.47,.56)
                tube((0,-.29,0),(0,h*.68,0),.299,"704b35",0,.123,k=6)
                for j in range(3):
                    E(cos(j*2.08)*.773,h*(.56+.112*j),sin(j*2.08)*.77,1.933,2.26,1.78,tint(pick(["658744","4f844c","779943"])),3,7,4,.136)
        with local(xx,niveau(xx,zz),zz,lod='m'):
            for j in range(5):
                E(cos(1.23*j)*.72,.29,sin(1.23*j)*.72,.78,.599,.731,tint("a39c83"),7,6,4,.141)
            plan["bushes"].append(W(2.17,0,.127))
            E(2.17,.683,.127,1.329,1.11,1.127,"618e42",3,8,5,.163)
    # Tournesols, coquelicots et rouleaux de foin aux limites des champs.
    for x,z in [(-58,-62),(-55,-81),(-46,-74),(83,39),(87,-45),(-57,54),(27,81),(-42,-79)]:
        for i in range(27):
            xx=x+U(-2.732,2.732);zz=z+U(-2.19,2.19)
            with local(xx,niveau(xx,zz),zz,U(-.44,.44),lod="d"):
                h=U(.56,1.3)
                tube((0,0,0),(.085,h,0),.019,"668936",k=4,caps=False)
                E(-.07,h*.54,0,.14,.057,.086,"64863c",3,5,3)
                pane(.084,h,0,.155,"edb037" if i%3 else "d7492d",8)
                pane(.084,h,.052,.086,"75412a",7)
    for x,z in [(-71,-47),(-78,-67),(97,-45),(90,41),(-62,58)]:
        for i in range(4):
            xx=x+3.1*i;zz=z+sin(i)*2
            with local(xx,niveau(xx,zz)+.714,zz,U(-.37,.37),lod="m"):
                tube((-.957,0,0),(.957,0,0),.779,"eac06c",7,k=15)
                for s in [-1,1]:
                    tube((.637*s,0,0),(.704*s,0,0),.797,"af8446",k=15,caps=False)
                    tube((.957*s,0,0),(.97*s,0,0),.564,"dba650",7,k=15)
                    tube((.97*s,0,0),(.98*s,0,0),.273,"f3ce74",7,k=15)
                solid(0,-.076,0,1.926,1.482,1.277)
aile()
moulin()
sentier()
bosquets()
setstate(etat)
