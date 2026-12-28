"""Validate a fresh open of visitor_v2_corrected.blend without saving."""
import bpy,bmesh,numpy as np
from mathutils.bvhtree import BVHTree
from collections import Counter
from pathlib import Path
obj,=[o for o in bpy.context.scene.objects if o.type=='MESH']
mod=obj.modifiers[0];rig=mod.object
assert not mod.use_deform_preserve_volume and rig.data.pose_position=='REST'
assert len(rig.data.bones)==39 and not bpy.data.actions
m=obj.data
assert len(m.uv_layers)==1 and len(m.materials)==1
bm=bmesh.new();bm.from_mesh(m)
assert all(v.is_manifold for v in bm.verts)
assert all(e.is_contiguous for e in bm.edges)
assert min(f.calc_area() for f in bm.faces)>1e-12
remaining=set(bm.faces);volumes=[]
while remaining:
    todo=[remaining.pop()];comp=[]
    while todo:
        f=todo.pop();comp.append(f)
        for e in f.edges:
            for g in e.link_faces:
                if g in remaining:remaining.remove(g);todo.append(g)
    volumes.append(sum(f.calc_area()*f.normal.dot(f.calc_center_median())/3 for f in comp))
print('Shells, minimum signed volume',len(volumes),min(volumes))
assert min(volumes)>0
bm.free()
print('Mesh',len(m.vertices),len(m.edges),len(m.polygons),len(m.loop_triangles))
assert max(len(v.groups) for v in m.vertices)<=4
assert max(abs(sum(g.weight for g in v.groups)-1) for v in m.vertices)<.0001
images=[n.image for n in m.materials[0].node_tree.nodes if n.type=='TEX_IMAGE']
assert len(images)==3
for im in images:
    file=Path(bpy.path.abspath(im.filepath))
    print(im.name,im.colorspace_settings.name,tuple(im.size),im.packed_file.size)
    assert im.packed_file and file.read_bytes()==im.packed_file.data
    assert im.colorspace_settings.name==('sRGB' if 'color' in im.name else 'Non-Color')
    assert tuple(im.size)==(2048,2048)
    if '_orm' in im.name:
        buf=np.empty(2048*2048*4,np.float32);im.pixels.foreach_get(buf)
        assert not buf[2::4].any()
for state in ('REST','POSE'):
    rig.data.pose_position=state
    bpy.context.view_layer.update()
    mesh=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    co=np.array([v.co[:] for v in mesh.vertices])
    ts=[t.vertices[:] for t in mesh.loop_triangles]
    b=BVHTree.FromPolygons(co.tolist(),ts,all_triangles=True)
    def label(i):
        j=ts[i][0]
        if j>=7798:return 'clump'
        return 'lock' if j>=7378 else 'body'
    stats=Counter(tuple(sorted([label(i),label(j)])) for i,j in b.overlap(b) if i<j and set(ts[i]).isdisjoint(ts[j]))
    print(state,'bounds',co.min(0),co.max(0),'intersections',stats)
    assert not stats[('body','body')]
    print('Highest palm or digit',max(p[2] for p,v in zip(co,m.vertices) if any('digit' in obj.vertex_groups[g.group].name or 'palm' in obj.vertex_groups[g.group].name for g in v.groups)))
print('Reopened study passed')

# Reselect the original spatial windows on the new rest cage, with the new
# triangulation. The saved production report also holds the fixed-index test.
sid=np.array([d.value for d in m.attributes['source_id'].data])
tri=np.array([t.vertices[:] for t in m.loop_triangles])
rest=np.array([v.co[:] for v in m.vertices])
def patchareas(coords):
    a,b,c=coords[tri].transpose(1,0,2)
    return .5*np.linalg.norm(np.cross(b-a,c-a),axis=1)
xc,yc,zc=rest[tri].mean(axis=1).T
last=sid[tri].max(1)
sleeve=((last>=704)&(last<968))|((last>=2082)&(last<2346))
for window,q in [('shoulder',sleeve&(abs(xc)<.328)&(zc>1.475)),('neck',(zc>1.77)&(zc<1.85)&(abs(xc)<.09))]:
    base=patchareas(rest)[q];posed=patchareas(co)[q]
    print(window,'reselected',len(base),'area',base.sum(),posed.sum(),'ratio',posed.sum()/base.sum(),'local p5/50/95',np.percentile(posed/base,[5,50,95]))
