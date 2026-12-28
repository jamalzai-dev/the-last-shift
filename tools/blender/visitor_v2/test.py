obj=mesh('Visitor V2 | private study')
rigobj=rig([obj])
bm=bmesh.new();bm.from_mesh(obj.data)
print('STAT mesh',len(bm.verts),len(bm.edges),len(bm.faces),'bad fans',len([v for v in bm.verts if not v.is_manifold]),'bad edges',sum(not e.is_manifold for e in bm.edges),'zero faces',sum(f.calc_area()<1e-10 for f in bm.faces))
bm.free()
def test():
    for f,g in [(0,0),(.25,.25),(.5,.5),(.75,.75),(1,1)]:
        move_rig(rigobj,f,g)
        m,vs,tr,hits=inspect(obj)
        for i,j in hits[::max(1,len(hits)//6)]:
            print('at',tuple(round(x,3) for x in vs[tr[i][0]]),m.loop_triangles[i].polygon_index,m.loop_triangles[j].polygon_index)
        co=np.array([v[:] for v in vs])
        print('STAT',f,np.round(co.min(0),4),np.round(co.max(0),4),np.min(co[co[:,0]<0,2]))
    move_rig(rigobj,0,0)
test()

if args[0]=='clay':
    studio()
    sc.cycles.samples=5
    shot('face',(0,-.08,1.982),.36,20,510,560)
    shot('body',(0,0,1.07),2.32,0,590,850)
    move_rig(rigobj,1,1)
    shot('posed',(0,0,1.05),2.3,0,650,810)
