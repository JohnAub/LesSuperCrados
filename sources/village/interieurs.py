"""Maisons traversantes de Montcrottin. Repère local des pièces : rue en +Z.
La façade est d'un seul tenant autour de chaque vraie baie. Les vitres arrêtent
les tirs sans en masquer la vue. La décoration fine n'ajoute pas de collision."""

def issue_arriere(name,a):
    # Ces deux issues coïncident avec les passages du marché aux trois auvents.
    if name=="Chez nous": return -2.40
    if not name and cos(a)<-.99: return -1.65
    return 0.

def gouttiere_fournil(h):
    # L'eau rejoint une grille au pied de la descente. Les deux chevrons
    # émaillés se voient depuis la cour. Le tube reste sans collision.
    with local(-3.80,0,-.409,pi,lod="m"):
        zinc="698494"
        jaune="ffbf23"
        cyl(0,(h+.01)*.5,0,.115,h-.529,zinc,k=10)
        tube((0,h-.51,0),(0,h-.239,-.10),.121,zinc,0,.178,k=10)
        tube((0,.318,0),(0,.153,.245),.114,zinc,k=10)
        tube((0,.153,.245),(0,.149,.272),.095,"263f4c",k=10)
        paving(0,.387,.58,.366,iron,0,.036)
        for i in range(-2,3):paving(.099*i,.387,.039,.293,zinc,0,.038)
        for i in range(10):
            y=.467+i*.588
            B(0,y,-.089,.266,.086,.222,iron)
            cyl(0,y,0,.144,.097,jaune,k=10)
            tube((-.212,y,.011),(.212,y,.011),.033,jaune,k=6)
        for y in [1.73,3.54]:
            B(0,y,.163,.61,.702,.046,jade)
            for v in [-.116,.116]:
                for s in [-1,1]:
                    B(s*.101,y+v,.2,.302,.073,.037,jaune,0,False,0,-s*.691)

def mur_de_cour(w,h,plaster,shutter,name,door):
    # Repère du mur arrière, face extérieure vers -Z. Passage au rez-de-chaussée
    # et porte-fenêtre à la mezzanine. La poignée est utilisable des deux côtés.
    span=.742
    if name=="Boulangerie":gouttiere_fournil(h)
    for start,end in [(-w/2,door-span),(door+span,w/2)]:
        B((start+end)*.5,h*.5,-.08,end-start,h,.29,plaster,7,True)
    with local(door):
        B(0,2.721,-.08,span*2,.743,.29,plaster,7,True)
        B(0,(h+5.51)*.5,-.08,span*2,h-5.51,.29,plaster,7,True)
        act(-.65,.026,-.086,"porte"+str(2 if name=="Boulangerie" else 0),"porte",(0,.4,-.14))
        path(0,1.43);path(0,-1.62)
        # Malgré l'ouvrant de 130 cm, la maçonnerie offre 148 cm à la navigation.
        for s in [-1,1]:
            B(.786*s,1.17,-.076,.181,2.34,.445,cream)
            B(.823*s,4.27,-.071,.215,2.44,.423,stone)
            B(1.11*s,4.29,-.269,.594,2.35,.105,shutter)
            for yy in (3.44,4.21,5.08):
                B(1.13*s,yy,-.336,.556,.08,.063,shade(shutter,.7))
        B(0,2.426,-.079,1.886,.182,.474,cream)
        B(0,5.619,-.08,1.912,.227,.427,stone)
        # Petit balcon ouvert en son milieu. En cas d'embuscade, saut dans la cour.
        B(0,3.015,-.458,2.588,.17,1.073,"c49b74",1,True)
        for s in (-1,1):
            for j in range(4):cyl(1.15*s,3.47,-.28-.219*j,.029,.776,iron,k=6)
            tube((1.15*s,3.86,-.248),(1.15*s,3.86,-1),.061,wood)
            tube((1.09*s,2.42,-.22),(1.09*s,2.947,-.891),.069,wood)
        plaque = "LIVRAISONS" if name=="Boulangerie" else ("MARCHÉ" if door<0 else "COUR")
        B(0,2.57,.196,1.995,.39,.093,jade)
        sign(0,2.577,.25,plaque,.193,cream)
        with local(0,0,-.331,pi):
            B(0,2.57,0,1.995,.39,.093,jade)
            sign(0,2.577,.054,"FOURNIL" if name=="Boulangerie" else "PASSAGE",.18,cream)
        # Tapis et repère de passage identiques à chaque entrée utilisable.
        for s in [-1,1]:
            paving(0,s*.619-.08,1.42,.734,"195855",7,.044)
            paving(0,s*.619-.08,1.313,.64,"2e9582",7,.046)
            for dx in [-.48,-.4,.4,.48]:paving(dx,s*.619-.08,.035,.614,cream,0,.048)

