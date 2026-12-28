"""Consolidate the material and produce evidence under neutral and moving illumination."""
def material(label):
    mat=bpy.data.materials.new(label);mat.use_nodes=True
    nt=mat.node_tree;bs=nt.nodes.get('Principled BSDF')
    return mat,nt,bs
mat,nt,bs=material('Roadside | skin, wet canvas and denim')
obj.data.materials.append(mat)
bs.inputs['Specular IOR Level'].default_value=.24
def node(kind,x,y):
    n=nt.nodes.new(kind);n.location=(x,y)
    return n
def texture(label,y):
    tex=node('ShaderNodeTexImage',-980,y)
    img=bpy.data.images.load(str(out/('visitor_'+label+'.png')))
    if label!='color':img.colorspace_settings.name='Non-Color'
    img.pack();img.filepath='//../textures/'+img.name
    tex.image=img
    return tex.outputs['Color']
base=texture('color',380);orm=texture('orm',30);nrm=texture('normal',-350)
split=node('ShaderNodeSeparateColor',-625,30)
nt.links.new(orm,split.inputs['Color'])
for i,k in [(1,'Roughness'),(2,'Metallic')]:nt.links.new(split.outputs[i],bs.inputs[k])
mixnode=node('ShaderNodeMixRGB',-515,330);mixnode.blend_type='MULTIPLY';mixnode.inputs[0].default_value=.68
nt.links.new(base,mixnode.inputs[1]);nt.links.new(split.outputs[0],mixnode.inputs[2])
nt.links.new(mixnode.outputs[0],bs.inputs['Base Color'])
n=node('ShaderNodeNormalMap',-490,-290);nt.links.new(nrm,n.inputs['Color']);nt.links.new(n.outputs[0],bs.inputs['Normal'])
clay,tree,diff=material('Neutral gray');diff.inputs['Base Color'].default_value=(.38,.36,.33,1);diff.inputs['Roughness'].default_value=.72
wire,tree,diff=material('Edge flow')
wf=tree.nodes.new('ShaderNodeWireframe');wf.use_pixel_size=True;wf.inputs[0].default_value=.92
mx=tree.nodes.new('ShaderNodeMixRGB');mx.inputs[1].default_value=(.54,.65,.73,1);mx.inputs[2].default_value=(.009,.012,.02,1)
tree.links.new(wf.outputs[0],mx.inputs[0]);tree.links.new(mx.outputs[0],diff.inputs['Base Color'])
studio()
quick='preview' in args
sc.cycles.samples=3 if quick else 8
sc.view_settings.view_transform='Standard'
sc.cycles.use_denoising=False
sc.cycles.max_bounces=1
sc.cycles.use_adaptive_sampling=not quick
sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.21,.22,.24,1)
def frame(*a,**kw):
    opts=list(a)
    factor=.54 if quick else .77
    sc.cycles.use_denoising=not quick and opts[0] in ('face','signature_front','signature_three_quarter','neutral_front','flashlight','hands','face_clay')
    opts[4]=int(opts[4]*factor);opts[5]=int(opts[5]*factor)
    shot(*opts,**kw)
frame('neutral_front',(0,0,1.065),2.32,0,1072,1480)
frame('face',(0,-.08,1.968),.373,10,970,1080)
if not quick:
    frame('neutral_side',(0,0,1.065),2.32,90,1072,1480)
    frame('neutral_back',(0,0,1.065),2.32,180,1072,1480)
    frame('neutral_three_quarter',(0,0,1.065),2.32,37,1072,1480)
    frame('hands',(.63,-.056,1.012),.38,51,920,1070)
    frame('feet',(0,-.061,.123),.89,11,1320,620,elev=29)
    frame('clay',(0,0,1.065),2.32,25,1072,1480,clay)
    frame('face_clay',(0,-.08,1.972),.37,37,970,1080,clay)
    frame('wireframe',(0,0,1.065),2.32,0,1480,2048,wire)
    frame('shoulder_wire',(.216,0,1.58),.54,20,1120,1050,wire)
    frame('elbow_wire',(.411,0,1.39),.34,41,1050,1050,wire)
    frame('material_left',(0,-.038,1.59),1.25,2,1010,1120,key=-1)
    frame('material_right',(0,-.038,1.59),1.25,2,1010,1120,key=1)
    raw.hide_render=False;raw.location.x=-.795
    # Snapshot avoids moving the skinned object relative to its armature.
    twin=bpy.data.objects.new('rest proof',obj.data);sc.collection.objects.link(twin)
    twin.location.x=.795;obj.hide_render=True
    shot('comparison',(0,0,1.067),3.23,0,1350,994)
    bpy.data.objects.remove(twin,do_unlink=True)
    raw.hide_render=True;raw.location.x=0;obj.hide_render=False
    for j in range(1,4):
        move_rig(rigobj,j/4,j/4)
        frame('transition_'+str(j),(0,0,1.04),2.53,15,1040,1000)
move_rig(rigobj,1,1)
frame('signature_front',(0,0,1.016),2.27,0,1190,1400)
frame('signature_three_quarter',(0,-.12,1.016),2.32,38,1190,1400)
if not quick:
    frame('signature_side',(0,-.21,1.016),2.32,90,1190,1400)
    # A soft ambient fill is retained so the beam never hides the jaw or jacket.
    beam=bpy.data.lights.new('Handheld','SPOT');beam.energy=15;beam.spot_size=radians(49);beam.spot_blend=.66
    beamo=bpy.data.objects.new('Handheld',beam);sc.collection.objects.link(beamo)
    beamo.location=(.065,-1.83,1.62)
    beamo.rotation_euler=(V((-.083,-.655,1.55))-beamo.location).to_track_quat('-Z','Y').to_euler()
    sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.08,.095,.12,1)
    frame('flashlight',(-.039,-.5,1.53),1.04,4,1380,1000,elev=-7)
    bpy.data.objects.remove(beamo,do_unlink=True)
    sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.21,.22,.24,1)
    sc.view_layers[0].material_override=None
    for ob in lamps+[sc.camera]:ob.hide_set(True)
    bpy.data.objects.remove(raw,do_unlink=True)
    for e in list(sc.objects):
        if e.type=='EMPTY':bpy.data.objects.remove(e,do_unlink=True)
    rigobj.data.pose_position='REST';rigobj.hide_set(True)
    select(obj)
    for screen in bpy.data.screens:
        for area in screen.areas:
            if area.type=='VIEW_3D':
                view=area.spaces.active;view.region_3d.view_location=(0,0,1.08)
                view.region_3d.view_distance=3.4;view.region_3d.view_rotation=Quaternion((1,0,0),pi/2)
                view.shading.type='SOLID';view.shading.color_type='TEXTURE'
                view.overlay.show_floor=False
    nt.nodes.active=base.node
    obj['review']='Temporary dual-quaternion test only. Set armature data from Rest Position to Pose Position for signature.'
    sc.render.filepath='//review.png'
    bpy.context.preferences.filepaths.save_version=0
    bpy.ops.wm.save_as_mainfile(filepath=str(out/'visitor_v2_refined.blend'),relative_remap=False)
