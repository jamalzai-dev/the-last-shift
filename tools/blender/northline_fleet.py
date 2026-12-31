"""Generate the private F6 vehicle set. blender -b --factory-startup --python-exit-code 1 -P ... -- fresh_dir"""
from pathlib import Path
import sys, math, json, struct
import bpy, bmesh
from mathutils import Vector as V, Matrix
from math import sin, cos, pi

finish = '--finish' in sys.argv
dest = Path(sys.argv[-1])
dest.mkdir(parents=True, exist_ok=False)
opts = dict(export_format='GLB', export_yup=True, export_apply=True, export_animations=False)
assert set(opts) <= set(bpy.ops.export_scene.gltf.get_rna_type().properties.keys())
bpy.ops.wm.read_factory_settings(use_empty=True)

def material(name, hex_value, rough=.5, metal=0., alpha=1.):
    mat=bpy.data.materials.new(name)
    assert mat.node_tree is not None
    node=mat.node_tree.nodes.get('Principled BSDF')
    node.inputs['Base Color'].default_value=tuple((v/255)**2.2 for v in bytes.fromhex(hex_value))+(1.,)
    node.inputs['Metallic'].default_value=metal
    node.inputs['Roughness'].default_value=rough
    if alpha<1:
        node.inputs['Alpha'].default_value=alpha
        mat.surface_render_method='BLENDED'
    return mat

rubber=material('Tread','242428',.8)
black=material('Seal','131819',.44)
trim=material('Weather strip','3d4243',.34,.25)
metal=material('Alloy','b6b9b7',.25,.62)
seat=material('Woven cloth','5e605c',.88)
glass=material('Smoked','446978',.14,.08,.42)
red=material('Stop','ab1e19',.2)
white=material('Lens','d7e8ec',.19,.23)
amber=material('Indicator','ff8d13',.21)
plate=material('Porcelain','d7d4bf',.5)
dark=material('Floor','292c2b',.74)
# Vertices are authored in Godot coordinates. Convert to Blender on commit.
def start():
    global verts,faces,slots,indices
    verts,faces,slots,indices=[],[],[],[]

def shape(points,polygons,mat):
    start_index=len(verts)
    verts.extend(map(V,points))
    faces.extend(tuple(start_index+j for j in f) for f in polygons)
    if mat not in slots:slots.append(mat)
    indices.extend([slots.index(mat)]*len(polygons))

def loft(rings,mat):
    n=len(rings[0])
    polys=[tuple(reversed(range(n))),tuple(range((len(rings)-1)*n,len(rings)*n))]
    for j in range(len(rings)-1):
        for i in range(n):
            a,b=j*n+i,j*n+(i+1)%n
            polys.append((a,b,b+n,a+n))
    shape(sum(rings,[]),polys,mat)

def box(p,d,m,rot=0):
    r=Matrix.Rotation(rot,3,'X')
    loft([[V(p)+r@V((x*d[0]/2,y*d[1]/2,z*d[2]/2)) for x,y in [(-1,-1),(1,-1),(1,1),(-1,1)]] for z in [-1,1]],m)

def tube(a,b,r,m,n=10,end=None):
    axis=(V(b)-V(a)).normalized()
    u=axis.orthogonal().normalized()
    v=axis.cross(u)
    loft([[V(p)+size*(u*cos(2*pi*i/n)+v*sin(2*pi*i/n)) for i in range(n)]
          for p,size in [(a,r),(b,r if end is None else end)]],m)

def rim(x,y,z,r,size,m,n=24,axis='x'):
    points=[(x,y+r*sin(i*2*pi/n),z+r*cos(i*2*pi/n)) if axis=='x' else
            (x+r*cos(i*2*pi/n),y+r*sin(i*2*pi/n),z) for i in range(n)]
    for a,b in zip(points,points[1:]+points[:1]):
        tube(a,b,size,m,6)

