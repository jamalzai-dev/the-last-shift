"""Blender 5.3.1 factory background. Pass a fresh staging folder after --."""
import json
import struct
import sys
from math import cos, sin, pi, sqrt
from pathlib import Path

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

out = Path(sys.argv[sys.argv.index("--")+1])
out.mkdir(parents=True, exist_ok=False)
source = Path(__file__).resolve().parents[2]/"art_source/third_party/cesium_man/CesiumMan.glb"
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(source))
base = bpy.data.objects["Cesium_Man"]
rig = bpy.data.objects["Armature"]
rig.data.pose_position = 'REST'
names = [b.name for b in rig.data.bones]
joints = [rig.matrix_world @ b.head_local for b in rig.data.bones]
parents = [names.index(b.parent.name) if b.parent else None for b in rig.data.bones]
assert len(names) == 19 and names[11] == 'leg_joint_L_1'
verts, faces, weights, uvs, slots = [], [], [], [], []
def vert(point, weight):
    weights.append(weight)
    verts.append(Vector(point))
    return len(verts)-1

def face(indices, slot, coords):
    faces.append(indices)
    slots.append(slot)
    uvs.extend(coords)

def clamp(x):
    return max(0, min(x, 1))

def stretch(p):
    return Vector((1.13*(p.x-.005), p.y*1.28, p.z*1.57))

# Retain the boot and trouser topology, finger shapes, UVs and lower body skin.
# Drop the marked torso entirely. Refit the hands from the spread bind pose.
heads = list(map(stretch, joints))
heads[2:5] = map(Vector, [(0,-.024,1.59),(0,-.04,1.71),(0,-.07,1.79)])
for s, a in [(1,5),(-1,8)]:
    heads[a:a+3] = map(Vector, [(s*.206,-.017,1.58),(s*.263,.013,1.18),(s*.277,-.073,.79)])
indices = {}
for poly in base.data.polygons:
    points = [base.matrix_world @ base.data.vertices[i].co for i in poly.vertices]
    low = max(p.z for p in points) < .687
    if not low and min(abs(p.x) for p in points) < .407:
        continue
    for i,p in zip(poly.vertices, points):
        if i in indices:
            continue
        if low:
            w = {names.index(base.vertex_groups[g.group].name):g.weight
                 for g in base.data.vertices[i].groups if g.weight > .0001}
            v = stretch(p)
            # Allow a little ease over the shins and bunch the trouser cuffs.
            full = clamp((v.z-.19)*8)*clamp((.84-v.z)*8)
            gain = (.16+.05*sin(v.z*84+p.y*18))*full
            v.x += (v.x - (.09 if p.x>0 else -.09))*gain
            v.y += (v.y + .05)*gain
        else:
            a = 7 if p.x > 0 else 10
            w = {a:1}
            axis = (joints[a]-joints[a-1]).normalized()
            q = axis.rotation_difference(Vector((0,-.16,-1)).normalized())
            v = q @ (p-joints[a])
            v.z *= 1.14
            v.x *= 1.32
            v.y *= 1.14
            v += heads[a]
        indices[i] = vert(v,w)
    face([indices[i] for i in poly.vertices], 1 if low else 2,
         [tuple(base.data.uv_layers.active.data[k].uv) for k in poly.loop_indices])

bpy.ops.wm.read_factory_settings(use_empty=True)
# Tailored cross sections from hem upwards. Angle zero is the storm placket.
def body(z):
    t = clamp((z-1.07)*2.4)
    return {0:1-t, 2:t}

def coat(z,rx,ry,y,theta):
    ripple = .006*sin(11*theta+3*z)+.004*sin(16*theta-7*z)+.003*sin(4*theta+32*z)
    drape = clamp((1.07-z)*3)
    ripple += .015*drape*sin(theta*7+z)
    h = z + drape*(.032*cos(theta)+.012*sin(3*theta)) + .008*sin(4*theta+2*z)
    return ((rx+ripple)*sin(theta),y-(ry+ripple)*cos(theta),h)

