"""Accessoires de proximité et silhouettes des éléments organiques et mécaniques."""
def tuft(x,y,z,rad=.24,h=.48):
    for j in range(6):
        a=tau*j/6
        xx=x+cos(a)*rad;zz=z+sin(a)*rad
        s=U(.55,1.14)*h
        q=U(.018,.048);c=pick(["508843","69933f","88ae4b","70953a"])
        u=[(xx-q,y,zz),(xx+q,y,zz),(xx+.07*cos(a),y+s,zz+.081*sin(a))]
        n=(.46*cos(a),.84,.46*sin(a))
        face(u,c,3,n);face(u[::-1],c,3,n)
def petal(x,y,z):
    c=pick(blooms);a=U(0,tau)
    for i in range(5):
        d=tau*i/5+a
        E(x+.063*cos(d),y+U(-.008,.02),z+.061*sin(d),.052,.051,.056,c,3,5,3)
    E(x,y+.031,z,.042,.042,.042,brass,0,6,3)
def bed(x,z,r):
    with local(x,0,z,0,lod="d"):
        for j in range(21):
            a=tau*j/21;xx=cos(a)*r;zz=sin(a)*r
            B(xx,.119,zz,.28,.192,.252,tint(stone))
        for j in range(31):
            a=tau*j/31;o=U(.48,r*.87);xx=cos(a)*o;zz=sin(a)*o;h=U(.19,.42)
            tuft(xx,.061,zz,.108,h)
            if j%2==1:
                tube((xx,.106,zz),(xx,h+.096,zz),.014,"4e7435",k=4,caps=False)
                petal(xx,h+.13,zz)
def feuilles(r,h,hue,off,height,rad,a):
    # Les bouquets de feuilles suivent la surface de chaque branche, sans billboards.
    for j in range(43):
        phi=a+U(-1.85,1.85) if off else U(0,tau)
        t=U(-.88,1.16)
        lat=cos(t);nx=cos(phi)*lat;ny=sin(t);nz=sin(phi)*lat
        x=cos(a)*off+nx*rad*.938;y=height+rad*ny*.938;z=sin(a)*off+nz*rad*.938
        col=shade(hue,U(.87,1.23)+ny*.107)
        normal=unit((nx,ny+.21,nz))
        for n in range(5):
            phi0=n*tau/5+phi
            l=U(.154,.32)
            ex=cos(phi0)*l;ey=U(-.12,.17);ez=sin(phi0)*l
            base=(x,y,z)
            corners=[base,(x+ex*.44-ez*.32,y+ey*.48+.066,z+ez*.44+ex*.32),(x+ex,y+ey,z+ez),(x+ex*.44+ez*.32,y+ey*.48-.019,z+ez*.44-ex*.32)]
            cc=tint(col,.119)
            if cross(sub(corners[1],base),sub(corners[2],base))[1]<0:corners=corners[::-1]
            face(corners,cc,3,normal)
            face(corners[::-1],cc,3,normal)
def carrosserie(i,c):
    # Sections arrondies avec capot, pavillon, montants, pare-chocs et cabochons.
    van=i==3
    def loft(prof,col,m=0):
        rows=[]
        for y,front,back,w,r in prof:
            row=[]
            for x,z,b in [(w-r,front-r,0),(-w+r,front-r,pi*.5),(-w+r,back+r,pi),(w-r,back+r,pi*1.5)]:
                for j in range(5):
                    a=b+j*pi/8
                    row.append((x+r*cos(a),y,z+r*sin(a)))
            rows.append(row)
        for k,(a,b) in enumerate(zip(rows,rows[1:])):
            for j in range(len(a)):
                q=(j+1)%len(a)
                face([a[j],b[j],b[q],a[q]],col,m)
        face(rows[0],col,m)
        face(rows[-1][::-1],col,m)
    loft([(.278,1.73,-1.77,.742,.33),(.354,1.911,-1.948,.868,.26),(.688,1.963,-1.93,.917,.296),(.892,1.804,-1.904,.885,.311),(.971,1.237,-1.806,.854,.221)],c)
    loft([(.318,1.861,-1.95,.822,.291),(.372,1.982,-1.999,.939,.269),(.48,1.993,-2,.944,.274),(.514,1.928,-1.975,.888,.292)],iron)
    loft([(.913,1.19,-1.782,.873,.226),(1.071,1.07,-1.723,.866,.24),(1.481,.633,-1.51,.765,.233),(1.571,.526,-1.438,.727,.246)],"385569",6)
    loft([(1.494,.647,-1.531,.777,.212),(1.582,.614,-1.464,.788,.223),(1.658,.417,-1.382,.693,.281)],c)
    if van:
        loft([(.91,-.017,-1.943,.89,.16),(1.863,-.035,-1.89,.878,.16),(2.028,-.091,-1.816,.8,.234)],c)
        for s in [-1,1]:
            B(s*.888,1.471,-.996,.072,.63,1.387,"2c8979")
            B(s*.932,1.472,-.996,.042,.106,.977,cream)
    for s in [-1,1]:
        tube((s*.832,.944,1.086),(s*.736,1.568,.518),.057,c,k=7)
        tube((s*.843,.949,-1.69),(s*.715,1.562,-1.435),.067,c,k=7)
        tube((s*.875,.955,-.308),(s*.765,1.566,-.308),.044,c,k=7)
        for z in [-1.21,1.212]:
            tube((s*.776,.382,z),(s*.969,.382,z),.382,"302f35",k=22)
            tube((s*.959,.382,z),(s*.982,.382,z),.239,"d1d1c8",k=16)
            tube((s*.982,.382,z),(s*1.003,.382,z),.119,iron,k=12)
            for k in range(5):
                theta=tau*k/5
                E(s*1.004,.377+cos(theta)*.156,z+sin(theta)*.156,.011,.036,.034,iron,0,5,3)
        E(s*.591,.708,1.902,.174,.151,.093,"e6d9bb")
        E(s*.591,.731,1.954,.134,.116,.097,"ffedb9",8)
        E(s*.676,.704,-1.902,.136,.128,.071,"b62931")
        B(s*.919,.862,-.11,.064,.066,.213,cream)
        E(s*.957,1.061,.751,.146,.094,.113,c)
        B(0,.465,s*1.994,.483,.141,.04,cream)
        B(0,.464,s*2.016,.366,.059,.012,iron)
        B(s*.91,.621,0,.03,.046,1.66,shade(c,.67))
    for j in range(4):B(0,.623+j*.061,1.958-j*.013,.719,.035,.038,iron)
    E(0,.854,1.877,.08,.046,.039,brass)
def home_window(w,d,h,plaster):
    # Baie latérale avec battant pivotant et véritable trou dans le mur.
    xx=-w*.5+.14; z0=d*.745
    for start,end in [(0,z0-.603),(z0+.603,d)]:
        B(xx,h*.5,(start+end)*.5,.28,h,end-start,plaster,7,True)
    B(xx,.426,z0,.28,.854,1.21,plaster,7,True)
    B(xx,2.24+(h-2.24)*.5,z0,.28,h-2.24,1.21,plaster,7,True)
    for s in [-1,1]:
        B(xx,1.55,z0+.645*s,.371,1.54,.103,cream)
        B(xx,1.55+.72*s,z0,.394,.108,1.42,cream)
    with local(xx,1.55,z0,-pi/2):
        act(-.56,0,.152,"volet","fenetre",(0,-.96,-.131))
# Les maisons traversantes partagent les mêmes primitives qu'atelier.py.
exec(compile(open(os.path.join(os.path.dirname(__file__),"interieurs.py")).read(),"interieurs.py","exec"))