def commit(name,pivot=(0,0,0),angle=0,bevel=.007):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([(x,-z,y) for x,y,z in (v-V(pivot) for v in verts)],[],faces)
    for m in slots:mesh.materials.append(m)
    for poly,idx in zip(mesh.polygons,indices):poly.material_index=idx
    mesh.validate()
    bm=bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if bevel:
        edges=[e for e in bm.edges if e.is_manifold and e.calc_face_angle()>1 and e.calc_length()>.09
               and all(adj.calc_length()>bevel*2.1 for v in e.verts for adj in v.link_edges)]
        bmesh.ops.bevel(bm,geom=edges,offset=bevel,segments=2,affect='EDGES',clamp_overlap=True)
    # Narrow trim can collapse at the end of a bevel. Test the actual
    # exported triangles so these slivers never contribute null normals.
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    collapsed=[f for f in bm.faces if f.calc_area()<1.e-8]
    if collapsed:
        bmesh.ops.delete(bm, geom=collapsed, context='FACES')
    bm.normal_update()
    assert all(f.normal.length>.99 for f in bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()
    uv=mesh.uv_layers.new()
    for poly in mesh.polygons:
        ax=max(range(3),key=lambda i:abs(poly.normal[i]))
        for idx in poly.loop_indices:
            v=mesh.vertices[mesh.loops[idx].vertex_index].co
            uv.data[idx].uv=(v[(ax+1)%3],v[(ax+2)%3])
    obj=bpy.data.objects.new(name,mesh)
    obj.location=(pivot[0],-pivot[2],pivot[1])
    obj.rotation_euler.z=angle
    bpy.context.collection.objects.link(obj)
    start()
    return obj

def wheel(x,z,r,sign):
    y=r
    def disc(a,b,rad,m,end=None):
        tube((x+a*sign,y,z),(x+b*sign,y,z),rad,m,32,end)
    disc(-.114,.077,r,rubber)
    disc(.077,.111,r,rubber,r-.035)
    disc(.112,.118,r*.68,metal)
    disc(.119,.123,r*.56,black)
    disc(.125,.155,r*.18,metal)
    rim(x+.113*sign,y,z,r*.8,.004,trim)
    for i in range(6):
        a=i*pi/3
        tube((x+.134*sign,y,z),(x+.13*sign,y+r*.595*sin(a),z+r*.595*cos(a)),.04,metal,6,.025)
        tube((x+.155*sign,y+.032*sin(a),z+.032*cos(a)),(x+.162*sign,y+.032*sin(a),z+.032*cos(a)),.007,black,6)

def vehicle(name,colour,L,W,H,front,back,axle,r):
    if finish and name not in ('saloon','wreck'):return
    start()
    crash=name=='wreck'
    van=name=='courier'
    truck=name=='pickup'
    sedan=name in ['wreck','saloon']
    paint=material(name+' mica',colour,.24,.39)
    belt=.93 if sedan or name=='hatch' else 1.1
    sill=.24 if not truck else .35
    if finish:
        paint.node_tree.nodes.get('Principled BSDF').inputs['Coat Weight'].default_value=.35
        glass.node_tree.nodes.get('Principled BSDF').inputs['Alpha'].default_value=.32
    # Separate arches, tapered waist and rolled shoulder.
    box((0,sill+.102,0),(W*1.47,.205,L*1.92),dark)
    for side in [-1,1]:
        wheel((W-.096)*side,axle,r,side)
        wheel((W-.096)*side,-axle,r,side)
        zs=[-L,-L+.13,-L+.3,L-.3,L-.13,L]
        for z in [axle,-axle]:
            zs.extend(z+(r+.055)*cos(i*pi/16) for i in range(17))
        if finish:
            zs.extend(side_z*(L-.05*i) for i in range(1,11) for side_z in (-1,1))
        rings=[]
        for z in sorted(set(zs)):
            dz=abs(abs(z)-axle)
            low=r+math.sqrt(max(0,(r+.055)**2-dz**2)) if dz<=r+.0551 else sill
            x=W-max(0,abs(z)-L+.27)**2*1.7
            high=belt-.12*max(0,abs(z)-L+.65)
            if crash and z>axle and side==1:
                high+=.09*sin(z*33)
                x-=.085
            # Leave an actual opening in the damaged driver's flank.
            if crash and side==1 and -.32<z<.88:high=low+.13
            section=[(-.19,low),(-.04,low),(0,low+.06),(.01,high-.08),(-.035,high),(-.19,high)]
            if finish:
                section=[(-.19,low),(-.04,low),(-.014,low+.025),(0,low+.06),
                         (.012,high-.096),(.007,high-.056),(-.007,high-.024),
                         (-.031,high-.006),(-.063,high+.005),(-.19,high)]
            rings.append([(side*(x+dx),y,z) for dx,y in section])
        if crash and side==1:
            rings=[row for row in rings if not -.32<row[0][2]<.88]
            j=next(i for i,row in enumerate(rings) if row[0][2]>.88)
            def cut(row,z):return [(x,y,z) for x,y,_ in row]
            loft(rings[:j]+[cut(rings[j-1],-.32)],paint)
            loft([cut(rings[j],.88)]+rings[j:],paint)
        else:loft(rings,paint)
        for center in [axle,-axle]:
            arc=[(side*(W+.013),r+(r+.06)*sin(i*pi/16),center+(r+.06)*cos(i*pi/16)) for i in range(17)]
            for a,b in zip(arc,arc[1:]):tube(a,b,.018,trim,6)
        box((side*W,sill+.06,0),(.058,.105,2*(axle-r-.09)),trim)
        if truck:
            box((side*(W-.09),belt,-(L-back)/2),(.17,.05,L+back),trim)
        if van:
            loft([[(side*(W+.009),belt-.08,z),(side*(W+.012),H-.16,z),
                   (side*(W-.07),H,z),(side*(W-.23),H,z),(side*(W-.18),belt-.08,z)] for z in [back-.01,-.32]],paint)
            for dy in [1.29,1.99]:
                box((side*(W+.026),dy,-1.45),(.04,.033,1.94),trim)
            for z in [-2.39,-1.34,-.51]:
                box((side*(W+.02),1.625,z),(.044,.749,.032),trim)
            box((side*(W+.034),1.32,-.56),(.064,.114,.243),black)
            box((side*(W+.067),1.33,-.56),(.044,.043,.168),metal)
            box((side*(W+.025),1.13,-1.16),(.01,.134,1.6),amber)
            box((side*(W+.03),1.46,-1.31),(.025,.034,1.85),trim)
        else:
            if not truck:
                for z in [-.38,back+.2]:
                    box((side*(W+.012),(sill+belt)/2,z),(.01,belt-sill,.015),black)
                box((side*(W+.037),belt-.145,-.94),(.05,.045,.16),trim)
    for side in [-1,1]:
        for z0,z1 in ([(-axle+r+.06,-.32)] if crash and side==1 else [(-axle+r+.06,axle-r-.06)]):
            box((side*(W+.013),sill+.221,(z0+z1)/2),(.035,.054,z1-z0),trim)
            box((side*(W+.033),sill+.237,(z0+z1)/2),(.008,.009,z1-z0),metal)
        tube((side*(W-.01),belt-.02,back+.026),(side*(W-.01),belt-.02,-.32),.018,trim)
        if truck:
            tube((side*(W-.087),belt+.093,-L+.11),(side*(W-.087),belt+.093,back-.12),.04,metal)
        if name=='hatch':
            a,b=front-.59,back+.17
            tube((side*(W-.273),H+.107,b+.03),(side*(W-.273),H+.107,a-.06),.024,metal)
            for z in [a-.15,b+.15]:box((side*(W-.273),H+.05,z),(.082,.117,.16),black)
    for s in [-1,1]:
        nose=s==1
        z=s*L-(.23 if crash and nose else 0)
        loft([[(-W+w,sill+.14,zz),(-W+w,belt-.224,zz),(-W+.17+w,belt-.096,zz),(W-.17-w,belt-.096,zz),(W-w,belt-.224,zz),(W-w,sill+.14,zz)] for zz,w in [(z-s*.31,.067),(z-s*.096,.089),(z-s*.02,.144)]],paint)
        loft([[(-W+w,sill,zz),(-W+w-.014,sill+.13,zz),(-W+w,sill+.21,zz),(W-w,sill+.21,zz),(W-w+.014,sill+.13,zz),(W-w,sill,zz)] for zz,w in [(z-s*.252,.014),(z-s*.036,.056),(z+s*.045,.151)]],trim)
        box((0,sill+.175,z+s*.042),(W*1.72,.025,.02),metal)
        box((0,belt-.28,z+s*.004),(.84,.225,.04),black)
        if nose:
            for i in range(5):box((0,belt-.37+i*.043,z+.031),(.81,.012,.022),metal)
        box((0,sill+.09,z+s*.052),(.46,.125,.025),plate)
        for i in range(7):box((-.15+i*.05,sill+.09,z+s*.068),(.028,.065,.007),trim)
        for side in [-1,1]:
            m=black if crash and side==1 and nose else white if nose else red
            box((side*(W-.292),belt-.206,z),(.38,.155,.055),trim)
            box((side*(W-.29),belt-.206,z+s*.03),(.344,.123,.031),m)
            for i in range(4):
                box((side*(W-.42+.08*i),belt-.21,z+s*.048),(.008,.106,.008),metal if m==white else trim)
            box((side*(W-.11),belt-.21,z),(.082,.135,.06),amber)
    # Separate segmented hood. Bunched steel and missing glass at the point of impact.
    rings=[]
    for i in range(10):
        t=i/9
        z=front+(L-front-.048)*t
        w=W-.045-.09*t**3
        y=belt-.11*t*t
        if crash:y+=.24*sin(pi*t)*sin(7*pi*t)**2
        rings.append([(a*w,y+b,z-(.28*t*t*(a+.95)/2 if crash else 0))
            for a,b in [(-1,-.09),(-1,0),(-.63,.032),(0,.045),(.63,.032),(1,0),(1,-.09)]])
    loft(rings,paint)
    a=front-(.45 if van else .59)
    b=back+(.59 if sedan else .17)
    def pane(s,low,high):
        def corners(y,z,w):return [(-w,y,z),(w,y,z)]
        loft([corners(belt,low+e,W-.074)+list(reversed(corners(H-.03,high+e,W-.194))) for e in [-.009,.009]],glass)
        for sign in [-1,1]:tube((sign*(W-.067),belt,low),(sign*(W-.18),H,high),.061,paint,8)
    pane(1,front,a)
    if not van:pane(-1,back,b)
    for i in [-1,1]:
        tube((.57*i,belt+.02,front+.026),(.57*i-.48,belt+.092,front-.045),.013,black)
    if crash:
        for i in range(11):
            def crack(t):
                u=.43+.34*t*sin(i*5.3)
                return (.3+.28*t*cos(i*5.3),belt+(H-belt-.03)*u,front+(a-front)*u+.019)
            tube(crack(0),crack(.37),.006,white,5)
            tube(crack(.37),crack(1),.004,white,5)
            tube(crack(.61),V(crack(.61))+V((.054,-.026,.033)),.0025,white,5)
    if finish:
        roof=[]
        for i in range(9):
            t=i/8
            w=W-.16+.026*sin(t*pi)
            z=b-.03+(a-b+.07)*t
            h=H+.026*sin(t*pi)
            roof.append([(u*w,h+dy,z) for u,dy in [
                (-1,-.049),(-1,-.01),(-.98,.014),(-.92,.032),(-.71,.047),
                (0,.056),(.71,.047),(.92,.032),(.98,.014),(1,-.01),(1,-.049)]])
        loft(roof,paint)
        for side in [-1,1]:
            tube((side*(W-.16),H-.036,b),(side*(W-.16),H-.036,a),.019,trim)
            tube((side*(W-.05),belt+.017,back+.05),(side*(W-.05),belt+.017,-.32),.013,metal)
            tube((side*(W-.047),belt,back+.19),(side*(W-.17),H-.03,b+.16),.024,black)
            box((side*.405,.794,-.137),(.466,.372,.024),dark,.12)
            for offset in [-.097,.097]:
                tube((side*.405+offset,1.02,-.258),(side*.405+offset,1.16,-.285),.011,metal)
        if crash:
            for i in range(8):
                u=i/7
                tube((.25+u*.51,belt+.012,front+.17),(.28+u*.54,belt+.04+.11*sin(i),front+.39),.012,trim,6)
    else:loft([[(-w,H-.045,z),(-w,H,z),(-w*.7,H+.045,z),(w*.7,H+.045,z),(w,H,z),(w,H-.045,z)] for w,z in [(W-.16,b-.03),(W-.14,(a+b)/2),(W-.16,a+.04)]],paint)
    for side in [-1,1]:
        if not truck and not van:
            loft([[(side*(W-.036+e),belt,-.325),(side*(W-.036+e),belt,back),
                   (side*(W-.176+e),H-.038,b),(side*(W-.176+e),H-.038,-.325)] for e in [0,.014]],glass)
        tube((side*(W-.04),belt,-.335),(side*(W-.17),H,-.335),.052,black)
        for z in [0,-.86] if sedan else [0]:
            box((side*.405,.5,z),(.54,.18,.51),seat)
            box((side*.405,.78,z-.237),(.53,.61,.13),seat,.12)
            box((side*.405,1.16,z-.285),(.29,.196,.128),seat)
    box((0,belt-.11,front-.1),(W*1.7,.24,.33),dark)
    rim(.43,belt-.042,front-.39,.185,.019,black,20,'z')
    tube((.43,belt-.042,front-.39),(.43,belt-.08,front),.057,black)
    if truck:
        box((0,.69,-1.46),(1.53,.04,1.94),black)
        for i in range(-6,7):box((i*.11,.72,-1.46),(.04,.03,1.9),trim)
        box((0,.79,back),(1.64,.62,.15),paint)
    commit('Body')
    box((-.41,belt-.132,front-.277),(.53,.17,.033),trim)
    box((-.41,belt-.099,front-.303),(.115,.024,.023),metal)
    commit('Glovebox',(-.41,belt-.219,front-.293))
    for side in [-1,1]:
        if side==1 and crash:
            box((W-.073,(sill+belt)/2,.28),(.147,belt-sill,1.2),paint)
            box((W-.16,(sill+belt)/2,.28),(.048,belt-sill-.04,1.1),trim)
        else:
            for z in [-.32,front-.04]:
                box((side*(W+.013),(sill+belt)/2,z),(.015,belt-sill,.015),black)
        tube((side*(W-.023),belt,-.323),(side*(W-.023),belt,front-.03),.022,trim)
        tube((side*(W-.023),belt,-.317),(side*(W-.16),H-.04,-.317),.024,trim)
        if crash and side==1:
            box((W+.012,sill+.221,.28),(.023,.057,1.168),trim)
            for j in range(6):
                tube((W+.018,.48+j*.017,.085),(W+.021,.515+j*.015,.25+j*.046),.004,metal,5)
        box((side*(W+.03),belt-.13,-.18),(.055,.039,.156),trim)
        loft([[(side*(W-.04+e),belt,-.312),(side*(W-.04+e),belt,front-.05),
               (side*(W-.176+e),H-.038,a),(side*(W-.176+e),H-.038,-.312)] for e in [0,.012]],glass)
        tube((side*W,belt,front-.13),(side*(W+.14),belt+.1,front-.17),.033,black)
        box((side*(W+.166),belt+.112,front-.18),(.17,.108,.114),trim)
        box((side*(W+.166),belt+.112,front-.24),(.146,.083,.008),metal)
        commit('DriverDoor' if side==1 else 'PassengerDoor',(side*W,belt,.88 if crash else front),-1.14 if side==1 and crash else 0)
    if van:
        for side in [-1,1]:
            box((side*.489,1.304,back-.08),(.952,1.72,.128),paint)
            box((side*.462,1.631,back-.15),(.728,.663,.037),trim)
            box((side*.462,1.631,back-.173),(.66,.598,.023),dark)
            box((side*.462,1.874,back-.19),(.664,.047,.019),metal)
            for y in [.76,1.84]:
                box((side*.892,y,back-.167),(.136,.081,.07),metal)
            for y in [.57,1.1]:
                box((side*.464,y,back-.153),(.697,.027,.026),trim)
            box((side*.212,1.18,back-.164),(.208,.085,.05),black)
            box((side*.462,.681,back-.16),(.598,.062,.034),amber)
            box((side*.94,1.217,back-.189),(.081,.351,.058),red)
        box((0,2.08,back-.167),(.5,.073,.04),red)
        box((0,.383,back-.133),(1.86,.164,.327),black)
        box((0,.413,back-.316),(.472,.124,.046),plate)
        box((0,1.298,back-.159),(.029,1.677,.036),black)
    elif truck:box((0,belt-.035,-L+.065),(1.81,.17,.131),paint)
    elif finish:
        loft([[(w*(W-.04-.076*t*t),belt+dy-.071*t*t,back-(L+back)*t) for w,dy in
               [(-1,-.091),(-1,-.032),(-.957,.008),(-.78,.023),(0,.029),
                (.78,.023),(.957,.008),(1,-.032),(1,-.091)]] for t in (0,.33,.68,.92,1)],paint)
        box((0,belt-.104,-L-.008),(.322,.031,.026),trim)
    else:box((0,belt-.04,(back-L)/2),(W*1.9,.102,L+back),paint)
    commit('Trunk',(0,belt,back))
    if finish:name+='_final'
    path=dest/(name+'.glb')
    bpy.ops.wm.save_as_mainfile(filepath=str(dest/(name+'.blend')))
    bpy.ops.export_scene.gltf(filepath=str(path),**opts)
    raw=path.read_bytes()
    doc=json.loads(raw[20:20+struct.unpack_from('<I',raw,12)[0]])
    tris=sum(doc['accessors'][p['indices']]['count']//3 for mesh in doc['meshes'] for p in mesh['primitives'])
    print('FLEET',name,tris,len(doc['meshes']),len(doc['materials']))
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()

vehicle('hatch','317e80',2.03,.87,1.46,.95,-1.91,1.27,.309)
vehicle('courier','e7e3cd',2.58,.997,2.19,1.77,-2.49,1.61,.36)
vehicle('saloon','704138',2.32,.91,1.39,.94,-1.64,1.4,.314)
vehicle('pickup','b37b3b',2.57,.988,1.74,1.07,-.49,1.57,.38)
vehicle('wreck','888e92',2.26,.899,1.42,.89,-1.63,1.39,.323)
