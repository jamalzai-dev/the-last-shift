"""Author and validate the UV layer. Bake entirely from local data."""
import itertools
m=obj.data
select(obj)
def unwrap():
    bpy.ops.object.mode_set(mode='EDIT');bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.unwrap(method='ANGLE_BASED',margin=.003)
    bpy.ops.uv.select_all(action='SELECT')
    bpy.ops.uv.average_islands_scale()
    bpy.ops.object.mode_set(mode='OBJECT')
def arrays():
    m.calc_loop_triangles()
    idx=np.array([t.loops[:] for t in m.loop_triangles])
    uv=np.array([l.uv[:] for l in m.uv_layers.active.data])
    xyz=np.array([v.co[:] for v in m.vertices])
    tri=np.array([t.vertices[:] for t in m.loop_triangles])
    regions=np.array([kinds[m.attributes['region'].data[t.polygon_index].value] for t in m.loop_triangles])
    return idx,uv,xyz,tri,regions
def overlap(U):
    lo,hi=np.floor(U.min(1)*100).astype(int),np.floor(U.max(1)*100).astype(int)
    grid={}
    for i,((a,b),(c,e)) in enumerate(zip(lo,hi)):
        for x in range(a,c+1):
            for y in range(b,e+1):grid.setdefault((x,y),[]).append(i)
    pairs=np.array(list(set(pair for row in grid.values() for pair in itertools.combinations(row,2))))
    a,b=pairs.T
    good=(np.minimum(U.max(1)[a],U.max(1)[b])>np.maximum(U.min(1)[a],U.min(1)[b])).all(axis=1)
    a,b=a[good],b[good]
    def test(i,j):
        A=U[i];B=U[j]
        axes=(A-np.roll(A,1,axis=1))[:,:,::-1]*[1,-1]
        L=axes@A.transpose(0,2,1);M=axes@B.transpose(0,2,1)
        return (np.minimum(L.max(2),M.max(2))-np.maximum(L.min(2),M.min(2))>1e-13).all(1)
    hit=test(a,b)&test(b,a)
    return a[hit],b[hit]
def report():
    idx,uv,xyz,tri,regions=arrays()
    U=uv[idx];T=xyz[tri]
    A=T[:,1:]-T[:,0:1];B=U[:,1:]-U[:,0:1]
    area=np.abs(np.linalg.det(B))*.5
    w=np.linalg.norm(A[:,0],axis=1)
    M=np.zeros((len(A),2,2));M[:,0,0]=w;M[:,1,0]=(A[:,0]*A[:,1]).sum(1)/w;M[:,1,1]=np.linalg.norm(np.cross(A[:,0],A[:,1]),axis=1)/w
    sv=np.linalg.svd(np.linalg.inv(M)@B,compute_uv=False)
    a,b=overlap(U)
    from collections import Counter
    print('STAT UV coverage',area.sum(),'degenerate',sum(area<1e-12),'stretch',np.percentile(sv[:,0]/np.maximum(sv[:,1],1e-15),[50,95,99,100]),'pairs',len(a),Counter(regions[a]),flush=True)
    if len(a):print('STAT overlap locations',np.round(T[a[::1+len(a)//6]].mean(1),3).tolist()[:7])
    return np.unique(np.r_[a,b,np.where(area<1e-12)[0]])
unwrap()
bad=report()
for p,d in zip(m.polygons,m.attributes['region'].data):
    kind=kinds[d.value]
    mult={'face':1.85,'socket':1.85,'mouth':1.85,'hand':1.12,'finger':1.12,'lock':1.3}.get(kind,1)
    for i in p.loop_indices:m.uv_layers.active.data[i].uv*=mult
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.uv.select_all(action='SELECT')
bpy.ops.uv.pack_islands(rotate=True,margin=.0036,margin_method='ADD',shape_method='AABB')
bpy.ops.object.mode_set(mode='OBJECT')
bad=report()

assert not len(bad)
if args[0] in ('paint','final'):run('bake')
