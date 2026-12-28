"""Continuation of build.py. Dimensions and landmarks in Blender metres."""
def cap(r,p,wt,kind):
    c=vert(p,wt)
    for i in range(len(r)):face([r[i-1],r[i],c],kind)
def centroid(ids):return sum((P[i] for i in ids),V())/len(ids)
def finger(s,j,port,axis,length,radius):
    l=str(s); p=centroid(port)
    k='digit%d.'%j+l
    mid=p+axis*length*.52
    bones[k]=(p,mid,'palm'+l)
    bones['tip'+k]=(mid,p+axis*length,k)
    border(port)
    # Fit successive elliptical contours to the shared interdigital web.
    d=V((s,0,.36));d=(d-axis*d.dot(axis)).normalized()
    b=axis.cross(d).normalized()
    angles=[atan2((P[i]-p).dot(b),(P[i]-p).dot(d)) for i in port]
    sign=1 if sin(angles[1]-angles[0])>0 else -1
    start=atan2(sum(sin(a-sign*2*pi*i/len(port)) for i,a in enumerate(angles)),sum(cos(a-sign*2*pi*i/len(port)) for i,a in enumerate(angles)))
    prev=port
    for t,r in [(.105,1),(.225,.9),(.396,.84),(.47,.92),(.535,.92),(.608,.79),(.716,.72),(.78,.75),(.91,.65),(.975,.49)]:
        wt=blend(blend('palm'+l,k,t/.23),'tip'+k,(t-.39)/.24)
        path=p+axis*(t*length+(.018*(1-t) if j==4 else 0))-d*length*(.22*max(t-.38,0)**2)
        ring=[]
        for i,a in enumerate(angles):
            ideal=start+sign*2*pi*i/len(port)
            a=ideal+atan2(sin(a-ideal),cos(a-ideal))*(1-sat(t/.30))
            ring.append(vert(path+(d*cos(a)*1.04+b*sin(a)*.91)*r*radius,wt))
        link(prev,ring,'finger')
        for n in (0,len(port)//2):seam(prev[n],ring[n])
        prev=ring
    cap(prev,path+axis*.004,wt,'finger')
def hand(s,r):
    l=str(s);a,e,w,h=arm(s)
    start=len(P)
    border(r);wt='palm'+l
    n=V((.93*s,0,.37));u=V((0,1,0));axis=(h-w).normalized()
    # Front and back rows run between index and little finger.
    grid=[(-1,0),(-1,-.25),(-1,-.5),(-1,-.75),(-1,-1),(-.5,-1),(0,-1),(.5,-1),(1,-1),(1,-.75),(1,-.5),(1,-.25),(1,0),(1,.25),(1,.5),(1,.75),(1,1),(.5,1),(0,1),(-.5,1),(-1,1),(-1,.75),(-1,.5),(-1,.25)]
    rows=[r]
    for j,(t,th,wide) in enumerate([(.017,.031,.038),(.038,.031,.047),(.061,.031,.055),(.084,.028,.059),(.105,.024,.061),(.119,.021,.062),(.135,.018,.062)]):
        b=[]
        for i,(x,y) in enumerate(grid):
            blendfac=sat((t-.014)/.113)
            X=-cos(i*pi/12)*(1-blendfac)+x*blendfac
            Y=-sin(i*pi/12)*(1-blendfac)+y*blendfac
            b.append(vert(w+axis*(t-.012*Y**2)+n*(X*th-.011*Y*Y)+u*Y*wide,blend('lo'+l,wt,(t+.029)/.07)))
        link(r,b,'hand',[5,6,7,8] if 1<=j<4 else ())
        seam(b[12],r[12]);seam(b[0],r[0])
        rows.append(b);r=b
    thumb=rows[1][4:9]+[rows[j][8] for j in (2,3)]+rows[4][4:9][::-1]+[rows[j][4] for j in (3,2)]
    finger(s,4,thumb,V((-.24*s,-.95,-.41)).normalized(),.118,.018)
    lines=[]
    for j in range(5):
        i=4-2*j
        if j==0:line=r[4:9]
        elif j==4:line=r[16:21][::-1]
        else:
            line=[r[i]]+[vert(P[r[i]].lerp(P[r[12-i]],q/4)-axis*.006,wt) for q in (1,2,3)]+[r[12-i]]
        lines.append(line)
    for j in range(4):
        port=lines[j]+[r[9+2*j]]+lines[j+1][::-1]+[r[3-2*j]]
        finger(s,j,port,V((s*(.29-.034*j),-.24+.16*j,-1)).normalized(),[.139,.159,.146,.114][j],[.0145,.0148,.014,.0125][j])
    for i in range(start,len(P)):
        turn=Quaternion(axis,radians(48*s*sat((w.z-P[i].z)/.13)))
        P[i]=w+turn@(P[i]-w)
def pants(r):
    border(r)
    for z,rx,ry in [(1.061,.209,.149),(1.036,.216,.152),(.988,.222,.154),(.954,.218,.155),(.925,.214,.152)]:
        q=[vert((rx*sin(i*pi/16),-ry*cos(i*pi/16)+.006,z+min(.042,(1.08-z)*.34)*abs(sin(i*pi/16))), 'hips') for i in range(32)]
        link(r,q,'denim')
        for i in [8,24]:seam(q[i],r[i])
        r=q
    bridge=[vert((0,y,.91+.012*(y/.1)**2),'hips') for y in [.086,.006,-.074]]
    for s in [1,-1]:
        l=str(s)
        prev=[r[s*i] for i in range(17)]+bridge
        border(prev)
        bones['leg'+l]=((s*.116,0,1.01),(s*.186,-.027,.575),'hips')
        bones['shin'+l]=((s*.186,-.027,.575),(s*.27,0,.11),'leg'+l)
        bones['sole'+l]=((s*.27,0,.11),(s*.29,-.17,.04),'shin'+l)
        for j,(z,rx,ry,y) in enumerate([(.892,.102,.123,.005),(.85,.103,.12,0),(.79,.103,.125,-.006),(.757,.098,.119,-.012),(.725,.093,.114,-.018),(.695,.093,.108,-.019),(.666,.089,.104,-.021),(.639,.087,.098,-.024),(.605,.081,.093,-.028),(.581,.08,.09,-.029),(.556,.08,.09,-.027),(.528,.082,.084,-.019),(.495,.081,.082,-.01),(.46,.086,.085,.006),(.417,.083,.088,.012),(.37,.077,.08,.016),(.312,.069,.074,.018),(.25,.063,.069,.014),(.223,.065,.064,.013),(.206,.061,.062,.008),(.19,.066,.066,.008),(.168,.067,.063,.006),(.156,.064,.062,.003),(.15,.049,.051,.003),(.127,.05,.056,.004),(.109,.053,.069,0),(.087,.059,.095,-.02),(.058,.068,.131,-.053),(.041,.071,.149,-.071),(.028,.071,.151,-.072),(.013,.069,.148,-.071),(.003,.064,.143,-.069)]):
            limb=blend('leg'+l,'shin'+l,(.675-z)/.185)
            wt=blend(blend('hips',limb,(.978-z)/.29),'sole'+l,(.174-z)/.098)
            q=[]
            for i in range(20):
                angle=(i-3)*pi/10
                x=sin(angle);cy=cos(angle)
                X=.129+.15*(1-z) if z>.114 else .263+.016*cy
                shift=.010*sin(i*2+j*.85)*exp(-((z-.49)/.16)**2) if s<0 else 0
                if z<.105:shift=0
                if z<.065:
                    x=x*(1+.27*cy)
                    cy=cy+max(0,cy)**2*.065*sin(i*4)
                zz=z+shift*.36
                p=V((s*(X+x*rx),y-cy*(ry+shift),zz))
                if j<2:p=P[prev[i]].lerp(p,.53 if j==0 else .81)
                q.append(vert(p,wt))
            if j>=27:
                for index in range(-2,9):
                    a=(index+2)/10
                    p=P[q[index]]
                    p.x=s*(.21+.148*a)
                    p.y=[-.118,-.146,-.157,-.15,-.122][j-27]+.048*a**3
                    p.z+=.002*cos(pi*a)
            slots=[0,1,2,3,4,5,6,7,8,19] if j>=29 and j<=31 else []
            link(prev,q,'denim' if z>.151 else 'foot',slots)
            if j==28:ball=q
            if j in (29,30):
                if j==29:edges=[[ball[i]] for i in range(-2,9,2)]
                for ii,line in enumerate(edges):
                    line.append(q[ii*2-2])
            if j==31:
                for ii,line in enumerate(edges):line.append(q[ii*2-2])
                for ii in range(5):
                    port=edges[ii]+[q[ii*2-1]]+edges[ii+1][::-1]+[ball[ii*2-1]]
                    toe(s,ii,port,wt)
            for i in [8,18]:seam(prev[i],q[i])
            if j in [22,30]:border(q)
            prev=q
        cap(prev,(s*.262,0,0),'sole'+l,'foot')
def toe(s,j,port,wt):
    center=centroid(port);r=port
    border(port)
    length=[.076,.074,.069,.06,.05][j]
    for u,sz in [(.19,1),(.46,.93),(.71,1),(.89,.95),(.98,.67)]:
        q=[]
        for i in range(10):
            angle=(i-1.5)*pi/5
            rx=(.015 if j==0 else .0133)*sz
            rz=(.018-.00165*j)*sz
            p=V((center.x-s*rx*cos(angle),center.y-u*length,.022-rz*sin(angle)))
            p.z-=.0012*j
            q.append(vert(p,wt))
        link(r,q,'toe')
        for i in [1,6]:seam(r[i],q[i])
        r=q
    cap(r,centroid(q)-V((0,.003,0)),wt,'toe')
def pose_extra(k,pos,Q,g,f):
    s=1 if '-' not in k else -1
    if k.startswith('leg'):
        Q=rot('X',-(34 if s>0 else 18)*g)@rot('Y',-s*9*g)
    if k.startswith('shin'):Q=rot('X',(14 if s>0 else 27)*g)@rot('Y',-s*5*g)
    if k.startswith('sole'):
        Q=rot('Z',s*9*g)
        pos.z=.11
    if 'digit' in k:
        j=int(k.split('digit')[1][0])
        angle=([32,47,55,62,19] if 'tip' in k else [24,29,35,40,14])[j]
        Q=Q@rot('Y',s*angle*f)@rot('X',([-3,-2,0,3,0][j])*f)
    return pos,Q
rows=torso()
pants(rows[0])

def run(file):
    exec(compile(Path(__file__).with_name(file+'.py').read_text(encoding='utf-8-sig'),file+'.py','exec'),globals())
run('head')
run('clothes')
run('test')
if args[0]=='sweep':run('sweep')
if args[0] in ('uv','paint','final'):run('atlas')