def facade_ouverte(w,d,h,plaster,name):
    # Même emprise que les vitrines et les fenêtres peintes, mais on voit la rue
    # depuis l'intérieur et le fournil depuis la place.
    shop=name=="Boulangerie"
    home=name=="Chez nous"
    for s in [-1,1]:
        outer=w*.5
        inner=.742
        mid=w*(.295 if shop else .306)
        radius=w*.136 if shop else .546
        low=.805 if shop else .719
        high=2.3 if shop else 2.209
        if not (shop or home):
            B(s*(outer+inner)*.5,h*.5,d-.125,outer-inner,h,.25,plaster,7,True)
            continue
        for start,end in [(inner,mid-radius),(mid+radius,outer)]:
            B(s*(start+end)*.5,h*.5,d-.125,end-start,h,.25,plaster,7,True)
        xx=s*mid
        B(xx,low*.5,d-.125,2*radius,low,.25,plaster,7,True)
        B(xx,(high+h)*.5,d-.125,2*radius,h-high,.25,plaster,7,True)
        solid(xx,(low+high)*.5,d-.034,2*radius,high-low,.064)
        B(xx,low-.037,d-.06,2*radius+.15,.108,.564,cream)
        for t in [-1,1]:
            B(xx+radius*t,(high+low)*.5,d-.064,.083,high-low+.21,.417,cream)
        B(xx,high+.022,d-.062,2*radius+.14,.077,.395,cream)
        # Deux reflets de verre graphiques. Hormis ces filets, la baie est claire.
        for shift in [0,.084]:
            p=xx-radius*.74+shift
            for z1 in [d-.037,d-.026]:
                B(p,high-.35,z1,.021,.37,.017,"c5e0dc",6,False,0,-.49)
    B(0,(h+2.35)*.5,d-.13,1.484,h-2.35,.27,plaster,7,True)
    for s in [-1,1]:
        B(s*.783,1.177,d-.234,.166,2.354,.142,cream)
        B(s*.752,1.177,d-.314,.063,2.354,.029,jade)
    B(0,2.43,d-.234,1.73,.19,.146,cream)
    paving(0,d+.569,1.582,.864,"275650",0,.044)
    paving(0,d+.569,1.467,.752,"297f70",0,.046)
    for i in [-1,1]:
        for xx in [.49,.568]:paving(xx*i,d+.569,.037,.723,cream,0,.048)

def vitrine_lulu(xx,w,d,trim):
    for side in (-1,1):
        B(xx+side*w*.154,1.51,d+.08,w*.036,3.02,.16,trim)
    B(xx,.388,d+.08,w*.345,.776,.16,trim)
    B(xx,2.659,d+.08,w*.345,.725,.16,trim)
    B(xx,2.325,d+.196,w*.29,.086,.165,cream)
    for off in (-1,0,1):
        x1=xx+off*w*.081
        with local(x1,.91,d+.31,.11*off,lod="d"):
            E(0,0,0,.243,.132,.125,"f5ac4a",0,10,5)
            for j in [-1,0,1]:
                tube((j*.098-.025,.083,.086),(j*.098+.019,.105,.047),.016,cream,k=5)
    # Présentoir bas et bannette devant la vitre, côté magasin.
    B(xx,.498,d-.386,w*.289,.904,.296,"995637",7)
    B(xx,.966,d-.425,w*.301,.076,.381,oak)
    for j in range(5):
        cx=xx+(j-2)*.409
        E(cx,1.071,d-.409,.193,.109,.131,"e38a2f" if j%2==0 else "f4b351",0,9,5)

