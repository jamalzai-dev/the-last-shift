"""Visitor V2 private study. Run with Blender --factory-startup. See production report."""
from pathlib import Path
import sys, hashlib, json, os
import bpy, bmesh, numpy as np
from math import sin, cos, pi, sqrt, exp, radians, atan2
from mathutils import Vector as V, Matrix, Quaternion
from mathutils.bvhtree import BVHTree
ROOT=Path(__file__).resolve().parents[3]
SRC=ROOT/'asset_sources/visitor_v2'
args=sys.argv[sys.argv.index('--')+1:]
out=Path(args[1]).resolve()
if out.is_relative_to(ROOT):
    raise ValueError('Use a fresh directory outside the project for transient build files.')
if args[0]!='final' and out.exists() and any(out.iterdir()):
    raise FileExistsError('Use an empty output directory for a fresh study.')
out.mkdir(exist_ok=True,parents=True)
assert hashlib.sha256((SRC/'raw/visitor_v2_raw.glb').read_bytes()).hexdigest()=='1132b9d9be5154dbd43deffec3e79258d798a535f618896dc7854b916455564c'
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
bpy.ops.import_scene.gltf(filepath=str(SRC/'raw/visitor_v2_raw.glb'),merge_vertices=False)
raw=next(o for o in sc.objects if o.type=='MESH')
raw.hide_render=True
raw.hide_set(True)
fac=2.13/raw.dimensions.z
raw.data.transform(Matrix.Translation((0,0,.4998357594*fac)) @ Matrix.Scale(fac,4))
raw.data.update()
P=[]; F=[]; W=[]; kinds=[]; cuts=set()
def vert(v,w):
    P.append(V(v)); W.append(w if isinstance(w,dict) else {w:1.})
    return len(P)-1
def face(ids,kind):
    F.append(list(ids)); kinds.append(kind)
def link(a,b,kind,skip=()):
    assert len(a)==len(b)
    for i in range(len(a)):
        if i not in skip: face((a[i-1],a[i],b[i],b[i-1]),kind)
def seam(a,b): cuts.add(tuple(sorted((a,b))))
def border(r):
    for i in range(len(r)):seam(r[i-1],r[i])
def sat(t):return min(1,max(0,t))
def blend(a,b,t):
    t=sat(t)
    z={}
    for d,v in [(a,1-t),(b,t)]:
        for k,u in (d if isinstance(d,dict) else {d:1}).items():
            if u*v>1e-6:z[k]=z.get(k,0)+u*v
    return z
gate=args[0].startswith('gate')
def spine(z):
    if z<1.27:return blend('hips','lumbar',(z-1.07)/.20)
    if z<1.5:return blend('lumbar','chest',(z-1.27)/.23)
    if z<1.73:return {'chest':1}
    if z<1.845 and gate:return blend('chest','neck',(z-1.73)/.115)
    if z<1.845:return blend(blend('chest','neck',(z-1.73)/.081),'head',(z-1.795)/.055)
    return blend('neck','head',(z-1.845)/.055)
bones={'hips':((0,0,.95),(0,0,1.12),None),'lumbar':((0,0,1.12),(0,0,1.38),'hips'),
       'chest':((0,0,1.38),(0,.01,1.74),'lumbar'),'neck':((0,.01,1.74),(0,-.02,1.88),'chest'),
       'head':((0,-.02,1.88),(0,-.065,2.09),'neck')}
def arm(s):
    return [V((s*x,y,z)) for x,y,z in [(.232,.008,1.641),(.415,-.002,1.376),(.593,-.053,1.143),(.642,-.04,1.021)]]
for s in (-1,1):
    l=str(s)
    a,e,w,h=arm(s)
    bones['cl'+l]=((s*.041,0,1.604),a,'chest')
    bones['up'+l]=(a,e,'cl'+l)
    bones['lo'+l]=(e,w,'up'+l)
    bones['palm'+l]=(w,h,'lo'+l)
def baseline(v):
    x,y,z=v; l=str(1 if x>0 else -1); x=abs(x)
    hand=blend('lo'+l,'palm'+l,(1.21-z)/.085)
    limb=blend('up'+l,hand,(1.443-z)/.112)
    limb=blend('cl'+l,limb,(1.73-z+1.6*(x-.214))/.19)
    return blend(spine(z),limb,(x-.143-max(0,1.57-z)*.245)/.127)
def base_test():
    m=raw.data
    ids=[vert(v.co,baseline(v.co)) for v in m.vertices]
    for poly in m.polygons:
        x,y,z=poly.center
        if 1.085<z<1.844 and (abs(x)<.46 or z>1.20):
            face([ids[i] for i in poly.vertices],'raw')
