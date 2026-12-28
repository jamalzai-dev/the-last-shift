"""Additional discrete checks between stills. Test both skinning methods in memory."""
def snapshot():
    m=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    pos=np.array([v.co[:] for v in m.vertices])
    triangles=np.array([t.vertices[:] for t in m.loop_triangles])
    labels=np.array([kinds[m.attributes['region'].data[t.polygon_index].value] for t in m.loop_triangles])
    return pos,triangles,labels
from collections import Counter
rest,T,labels=snapshot()
centers=rest[T].mean(1)
x,y,z=centers.T
a=np.abs(x)
windows={'shoulder':(labels=='jacket')&(a<.328)&(z>1.475),
         'elbow':(labels=='skin')&(z>1.321)&(z<1.43),
         'throat':(z>1.77)&(z<1.85)&(a<.09),
         'chest':(a<.123)&(z>1.31)&(z<1.65),
         'fingers':labels=='finger'}
def area(pos):
    t=pos[T]
    return np.linalg.norm(np.cross(t[:,1]-t[:,0],t[:,2]-t[:,0]),axis=1)*.5
base=area(rest)
for mode in (True,False):
    obj.modifiers[0].use_deform_preserve_volume=mode
    for i in range(21):
        f=i/20
        move_rig(rigobj,f,f)
        co,_,_=snapshot()
        b=BVHTree.FromPolygons(co.tolist(),T.tolist(),all_triangles=True)
        hits=Counter(tuple(sorted([str(labels[j]),str(labels[k])])) for j,k in b.overlap(b)
                     if j<k and set(T[j]).isdisjoint(T[k]))
        strands=hits.pop(('face','lock'),0)
        ar=area(co)
        print('SWEEP',mode,i,strands,sum(hits.values()),dict(hits),
              'area',*(round(ar[v].sum()/base[v].sum(),3) for v in windows.values()),
              'span',round(np.ptp(co[:,0]),4),flush=True)
