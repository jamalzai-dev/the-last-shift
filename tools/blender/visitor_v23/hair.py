"""Tapered wet clumps with a seam under each strand. Reuse empty areas of the V2.2 tile."""
import math
origLoops=len(m.loops)
origUV=np.array([l.uv[:] for l in m.uv_layers.active.data])
nbase=len(m.vertices)
skin=BVHTree.FromPolygons(rest.tolist(),T[np.all(regionT!='lock',axis=1)].tolist(),all_triangles=True)
rng=np.random.default_rng(214)
C=V((0,-.055,2.008))
# Candidate chart rectangles have an explicit gutter around the UV bounding boxes.
space=np.zeros((2048,2048),bool)
for t in m.loop_triangles:
    u=origUV[list(t.loops)]*2048
    x0,y0=np.floor(u.min(0)).astype(int);x1,y1=np.ceil(u.max(0)).astype(int)
    space[max(0,y0-6):y1+7,max(0,x0-6):x1+7]=True
def findslots(width,height):
    slots=[]
    for y in range(8,2040-height,height+10):
        row=space[y:y+height].any(0)
        x=8
        while x<2040-width:
            if not row[x:x+width].any():
                slots.append((x,y));x+=width+10
            else:x+=1
    return slots
count=52
for wid,ht in [(18,82),(16,64),(14,49),(12,40)]:
    slots=findslots(wid,ht)
    if len(slots)>=count:break
print('HAIR slots',len(slots),wid,ht)
assert len(slots)>=count
bm=bmesh.new();bm.from_mesh(m)
uvkey=bm.loops.layers.uv.active
weights=bm.verts.layers.deform.verify()
headIndex=obj.vertex_groups['head'].index
sids=bm.verts.layers.int.get('source_id')
facegroup=bm.faces.layers.int.get('region')
def uvface(vs,xy):
    f=bm.faces.new(vs);f.smooth=True
    f[facegroup]=-1
    for loop,xy0 in zip(f.loops,xy):
        loop[uvkey].uv=((sx+xy0[0]*wid)/2048,(sy+xy0[1]*ht)/2048)
for j in range(count):
    sx,sy=slots[j]
    a=j*2*pi/count+.03
    start=rng.uniform(.036,.37)
    stop=1.08+.69*(1-cos(a))+.18*sin(2*a)+rng.uniform(-.20,.14)
    stop=min(stop,2.03)
    length=rng.uniform(.84,1.13)
    phase=rng.uniform(0,2*pi)
    for k in range(8):
        t=k/7
        theta=start+(stop-start)*t
        phi=a+.42*exp(-1.8*theta)+.105*sin(2.7*theta+1.3*sin(a))+.012*sin(9*t+phase)
        d=V((.096*sin(theta)*sin(phi),-.133*sin(theta)*cos(phi),.121*cos(theta))).normalized()
        hit=skin.ray_cast(C,d,.205)[0]
        assert hit is not None
        lateral=V((cos(phi),sin(phi),0)).normalized()
        lift=(-.0027 if k==0 else .005+.010*sin(t*pi)*length+.0045*sin(t*8+phase))
        p=hit+d*lift
        if t>.69:p.z-=((t-.69)/.31)**2*.024*length
        width=(.00015+.0046*sin(theta))*min(1,(1.04-t)*2.3)*length
        height=.46*width
        row=[]
        for i in range(3):
            v=bm.verts.new(p+lateral*(width*(i-1))+d*(height*(1 if i==1 else -.6)))
            v[weights][headIndex]=1.
            v[sids]=int(sid.max())+1+j*24+k*3+i
            row.append(v)
        y=.05+.90*t
        if k:
            for i in range(3):
                h=(i+1)%3
                uvface([prev[i],prev[h],row[h],row[i]],[(i/3,last),((i+1)/3,last),((i+1)/3,y),(i/3,y)])
        if k==0:uvface(row,[(0,.05),(.333,0),(.666,.05)])
        if k==7:uvface(row,[(0,.95),(.333,1),(.666,.95)])
        prev=row;last=y
bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
print('INTEGRITY',len(bm.verts),len(bm.faces),'nonmanifold',sum(not v.is_manifold for v in bm.verts),sum(not e.is_contiguous for e in bm.edges),'degenerate',sum(f.calc_area()<1e-11 for f in bm.faces))
bm.to_mesh(m);bm.free();m.update()
m.calc_loop_triangles()
uv=np.array([l.uv[:] for l in m.uv_layers.active.data])
assert np.max(abs(uv[:origLoops]-origUV))<1e-7
uvtri=np.array([t.loops[:] for t in m.loop_triangles])
U=uv[uvtri]
a,b=overlap(U)
ar=abs(np.linalg.det(U[:,1:]-U[:,0:1]))*.5
print('ATLAS',len(uvtri),'coverage',sum(ar),'overlaps',len(a),'degenerate',sum(ar<1e-12),flush=True)
assert not len(a) and min(ar)>1e-12
Tall=np.array([t.vertices[:] for t in m.loop_triangles])
def fullhits():
    pts=snapshot()
    bvh=BVHTree.FromPolygons(pts.tolist(),Tall.tolist(),all_triangles=True)
    def label(i):
        if i>=nbase:return 'clump'
        return regions[i].item() if regions[i]=='lock' else 'body'
    groups=Counter(tuple(sorted((label(Tall[i,0]),label(Tall[j,0])))) for i,j in bvh.overlap(bvh) if i<j and set(Tall[i]).isdisjoint(Tall[j]))
    print('FULL',len(Tall),np.round(pts.min(0),5),np.round(pts.max(0),5),'crown',round(pts[np.r_[regions=='face',np.ones(len(pts)-nbase,bool)],2].max(),5),groups)
fullhits()
move_rig(rig,0,0);fullhits()
move_rig(rig,1,1)