def torso():
    # z, half-width, chest depth, sagittal offset. Rings 10..16 form sleeve sockets.
    rings=[(1.085,.212,.146,0),(1.105,.213,.148,0),(1.13,.21,.145,0),(1.16,.206,.143,0),
    (1.206,.199,.142,0),(1.247,.197,.141,0),(1.283,.195,.145,.001),(1.326,.198,.151,.005),
    (1.366,.199,.155,.008),(1.41,.207,.159,.008),(1.447,.209,.161,.009),
    (1.49,.218,.166,.009),(1.54,.229,.171,.009),(1.602,.239,.168,.009),
    (1.656,.237,.16,.011),(1.698,.223,.148,.014),(1.735,.193,.133,.016),
    (1.754,.158,.120,.014),(1.774,.116,.108,.009),(1.792,.091,.094,0),
    (1.818,.076,.081,-.009),(1.841,.073,.078,-.017)]
    rows=[]
    for j,(z,r,d,y) in enumerate(rings):
        row=[]
        for i in range(32):
            t=i*pi/16; x=sin(t)*r; s=1 if i<16 else -1
            zz=z
            if j in (10,16) and abs(i*s%32-8)<=3:
                zz+=(-1 if j==16 else 1)*.032*((i*s%32-8)/3)**2
            w=blend(spine(z),'cl'+str(s),sat((abs(x)-.061)/.125)*sat((z-1.37)/.34)*.78)
            row.append(vert((x,y-d*cos(t),zz),w))
        if j:
            link(rows[-1],row,'torso',list(range(6,12))+list(range(22,28)) if 10<j<=16 else ())
            for i in (8,24):seam(rows[-1][i],row[i])
        rows.append(row)
    for s in (-1,1):
        path=[(10,8),(10,7),(10,6),(10,5)]+[(j,5) for j in range(11,17)]+[(16,i) for i in range(6,12)]+[(j,11) for j in range(15,9,-1)]+[(10,10),(10,9)]
        port=[rows[j][i*s] for j,i in path]
        border(port)
        wrist=sleeve(s,port)
        if 'hand' in globals():hand(s,wrist)
    return rows
def sleeve(s,port):
    l=str(s); a,e,w,h=arm(s); r=port
    # Cross sections perpendicular to the humerus, elbow support and paired wrist loops.
    specs=[(-.024,.109,.121,.05),(.014,.112,.12,.15),(.046,.109,.116,.33),
    (.086,.102,.11,.58),(.127,.093,.096,.86),(.166,.088,.092,1),(.192,.09,.087,1),
    (.208,.097,.093,1),(.223,.090,.085,1),(.24,.093,.089,1),(.247,.067,.064,1),
    (.265,.057,.057,1),(.288,.054,.055,1),(.306,.053,.054,1),(.323,.054,.052,1),
    (.342,.053,.052,1),(.365,.055,.054,1),(.398,.057,.056,1),(.44,.054,.051,1),
    (.489,.047,.044,1),(.542,.039,.036,1),(.583,.034,.031,1),(.608,.034,.030,1),(.62,.035,.031,1)]
    u=(e-a).normalized();v=(w-e).normalized()
    for j,(dist,rx,ry,f) in enumerate(specs):
        c=a+u*dist if dist<.322 else e+v*(dist-.322)
        theta=.21+.4*sat((j-1)/4)
        n=V((s*cos(theta),0,sin(theta)))
        if j<4:n=V((s*sin(.44+.15*j),0,cos(.44+.15*j)))
        hand=blend('lo'+l,'palm'+l,(dist-.582)/.08)
        lower=blend('up'+l,hand,(dist-.224)/.202)
        ring=[]
        for i in range(24):
            t=i*pi/12
            p=c-n*(cos(t)*rx)-V((0,ry*sin(t),0))
            if j<5:
                # Deltoid curves from the keyed socket into the circular sleeve.
                q=P[port[i]]
                d=a+u*.166-V((s*.072*cos(t),.092*sin(t),.050*cos(t)))
                f0=(j+1)/6
                p=q.lerp(d,f0)
                p.x+=s*(.03-.017*cos(t))*sin(pi*f0)
                p.y-=.016*sin(t)*sin(pi*f0)
                p.z+=.034*max(0,-cos(t))*sin(pi*(j+1)/6)
            wt=blend(blend(W[port[i]],'cl'+l,sat((j+1)/4)),lower,[.07,.21,.40,.62,.82][j] if j<5 else f)
            ring.append(vert(p,wt))
        link(r,ring,'jacket' if j<=10 else 'skin')
        seam(r[0],ring[0])
        if j==10:border(ring)
        r=ring
    return r
