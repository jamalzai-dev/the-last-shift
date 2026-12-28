"""Rasterize UVs, transfer source surface colors, and synthesize micro-relief. No external dependencies."""
import zlib, struct
def png(file,arr):
    def chunk(k,b):
        return struct.pack('>I',len(b))+k+b+struct.pack('>I',zlib.crc32(k+b))
    h,w=arr.shape[:2]
    data=np.uint8(np.clip(arr[::-1]*255+.5,0,255))
    data=np.column_stack((np.zeros(h,np.uint8),data.reshape(h,-1)))
    file.write_bytes(b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>II5B',w,h,8,2,0,0,0))+chunk(b'IDAT',zlib.compress(data.tobytes(),5))+chunk(b'IEND',b''))
def pix(image):
    w,h=image.size[:];buf=np.empty(w*h*4,np.float32)
    image.pixels.foreach_get(buf)
    buf=buf.reshape(h,w,4)[:,:,:3]
    return np.where(buf<=.0031308,buf*12.92,1.055*buf**(1/2.4)-.055)
def sample(im,x,y):
    x=np.clip(x,0,im.shape[1]-1.001);y=np.clip(y,0,im.shape[0]-1.001)
    a=x.astype(int);b=y.astype(int)
    fx=(x-a)[:,None];fy=(y-b)[:,None]
    return (im[b,a]*(1-fx)+im[b,a+1]*fx)*(1-fy)+(im[b+1,a]*(1-fx)+im[b+1,a+1]*fx)*fy
idx,uv,xyz,tri,regions=arrays()
U=uv[idx]
N=2048
def raster():
    ids=np.full((N,N),-1,np.int32)
    bary=np.zeros((N,N,3),np.float32)
    layout=np.full((N,N,3),.92,np.float32)
    for i,points in enumerate(U*N-.5):
        a,b=points.min(0).astype(int)
        c,d=points.max(0).astype(int)
        grid=np.mgrid[b:d+1,a:c+1][::-1].reshape(2,-1).T
        mat=np.linalg.inv(np.column_stack((points,np.ones(3))))
        weights=grid@mat[:2]+mat[2]
        keep=np.min(weights,1)>=0
        x,y=grid[keep].T
        ids[y,x]=i;bary[y,x]=weights[keep]
        layout[y,x]=[.66,.76,.78]
    for i,points in enumerate(U*N-.5):
        for a,b in zip(points,np.roll(points,1,axis=0)):
            x,y=np.linspace(a,b,2+int(abs(b-a).max()*1.4)).round().astype(int).T
            layout[y,x]=[.12,.19,.23]
    png(out/'uv.png',layout)
    return ids,bary
def ambient():
    tree=BVHTree.FromPolygons(xyz.tolist(),tri.tolist(),all_triangles=True)
    result=[]
    for v in m.vertices:
        n=v.normal
        t=n.orthogonal().normalized();b=n.cross(t)
        base=v.co+n*.00065
        occ=0
        for j in range(40):
            a=j*2.399963;r=sqrt((j+.5)/40)
            ray=n*sqrt(1-r*r)+r*(sin(a)*b+cos(a)*t)
            dist=tree.ray_cast(base,ray,.175)[-1]
            if dist:occ+=1-dist/.175
        result.append(max(.19,1-.92*occ/40))
    return np.array(result)
def rawsetup():
    mm=raw.data
    coords=[v.co.copy() for v in mm.vertices];faces=[p.vertices[:] for p in mm.polygons]
    bvh=BVHTree.FromPolygons(coords,faces,all_triangles=True)
    T=np.array(coords)[faces]
    edge=T[:,1:]-T[:,0:1]
    inv=np.linalg.pinv(edge)
    rawuv=np.array([l.uv[:] for l in mm.uv_layers.active.data]).reshape(-1,3,2)
    img=next(n.image for n in raw.data.materials[0].node_tree.nodes if n.type=='TEX_IMAGE')
    return bvh,T,inv,rawuv,pix(img)
def nearest(v):
    tree,T,inv,rawuv,pixels=transfer
    # Nearest point on the immutable normalized TRELLIS surface.
    hits=[tree.find_nearest(p) for p in v.tolist()]
    pt=np.array([a[:] for a,_,_,_ in hits]);i=np.array([j for _,_,j,_ in hits])
    uv2=np.einsum('ij,ijk->ik',pt-T[i,0],inv[i])
    coords=rawuv[i,0]+np.einsum('ij,ijk->ik',uv2,rawuv[i,1:]-rawuv[i,0:1])
    return sample(pixels,coords[:,0]*2048-.5,coords[:,1]*2048-.5)
def cl(v):return np.clip(v,0,1)
def mix(a,b,t):return a+(b-a)*np.asarray(t)[...,None]
def paint(v,normal,kind,src):
    x,y,z=v.T;ax=np.abs(x);fg=cl(-normal[:,1]*1.65)
    def noise(freq):
        xyz=v*freq;abc=np.floor(xyz).astype(int);uvw=xyz-abc
        uvw=uvw*uvw*(3-2*uvw)
        val=np.zeros(len(x))
        for i,j,k in itertools.product((0,1),repeat=3):
            a,b,c=(abc+[i,j,k]).T
            u0,u1,u2=np.abs(uvw-[1-i,1-j,1-k]).T
            val+=rand[a%61,b%61,c%61]*(1-u0)*(1-u1)*(1-u2)
        return val
    fine=noise(335);grain=noise(130);patch=noise(39);mud=noise(12)
    patina=grain*.032+patch*.036+mud*.046+fine*.031
    weave=np.sin((x+y*.8)*2850+np.sin(z*1950)*.41)*np.sin(z*2300+x*465)
    def mask(*keys):return np.isin(kind,keys)
    torso=mask('torso')
    sleeve=mask('jacket')
    head=mask('face','hair','socket','mouth','lock')
    leg=mask('denim')
    toe=mask('foot','toe')
    jacket=sleeve|(torso&(((ax>.073+.014*np.sin((z-1.1)*6))|(y>-.07))&(z<1.777)))
    knee=((ax-.19)/.055)**2+((z-.578)/.093)**2
    exposed=leg&(((knee<1+patch*.17)&(y<-.039))|((x>0)&(z<.56+patch*.012)))
    fabric=leg&~exposed
    hair=mask('hair','lock')|(head&(z>2.075+patch*.006-.102*cl((y+.17)*6)+.007*grain+.009*np.sin(110*x)+.011*mud))
    eye=mask('socket')
    oral=mask('mouth')
    pal=np.array([.61,.475,.42])
    base=mix(np.broadcast_to(pal,src.shape),np.clip(src,[.31,.18,.15],[.81,.73,.68]),.35)
    base[jacket]=mix(np.array([.19,.19,.18]),np.minimum(src[jacket]*[.84,.9,.96],.42),.63)
    base[fabric]=mix(np.array([.133,.158,.18]),np.minimum(src[fabric]*[.81,.91,1.05],.33),.69)
    base[exposed]=mix(base[exposed],np.array([.48,.342,.285]),.40)
    # Color projection from the creator-supplied rest study, limited to its visible surfaces.
    def project(q,u,v0,amt):
        if np.any(q):
            col=sample(study,u[q],1535-v0[q])
            col=col*.895+.043
            base[q]=mix(base[q],col,amt[q])
    zc=[1.84,1.87,1.898,1.925,1.944,1.988,2.017,2.061,2.127]
    py=np.interp(z,zc,[222,209,190,173,161,133,116,78,33])
    px=515+x*np.interp(z,zc,[520,560,556,588,625,636,626,608,603])
    project(head,px,py,cl((-y-.066)*18)*cl((.094-ax)*115)*.94)
    py=np.interp(z,[1.085,1.236,1.29,1.4,1.54,1.66,1.735,1.84],[698,601,569,495,397,308,265,212])
    px=512+x*(646-40*cl((z-1.5)*4))
    project(torso|mask('neck'),px,py,cl((-y-.018)*12)*.90)
    py=np.interp(z,[1.394,1.49,1.64,1.775],[493,422,305,247])
    px=512+x*634
    project(sleeve,px,py,cl(-y*10)*.78*cl((779-px)/16)*cl((px-245)/16))
    py=np.interp(z,[.145,.32,.575,.753,1.086],[1393,1272,1020,882,694])
    px=512+np.sign(x)*(ax*677-2)
    project(fabric,px,py,cl((-y-.013)*14)*cl((ax-.046)*21)*.67)
    # Darken hair and apply wet lock definition and separation to the dental arch.
    base[hair]=mix(np.array([.066,.051,.047]),base[hair],.13)
    base[mask('lock')]=[.054,.041,.036]
    socket=((ax-.038)/.026)**2+((z-1.988-.0018*np.sign(x))/.016)**2
    base[eye]=mix(base[eye],[.022,.014,.016],cl((.79-socket[eye])*3))
    ellipse=(x/.035)**2+((z-1.898-.002*x/.035)/.021)**2
    inside=oral&(ellipse<.34)&(y>-.178)
    base[inside]*=.17
    teeth=oral&(ellipse<.59)&(ax<.022)&(np.abs(z-1.898-.002*x/.035)>.008)&(y>-.184)&(y<-.175)
    enamel=.405+.21*np.cos(x[teeth]*905)
    base[teeth]=mix(base[teeth],enamel[:,None]*[1,.84,.65],.78)
    jacket=(jacket&~torso)|(torso&(base.mean(1)<.35))
    dirt=cl((.43-z)*1.7+mud*.33+patch*.27)*~head
    base=mix(base,[.24,.19,.147],dirt*.43)
    base[fabric]*=[.69,.75,.82]
    base[jacket]*=[.71,.75,.79]
    base[hair]*=.80
    base[hair]+=np.sin((x[hair]*709+y[hair]*90+z[hair]*220)+3*mud[hair]+patch[hair])[:,None]*.022
    handzone=mask('hand','finger','skin')
    fade=cl((1.26-z)/.23)*handzone
    base*=1-fade[:,None]*[.14,.23,.26]
    # Irregular tension lines running over the back of the hands.
    metacarpal=np.sin((ax*.67-y*.74+.17*z)*199+patch*.46)
    base+=(.016*metacarpal*fade)[:,None]
    base[eye]*=(1-.32*cl((1.38-socket[eye])*1.7))[:,None]
    # Replace the flat boundary at the knees with torn denim threads and a ragged inner edge.
    tear=np.sqrt(knee)-1-grain*.06-patch*.10
    line=leg&(y<-.04)&(abs(tear)<.12)&((x<0)|(z>.557))
    base[line]=mix(base[line],[.36,.315,.269],cl(.82-abs(tear[line])*4))
    base[exposed]*=[.81,.75,.73]
    ankle=cl((.267-z)/.12)*cl((z-.05)/.084)*(x>0)
    base=mix(base,np.array([.49,.346,.298]),ankle*.85)
    base[toe]*=[.92,.88,.86]
    welt=leg&(x>0)&(z<.56+patch*.012)&(ax>.22)
    base[welt]*=1-.22*cl(1-abs(x[welt]-.245-.005*patch[welt])/.016)[:,None]*cl(1-abs(z[welt]-.39)/.11)[:,None]
    jaw=head&~hair
    base[jaw]*=[.94,.88,.85]
    # Clouding in the lateral projection softens the source chart breaks behind the temple.
    temple=cl((y+.141)*21)*cl((z-1.81)/.12)*jaw
    base=mix(base,np.array([.49,.355,.303]),.60*temple)
    ear=cl(1-((z-1.969)/.038)**2-((y+.052)/.02)**2)*head
    base*=1-ear[:,None]*[.18,.34,.33]
    # Subtle double stitching along the jacket back and worn denim pockets.
    back=cl(y*9)
    welt0=abs(ax-.119-.036*(z-1.31))
    seam0=(np.exp(-(welt0/.0026)**2)+.75*np.exp(-((welt0-.006)/.0018)**2))*back*jacket*cl((z-1.079)*50)
    base+=(.082*seam0)[:,None]
    pocket=np.maximum(abs(ax-.121)-.066,abs(z-.957+.18*abs(ax-.12))-.07)
    base+=(.095*np.exp(-(pocket/.0023)**2)*fabric*back)[:,None]
    base+=patina[:,None]*np.where(hair,.19,1)[:,None]
    base+=(jacket|fabric)[:,None]*weave[:,None]*.017
    # Authored grain, seams, folds and pores. No claim of recovered high-poly detail.
    height=.19*grain+.12*fine+.21*patch+.16*weave*(jacket|fabric)+.63*base.mean(1)
    height+=np.where(torso&~jacket,.48*np.sin(z*104-ax*31),0)
    height+=np.where(hair,.12*np.sin(x*1100+y*410+z*265+mud*5),0)
    rough=np.where(fabric,.74,np.where(jacket,.53,np.where(hair,.395,np.where(eye,.48-.19*cl(1-socket),.50))))
    rough+=.04*grain+.071*patch+.061*mud+.17*dirt
    return cl(base),height,np.clip(rough,.15,.89)
def fill(data,mask,steps):
    valid=mask.copy()
    for j in range(steps):
        for dim in (0,1):
            new=valid.copy()
            for k in (1,-1):
                take=(~valid)&np.roll(valid,k,axis=dim)
                y,x=np.where(take)
                data[y,x]=data[(y-k*(1-dim))%N,(x-k*dim)%N]
                new|=take
            valid=new
    return data
def bake():
    ids,bary=raster();A=ambient()
    np.savez_compressed(out/'transfer.npz',indices=ids,bary=bary,ao=A,uv=uv)
    y,x=np.where(ids>=0)
    normal=np.array([v.normal[:] for v in m.vertices])
    data=np.zeros((N,N,6),np.float32)
    for offset in range(0,len(x),90000):
        yy=y[offset:offset+90000];xx=x[offset:offset+90000]
        j=ids[yy,xx];b=bary[yy,xx]
        def interpolate(vals):return np.einsum('ij,ijk->ik',b,vals[tri[j]])
        pos=interpolate(xyz)
        cache=out/('source_%d.npy'%offset)
        if cache.exists() and 'reuse' in args:orig=np.load(cache)
        else:
            orig=nearest(pos)
            np.save(cache,orig)
        base,height,rough=paint(pos,interpolate(normal),regions[j],orig)
        data[yy,xx,:3]=base
        data[yy,xx,3]=height
        data[yy,xx,4]=interpolate(A[:,None])[:,0]
        data[yy,xx,5]=rough
        if offset%450000==0:print('BAKE',offset,len(x),flush=True)
    fill(data,ids>=0,7)
    png(out/'visitor_color.png',data[:,:,:3])
    png(out/'visitor_orm.png',np.dstack((data[:,:,4:],np.zeros((N,N),np.float32))))
    dy,dx=np.gradient(data[:,:,3])
    norm=np.dstack((-dx*.52,-dy*.52,np.ones_like(dx)))
    norm/=np.linalg.norm(norm,axis=2)[:,:,None]
    png(out/'visitor_normal.png',norm*.5+.5)
transfer=rawsetup()
study=pix(bpy.data.images.load(str(SRC/'references/04_visitor_v2_neutral_a_pose.png')))
rand=np.random.default_rng(447).normal(size=(61,61,61))
if args[0]=='paint':bake()
else:
    old=np.load(out/'transfer.npz')
    assert np.max(abs(old['uv']-uv))<.000001
run('review')