def fenetre_foyer(xx,d,shutter):
    for s in (-1,1):
        B(xx+.829*s,1.458,d+.109,.506,1.543,.087,shutter)
        for j in range(6):B(xx+.829*s,1.458+(j-2.5)*.212,d+.167,.407,.057,.055,shade(shutter,.78))
        # Rideaux noués, lisibles depuis le salon et depuis la rue.
        for j in range(4):
            u=.47-j*.071
            B(xx+u*s,1.89,d-.234,.078,.658,.114,"f8c276" if j%2 else "fcdb98",0,False,0,-s*.16)
    B(xx,1.45,d+.045,.057,1.531,.162,cream)
    B(xx,1.64,d+.046,1.14,.073,.162,cream)
    B(xx,.687,d+.148,1.542,.135,.412,stone)
    if xx>0:flore(xx,.751,d+.354,1.244)

def fleche(x,y,z,scale,c):
    B(x-.094*scale,y,z,.471*scale,.089*scale,.032,c)
    for s in [-1,1]:
        B(x+.156*scale,y+.082*s*scale,z,.287*scale,.089*scale,.033,c,0,False,0,-s*.704)

def motif_etoile(x,y,z,r,c):
    pts=[]
    for i in range(10):
        a=pi*.5+i*tau/10
        radius=r if i%2==0 else .44*r
        pts.append((x+radius*cos(a),y+radius*sin(a),z))
    for j in range(10):face([(x,y,z),pts[j],pts[(j+1)%10]],c)

def baguette(x,y,z,angle1=.0):
    # Baguette du pays, avec les entailles du boulanger et les extrémités effilées.
    with local(x,y,z,a=angle1):
        E(0,0,0,.478,.073,.075,"e49b41",0,12,6)
        for j in range(-2,3):
            xx=j*.145
            tube((xx-.047,.049,.043),(xx+.035,.070,-.039),.013,"ffe0a2",k=5)

def patisserie(x,y,z,kind):
    if kind==0:
        # Croissants feuilletés par petits segments, pointes incurvées vers la vitrine.
        for j in range(-2,3):
            E(x+j*.058,y+.061-.006*abs(j),z+j*j*.018,.060,.083-.015*abs(j),.105-.022*abs(j),"ef9e3b" if j%2 else "d9802c",0,7,4)
    elif kind==1:
        cyl(x,y+.037,z,.142,.074,"dc7c2d",0,.166)
        E(x,y+.071,z,.142,.046,.142,cream)
        for j in range(5):
            a=j*tau/5
            E(x+cos(a)*.075,y+.12,z+sin(a)*.075,.046,.059,.046,red,0,6,4)
        E(x,y+.141,z,.047,.03,.046,"ffdf73")
    else:
        E(x,y+.067,z,.165,.083,.101,"e5a84c")
        E(x,y+.115,z,.167,.056,.105,"693529")
        for j in range(-1,2):E(x+j*.079,y+.168,z,.011,.006,.02,cream,0,5,3)