def panels(rows, count, surface, slot=0, closed=True, flip=False):
    grid = []
    for j,row in enumerate(rows):
        grid.append([vert(*surface(row,i/count)) for i in range(count if closed else count+1)])
        if not j:
            continue
        for i in range(count):
            k = (i+1)%len(grid[j])
            p = [grid[j-1][i],grid[j-1][k],grid[j][k],grid[j][i]]
            uv = [(u/count,v/(len(rows)-1)) for u,v in [(i,j-1),(i+1,j-1),(i+1,j),(i,j)]]
            mat = slot(j,i) if callable(slot) else slot
            face(p[::-1] if flip else p,mat,uv[::-1] if flip else uv)

cut = [(.735,.223,.192,.004),(.744,.226,.194,.004),(.763,.22,.19,.004),
       (.84,.215,.181,0),(.97,.201,.16,0),(1.04,.191,.149,0),
       (1.126,.17,.137,0),(1.158,.177,.144,0),(1.18,.169,.14,0),
       (1.26,.164,.138,-.005),(1.36,.178,.145,-.018),(1.43,.189,.148,-.024),
       (1.5,.211,.14,-.019),(1.594,.238,.117,-.02),(1.66,.165,.108,-.03),
       (1.709,.1,.091,-.039)]
def tailor(row,u):
    return coat(*row,2*pi*u),body(row[0])
panels(cut,48,tailor,lambda j,i: 1 if j==1 else 0)
# Offset overlapping placket, welt pockets, short storm cape and tarnished tape.
def welt(row,u):
    z,x,y,c = row
    return coat(z,x+.006,y+.012,c,(u-.65)*.32),body(z)
panels(cut,6,welt,1,False)
for s in [-1,1]:
    def pocket(j,u):
        return coat(1.01+j*.025,.206,.17,0,s*(.46+.084*j)+.21*u),body(1)
    panels(range(6),4,pocket,1,False)
cape = [(1.428,.215,.17,-.022),(1.44,.214,.17,-.022),(1.45,.214,.17,-.022),
        (1.465,.217,.169,-.022),(1.48,.219,.168,-.022),(1.57,.25,.152,-.02),
        (1.617,.243,.14,-.02),(1.65,.204,.131,-.026),(1.7,.136,.118,-.045)]
panels(cape,48,tailor,lambda j,i: 3 if j==3 and i not in (0,47) else 0)
for s,a in [(1,5),(-1,8)]:
    def sleeve(row,u):
        z,r = row
        th = u*2*pi
        r += .005*sin(6*th+z*17)+.003*sin(th*2+z*54)
        t = clamp((z-1.1)/.17)
        cx = .278-.069*clamp((z-1.08)*2)
        cy = .016-.09*clamp((1.18-z)*2.7)-.04*clamp((z-1.3)*3)
        return (s*cx+r*sin(th),cy-r*1.21*cos(th),z+.011*sin(th*2+z*8)),{a:t,a+1:1-t}
    panels([(.757,.061),(.772,.065),(.783,.059),(.82,.06),(.835,.068),
            (.858,.062),(.89,.074),(1.01,.069),(1.105,.076),(1.13,.069),
            (1.161,.08),(1.184,.068),(1.21,.082),(1.29,.072),(1.43,.084),
            (1.527,.09),(1.587,.085),(1.627,.065),(1.651,.031),(1.655,.002)],
           24,sleeve,lambda j,i: 1 if j<=3 else 0)
# Forward-sloping deep cowl. Rolled lip returns into a black recessed lining.
def cowl(row,u):
    y,w,h,mid,slant = row
    t = 2*pi*u
    f = .003*sin(7*t+y*9)+.004*sin(3*t+14*y)
    return ((w+f)*cos(t)+.017*sin(t), y-slant*sin(t)+f,mid+(h+f)*sin(t)),{4:1}