def mesh(name):
    m=bpy.data.meshes.new(name)
    m.from_pydata(P,[],F);m.update()
    att=m.attributes.new('source_id','INT','POINT')
    att.data.foreach_set('value',list(range(len(P))))
    att=m.attributes.new('region','INT','FACE')
    att.data.foreach_set('value',list(range(len(F))))
    for e in m.edges:e.use_seam=tuple(sorted(e.vertices)) in cuts
    bm=bmesh.new();bm.from_mesh(m)
    bmesh.ops.delete(bm,geom=[v for v in bm.verts if not v.link_faces],context='VERTS')
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(m);bm.free();m.update()
    o=bpy.data.objects.new(name,m);sc.collection.objects.link(o)
    groups={k:o.vertex_groups.new(name=k) for k in bones}
    for i,d in enumerate(m.attributes['source_id'].data):
        for k,v in W[d.value].items():groups[k].add([i],v,'REPLACE')
    for p in m.polygons:p.use_smooth=True
    return o
def select(o):
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active=o;o.select_set(True)
def rig(objects):
    data=bpy.data.armatures.new('Pose checks only')
    o=bpy.data.objects.new('V2 | temporary fit rig',data);sc.collection.objects.link(o)
    select(o);bpy.ops.object.mode_set(mode='EDIT')
    for name,(head,tail,parent) in bones.items():
        b=data.edit_bones.new(name);b.head=head;b.tail=tail
        if parent:b.parent=data.edit_bones[parent]
    bpy.ops.object.mode_set(mode='OBJECT')
    for obj in objects:
        md=obj.modifiers.new('Test skin · dual quaternion','ARMATURE')
        md.object=o;md.use_deform_preserve_volume=True
    o.show_in_front=True;data.display_type='STICK'
    return o
def rot(axis,deg):return Matrix.Rotation(radians(deg),3,axis)
def move_rig(o,f,lean):
    loc={};R={}
    for k,(head,tail,parent) in bones.items():
        h=V(head);t=V(tail)
        base=R.get(parent,Matrix.Identity(3))
        pos=loc[parent]+base@(h-V(bones[parent][0])) if parent else h.copy()
        Q=base
        if k=='hips':pos+=V((.027,.07,-.091))*lean
        if k=='lumbar':Q=rot('X',27*lean)@rot('Z',-7*lean)
        if k=='chest':Q=rot('Z',-11*lean)@rot('Y',-5*lean)@rot('X',(58 if gate else 67)*lean)
        if k=='neck':Q=rot('Z',-9*lean)@rot('X',52*lean)
        if k=='head':
            Q=rot('Z',4*lean)@rot('Y',(18 if gate else 16)*lean)@rot('X',12*lean)
            if not gate:pos+=V((0,-.061,.019))*lean
        if k.startswith(('cl','up','lo','palm')):
            s=1 if '-' not in k else -1
            if k.startswith('cl'):
                Q=base@rot('Y',-s*(28 if s==1 else 20)*f)
            else:
                if k.startswith('up'):
                    aim=(.04,.66,.83) if s==1 else (-.29,.68,.71)
                    if gate:aim=(.36,.61,.77) if s==1 else (-.41,.74,.48)
                    pos+=V((s*.082,.016,.055))*f
                elif k.startswith('lo'):
                    aim=((.48,-.35,.79) if gate else (.58,-.44,.67)) if s==1 else ((-.95,.08,-.28) if gate else (-.91,-.24,-.35))
                else:aim=((.76,-.6,-.20) if gate else (.65,-.71,-.42)) if s==1 else (-.31,-.23,-.93)
                start=(t-h).normalized()
                # Pass laterally through the intermediate heights, with independent forearm roll.
                middle=V((s*.98,.24,.11)).normalized()
                end=V(aim).normalized()
                q1=start.rotation_difference(middle)
                q2=middle.rotation_difference(end)
                Q=(Quaternion().slerp(q1,min(1,f*2)) if f<.5 else Quaternion().slerp(q2,2*f-1)@q1).to_matrix()
        if 'pose_extra' in globals():pos,Q=pose_extra(k,pos,Q,lean,f)
        R[k]=Q;loc[k]=pos
        rest=o.data.bones[k].matrix_local
        mat=Q.to_4x4()@rest;mat.translation=pos
        pb=o.pose.bones[k]
        if parent:
            par=o.data.bones[parent].matrix_local
            pb.matrix_basis=rest.inverted()@par@desired[parent].inverted()@mat
        else:
            desired={};pb.matrix_basis=rest.inverted()@mat
        desired[k]=mat
    bpy.context.view_layer.update()