def comptoir_lulu():
    with local(-1.929,0,-.503):
        B(0,.499,0,3.596,.976,.91,"754631",7,True)
        B(0,.969,0,3.7,.098,1.023,"ffedc7")
        B(0,.107,.452,3.65,.108,.094,"e8a34d")
        for s in [-1,1]:
            B(s*1.766,.539,.478,.086,.82,.075,oak)
            B(s*1.753,1.397,-.293,.061,.799,.062,brass)
        for i in range(3):
            xx=(i-1)*1.153
            B(xx,.536,.451,1.082,.679,.092,"ca7f49")
            B(xx,.539,.511,.989,.314,.048,jade)
            sign(xx,.543,.541,["CROISSANTS","TARTELETTES","ÉCLAIRS"][i],.112,cream)
            B(xx,1.05,0,1.119,.064,.877,wood)
            for j in range(4):patisserie(xx+(j%2-.5)*.481,1.082,(j//2-.5)*.391,i)
        B(0,1.789,-.29,3.62,.073,.387,oak)
        for i in range(3):baguette(-1.15+1.151*i,1.891,-.27,.09*i)
        # La vitre décorative du haut n'entrave pas le passage.
        solid(0,1.338,-.28,3.52,.828,.188)
    motion(-1.39,.04,-1.993,"boulanger","boulanger")
    # Le four reste à l'écart de la circulation entre les deux portes.
    with local(-2.427,.024,-3.488):
        B(0,1.076,0,2.24,2.095,1.148,"be6744",1,True)
        B(0,.224,.59,2.18,.322,.16,"924932")
        for j in [-1,0,1]:
            B(j*.682,.525,.587,.629,.243,.129,"653c32")
            for k in range(3):
                tube((j*.682-.17+k*.18,.504,.551),(j*.682-.156+k*.18,.514,.687),.09,oak,k=7)
        B(0,.822,.636,2.361,.137,.377,stone)
        B(0,1.09,.582,1.387,.397,.106,"472830")
        pane(0,1.307,.594,.697,"46252a",24)
        B(0,1.132,.651,1.268,.461,.084,"69291f")
        arc(0,1.306,.683,.69,.916,cream,k=22)
        for s in [-1,1]:B(s*.795,1.103,.648,.215,.448,.149,cream)
        for j in range(13):
            aa=(j+.5)*pi/13
            B(.81*cos(aa),1.308+.81*sin(aa),.71,.19,.214,.124,"da9359",0,False,0,aa-pi/2)
        for j in range(8):
            xx=-.523+j*.15
            E(xx,1.001,.707,.116,.067,.041,"ff5c26",8,7,4)
            E(xx,1.179,.712,.069,.254-.101*abs(sin(j*.94)),.046,"ffa32f",8,7,4)
            E(xx,1.105,.751,.054,.148-.052*abs(cos(j)),.036,"ffe078",8,7,4)
        B(0,2.234,-.256,1.47,.558,.636,"a45335",1)
        plan["lights"].append([W(.0,1.184,.91),"ffaf5d",.59])
        with local(1.064,0,.929,-.17):
            tube((0,.079,0),(-.28,1.54,-.061),.031,wood,k=6)
            B(-.314,1.718,-.07,.248,.433,.051,oak,7,False,0,.18)
    # Pains de campagne et sac de farine sur le flanc gauche.
    with local(-3.728,.051,.886,pi/2):
        for j in range(3):
            y=.41+j*.537
            B(0,y,-.012,1.341,.069,.382,wood)
            for i in [-1,0,1]:
                E(.43*i,y+.152,.027,.194,.131,.15,tint("f1ad49"),0,9,5)
                for k in [-1,0,1]:
                    tube((.43*i+.067*k-.024,y+.261,.043),(.43*i+.067*k+.019,y+.256,-.058),.013,cream,k=5)
        for s in [-1,1]:B(s*.677,1.02,0,.073,2.093,.372,oak)
        B(0,2.061,0,1.392,.277,.11,jade)
        sign(0,2.054,.064,"PAINS DU JOUR",.143)
    with local(-3.901,1.766,-1.628,pi/2):
        B(0,0,0,1.642,1.502,.119,oak)
        B(0,0,.073,1.511,1.386,.055,"22443c")
        for j,title in enumerate(["CHEZ LULU","Baguette   1 €","Croissant   1 €","Tartelette  2 €"]):
            sign(0,.459-j*.309,.111,title,.147,cream if j==0 else white)
    for x in [-2.847,-.913]:
        cyl(x,2.652,.473,.023,.47,iron,k=6)
        cyl(x,2.387,.473,.254,.201,"db503d",0,.116)
        E(x,2.294,.473,.088,.083,.088,"ffeab2",8)
    for i in range(12):
        for j in range(12):
            if (i+j)%2==0:paving(-3.52+.64*i,-3.52+j*.64,.626,.626,"f8d59c",7,.045)
    # Sol en carreaux colorés pour guider vers la porte de livraison.
    for i in range(8):
        z=3.155-.897*i
        x=.854*min(1.,(3.79-abs(z))*.74)
        with local(x,0,z,pi*.25):paving(0,0,.192,.192,"317869",0,.051)

def dessin_enfant(x,y,z,variant):
    # Crayons de cire et ruban adhésif, avec une ombre biseautée en papier kraft.
    B(x,y,z,.638,.698,.031,"b67849")
    B(x,y,z+.024,.609,.672,.02,white)
    for s in [-1,1]:
        B(x+s*.233,y+.311,z+.041,.132,.064,.012,"e7c674",0,False,0,-s*.43)
    def ligne(a,b,col,r=.011):
        tube((x+a[0],y+a[1],z+.045),(x+b[0],y+b[1],z+.045),r,col,k=5)
    if variant==0:
        pane(x+.14,y+.172,z+.047,.073,"ffc237",12)
        for i in range(7):
            a=i*tau/7
            ligne((.14+.091*cos(a),.172+.091*sin(a)),(.14+.126*cos(a),.172+.126*sin(a)),brass,.007)
        for j in range(5):ligne((-.257,-.25+j*.013),(.234,-.254+j*.012),"57aa59")
        for a,b in [((-.19,-.21),(-.19,.04)),((.066,-.209),(.069,.038)),((-.194,.04),(.069,.04))]:ligne(a,b,sky)
        ligne((-.243,.019),(-.062,.188),red,.017)
        ligne((-.062,.188),(.117,.025),red,.017)
        B(x-.07,y-.123,z+.052,.066,.148,.019,jade)
    else:
        face([(x-.042,y+.086,z+.05),(x-.25,y-.151,z+.05),(x+.012,y-.079,z+.05)],red)
        pane(x,y+.122,z+.057,.082,"f5b576",14)
        for s in [-1,1]:
            pane(x+s*.033,y+.137,z+.096,.024,iron,10)
            ligne((.019*s,-.067),(.095*s,-.236),iron,.018)
            ligne((.01*s,.011),(.129*s,.1*s),jade,.017)
        ligne((0,.042),(0,-.091),sky,.047)
        motif_etoile(x+.181,y+.169,z+.052,.098,brass)

def panoplie(x,y,z):
    # Le costume de rechange reprend la passoire et le masque de Capitaine Passoire.
    B(x,y+.068,z,1.353,.103,.524,oak,7)
    for j in [-1,1]:
        B(x+j*.53,y+.693,z-.096,.112,1.31,.134,wood)
    B(x,y+1.338,z-.1,1.527,.155,.132,oak)
    for s in [-1,1]:
        px=x-.284+s*.123
        cyl(px,y+.352,z,.11,.327,"ffb518",0,.126)
        cyl(px,y+.481,z,.127,.069,"ed5639")
        E(px,y+.189,z+.074,.123,.092,.183,"ffbe27")
        E(px,y+.141,z+.069,.126,.046,.191,"774136")
    # Cape découpée dans une nappe.
    face([(x-.487,y+.558,z-.015),(x-.008,y+.527,z-.015),(x-.092,y+1.269,z-.015),(x-.386,y+1.281,z-.015)],red)
    motif_etoile(x-.239,y+.933,z+.001,.137,cream)
    for s in [-1,1]:
        pane(x+.301+s*.089,y+1.116,z+.028,.123,"cf394f")
        pane(x+.301+s*.089,y+1.116,z+.066,.091,iron)
        pane(x+.301+s*.089,y+1.116,z+.1,.061,"98e0f3")
    E(x+.293,y+.366,z,.233,.231,.202,"a1c9d0",6,14,7)
    cyl(x+.293,y+.31,z,.243,.056,"658786",6,k=16)
    for s in [-1,1]:
        tube((x+.293+s*.195,y+.316,z),(x+.293+s*.318,y+.359,z),.025,red)
    for i in range(7):
        a=(i-3)*.286
        E(x+.293+.214*sin(a),y+.419,z+.187*cos(a),.018,.021,.017,iron,0,6,3)
    B(x,y+1.598,z-.09,1.622,.333,.122,"166159")
    sign(x,y+1.596,z-.021,"MON SUPER-KIT",.154,cream)

def coin_lavabo():
    # Même vasque ivoire, faïence menthe, robinet doré, serviette et canard
    # que dans la séquence de lavage. Les accessoires sont hors du passage.
    B(0,1.41,0,2.964,2.751,.139,"369a97")
    for j in range(9):
        for i in range(10):
            B((i-4.5)*.291,.209+j*.288,.079,.282,.276,.039,"b7e6d9" if j!=3 else "439e99")
    for s in [-1,1]:
        B(s*1.479,1.393,.357,.154,2.762,.773,cream,7,True)
        B(s*1.479,1.362,.748,.064,2.697,.059,jade)
    B(0,2.667,.374,3.126,.238,.86,cream)
    B(0,2.637,.826,1.94,.328,.074,jade)
    sign(0,2.641,.873,"SALLE DE BAINS",.174,white)
    B(0,.468,.435,2.03,.856,.593,"207975",0,True)
    for i in range(4):
        x=(i-1.5)*.497
        B(x,.471,.739,.473,.667,.056,"3bac9b")
        pane(x,.594,.786,.037,brass,10)
    B(0,.923,.446,2.21,.097,.763,white)
    B(0,1.712,.136,1.83,1.149,.113,wood)
    B(0,1.712,.2,1.763,1.085,.072,cream)
    B(0,1.712,.24,1.701,1.036,.051,"74a9b5",6)
    for i in range(2):B(-.573+i*.104,1.908,.273,.041,.5,.012,"b9e8ea",6,False,0,-.473)
    E(0,1.003,.496,.495,.126,.282,cream,0,18,8)
    E(0,1.075,.496,.404,.058,.221,"7dc9bc",6,16,6)
    tube((.098,.962,.319),(.098,1.313,.319),.038,brass)
    tube((.098,1.313,.319),(.098,1.313,.507),.033,"6c9099",6)
    tube((.098,1.337,.507),(.098,1.231,.507),.034,brass)
    E(.598,1.043,.362,.112,.084,.104,brass)
    E(.579,1.148,.409,.082,.084,.079,"ffca24")
    E(.579,1.132,.486,.057,.017,.041,"ff7a0e")
    for s in [-1,1]:
        E(.579+.038*s,1.164,.478,.011,.014,.011,iron)
        E(1.122*s,1.798,.222,.098,.208,.088,"fff2b5",8)
    B(.809,.991,.64,.207,.069,.119,"ffd537")
    B(-.711,1.007,.619,.208,.075,.148,"f47391")
    B(-1.183,1.425,.224,.32,.671,.059,"e95261")
    for yy in (1.149,1.204):B(-1.183,yy,.257,.324,.02,.018,cream)
    plan["lights"].append([W(.0,2.257,1.19),"d4fff8",.73])

def salon(w,d,name,shutter,door):
    # Le canapé et la table laissent un couloir de 1,70 m au centre.
    with local(-2.039,0,.378):
        B(0,.398,0,2.283,.688,1.01,"296f79",0,True)
        B(0,.797,-.421,2.35,.719,.28,"58949b")
        for s in (-1,1):
            B(s*.99,.69,0,.31,.44,1.16,"509194")
            E(s*.556,.859,-.21,.318,.288,.209,red if s>0 else brass)
            B(s*.411,.72,.084,.747,.106,.639,"6da7a1")
        B(0,.397,1.39,1.427,.111,.733,oak)
        for i in [-.52,.52]:B(i,.226,1.39,.102,.41,.60,wood)
        B(0,.047,.92,2.837,.018,2.604,"c34747")
        B(0,.06,.92,2.621,.01,2.43,"f09f57")
        B(0,.07,.92,2.52,.01,2.31,"b53949")
        for i in range(3):
            with local(.236,.47+i*.043,1.35,.168*i):
                B(0,0,0,.38,.037,.294,[sky,brass,red][i])
                B(0,0,.148,.337,.016,.011,cream)
        cyl(-.46,.531,1.303,.094,.172,jade,0,.107)
        disk(-.46,.62,1.303,.087,"643c27")
    if name=="Chez nous":
        with local(.596,0,-d*.5+.147):coin_lavabo()
        with local(-w*.5+.417,.04,-1.69,pi*.5):panoplie(0,0,.114)
        with local(-w*.5+.374,1.586,.013,pi/2):
            for i in [-1,1]:dessin_enfant(i*.412,.096*i,.016,int(i==1))
        # Petit vestiaire et signalétique du hall.
        with local(1.793,0,d*.5-.358,pi):
            B(0,1.394,0,1.357,.146,.11,oak)
            for x in [-.51,-.14,.21,.53]:E(x,1.384,.078,.045,.045,.055,brass)
            B(.4,1.154,.071,.219,.409,.055,red)
            dessin_enfant(-.193,.836,.067,1)
        with local(-1.922,0,-.274):
            B(0,2.644,0,1.717,.297,.09,jade)
            sign(-.176,2.644,.051,"Lavabo",.188,white)
            fleche(.547,2.644,.058,.769,cream)
        with local(-3.872,0,-3.192):
            pot(0,0,0,.226)
        # Tapis tressé du vestibule. Aucun relief physique sur le sol.
        for j in range(19):
            paving(0,1.247+j*.124,1.288,.121,"f4c559" if j%5 in [0,1] else "c54833",7,.057)
        for s in [-1,1]:paving(s*.556,2.398,.066,2.29,"ffedc7",0,.059)
    else:
        # Pour la maison qui donne sur le marché, desservir le côté droit.
        xx=1.124 if door<0 else -2.296
        with local(xx,0,-d*.5+.613):
            B(0,.501,0,2.49,.974,.811,shutter,7,True)
            B(0,1,0,2.537,.12,.897,cream)
            for i in [-1,0,1]:
                B(i*.802,.512,.414,.746,.76,.045,shade(shutter,1.21))
                B(i*.802,.77,.451,.269,.05,.06,brass)
            pot(-.664,.004,1.07,.2)
            for s in [-1,1]:
                B(.585*s,2.02,-.427,1.103,.94,.13,wood)
                B(.585*s,2.02,-.354,.991,.839,.093,"80bbc9")
                E(.585*s,1.906,-.284,.451,.242,.029,"588a45")
                pane(.585*s+.177,2.198,-.244,.123,brass)

def ameublement_etage(w,d,name,shutter):
    if name=="Boulangerie":
        with local(-2.262,3.109,.474):
            B(0,.517,0,2.582,1.031,1.499,"a25b34",7,True)
            B(0,1.055,0,2.673,.129,1.558,"f1c48b")
            for i in [-1,0,1]:
                baguette(i*.671,1.206,.296,.703)
                E(i*.649,1.223,-.361,.215,.106,.203,"fae6b5")
        for i in range(3):
            E(-3.419,3.573,-1.821-i*.658,.414,.489,.351,"efd09b")
            cyl(-3.419,4.039,-1.821-i*.658,.144,.127,"d5a666",0,.191)
    else:
        bed_z=1.04 if issue_arriere(name,angle)<0 else -.479
        with local(-2.071,3.104,bed_z):
            B(0,.256,0,1.728,.528,2.616,wood,0,True)
            B(0,.558,0,1.682,.22,2.543,cream)
            B(0,.679,.41,1.706,.217,1.588,"d44950")
            E(0,.796,-.827,.629,.143,.402,white)
            for i in [-1,0,1]:B(i*.525,.797,.41,.059,.013,1.508,"ffbe44")
        with local(-w*.5+.574,3.11,-d*.5+.571):
            B(0,.963,0,.792,1.898,.702,shutter,0,True)
            for s in [-1,1]:B(.179*s,.954,.352,.317,1.67,.031,shade(shutter,1.16))
            for s in [-1,1]:pane(.064*s,.904,.379,.034,brass,8)
        if name=="Chez nous":
            with local(-w*.5+.351,4.614,1.004,pi/2):
                for i in range(3):dessin_enfant((i-1)*.753,.096*sin(i*1.38),0,i%2)
                for i in range(5):motif_etoile((i-2)*.486,.64+.113*cos(i),.047,.118,brass)
    # Lumière du jour en haut et plancher sous les chevrons.
    plan["lights"].append([W(-.67,5.102,-d*.24),"ffdfb4",.66])
    for i in range(int(d/.36)):
        B(-1.03,3.103,-d*.5+.231+i*.36,w-2.147,.008,.012,wood)

def interior_details(w,d,name):
    plan["lights"].append([W(-.4,2.469,.889),"ffdb9b",1.17 if name=="Boulangerie" else .91])
    for t in range(3):B(-.98,2.85,-d*.31+t*d*.31,w-2.18,.167,.16,"895231")
    if name in ["Boulangerie","Chez nous"]:
        plan["lights"].append([W(-2.437,2.186,d*.396),"fff3d4",.73])
    path(.923 if name=="Boulangerie" else .17,0)
    if name=="Boulangerie":
        path(.927,-1.864);path(.927,1.479)
    if issue_arriere(name,angle)<0:
        path(-.038,-1.298)
        path(issue_arriere(name,angle),-2.408)