panels([(.122,.009,.009,1.84,0),(.105,.071,.134,1.828,.005),
        (.073,.116,.19,1.826,.019),(.025,.141,.209,1.829,.04),
        (-.036,.152,.221,1.83,.048),(-.111,.155,.215,1.833,.05),
        (-.17,.146,.194,1.838,.068),(-.205,.135,.171,1.85,.062),
        (-.224,.132,.16,1.85,.067),(-.232,.134,.161,1.85,.067),
        (-.237,.127,.154,1.85,.067),(-.231,.117,.146,1.85,.067),
        (-.178,.108,.14,1.85,.039),(-.141,.086,.115,1.852,.02),
        (-.156,.053,.084,1.85,0),(-.171,.003,.004,1.85,0)],
       40,cowl,lambda j,i: 4 if j>=12 else (1 if j==10 else 0))
# Raised collar intersects hood below the chin.
panels([(1.616,.143,.158,-.044),(1.654,.157,.177,-.048),(1.702,.157,.171,-.064),
        (1.716,.158,.172,-.064),(1.735,.155,.169,-.064)],36,tailor,lambda j,i: 1 if j==3 else 0)

# Welt, rubber toe cap and turned-down boot top over the original shoes.
for s,ankle in [(1,13),(-1,17)]:
    def boot(row,u):
        z,rx,ry,cy=row
        a=2*pi*u
        w=rx*(1+.08*cos(a))
        t=clamp((z-.12)*9)
        return (s*.09+w*sin(a),cy-ry*cos(a),z),{ankle:1-t,ankle-1:t}
    panels([(.001,.062,.157,-.074),(.024,.064,.158,-.074),(.029,.064,.158,-.074),
            (.033,.061,.152,-.074),(.061,.059,.148,-.073),(.084,.058,.122,-.05),
            (.1,.057,.089,-.019),(.135,.058,.077,-.004),(.18,.065,.078,-.007),
            (.22,.069,.084,-.017),(.228,.073,.089,-.017),(.246,.074,.089,-.018),
            (.253,.064,.08,-.018),(.25,.042,.049,-.018)],
           24,boot,lambda j,i: 1 if j<4 or j==11 else 0)

# Individually bent fingertips emerge from the gloves.
for s,index in [(1,7),(-1,10)]:
    for finger,length in enumerate([.117,.136,.128,.099,.086]):
        def digit(row,u):
            f,width = row
            th = u*2*pi
            x = s*(.275-.031*f**2+.012*(finger==4))
            y = -.137+.021*finger if finger<4 else -.167
            z = .704 if finger<4 else .742
            return (x+width*sin(th),y-width*cos(th)+f*(finger-1)*.005,z-length*f),{index:1}
        panels([(0,.014),(.26,.013),(.52,.011),(.69,.012),(.92,.009),(1,.004)],
               9,digit,2,flip=True)
# Dull press studs down the overlap.
for z,rx,ry,y in cut[3:12:2]:
    def snap(d,u):
        point=Vector(coat(z,rx+.006,ry+.012,y,-.04))
        return point+Vector((.009*cos(2*pi*u),-d,.009*sin(2*pi*u))),body(z)
    panels([-.004,.005],10,snap,3)
    face(list(range(len(verts)-10,len(verts))),3,[(.5+.5*cos(i*pi/5),.5+.5*sin(i*pi/5)) for i in range(10)])
mesh = bpy.data.meshes.new('Slicker')
mesh.from_pydata(verts,[],faces)
mesh.update()
assert not mesh.validate() and len(uvs)==len(mesh.loops)
uv = mesh.uv_layers.new()
uv.uv.foreach_set('vector',np.array(uvs,dtype=np.float32).ravel())
skin = bpy.data.objects.new('Raincoat',mesh)
scene = bpy.context.scene
scene.collection.objects.link(skin)
# Shared tile of uneven, vertically streaked wax and small water beads.
rng = np.random.default_rng(13)
def noise(w,h):
    a = rng.random((h,w))
    x,y = np.meshgrid(np.arange(512)*w/512,np.arange(512)*h/512)
    i,j = x.astype(int),y.astype(int)
    x,y = x-i,y-j
    return sum(a[(j+b)%h,(i+c)%w]*(x if c else 1-x)*(y if b else 1-y)
               for b in range(2) for c in range(2))
