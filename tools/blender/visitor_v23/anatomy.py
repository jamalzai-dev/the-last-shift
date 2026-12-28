"""Edit existing ordered rings. Leave face corners and UV correspondence intact."""
def bump(a,b):return exp(-a*a-b*b)
for v,j in zip(m.vertices,sid):
    p=v.co;x,y,z=p;u=abs(x);s=1 if x>=0 else -1
    if head0<=j<=faceEnd:
        # Retract the old ear bulge, cut a much smaller antihelix into the existing topology.
        if u>.060 and y>-.109 and j<faceEnd:
            d=((y+.055)/.025)**2+((z-1.966)/.045)**2
            p.x-=s*(.035*exp(-d)-.019*exp(-5*d))
            p.x+=s*(.010*bump((y+.055)/.022,(z-1.968)/.029)-.004*bump((y+.058)/.011,(z-1.967)/.016))
        if y<-.106 and z<2.038:
            malar=bump((u-.058)/.019,(z-1.958)/.016)
            hollow=bump((u-.057)/.017,(z-1.92)/.024)
            p.y+=.006*hollow-.006*malar-.005*bump((u-.036)/.026,(z-2.012)/.009)
            p.x+=s*(.003*malar-.007*hollow)
            p.y+=.004*bump((u-.042)/.009,(z-1.905)/.028)
            p.y-=.006*bump(x/.026,(z-1.862)/.011)
            p.x-=.003*bump(x/.039,(z-1.868)/.018)
            p.y+=.004*bump(x/.014,(z-1.944)/.012)
            p.y+=.004*bump((u-.014)/.005,(z-1.94)/.005)
        if z>2.055:
            p.z+=.002*sin(64*x+18*y)*sat((z-2.055)/.032)
    elif faceEnd<j<=faceEnd+394:
        # Narrow the eye aperture. Move the corneal bulge back behind the lid lip.
        i=(j-faceEnd-1)%197;row=i//28
        cx=.038*s;cz=1.988+.0018*s
        t=(x-cx)/.025
        p.z=cz+(z-cz)*(.76+.11*abs(t))+.0015*sin(3.7*t+1.1*s)+.0008*s
        p.y+=[-.0018,-.002,-.0035,.001,.003,.009,.010,.010][row]
        if z>cz:p.y-=.003*exp(-((row-2)/1.2)**2)
    elif faceEnd+394<j<=faceEnd+755:
        i=j-faceEnd-395;row=i//36;theta=2*pi*((i%36)-7)/36-pi/2
        # Less circular lip line. Offset lower mandible and tuck the corners.
        eta=z-1.898-.002*x/.035
        span=abs(x/.035)
        p.x=x*(1.08-.085*span**2)-.0025*sat(-eta/.013)
        p.z=1.898+eta*(.77+.20*span)+.003*x/.035-.0021*span**2
        if eta>0:p.z+=.0016*exp(-((u-.010)/.006)**2)-.001*exp(-(x/.006)**2)
        p.y+=.003*span**2+.002*x/.035
        if row<3:p.y+=.002-.0014*sin(theta*3+.45)
        if row in (4,5,6) and abs(sin(theta))>.5:
            p.z+=.00075*sin(5.32*i)
    elif j>faceEnd+755:
        # Vary the fall of the existing fringe and sweep away from the left temple.
        lane=(j-faceEnd-756)//21;f=((j-faceEnd-756)%21//3)/6
        p.x+=(.012*sin(f*pi*.9)-.006*f)*(.92+.05*cos(lane))
        p.z-=.001*f*(.3+sin(lane*1.38))
    if j<704:
        row,col=divmod(j,32);k=min(col,32-col)
        if 1<=k<=4 and 13<=row<=19:
            p.y-=.026*bump((k-2.5)/1.14,(row-16)/1.64)
            p.z+=.013*bump((k-3)/1.15,(row-17)/1.4)
        if 2<=k<=7 and row<4:
            p.x+=s*.009*(1-row/4)
            p.z+=.006*sin(2.91*col)*exp(-row)
        if k<2 and 5<row<15:p.y+=.005*cos(row*pi)
    if regions[v.index]=='legs':
        # Raised denim rim around exposed knees. Follow the shape of the calf.
        delta=sqrt(((u-.19)/.056)**2+((z-.58)/.101)**2)
        if y<-.044 and .43<z<.72:
            p.y+=.010*exp(-delta*delta)-.010*exp(-((delta-1)/.19)**2)
            p.z+=.006*sin(125*x)*exp(-((delta-1)/.29)**2)
    for start in (left0,right0):
        row,k=divmod(j-start,24)
        if row<0 or row>9:continue
        # Diagonal compression folds and irregular rolled cut edge.
        t=k*pi/12
        fold=.0047*sin(2.18*row+2*t)*sat(row/3)*sat((9-row)/2)
        p.x-=s*cos(t)*fold
        p.y-=sin(t)*fold
        if row==9:
            p.z-=.005*max(0,sin(t*5+.7*s))**3
        if row==7:p.z+=.003*sin(t*3+1.4*s)
m.update()
