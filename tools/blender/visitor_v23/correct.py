"""Private V2.3 correction. Run from project root in Blender 5.3.1."""
import bpy,bmesh,sys,ast,hashlib,json,itertools
import numpy as np
from mathutils import Vector as V, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
from pathlib import Path
from collections import Counter
from math import sin,cos,exp,pi,sqrt,atan2,radians
HERE=Path(__file__).resolve().parent
OLD=HERE.parent/'visitor_v2'
SRC=HERE.parents[2]/'asset_sources/visitor_v2'
args=sys.argv[sys.argv.index('--')+1:]
out=Path(args[0]).resolve()
assert not out.is_relative_to(HERE.parents[2])
out.mkdir(exist_ok=True,parents=True)
def run(name):exec(compile((HERE/(name+'.py')).read_text(encoding='utf-8-sig'),name+'.py','exec'),globals())
def reuse(module,names):
    # Load named helpers only. Never run previous builds or change their outputs.
    p=OLD/(module+'.py')
    tree=ast.parse(p.read_text(encoding='utf-8-sig'))
    tree.body=[n for n in tree.body if isinstance(n,ast.FunctionDef) and n.name in names.split()]
    exec(compile(tree,str(p),'exec'),globals())
reuse('build','rot move_rig arm baseline blend sat select')
reuse('detail','pose_extra')
old_extra=pose_extra
reuse('atlas','overlap')
reuse('bake','sample png fill')
raw_path=SRC/'raw/visitor_v2_raw.glb'
original=SRC/'working/visitor_v2_refined.blend'
assert hashlib.sha256(raw_path.read_bytes()).hexdigest()=='1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c'
assert hashlib.sha256(original.read_bytes()).hexdigest()=='d22f608b048d9f62f95c0e5277fe037f55a0d3f2e20ecf404e4a503a793f64c3'
bpy.ops.wm.open_mainfile(filepath=str(original),load_ui=False)
sc=bpy.context.scene
obj=next(o for o in sc.objects if o.type=='MESH')
mod=obj.modifiers[0];rig=mod.object;rig.data.pose_position='POSE'
bones={b.name:(b.head_local.copy(),b.tail_local.copy(),b.parent.name if b.parent else None) for b in rig.data.bones}
gate=False
m=obj.data
# Recover the V2.2 contour indices from its stored provenance attributes.
sid=np.array([a.value for a in m.attributes['source_id'].data])
lookup={j:i for i,j in enumerate(sid)}
basepts=np.array([v.co[:] for v in m.vertices])
T=np.array([t.vertices[:] for t in m.loop_triangles])
head0=max(sid)+1-420-361-394-1-48*29
faceEnd=head0+48*29
left0=704
# The second 24-ring sleeve starts after the first wrist and five digits.
right0=next(i for i in sorted(lookup) if i>1280 and basepts[lookup[i],0]>0)
print('LANDMARKS',head0,basepts[lookup[head0]],right0,basepts[lookup[right0]])
def tag(id):
    if id<704:return 'torso'
    if id<right0:return 'jacket' if id<left0+264 else 'skin' if id<left0+576 else 'hand'
    if id<right0+264:return 'jacket'
    if id<right0+576:return 'skin'
    if id<2*right0-704:return 'hand'
    if id<head0:return 'legs'
    if id<=faceEnd:return 'face'
    if id<=faceEnd+394:return 'socket'
    if id<=faceEnd+394+361:return 'mouth'
    return 'lock'
regions=np.array([tag(i) for i in sid])
regionT=regions[T]
centers=basepts[T].mean(1)
x,y,z=centers.T
# Label by the outgoing ring as in build.sleeve().
sleeve_ids=sid[T].max(1)
sleeve_tag=np.array([tag(i) for i in sleeve_ids])
shoulder=(sleeve_tag=='jacket')&(abs(x)<.328)&(z>1.475)
elbow=(sleeve_tag=='skin')&(z>1.321)&(z<1.43)
throat=(z>1.77)&(z<1.85)&(abs(x)<.09)
chest=(abs(x)<.123)&(z>1.31)&(z<1.65)
def snapshot(o=obj):
    bpy.context.view_layer.update()
    data=o.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    a=np.empty(len(data.vertices)*3,np.float32);data.vertices.foreach_get('co',a)
    return a.reshape(-1,3).astype(float)
def areas(p):
    a,b,c=p[T].transpose(1,0,2)
    return np.linalg.norm(np.cross(b-a,c-a),axis=1)*.5
def contacts(p):
    tree=BVHTree.FromPolygons(p.tolist(),T.tolist(),all_triangles=True)
    hits=[(a,b) for a,b in tree.overlap(tree) if a<b and set(T[a]).isdisjoint(T[b])]
    roots=[(a,b) for a,b in hits if 'lock' in regionT[a] or 'lock' in regionT[b]]
    return [(a,b) for a,b in hits if (a,b) not in roots],len(roots)