wet = .42*noise(20,9)+.31*noise(170,8)+.17*noise(512,512)+.1*noise(80,50)
bead = noise(300,240)>.92
def texture(name,values):
    im = bpy.data.images.new(name,512,512,alpha=False)
    im.colorspace_settings.name='Non-Color' if name=='Saturation' else 'sRGB'
    im.pixels.foreach_set(np.dstack((*values,np.ones_like(wet))).astype('f').ravel())
    im.pack()
    return im
color = texture('Oilskin',[(.21+wet*.58+bead*.23)*k for k in (.32,.396,.40)])
rough = texture('Saturation',[.14+wet*.38-bead*.16]*3)
for i,(title,rgb,r) in enumerate([('Oilskin',(.02,.025,.027),.33),('Serge',(.012,.016,.017),.61),
        ('Gloves',(.036,.029,.024),.4),('Ochre',(.21,.12,.042),.33),('Lining',(.001,.001,.001),.97)]):
    mat = bpy.data.materials.new(title)
    if mat.node_tree is None:
        mat.use_nodes=True
    mat.use_backface_culling=True
    shader=mat.node_tree.nodes['Principled BSDF']
    shader.inputs['Base Color'].default_value=(*rgb,1)
    shader.inputs['Roughness'].default_value=r
    if i==0:
        for k,(im,socket) in enumerate([(color,'Base Color'),(rough,'Roughness')]):
            node=mat.node_tree.nodes.new('ShaderNodeTexImage')
            node.location=(-620,260-350*k)
            node.image=im
            mat.node_tree.links.new(node.outputs[0],shader.inputs[socket])
    mesh.materials.append(mat)
for p,slot in zip(mesh.polygons,slots):
    p.material_index=slot
    p.use_smooth=True
    assert p.normal.length > .99

arm = bpy.data.armatures.new('Visitor')
actor = bpy.data.objects.new('Visitor',arm)
scene.collection.objects.link(actor)
bpy.context.view_layer.objects.active=actor
bpy.ops.object.mode_set(mode='EDIT')
for i,name in enumerate(names):
    bone=arm.edit_bones.new(name)
    bone.head=heads[i]
    bone.tail=heads[i]+Vector((0,0,.09))
    if i in [5,6,8,9,11,12,13,15,16,17]:
        bone.tail=heads[i+1]
    if parents[i] is not None:
        bone.parent=arm.edit_bones[names[parents[i]]]
bpy.ops.object.mode_set(mode='OBJECT')
groups=[skin.vertex_groups.new(name=name) for name in names]
for i,row in enumerate(weights):
    for idx,w in row.items():
        if w>0:
            groups[idx].add([i],w,'REPLACE')
skin.modifiers.new('Skin','ARMATURE').object=actor
skin.parent=actor

# Feet move at belt speed while planted. Solve each knee against its ankle
# target. During a quarter turn lift one boot, shift weight, follow with the other.
scene.render.fps=24
actor.animation_data_create()
def rot(angle,axis='Z'):
    return Quaternion(axis_vector[axis],angle)
axis_vector={'X':(1,0,0),'Y':(0,1,0),'Z':(0,0,1)}
def smooth(x):
    x=clamp(x)
    return x*x*(3-2*x)
