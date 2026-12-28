"""Orthographic views, soft light, no post processing."""
lamps=[o for o in sc.objects if o.type=='LIGHT']
for lamp in lamps:lamp.hide_set(False)
cam=sc.camera;cam.hide_set(False)
sc.render.engine='CYCLES';sc.cycles.samples=4;sc.cycles.use_denoising=False
sc.cycles.use_adaptive_sampling=False;sc.cycles.max_bounces=1
sc.world.node_tree.nodes.get('Background').inputs[0].default_value=(.28,.295,.32,1)
sc.render.image_settings.file_format='PNG'
sc.render.image_settings.color_mode='RGB'
sc.render.resolution_percentage=100
sc.view_settings.view_transform='Standard'
def shot(name,center,scale,yaw,w,h,override=None,elev=0):
    c=V(center);A=rot('Z',yaw);cam.data.type='ORTHO'
    cam.location=c+A@rot('X',-elev)@V((0,-4,0))
    cam.rotation_euler=(c-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    for lamp,(x,y,z,power,size) in zip(lamps,[(-1.6,-1.8,1.65,75,1.55),(1.8,-1.2,.2,34,1.3),(.7,1.6,1.3,65,1)]):
        lamp.location=c+A@V((x,y,z));lamp.data.energy=power;lamp.data.size=size
        lamp.rotation_euler=(c-lamp.location).to_track_quat('-Z','Y').to_euler()
    sc.render.resolution_x=w;sc.render.resolution_y=h
    sc.view_layers[0].material_override=override
    sc.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)
if 'proof' in args:
    shot('pose',(0,-.32,1.51),1.54,0,670,520)
    shot('side',(0,-.32,1.51),1.54,47,670,520)
