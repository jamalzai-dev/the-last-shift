"""Bake V2.3's approved asymmetric pose and six compatible local actions.
Run with the corrected checkpoint open, passing a fresh output folder after --.
"""
import bpy
from mathutils import Matrix, Vector
from math import sin, cos, pi, sqrt
from pathlib import Path
import sys, json, struct, hashlib

out = Path(sys.argv[sys.argv.index('--')+1]).resolve()
out.mkdir(parents=True, exist_ok=False)
assert hashlib.sha256(Path(bpy.data.filepath).read_bytes()).hexdigest() == '1cd663f2a14037fbe086e85f57f4123d608c69bf1ed93600c445407bea3ae0cb'
scene = bpy.context.scene
coat, = [o for o in scene.objects if o.type == 'MESH']
rig = coat.modifiers[0].object
assert not coat.modifiers[0].use_deform_preserve_volume and not bpy.data.actions
rig.name, coat.name = 'Visitor', 'Raincoat'
rig.data.name = 'Northline'
rig.data.pose_position = 'POSE'
rig.hide_set(False)
rig.hide_viewport = False
bpy.context.view_layer.objects.active = rig
bpy.context.view_layer.update()
bones = rig.pose.bones
sig = {b.name:b.matrix.copy() for b in bones}
bpy.ops.object.mode_set(mode='EDIT')
edit = rig.data.edit_bones
root = edit.new("root")
root.head, root.tail = (0,0,0), (0,0,.15)
edit['hips'].parent = root
bpy.ops.object.mode_set(mode='OBJECT')
bones = rig.pose.bones
rest = {b.name:b.bone.matrix_local.copy() for b in bones}
sig['root'] = rest['root']
coat.parent = rig
for b in bones:
    b.rotation_mode = 'QUATERNION'
T = Matrix.Translation
def spin(r, axis='Z'):
    return Matrix.Rotation(r, 4, axis)
def pivot(name, r):
    p = sig[name].translation
    return T(p) @ r @ T(-p)
def smooth(t):
    t = min(1,max(0,t))
    return t*t*(3-2*t)

# Two-link solve in station coordinates. Keep the Phase A ankle offset
# between shin tail and sole pivot. The stance foot is world-locked.
def solve(M, body, foot, side, yaw):
    leg, shin, sole = [x+side for x in ('leg','shin','sole')]
    a,b,c = [sig[k].translation for k in (leg,shin,sole)]
    hip, ankle = body @ a, foot @ c
    line = ankle-hip
    u,v = (b-a).length,(c-b).length
    assert line.length < u+v, (side,line.length,u+v)
    axis = line.normalized()
    t = (u*u+line.length_squared-v*v)/(2*line.length)
    pole = yaw @ ((b-a)-(b-a).project(c-a))
    knee = hip + axis*t + (pole-pole.project(line)).normalized()*sqrt(max(0,u*u-t*t))
    for name, p, q, d in [(leg,a,hip,knee-hip),(shin,b,knee,ankle-knee)]:
        ref = b-a if name==leg else c-b
        adjust = (yaw @ ref).rotation_difference(d).to_matrix().to_4x4()
        M[name] = T(q) @ adjust @ yaw @ T(-p) @ sig[name]
    M[sole] = foot @ sig[sole]

