"""Compare actual GLB reimport with rigged Blender source, no saved changes."""
import bpy, json, struct, sys
import numpy as np
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree
from pathlib import Path

path = Path(sys.argv[-1]).resolve()
data = path.read_bytes()
size = struct.unpack_from('<I',data,12)[0]
doc = json.loads(data[20:20+size])
assert len(doc['skins'][0]['joints'])==40 and len(doc['materials'])==len(doc['meshes'])==1
prim, = doc['meshes'][0]['primitives']
assert doc['accessors'][prim['indices']]['count']==17800*3
assert set(prim['attributes'])=={'TANGENT','TEXCOORD_0','POSITION','NORMAL','JOINTS_0','WEIGHTS_0'}
mat = doc['materials'][0]
assert mat['occlusionTexture']['index']==mat['pbrMetallicRoughness']['metallicRoughnessTexture']['index']
for im in doc['images']:
    view = doc['bufferViews'][im['bufferView']]
    start = 28+size+view['byteOffset']
    assert struct.unpack_from('>II',data,start+16)==(2048,2048)
    print(im['name'],view['byteLength'])
lengths = {'Idle':96,'Turn':30,'Walk':48,'HeadSnap':24,'Observation':48,'Twitch':24}
assert {a['name']:round(doc['accessors'][a['samplers'][0]['input']]['max'][0]*24) for a in doc['animations']}==lengths

def points(mesh):
    arr = np.empty(len(mesh.vertices)*3,np.float32)
    mesh.vertices.foreach_get('co',arr)
    return arr.reshape(-1,3)

def pose(f):
    bpy.context.scene.frame_set(f)
    return points(obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data)

obj = bpy.data.objects['Raincoat']
rig = obj.modifiers[0].object
assert not obj.modifiers[0].use_deform_preserve_volume
assert max(len(v.groups) for v in obj.data.vertices)<=4
tri = [t.vertices[:] for t in obj.data.loop_triangles if max(t.vertices)<7378]
tree = KDTree(len(obj.data.vertices))
for v in obj.data.vertices:
    tree.insert(v.co,v.index)
tree.balance()
samples = {}
for k,n in lengths.items():
    rig.animation_data.action = bpy.data.actions[k]
    hits = []
    for f in range(n+1):
        xyz = pose(f)
        samples[k,f] = xyz
        if f%2==0:
            bv = BVHTree.FromPolygons(xyz.tolist(),tri,all_triangles=True)
            count = sum(i<j and set(tri[i]).isdisjoint(tri[j]) for i,j in bv.overlap(bv))
            if count: hits.append((f,count))
    print(k,'body contacts',hits)
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.context.scene.render.fps = 24
bpy.ops.import_scene.gltf(filepath=str(path))
print([(o.name,o.type) for o in bpy.context.scene.objects])
obj, = [o for o in bpy.context.scene.objects if o.type=='MESH' and len(o.data.vertices)>8000]
rig = obj.modifiers[0].object
ad = rig.animation_data
actions = {tr.name:tr.strips[0].action for tr in ad.nla_tracks}
print('Imported',obj.name,rig.name,actions.keys(),len(obj.data.vertices))
assert len(rig.data.bones)==40 and all(p.normal.length>.99 for p in obj.data.polygons)
assert all(len(v.groups)<=4 and abs(sum(g.weight for g in v.groups)-1)<.0001 for v in obj.data.vertices)
ad.use_nla = False
idx = np.array([tree.find(v.co)[1] for v in obj.data.vertices])
def norm(d):
    return np.linalg.norm(d,axis=-1).max()
for k,n in lengths.items():
    ad.action = actions[k]
    ad.action_slot = ad.action.slots[0]
    poses = np.array([pose(f) for f in range(n+1)])
    diff = max(norm(poses[f]-samples[k,f][idx]) for f in range(n+1))
    ref = samples['Observation',0][idx]
    end = ref[:,[1,0,2]]*[-1,1,1] if k=='Turn' else ref
    feet = np.min(poses[:,:,2],axis=1)
    print(k,'max error',diff,'width',np.ptp(poses[:,:,0],axis=1).max(),
          'floor range',feet.min(),feet.max(),'radius',norm(poses-[0,0,1]),'endpoint',norm(poses[-1]-end))
    assert max(diff,norm(poses[0]-ref),norm(poses[-1]-end))<.0001
    if k in ('Turn','Walk'):
        step = 12 if k=='Walk' else 15
        for j in range(n//step):
            sign = (-1)**(j+(k=='Turn'))
            support = (ref[:,2]<.035)&(ref[:,0]*sign>0)
            foot = poses[j*step:(j+1)*step+1,support].copy()
            if k=='Walk':
                foot[:,:,1] -= np.arange(step+1)[:,None]*.52/24
            print('support',j,'drift mm',1000*norm(foot-foot[0]))
print('Reimport verified')