def inspect(obj):
    m=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    m.calc_loop_triangles()
    vs=[v.co.copy() for v in m.vertices];tri=[tuple(t.vertices) for t in m.loop_triangles]
    tree=BVHTree.FromPolygons(vs,tri,all_triangles=True)
    hits=[(i,j) for i,j in tree.overlap(tree) if i<j and set(tri[i]).isdisjoint(tri[j]) and not any(vs[a]==vs[b] for a in tri[i] for b in tri[j])]
    def label(i):return kinds[m.attributes['region'].data[m.loop_triangles[i].polygon_index].value]
    from collections import Counter
    print('CHECK',obj.name,len(vs),len(tri),len(hits),Counter(tuple(sorted((label(i),label(j)))) for i,j in hits).most_common(8),flush=True)
    return m,vs,tri,hits
def studio():
    sc.render.engine='CYCLES';sc.cycles.samples=10;sc.cycles.max_bounces=1
    sc.cycles.use_denoising=False;sc.cycles.use_adaptive_sampling=False
    sc.view_settings.view_transform='AgX'
    sc.world=bpy.data.worlds.new('Studio');sc.world.use_nodes=True
    sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.36,.38,.41,1)
    sc.camera=bpy.data.objects.new('Review',bpy.data.cameras.new('Review'));sc.collection.objects.link(sc.camera)
    sc.camera.data.type='ORTHO'
    for j in range(3):
        d=bpy.data.lights.new('Panel','AREA');o=bpy.data.objects.new('Panel',d);sc.collection.objects.link(o)
        lamps.append(o)
def shot(name,center,scale,yaw=0,w=800,h=900,override=None,key=-1,elev=0):
    c=V(center);A=rot('Z',yaw);cam=sc.camera
    cam.location=c+A@rot('X',-elev)@V((0,-4,0))
    cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    for lamp,(x,y,z,energy,size) in zip(lamps,[(key*1.6,-1.8,1.6,150,1.55),(-key*1.8,-1.2,.3,70,1.4),(.65,1.45,1.5,155,1.2)]):
        lamp.location=c+A@V((x,y,z));lamp.data.energy=energy*(1 if args[0].startswith("gate") else .43);lamp.data.size=size
        lamp.rotation_euler=(c-lamp.location).to_track_quat('-Z','Y').to_euler()
    sc.render.resolution_x=w;sc.render.resolution_y=h;sc.render.resolution_percentage=100
    sc.view_layers[0].material_override=override
    sc.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
lamps=[]
if args[0].startswith('gate'):
    base_test();orig=mesh('A | original')
    P.clear();W.clear();F.clear();cuts.clear()
    kinds.clear()
    torso();new=mesh('B | rebuilt')
    # Original faces share a label in this comparison.
    for d in orig.data.attributes['region'].data:d.value=0
    o=rig([orig,new]);studio()

    # Offset only for rendering. Skin each twin in the same bind space.
    for i,(f,g) in enumerate([(0,0),(.32,0),(.67,0),(1,0),(1,1)]):
        orig.location.x=new.location.x=0
        move_rig(o,f,g)
        for ob in [orig,new]:
            m,vs,tri,hits=inspect(ob)
            if hits:print('first',[(tuple(round(x,3) for x in vs[tri[j][0]])) for j,k in hits[::max(1,len(hits)//5)]])
        if args[0]=='gatequick':continue
        for ob,x in [(orig,-.88),(new,.88)]:
            ob.modifiers[0].show_render=False
            snap=bpy.data.meshes.new_from_object(ob.evaluated_get(bpy.context.evaluated_depsgraph_get()))
            ob.hide_render=True
            snapob=bpy.data.objects.new('proof',snap);sc.collection.objects.link(snapob);snapob.location.x=x
        shot('gate_'+str(i),(0,0,1.55 if i==0 else 1.75 if i<4 else 1.45),3.6,0,1440,690,elev=9 if i==4 else 0)
        for ob in list(sc.objects):
            if ob.name.startswith('proof'):bpy.data.objects.remove(ob,do_unlink=True)
        for ob in [orig,new]:ob.hide_render=False;ob.modifiers[0].show_render=True
    bpy.ops.wm.save_as_mainfile(filepath=str(out/'feasibility.blend'))
else:
    exec(compile(Path(__file__).with_name('detail.py').read_text(encoding='utf-8-sig'),'detail.py','exec'))