def sweep(name,rest,steps):
    ref=areas(rest)
    for step in steps:
        f=step/20
        move_rig(rig,f,f)
        p=snapshot();A=areas(p)
        ratios=[round(A[w].sum()/ref[w].sum(),4) for w in (shoulder,elbow,throat,chest)]
        hits,roots=contacts(p)
        sample=[(sid[T[i,0]],sid[T[j,0]]) for i,j in hits[::max(1,len(hits)//3)]]
        print('POSE',name,step,*ratios,len(hits),roots,round(np.ptp(p[:,0]),5),round(p[regions=='face',2].max(),5),round(p[regions=='hand',2].max(),5),round(p[:,2].max(),5),str(sample).replace('np.int32',''),flush=True)
    return p
move_rig(rig,0,0)
before=m.copy()
before.materials[0]=m.materials[0].copy()
if 'compare' in args:
    oldDQ=sweep('V22-DQ',basepts,[20])
    mod.use_deform_preserve_volume=False
    oldLin=sweep('V22-linear',basepts,[20])
mod.use_deform_preserve_volume=False
mod.name='Study | linear blend'
def pose_extra(k,pos,Q,g,f):
    pos,Q=old_extra(k,pos,Q,g,f)
    s=-1 if '-' in k else 1
    if k.startswith('up'):
        pos+=V((s*(dx-.082),dy-.016,dz-.055))*f
    if k=='head':pos+=V((0,.061-nx,nz-.019))*g
    return pos,Q
def sculpt():
    # Reshape the attached sleeve cross-sections, preserving the armpit socket.
    for start,s in [(left0,-1),(right0,1)]:
        a,e,w,h=arm(s);axis=(e-a).normalized()
        for j in range(24):
            ids=[lookup[k] for k in range(start+j*24,start+j*24+24)]
            center=V(basepts[ids].mean(0))
            for i,ix in enumerate(ids):
                v=m.vertices[ix];p=v.co
                t=i*pi/12
                if j<11:
                    taper=[.91,.82,.755,.722,.745,.78,.8,.805,.8,.84,.91][j]
                    d=p-center
                    p[:]=center+d*taper
                    p.x-=s*.015*sin(pi*(j+1)/11)
                    p.z-=.009*max(0,-cos(t))*sin(pi*(j+1)/11)
                    p.y+=.005*sin(2*t+.78*j)*sin(pi*(j+1)/11)
                    if j<5:
                        # Limit the rotating upper-arm influence near the chest.
                        weights={obj.vertex_groups[g.group].name:g.weight for g in v.groups}
                        u='up'+str(s);c='cl'+str(s)
                        shift=weights.get(u,0)*.10*(1-j/5)
                        if shift:
                            obj.vertex_groups[u].add([ix],weights[u]-shift,'REPLACE')
                            obj.vertex_groups[c].add([ix],weights.get(c,0)+shift,'REPLACE')
                elif j<21:
                    p[:]=center+(p-center)*(.92+.07*sat((j-17)/4))
    for id in range(704):
        if id not in lookup:continue
        j,i=divmod(id,32);p=m.vertices[lookup[id]].co
        k=min(i,32-i)
        p.x*=1-.073*sat((j-3)/6)*sat((20-j)/4)
        p.y*=1-.093*sat((j-5)/5)*sat((20-j)/5)
        if 5<=k<=11 and j in [10,16]:p.z+=(.022 if j==10 else -.012)*sin((k-5)*pi/6)
        if j in range(19,22):
            p.x*=.91;p.y*=.93
            if k>8 and j>=20:
                v=lookup[id];q=.55 if j==20 else 1.
                for g in list(m.vertices[v].groups):
                    obj.vertex_groups[g.group].remove([v])
                if q<1:obj.vertex_groups['neck'].add([v],1-q,'REPLACE')
                obj.vertex_groups['head'].add([v],q,'REPLACE')
    m.update()
dx,dy,dz,nx,nz=.026,0,.042,.019,.018
sculpt()
if 'art' in args:run('anatomy')
rest=np.array([v.co[:] for v in m.vertices])
steps=range(21) if 'sweep' in args else (0,5,10,15,18,20)
if 'range' in args:
    for dx,dy,dz,nx,nz in [(.046,.018,.046,.035,.017),(.032,.008,.047,.026,.016),(.034,.003,.042,.018,.021),(.026,0,.042,.019,.018),(.032,.014,.032,.024,.016),(.042,.012,.034,.018,.018),(.035,.019,.05,.016,.021)]:
        print('SET',dx,dy,dz,nx,nz)
        sweep('sample',rest,[17,20])
if 'both' in args:
    mod.use_deform_preserve_volume=True
    sweep('V23-DQ',rest,steps)
    mod.use_deform_preserve_volume=False
sig=sweep('V23-linear',rest,steps)
if 'hair' in args:run('hair')
if 'proof' in args:run('lights')
if 'paint' in args:
    # Keep the rasterizer's temporary arrays out of pose and camera settings.
    exec(compile((HERE/'surface.py').read_text(encoding='utf-8-sig'),'surface.py','exec'),globals().copy())
if 'render' in args:run('review')
