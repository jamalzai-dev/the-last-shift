"""Relief and fraying at the silhouette, in the same skin as the body."""
for j,row in enumerate(rows):
    for i,id in enumerate(row):
        p=P[id];k=min(i,32-i)
        if 2<=k<=6 and j<=18:
            if k==2:p.x*=.84
            # Raised facing and collar roll.
            p.y-=(.024 if k==2 else .012 if k==3 else .004)
            p.y-=.024*exp(-((j-16)/1.6)**2-((k-3)/1.8)**2)
            p.z+=.018*exp(-((j-17)/1.4)**2-((k-3)/1.2)**2)
            if j<5:p.x*=1+.062*(5-j)/5
        if j in range(3,16) and k<2:
            p.y+=.027+.009*cos(j*pi)+.007*(1-k)
        if j<8 and k>5:p.x*=1+.012*sin(j*2+.9*i)
for i,(v,w) in enumerate(zip(P,W)):
    x,y,z=v;s=1 if x>0 else -1
    if any(k.startswith(('up','lo')) for k in w) and abs(x)>.273 and 1.41<z<1.59:
        dist=(v-arm(s)[0]).length
        crinkle=sin(dist*145+atan2(y,z-1.5)*2.6)
        if dist<.276:
            v.y*=1+.064*crinkle
            v.x+=s*.003*crinkle
            if .243<dist<.265:
                v.z-=.012*(.56+.44*sin(i*3.72))
    if .174<z<.87 and abs(x)<.37:
        v.y+=.003*sin(z*78+x*23)*sin(z*32-y*17)
        if s>0 and z<.59:
            v.x-=.012*sat((.59-z)/.08)*sat((z-.174)/.09)*((x-.129-.15*(1-z))/.079)
            v.y*=1-.14*sat((.59-z)/.085)*sat((z-.174)/.09)
    if 2.055<z<2.124 and 'head' in w and i<rings[-1][-1]:
        v.z+=.0028*sin(i*2.16)
        v.x*=1+.028*sin(i*4.4)
# Retain a clean shirt opening down to the belt, with worn, slightly uneven facings.
for j in range(1,17):
    for s in (-1,1):
        p=P[rows[j][2*s]]
        p.y-=.005*sin(1.7*j+s)
        p.x+=s*.004*sin(2.3*j)

# Narrow the torn-side shin and break up the sleeve edge and the lower side seams.
for i,(p,w) in enumerate(zip(P,W)):
    x,y,z=p
    if .145<z<.59 and x>.13:
        a=sat((.59-z)/.115)*sat((z-.145)/.023)
        p.x-=.29*a*(x-.129-.15*(1-z))
        p.y*=1-.29*a
    if x>.18 and .11<z<=.25:
        # Rebuild the bare ankle without the rolled cuff of the covered side.
        c=.129+.15*(1-z)
        dx=x-c;dy=y-.006
        angle=atan2(dy,dx)
        target=.048+.014*sat((z-.163)/.094)+.004*exp(-((z-.125)/.025)**2)
        a=sat((z-.11)/.03)*sat((.25-z)/.04)
        p.x=x*(1-a)+a*(c+target*cos(angle))
        p.y=y*(1-a)+a*(.006+target*sin(angle))
    if abs(x)>.26 and z>1.407 and any(k.startswith(('up','lo')) for k in w):
        s=1 if x>0 else -1
        center,elbow,_,_=arm(s)
        delta=p-center;u=(elbow-center).normalized()
        dist=delta.dot(u)
        if .12<dist<.305:
            p-=(delta-u*dist)*.108
            if .218<dist<.25:p+=u*.009*(.5+.5*sin(i*7.5))
for j,row in enumerate(rows[:7]):
    for i,id in enumerate(row):
        k=min(i,32-i)
        if 2<=k<=11:
            p=P[id]
            p.x*=1+.067*(1-j/7)
            p.z-=.015*(1-j/7)*(.4+.55*sin(2.1*i))
