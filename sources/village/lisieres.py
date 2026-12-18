"""Chemins de ronde et limites agricoles. La géométrie des haies rejoint la
collision du domaine. Les sentiers font demi-tour bien avant les parcelles closes."""
from random import getstate, setstate
etat_haies=getstate()
seed(49012)
def haie_limite(cote):
    # Le pied pousse sur le talus. La crête irrégulière masque l'arrêt du chemin.
    def pt(x,d,h):
        X,Z=[(x,d),(-d,x),(-x,-d),(d,-x)][cote]
        return X,niveau_reel(X,Z)+h,Z
    last=None
    for i in range(165):
        x=-196.8+i*2.4
        choisie=pick(["639145","6a913b","4c7f43","5e9141"])
        chose("lot_f_lisiere_%d_%d"%(cote,i//25))
        haut=U(2.40,3.22)
        rang=[pt(x,192.65,-.34),pt(x,195.33,.68),pt(x,196.27,1.05),pt(x,196.47,haut*.86),pt(x,197.23,haut),pt(x,198.32,haut*.851),pt(x,198.98,-.61)]
        if last:
            for j in range(len(rang)-1):
                cc="8da64e" if j<2 else choisie
                v=[last[j],last[j+1],rang[j+1],rang[j]]
                face(v,cc,2 if j<2 else 3)
                face(v[::-1],cc,2 if j<2 else 3)
            if i%2==0:
                u,v,w=pt(x-1.13,196.71,2.38)
                E(u,v,w,2.174 if cote%2==0 else .981,U(.636,1.227),.981 if cote%2==0 else 2.174,tint(choisie),3,6,3,.13)
            for h in [.671,1.14]:
                tube(pt(x-2.4,195.066,h),pt(x,195.066,h),.064,"9a6746",7,k=4,caps=False)
        tube(pt(x,195.066,.093),pt(x,195.066,1.487),.113,"794832",7,k=5,caps=False)
        last=rang
for cote in range(4):haie_limite(cote)

def boucle_champs(i):
    # Les chemins préexistants partent sur quatre axes. Chaque nouveau virage
    # revient vers un lieu identifiable, en gardant visibles les coteaux.
    z0=105 if i==3 else 45
    def axe(d):
        t=sin(d*.042+i)*11
        return [(t,d),(-d,t),(-t,-d),(d,-t)][i]
    debut=[axe(j) for j in range(z0,126,4)]
    if z0==105:debut.insert(0,(97.81,8.981))
    if i==0:debut=[(.2,43.72),(5.67,45.46)]+debut
    if i==1:debut=[(-40.59,0),(-44.1,-.28)]+debut
    if i==2:debut=[(-20.1,-45.28),(-10.2,-46.8)]+debut
    fin=[
        [(-10.09,132.16),(-5.83,137),(2.28,137.35),(7.98,127.51),(13.11,100.02),(20.8,84.34),(22.55,77.69),(22.34,56.74),(20.71,50.31),(10.55,42.23)],
        [(-132,3.75),(-134.66,11.02),(-127.73,17.92),(-116.21,21.32),(-86.54,28.28),(-62.03,26.17),(-44.06,22.871),(-37.07,18.19),(-34.27,12.15)],
        [(-14.11,-131.21),(-21.86,-133.23),(-31.32,-126.09),(-38.11,-108.19),(-38.06,-88.4)],
        [(132.116,-6.431),(134.479,.493),(131.035,9.688),(123.295,18.401),(113.881,20.23),(99.714,18.476),(97.61,18)]][i]
    chose("lot_f_boucle_%d"%i)
    piste(debut,4.145,"d5b882",2,.061,1.31)
    piste([debut[-1]]+fin,3.253,"d6b87f",2,.066,1.27)
for i in range(4):boucle_champs(i)
# Connexion piétonne entre la rive et le potager par l'ancien chemin du moulin.
with local(lod="m"):
    piste([(46.98,-2.14),(47.51,-9.76),(46.55,-18.96),(45.71,-30.33),(40.33,-34.24),(35.96,-34.33)],2.14,"c6aa75",2,.047)
    panneau(46.108,-10.51,.014,[("POTAGER",0,jade),("PONT",1,"925239")])
    panneau(12.37,43.81,-2.47,[("MARCHÉ",1,jade),("VERGER",-1,"8e4a36")])
setstate(etat_haies)
