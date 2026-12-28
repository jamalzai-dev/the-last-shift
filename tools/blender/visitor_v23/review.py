run('lights')
sc.cycles.samples=6
if 'panels' in args:
    import ast
    script=ast.parse((HERE/'gallery.py').read_text(encoding='utf-8-sig'))
    script.body=[n for n in script.body if isinstance(n,ast.FunctionDef) and n.name in ('still','study_material')]
    exec(compile(script,'gallery.py','exec'))
    neutral=(0,0,1.075)
    clay=study_material('Clay')
    move_rig(rig,0,0)
    text=(HERE/'gallery.py').read_text(encoding='utf-8-sig')
    exec(compile(text[text.index('bpy.ops.import_scene.gltf'):],'comparisons','exec'))
elif 'preview' in args:
    shot('posed',(0,-.28,1.45),1.53,0,670,570)
    move_rig(rig,0,0)
    shot('head',(0,-.075,1.978),.39,11,510,535)
    shot('body',(0,0,1.074),2.32,0,550,792)
else:run('gallery')
