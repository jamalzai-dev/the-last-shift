"""Final Phase A visuals. Same scale and lights in each triptych."""
assert 'compare' in args
# Store as rest with a manual pose toggle. No keyed animation or drivers.
move_rig(rig,1,1)
rig.data.pose_position='REST'
obj.name='Visitor V2.3 | correction study'
obj['review']='Select the temporary fit rig and switch Rest Position to Pose Position. Test only.'
rig.hide_set(True);select(obj)
for lamp in lamps+[cam]:lamp.hide_set(True)
sc.render.filepath='//review.png'
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'visitor_v2_corrected.blend'),relative_remap=False)
rig.data.pose_position='POSE'
for lamp in lamps+[cam]:lamp.hide_set(False)
def still(name,c,scale,angle,width,height,material=None,denoise=False,elev=0):
    sc.cycles.samples=7
    sc.cycles.use_denoising=denoise
    shot(name,c,scale,angle,width,height,material,elev)
neutral=(0,0,1.075);posed=(0,-.20,1.014)
for name,angle in [('signature_front',0),('signature_side',90),('signature_three_quarter',36)]:
    still(name,posed,2.23,angle,824,1050,denoise=name!='signature_side')
beam=bpy.data.lights.new('Inspection spot','SPOT')
beam.energy=16;beam.spot_size=radians(39);beam.spot_blend=.62
spot=bpy.data.objects.new('Inspection spot',beam);sc.collection.objects.link(spot)
spot.location=(.065,-1.83,1.62)
spot.rotation_euler=(V((-.087,-.635,1.565))-spot.location).to_track_quat('-Z','Y').to_euler()
still('flashlight',(-.06,-.53,1.566),.705,3,905,724,denoise=True,elev=-6)
bpy.data.objects.remove(spot,do_unlink=True)
for i in [5,10,15]:
    move_rig(rig,i/20,i/20)
    still('motion_'+str(i),(0,-.1,1.055),2.48,8,765,730)
move_rig(rig,0,0)
for name,angle in [('front',0),('side',90),('back',180),('three_quarter',34)]:
    still('neutral_'+name,neutral,2.31,angle,760,1060,denoise=name=='front')
still('face',(0,-.07,1.98),.385,6,826,930,denoise=True)
still('hair',(0,-.067,2.023),.38,66,867,800,denoise=True,elev=19)
still('hand',(.63,-.055,1.011),.386,50,700,840,denoise=True)
still('feet',(0,-.06,.132),.87,15,930,520,elev=26)
still('material',neutral,2.30,-22,820,1140)
def study_material(name,iswire=False):
    ma=bpy.data.materials.new(name);ma.use_nodes=True
    nt=ma.node_tree;shader=nt.nodes.get('Principled BSDF')
    shader.inputs['Roughness'].default_value=.8
    shader.inputs['Base Color'].default_value=(.45,.43,.41,1)
    if iswire:
        wire=nt.nodes.new('ShaderNodeWireframe');wire.use_pixel_size=True;wire.inputs[0].default_value=1.05
        mx=nt.nodes.new('ShaderNodeMixRGB')
        mx.inputs[1].default_value=(.54,.61,.64,1);mx.inputs[2].default_value=(.006,.01,.018,1)
        nt.links.new(wire.outputs[0],mx.inputs[0]);nt.links.new(mx.outputs[0],shader.inputs['Base Color'])
    return ma
wire=study_material('Loop review',True)
clay=study_material('Clay')
still('shoulder_topology',(.218,0,1.578),.567,25,915,760,wire)
still('face_clay',(0,-.07,1.98),.375,25,700,755,clay,True)
# Render exact geometry snapshots side by side, independent of rig parenting.
bpy.ops.import_scene.gltf(filepath=str(raw_path),merge_vertices=False)
raw=next(o for o in sc.objects if o.type=='MESH' and o!=obj)
raw.parent=None
height=2.13/raw.dimensions.z
raw.data.transform(Matrix.Translation((0,0,.4998357594*height)) @ Matrix.Scale(height,4))
raw.data.update()

old=bpy.data.objects.new('V2.2',before);sc.collection.objects.link(old)
obj.hide_render=True
new=bpy.data.objects.new('V2.3',m.copy());sc.collection.objects.link(new)

import zlib,struct
def readback(label,width=None,height=None):
    image=bpy.data.images.load(str(out/(label+'.png')),check_existing=False)
    image.colorspace_settings.name='Non-Color'
    if width:image.scale(width,height)
    ww,hh=image.size[:];a=np.empty(ww*hh*4,np.float32)
    image.pixels.foreach_get(a);bpy.data.images.remove(image)
    return a.reshape(hh,ww,4)[:,:,:3]
def panels(label,center,scale,width,height,override=None):
    frames=[]
    for j,member in enumerate([raw,old,new]):
        for o in [raw,old,new]:o.hide_render=o!=member
        part='part_'+label+str(j)
        still(part,center,scale,0,width,height,override)
        frames.append(readback(part))
    png(out/(label+'.png'),np.hstack(frames))
panels('comparison_neutral',neutral,2.30,586,884)
panels('comparison_face',(0,-.08,1.976),.39,490,555)
def assign(mesh,pts):
    mesh.vertices.foreach_set('co',np.asarray(pts,dtype=np.float32).ravel());mesh.update()
move_rig(rig,1,1)
assign(new.data,snapshot());assign(old.data,oldDQ)
# The raw GLB has no authored skin. Estimate an upper-body bind for comparison.
reuse('build','spine')
transforms={p.name:p.matrix@p.bone.matrix_local.inverted() for p in rig.pose.bones}
for v in raw.data.vertices:
    p=v.co.copy()
    weights=baseline(p) if (p.z>1.04 or abs(p.x)>.48) else {'hips':1}
    v.co=sum((w*(transforms[k]@p) for k,w in weights.items()),V())
raw.data.update()
panels('comparison_shoulders',(0,-.2,1.509),1.715,630,433,clay)
assign(old.data,oldLin)
panels('comparison_linear',(0,-.2,1.509),1.715,630,433,clay)
png(out/'maps.png',np.vstack([np.hstack([readback(n,640,640) for n in pair])
                           for pair in [('v23_orm','uv'),('v23_color','v23_normal')]]))
print('REVIEW DONE',flush=True)
