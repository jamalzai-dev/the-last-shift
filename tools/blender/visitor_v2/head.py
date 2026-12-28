"""Facial patch construction on the neck contour, with concentric socket and oral loops."""
def oval(hole,kind,profile):
    prev=hole
    border(hole)
    for ring in profile:
        q=[vert(p,'head') for p in ring]
        link(prev,q,kind);prev=q
    cap(prev,centroid(prev)+V((0,.003,0)),'head',kind)
def rectangle(r,j,k,l,h):
    return ([r[j][i] for i in range(l,h)]+[r[i][h] for i in range(j,k)]
           +[r[k][i] for i in range(h,l,-1)]+[r[i][l] for i in range(k,j,-1)])
def join(a,b,kind):
    i=j=0
    while i<len(a) or j<len(b):
        da=(i+1)*len(b);db=(j+1)*len(a)
        ids=[a[i%len(a)]]
        if da<=db:i+=1;ids.append(a[i%len(a)])
        if db<=da:ids.append(b[(j+1)%len(b)])
        ids.append(b[j%len(b)])
        if db<=da:j+=1
        face(ids,kind)
def head(r):
    border(r); rings=[]
    # Cross sections of the jaw, malar ridge, orbital rim and asymmetric cranium.
    levels=[(1.846,.066,-.153,.062),(1.855,.064,-.18,.065),(1.863,.066,-.189,.068),
    (1.871,.069,-.19,.071),(1.884,.072,-.188,.073),(1.898,.074,-.189,.075),
    (1.911,.075,-.188,.077),(1.924,.077,-.186,.079),(1.932,.078,-.182,.079),
    (1.939,.079,-.181,.08),(1.948,.082,-.18,.081),(1.957,.085,-.181,.082),
    (1.965,.087,-.182,.082),(1.973,.089,-.183,.082),(1.984,.089,-.185,.081),
    (1.993,.09,-.187,.08),(2.002,.091,-.189,.079),(2.011,.092,-.192,.078),
    (2.02,.092,-.193,.076),(2.032,.093,-.191,.074),(2.045,.094,-.187,.071),
    (2.059,.094,-.18,.067),(2.073,.092,-.171,.062),(2.087,.087,-.16,.053),
    (2.099,.078,-.149,.04),(2.11,.066,-.133,.025),(2.118,.047,-.114,.008),
    (2.124,.029,-.093,-.015),(2.126,.013,-.071,-.037)]
    for j,(z,w,front,back) in enumerate(levels):
        q=[]
        for i in range(48):
            k=i if i<=24 else i-48
            t=k*pi/32 if abs(k)<=16 else (1 if k>0 else -1)*(pi/2+(abs(k)-16)*pi/16)
            x=w*sin(t)
            y=(front+back)/2-cos(t)*(back-front)/2
            zz=z+(.002*sin(2*t)+.001*cos(3*t))*sin(j*pi/28)
            if abs(k)<16:
                def bump(cx,cz,dx,dz):return exp(-((abs(x)-cx)/dx)**2-((z-cz)/dz)**2)
                y-=.032*bump(0,1.947,.013,.024)+.016*bump(0,1.944,.017,.011)
                y-=.013*bump(.016,1.94,.009,.008)+.012*bump(.004,1.978,.011,.031)
                y+=.008*bump(.01,1.935,.005,.006)
                y-=.012*bump(.051,1.959,.023,.018)+.012*bump(.039,2.017,.028,.01)
                y+=.012*bump(.051,1.922,.019,.027)
                y-=.009*bump(.038,1.896,.014,.034)
                x+=.0025*bump(0,1.94,.029,.03)
            x*=1-.095*exp(-((z-1.875)/.047)**2)
            q.append(vert((x,y,zz),'head'))
        if j==0:join(r,q,'neck')
        else:
            skip=[]
            for a,b,l,h in [(3,7,-7,7),(12,17,1,10),(12,17,-10,-1)]:
                if a<j<=b:skip.extend(i%48 for i in range(l+1,h+1))
            link(r,q,'face',skip)
            for i in (15,33):seam(r[i],q[i])
        r=q;rings.append(r)
    cap(r,(0,-.052,2.127),'head','hair')
    border(rings[-1]);border(rings[23]);border(rings[0]);seam(rings[0][0],rows[-1][0])
    for s in (-1,1):
        eye=rectangle(rings,12,17,*((1,10) if s>0 else (-10,-1)))
        cx=.038*s;cz=1.988+.0018*s
        profile=[]
        for rad,depth in [(1.0,.0),(.88,.007),(.75,.014),(.64,.021),(.51,.023),(.39,.018),(.24,.016)]:
            ring=[]
            for ix,id in enumerate(eye):
                a=2*pi*(ix-4.5)/len(eye)-pi/2
                x=cx+.025*rad*cos(a);z=cz+.0155*rad*sin(a)+.002*s*cos(a)
                y=-.187+.023*(x/.067)**2+depth
                ring.append(V((x,y,z)))
            profile.append(ring)
        oval(eye,'socket',profile)
    mouth=rectangle(rings,3,7,-7,7)
    profile=[]
    for rad,dep in [(1.0,-.006),(.94,-.009),(.85,-.006),(.805,.004),(.76,.007),(.68,.009),(.57,.01),(.49,.015),(.42,.031),(.29,.05)]:
        ring=[]
        for i,id in enumerate(mouth):
            a=2*pi*(i-7)/len(mouth)-pi/2
            x=.035*rad*cos(a);z=1.898+.021*rad*sin(a)+.002*cos(a)
            y=-.189+.009*cos(a)**2+dep
            if .49<rad<.805 and abs(sin(a))>.42:
                y+=.0018*(i%2)
                z+=.001*sin(i*7.4)
            ring.append(V((x,y,z)))
        profile.append(ring)
    oval(mouth,'mouth',profile)
    # Ear relief from the temple, helix and concha integrated into the side wall.
    for j,q in enumerate(rings):
        for i,id in enumerate(q):
            p=P[id]
            if abs(p.x)>.06 and p.y>-.109:
                d=((p.y+.055)/.025)**2+((p.z-1.966)/.045)**2
                p.x+=(1 if p.x>0 else -1)*(.035*exp(-d)-.019*exp(-5*d))
    return rings