def sample(clip, t):
    turn = clip == 'Turn'
    walk = clip == 'Walk'
    angle = pi*.5*smooth(t)
    cycle = 4*pi*t
    yaw = spin(angle if turn else 0)
    body = yaw
    sway = nod = reach = 0
    if turn:
        # Dip over the supporting leg before transferring weight.
        body = yaw @ T((-.046*sin(2*pi*t),0,-.045*sin(pi*t)**2))
        sway = .09*sin(pi*t)**2
        nod = .14*sin(pi*t)**2
    if walk:
        body = T((.037*sin(cycle),0,-.021*sin(cycle)**2)) @ spin(.032*sin(cycle))
        sway = -.046*sin(cycle)
        reach = .045*sin(cycle)
    if clip == 'Idle':
        # A held beat at both ends, shallow exhale and slow recovery.
        sway = .009*(smooth((t-.12)/.33)-smooth((t-.45)/.46))
        nod = -1.4*sway
    if clip == 'HeadSnap':
        nod = -.34*(smooth((t-.18)/.14)-smooth((t-.57)/.39))
    if clip == 'Twitch':
        reach = .095*(smooth((t-.21)/.16)-smooth((t-.37)/.25))-.03*sin(pi*t)**6
    upper = body @ pivot('chest',spin(sway) @ spin(.34*sway,'X'))
    head = upper @ pivot('head',spin(nod) @ spin(.28*nod,'Y'))
    M = {name:upper @ mat for name,mat in sig.items()}
    M['root'] = yaw @ sig['root']
    for k in ('hips','lumbar'):
        M[k] = body @ sig[k]
    M['head'] = head @ sig['head']
    for i,side in enumerate(('1','-1')):
        foot = Matrix.Identity(4)
        if turn:
            phase = smooth(2*t-i)
            foot = T((0,0,.063*sin(pi*phase))) @ spin(pi*.5*phase)
        if walk:
            phase = (2*t)%1
            # Front foot supports first, rear foot drags through more slowly.
            swing = phase >= .5 if i==0 else phase < .5
            u = phase*2 if i else phase*2-1
            y = .52*(phase-smooth(u))
            lift = (.063 if i==0 else .042)*sin(pi*u)**2 if swing else 0
            foot = T((0,y,lift))
        solve(M,body,foot,side,yaw)
        # Carry the curled fingers with the palm, preserving the sleeve.
        tremor = reach*(1 if i==0 else -.43)
        arm = upper @ pivot('up'+side,spin(.36*tremor,'X'))
        hand = arm @ pivot('palm'+side,spin(tremor,'Y'))
        for k in ['up'+side,'lo'+side]:
            M[k] = arm @ sig[k]
        for b in bones:
            if b.name=='palm'+side or b.parent_recursive and bones['palm'+side] in b.parent_recursive:
                M[b.name] = hand @ sig[b.name]
    return M

rig.animation_data_create()
scene.render.fps,scene.render.fps_base = 24,1
scene.frame_start,scene.frame_end = 0,96
for clip,frames in [('Observation',48),('Turn',30),('Walk',48),('HeadSnap',24),('Twitch',24),('Idle',96)]:
    action = bpy.data.actions.new(clip)
    rig.animation_data.action = action
    action.use_fake_user = True
    previous = {}
    for frame in range(0,frames+1,48 if clip=='Observation' else 1):
        M = sample(clip,frame/frames)
        for b in bones:
            k = b.name
            local = M[k]
            if b.parent:
                p = b.parent.name
                local = rest[p] @ M[p].inverted() @ local
            loc, rot, scale = (rest[k].inverted() @ local).decompose()
            if k in previous and previous[k].dot(rot)<0:
                rot.negate()
            previous[k] = rot
            b.location, b.rotation_quaternion = loc, rot
            b.keyframe_insert('location',frame=frame)
            b.keyframe_insert('rotation_quaternion',frame=frame)
    for layer in action.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                for curve in bag.fcurves:
                    for pt in curve.keyframe_points:
                        pt.interpolation = 'LINEAR'
    rig.animation_data.action = None
rig.animation_data.action = action
scene.frame_set(0)
bpy.ops.object.select_all(action='DESELECT')
for o in (rig,coat):
    o.select_set(True)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'visitor_v2_rigged.blend'))

# In the export copy separate AO from albedo. Reuse the packed R channel.
tree = coat.data.materials[0].node_tree
nodes = tree.nodes
tree.links.new(nodes['Image Texture'].outputs[0],nodes['Principled BSDF'].inputs['Base Color'])
group = bpy.data.node_groups.new('glTF Material Output','ShaderNodeTree')
group.interface.new_socket(name='Occlusion',in_out='INPUT',socket_type='NodeSocketFloat')
ao = nodes.new('ShaderNodeGroup')
ao.node_tree = group
tree.links.new(nodes['Separate Color'].outputs[0],ao.inputs[0])
glb = out/'visitor_v2.glb'
opts = dict(filepath=str(glb),use_selection=True,export_format='GLB',export_animation_mode='ACTIONS',
            export_skins=True,export_animations=True,export_yup=True,export_frame_range=False,
            export_tangents=True,export_image_format='AUTO')
assert opts.keys() <= set(bpy.ops.export_scene.gltf.get_rna_type().properties.keys())
bpy.ops.export_scene.gltf(**opts)
data = glb.read_bytes()
doc = json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
print('GLB',len(data),doc.get('materials'),doc.get('images'),[(a['name'],len(a['channels'])) for a in doc['animations']])
