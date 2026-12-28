"""Run after opening the packaged study in a fresh background Blender process."""
import bpy,bmesh,numpy as np
from mathutils.bvhtree import BVHTree
from collections import Counter
from pathlib import Path
import hashlib
obj=next(o for o in bpy.context.scene.objects if o.type=='MESH')
mod=obj.modifiers[0];arm=mod.object
assert arm.data.pose_position=='REST'
m=obj.data
bm=bmesh.new();bm.from_mesh(m)
assert not any(not v.is_manifold for v in bm.verts)
assert not any(not e.is_contiguous for e in bm.edges)
assert not any(f.calc_area()<1e-10 for f in bm.faces)
print('DATA',len(m.vertices),len(m.edges),len(m.polygons),Counter(len(p.vertices) for p in m.polygons),len(m.loop_triangles))
volumes=[]
remaining=set(bm.faces)
while remaining:
    stk=[remaining.pop()];comp=[]
    while stk:
        f=stk.pop();comp.append(f)
        for edge in f.edges:
            for g in edge.link_faces:
                if g in remaining:remaining.remove(g);stk.append(g)
    volumes.append(sum(t.calc_area()*t.normal.dot(t.calc_center_median())/3 for t in comp))
print('ORIENTATION',len(volumes),'parts',min(volumes),max(volumes))
assert min(volumes)>0
bm.free()
assert len(m.materials)==len(m.uv_layers)==1
images=[n.image for n in m.materials[0].node_tree.nodes if n.type=='TEX_IMAGE']
assert len(images)==3
for img in images:
    file=Path(bpy.path.abspath(img.filepath))
    assert img.packed_file and tuple(img.size)==(2048,2048)
    assert file.read_bytes()==img.packed_file.data
    pix=np.empty(2048*2048*4,np.float32);img.pixels.foreach_get(pix);pix=pix.reshape(-1,4)
    if img.name=='visitor_orm.png':assert np.max(pix[:,2])==0
    print('MAP',img.name,img.colorspace_settings.name,pix.min(0),pix.max(0))
groups=[obj.vertex_groups[max(v.groups,key=lambda g:g.weight).group].name for v in m.vertices]
print('WEIGHTS',len(arm.data.bones),'max',max(len(v.groups) for v in m.vertices),'error',max(abs(sum(g.weight for g in v.groups)-1) for v in m.vertices))
def measure(label):
    bpy.context.view_layer.update()
    me=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    pts=np.array([v.co[:] for v in me.vertices])
    faces=[t.vertices[:] for t in me.loop_triangles]
    tree=BVHTree.FromPolygons(pts.tolist(),faces,all_triangles=True)
    hits=Counter()
    for i,j in tree.overlap(tree):
        if i<j and set(faces[i]).isdisjoint(faces[j]):
            hits[tuple(sorted([groups[faces[k][0]] for k in (i,j)]))]+=1
    print(label,'bounds',pts.min(0),pts.max(0),'width',np.ptp(pts[:,0]),'crown',max(p[2] for p,g in zip(pts,groups) if g=='head'),'hits',hits)
    for s in ['1','-1']:
        digits=[pts[np.array(groups)=='tipdigit%d.'%j+s] for j in range(5)]
        spacing=min(np.linalg.norm(a[:,None]-b[None,:],axis=2).min() for i,a in enumerate(digits) for b in digits[:i])
        hand=np.concatenate(digits)
        base=arm.pose.bones['up'+s].head if label!='rest' else arm.data.bones['up'+s].head_local
        print('HAND',s,'height',hand[:,2].max(),'radius',np.linalg.norm(hand-np.array(base),axis=1).max(),'distal vertex distance',spacing)
measure('rest')
arm.data.pose_position='POSE'
measure('signature')
mod.use_deform_preserve_volume=False
measure('linear comparison')

# Chart count and filtered seam continuity at native resolution and first two mip levels.
from collections import defaultdict
adj=defaultdict(list)
for p in m.polygons:
    loops=list(p.loop_indices)
    for a,b in zip(loops,loops[1:]+loops[:1]):
        i,j=m.loops[a].vertex_index,m.loops[b].vertex_index
        uv=[m.uv_layers.active.data[k].uv[:] for k in (a,b)]
        adj[min(i,j),max(i,j)].append((p.index,uv if i<j else uv[::-1]))
links={p.index:set() for p in m.polygons};pairs=[]
for (i,a),(j,b) in adj.values():
    if a==b:links[i].add(j);links[j].add(i)
    else:pairs.append([a,b])
count=0
while links:
    todo=[next(iter(links))];count+=1
    while todo:todo.extend(links.pop(todo.pop(),[]))
print('CHARTS',count,'seams',len(pairs))
coords=np.mean(np.array(pairs),axis=2)
im=next(img for img in images if 'color' in img.name)
im.pixels.foreach_get(pix.ravel())
buf=pix.reshape(2048,2048,4)[:,:,:3]
# Sample the saved sRGB codes explicitly as non-color, then linearize before filtering.
im.colorspace_settings.name='Non-Color'
im.pixels.foreach_get(pix.ravel())
buf=np.where(buf<=.04045,buf/12.92,((buf+.055)/1.055)**2.4)
for level in range(3):
    uv=coords*len(buf)-.5
    i,j=uv.astype(int).transpose(2,0,1)
    a,b=(uv-uv.astype(int)).transpose(2,0,1)
    colors=sum(buf[(j+dy)%len(buf),(i+dx)%len(buf)]*((a if dx else 1-a)*(b if dy else 1-b))[:,:,None] for dx in (0,1) for dy in (0,1))
    colors=np.where(colors<=.0031308,colors*12.92,1.055*colors**(1/2.4)-.055)
    print('MIP',level,'seam RGB midpoint median/p95',np.percentile(abs(colors[:,0]-colors[:,1]).mean(1)*255,[50,95]))
    buf=buf.reshape(len(buf)//2,2,len(buf)//2,2,3).mean((1,3))