def locks(rings):
    rng=np.random.default_rng(133)
    # Follow the surface of the forehead. Tapered triangular locks share the dark scalp shading.
    def surface(x,z):
        front=[P[v] for v in rings[0]]
        def at(q):
            vals=sorted([(P[v].x,P[v].y) for v in q if P[v].y<-.055])
            return np.interp(x,*zip(*vals)) if vals else -.06
        return np.interp(z,[P[q[0]].z for q in rings],[at(q) for q in rings])
    for j in range(20):
        side=1 if j%2 else -1
        x0=(j-9.5)*.0064;x1=(j-9)*.0077
        side=1 if j>=10 else -1
        z0=2.095-.026*abs(x0/.064)**2;z1=rng.uniform(2.001,2.061)
        yoff=rng.uniform(.006,.009); width=rng.uniform(.0011,.0022)
        prev=None
        for k in range(7):
            t=k/6;z=z0*(1-t)+z1*t
            x=x0*(1-t)+x1*t+.0035*sin(t*pi*1.3)
            y=surface(x,z)-yoff-.005*sin(t*pi) if k else surface(x,z)+.003
            c=V((x,y,z));d=width*(1.04-t)
            q=[vert(c+V((d*cos(a),d*.45*sin(a),0)),'head') for a in [0,2*pi/3,4*pi/3]]
            if prev:
                link(prev,q,'lock');seam(prev[0],q[0])
            else:face(q,'lock');border(q)
            prev=q
        face(q,'lock');border(q)
rings=head(rows[-1])
locks(rings)