def animate(t,clip):
    turning = clip=='Turn'
    walking = clip=='Walk'
    phase=2*pi*t
    turn=pi/2*smooth((t-.14)/.74) if turning else 0
    yaw=rot(turn)
    lean=.026*sin(phase) if walking else (.036*sin(phase) if turning else 0)
    bob=-.031+.018*sin(phase)**2 if walking else (-.025*sin(phase)**2 if turning else 0)
    offset=Vector((lean,0,bob))
    origins=heads.copy()
    origins[0]=heads[0]+offset
    rotations=[yaw]*len(heads)
    rotations[1]=yaw@rot(.012*sin(phase),'X')
    rotations[2]=yaw@rot(-.06*sin(phase) if walking else 0)
    rotations[4]=(rot(pi/2*smooth(t/.7)) if turning else yaw)@rot(.059+.012*sin(phase),'Y')
    for side,a,l in [(1,5,11),(-1,8,15)]:
        foot=heads[l+2].copy()
        knee_rot=yaw
        if walking:
            f=(t+(.5 if side<0 else 0))%1
            swing=clamp((f-.5)*2)
            foot.y += .52*(f*2-.5 if f<=.5 else .5+swing-2*smooth(swing))
            foot.z += .072*sin(pi*swing)**2
            rotations[a]=yaw@rot(-side*.22*cos(phase),'X')
            rotations[a+1]=rotations[a]@rot(-.07*sin(phase)**2,'X')
            rotations[a+2]=rotations[a+1]
        if turning:
            shift=smooth((t-(.04 if side<0 else .5))/.44)
            knee_rot=rot(pi/2*shift)
            foot=knee_rot@foot
            foot.z+=.054*sin(pi*shift)
        hip=yaw@(heads[l]-heads[0])+origins[0]
        d=foot-hip
        u=(heads[l+1]-heads[l]).length
        v=(heads[l+2]-heads[l+1]).length
        along=(u*u+d.length_squared-v*v)/(2*d.length)
        pole=knee_rot@Vector((0,-1,0))
        knee=hip+d.normalized()*along+(pole-pole.project(d)).normalized()*sqrt(max(0,u*u-along*along))
        for j,line in [(l,knee-hip),(l+1,foot-knee)]:
            rotations[j]=(knee_rot@(heads[j+1]-heads[j])).rotation_difference(line)@knee_rot
        rotations[l+2]=rotations[l+3]=knee_rot
    for i,name in enumerate(names):
        b=actor.pose.bones[name]
        if i:
            p=parents[i]
            origins[i]=origins[p]+rotations[p]@(heads[i]-heads[p])
        m=Matrix.Translation(origins[i])@rotations[i].to_matrix().to_4x4()@arm.bones[name].matrix_local.to_3x3().to_4x4()
        b.matrix=m
        bpy.context.view_layer.update()
        b.keyframe_insert('rotation_quaternion')
        if i==0:
            b.keyframe_insert('location')

for clip,length in [('Turn',30),('Walk',48),('Idle',96)]:
    action=bpy.data.actions.new(clip)
    actor.animation_data.action=action
    action.use_fake_user=True
    for k in range(0,length+1,2):
        scene.frame_set(k)
        animate(k/length,clip)
    actor.animation_data.action=None
actor.animation_data.action=action
scene.frame_start,scene.frame_end=0,96
scene.frame_set(1)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'visitor.blend'))
glb=out/'visitor.glb'
opts=dict(filepath=str(glb),export_format='GLB',export_animation_mode='ACTIONS',
          export_skins=True,export_animations=True,export_yup=True,export_frame_range=False)
assert opts.keys() <= set(bpy.ops.export_scene.gltf.get_rna_type().properties.keys())
bpy.ops.export_scene.gltf(**opts)
data=glb.read_bytes()
doc=json.loads(data[20:20+struct.unpack_from('<I',data,12)[0]])
print('GLB',len(data),'meshes',len(doc['meshes']),'triangles',
      sum(doc['accessors'][p['indices']]['count']//3 for m in doc['meshes'] for p in m['primitives']),
      'materials',len(doc['materials']),'skins',len(doc['skins']),'animations',
      [a['name'] for a in doc['animations']])
assert len(doc['animations'])==3 and len(doc['skins'][0]['joints'])==19
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=str(glb))
for o in bpy.context.scene.objects:
    if o.type=='MESH':
        assert o.data.uv_layers and all(p.normal.length>.99 for p in o.data.polygons)
        print('Reimport',o.name, o.dimensions[:])
