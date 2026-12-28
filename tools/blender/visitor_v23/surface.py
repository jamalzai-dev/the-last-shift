"""Selective surface reprojection onto the retained atlas. Input pixels explicitly read as codes."""
import struct,zlib
helpers=ast.parse((OLD/'bake.py').read_text(encoding='utf-8-sig'))
helpers.body=[n for n in helpers.body if isinstance(n,ast.FunctionDef) and n.name in ('raster','cl','mix','ambient','fill','png')]
exec(compile(helpers,'bake.py','exec'),globals())
N=2048
def codes(path):
    img=bpy.data.images.load(str(path),check_existing=False)
    img.colorspace_settings.name='Non-Color'
    w,h=img.size[:];buf=np.empty(w*h*4,np.float32);img.pixels.foreach_get(buf)
    bpy.data.images.remove(img)
    return buf.reshape(h,w,4)[:,:,:3].copy()
def source(label):return codes(SRC/'textures'/('visitor_'+label+'.png'))
xyz=np.array([v.co[:] for v in m.vertices])
tri=Tall
if (out/'cache.npz').exists():
    saved=np.load(out/'cache.npz')
    assert np.array_equal(saved['xyz'],xyz) and np.array_equal(saved['uv'],uv)
    rasterId=saved['ids'];bary=saved['b'];ao=saved['ao']
else:
    rasterId,bary=raster()
    ao=ambient()
    np.savez(out/'cache.npz',ids=rasterId,b=bary,ao=ao,xyz=xyz,uv=uv)
base=source('color');normal=source('normal');orm=source('orm')
concept=codes(SRC/'references/03_visitor_v2_concept_sheet.png')
study=codes(SRC/'references/04_visitor_v2_neutral_a_pose.png')
srcTags=np.r_[regions,np.full(len(xyz)-nbase,'lock')]
normals=np.array([v.normal[:] for v in m.vertices])
# Local nail beds follow the dorsal surface of each tip in rest coordinates.
nails=np.zeros(len(xyz))
for group in obj.vertex_groups:
    if not group.name.startswith('tipdigit'):continue
    ids=[v.index for v in m.vertices if any(g.group==group.index and g.weight>.98 for g in v.groups)]
    pts=xyz[ids];s=np.sign(np.mean(pts[:,0]))
    end=pts[-1]
    unit=V((s*.73,-.68,.20)).normalized()
    for ix in ids:
        q=xyz[ix]
        dist=np.linalg.norm(q-end)
        nails[ix]=exp(-((dist-.014)/.012)**2)*sat((V(normals[ix]).dot(unit)-.25)*2)
# Toe tips use the same approach with the upper foot as normal reference.
for i,id in enumerate(sid):
    if 0<basepts[i,2]<.052 and basepts[i,1]<-.142:
        nails[i]=sat((basepts[i,2]-.024)/.01)*sat((normals[i,2]-.4)*2)*sat((-basepts[i,1]-.161)/.035)
height=np.zeros((N,N),np.float32)
Y,X=np.where(rasterId>=0)
for offset in range(0,len(Y),100000):
    yy=Y[offset:offset+100000];xx=X[offset:offset+100000]
    A=rasterId[yy,xx];ids=tri[A];B=bary[yy,xx]
    def interp(vals):return np.einsum('ij,ijk->ik',B,vals[ids])
    x,y,z=interp(xyz).T
    nx,ny,nz=interp(normals).T
    u=abs(x);s=np.sign(x)
    tag=srcTags[ids[:,0]];front=cl((-y-.025)*12)
    C0=base[yy,xx].copy().astype(float)
    L=C0.mean(1)
    k=orm[yy,xx,1]
    cloth=(tag=='jacket')|((tag=='torso')&((u>.072+.011*np.sin(z*13))|(y>-.07))&(z<1.776))
    denim=(tag=='legs')&(z>.146)&((x<0)|(z>.55))
    side=cl((u-.175)*6)
    face=np.isin(tag,['face','socket','mouth'])
    lock=tag=='lock'
    hair=lock|(face&(z>2.072-.111*cl((y+.171)*6.7)+.011*np.sin(96*x)+.004*np.cos(477*x+35*y)))
    h0=base[yy,xx].mean(1)
    ridge=np.sin(318*x+72*z)*np.sin(336*z-71*y)
    # Preserve the transfer's large folds while suppressing changes in tone from the source charts.
    c=mix(C0,C0.mean(1)[:,None]*[1.11,.98,.93],.33)
    c*=np.array([.99,.96,.93])
    c[cloth]=(.20+.58*L[cloth,None])*np.array([.44,.465,.46])
    c[denim]=(.115+.59*L[denim,None])*np.array([.47,.552,.627])
    rough=np.clip(.505+(k-.49)*.44,.39,.64)
    rough[denim]=.68+.1*(k[denim]-.5)
    rough[cloth]=.49+.18*(k[cloth]-.48)
    # Neutral study landmarks drive jacket pockets, seam edges, open placket and ribs.
    cuff=tag=='jacket'
    def stamp(mask,img,xp,yp,strength,tint):
        rawcolor=sample(img,xp[mask],img.shape[0]-1-yp[mask])
        col=rawcolor*tint
        # Gate the gray background at the outer silhouette of the neutral sheet.
        outdoor=(denim|cuff)[mask]
        fade=cl((.53-rawcolor.mean(1))/.18)
        c[mask]=mix(c[mask],col,strength[mask]*np.where(outdoor,fade,1.))
    up=tag=='torso'
    yp=np.interp(z,[1.065,1.22,1.31,1.49,1.595,1.71,1.795,1.848],[716,598,547,414,351,274,222,201])
    xp=512+x*(658+32*cl((z-1.41)*4))
    stamp(up,study,xp,yp,cl((-y-.025)*14)*.86*cl((1.792-z)*18),[1.02,1.01,1])
    # Project the reference's crumpled cloth panel around the back of each sleeve.
    # Keep the angular mapping continuous over the high-stretch underarm zone.
    caxis=.569*(u-.232)-.822*(z-1.641)
    across=.822*(u-.232)+.569*(z-1.641)
    sx0=512+s*(203+327*caxis+300*across)
    sy0=327+587*caxis+113*across
    stamp(cuff,study,sx0,sy0,.64*cl((caxis+.05)*13),[.87,.91,.94])
    xp=512+x*661;yp=np.interp(z,[1.37,1.49,1.646,1.762],[512,421,303,243])
    stamp(cuff,study,xp,yp,cl(-ny)*.68*cl((.389-u)*17),[.91,.925,.95])
    xp=512+x*668;yp=np.interp(z,[.144,.284,.56,.72,.85,1.08],[1394,1294,1020,902,809,700])
    leg=(tag=='legs')&(z>.16)
    tear=np.sqrt(((u-.19)/.061)**2+((z-.57)/.111)**2)+.052*np.sin(x*355)+.033*np.sin(z*507+x*13)
    edge=leg&(y<-.04)&(tear<1.07)
    stamp(denim|edge,study,xp,yp,cl(-ny*1.65)*cl((-y-.022)*19)*.88*cl((u-.055)*16),[.87,.93,1.05])
    worn=edge&(tear>.89)
    c[worn]=mix(c[worn],.34*np.array([1,.92,.83]),.45+.31*ridge[worn])
    rough[edge]=.53
    # Distressed outer seam along both thighs from hip to cuff.
    seam=cl(1-abs(y-.01-.02*np.sin(4*z))/.006)*cl((abs(nx)-.67)*5)*denim
    c=mix(c,[.31,.30,.265],seam*.56)
    c[denim]=np.minimum(c[denim],[.43,.435,.47])
    # Shape the wet band at the damaged sleeve and trouser hem.
    band=cl(1-abs(.554-z+.012*np.sin(x*212)+.009*np.sin(y*294))/.032)*(x>0)*(tag=='legs')
    c=mix(c,[.11,.12,.134],band*.64)
    skin=np.isin(tag,['skin','hand'])|((tag=='legs')&~denim)
    c[skin]=mix(c[skin],np.array([.48,.356,.31]),.27)
    c[skin]*=np.clip((1-.08*np.sin(82*z+73*u)-.04*np.sin(137*(y+z)))[skin,None],.87,1.1)
    # Nail and knuckle differentiation is surface shading only.
    nail=interp(nails[:,None])[:,0]
    c=mix(c,[.625,.526,.431],cl(nail*1.35)*.88)
    rough-=.122*nail
    c=mix(c,[.64,.55,.46],cl(nail*1.64)*.52)
    # Align the tilted close portrait from the supplied sheet to brow, nose and open jaw.
    xf=x*1085
    yf=np.interp(z,[1.845,1.867,1.898,1.936,1.955,1.988,2.02,2.066,2.13],[148,121,95,57,37,0,-34,-84,-154])
    xp=191+.943*xf-.33*yf;yp=239+.333*xf+.943*yf
    fweight=cl((-y-.104)*18)*cl((.084-u)*53)*cl((z-1.848)*44)
    portrait=sample(concept,xp,1023-yp)
    portrait=np.minimum(.89,portrait*[1.19,1.16,1.13]+[.058,.043,.042])
    c[face]=mix(c[face],portrait[face],fweight[face]*.86)
    # The close portrait has a different jaw angle. Anchor the mouth to the neutral
    # sheet instead to prevent a second set of teeth above the modeled opening.
    lower=cl((1.943-z)/.018)*cl((z-1.843)/.022)*cl((.078-u)/.042)*cl((-y-.1)*19)*face
    oralphoto=sample(study,513+566*x,1535-(190-733*(z-1.898-.003*x/.035)))
    c=mix(c,oralphoto*[.99,.937,.923]+.026,lower)
    # Real cavity shading follows the new lip and lid rings.
    eye=((u-.038)/.024)**2+((z-1.988-s*.002)/.012)**2
    aperture=cl((1.13-eye)*2.12)*(tag=='socket')
    c=mix(c,[.039,.028,.031],aperture)
    rough=.56*aperture+(1-aperture)*rough
    mouth=(tag=='mouth')
    delta=(z-1.898-.003*x/.035)
    cavity=(x/.037)**2+(delta/.0167)**2
    lip=cl(1-abs(cavity-.86)*2.9)*mouth
    c=mix(c,[.218,.088,.071],.43*lip)
    c=mix(c,[.054,.021,.021],cl((.68-cavity)*5)*mouth)
    tooth=cl(1-abs(abs(delta)-.0096-.0013*np.sin(562*x))/.0045)*cl((.023-u)*230)*mouth
    enamel=(.45+.141*np.cos(x*844)+.053*np.sin(x*402))[:,None]*[1,.826,.629]
    c=mix(c,enamel,tooth)
    # Dark irregular scalp with directional highlights from roughness and normals.
    fibre=np.sin(1170*x+520*y+z*516+np.sin(x*49)*8)
    c[hair]=(.072+.016*fibre[hair,None]+.024*ridge[hair,None])*[1,.89,.82]
    c[lock]=(.066+.019*ridge[lock,None])*[1,.88,.85]
    rough[hair]=.573+.061*ridge[hair]+.036*fibre[hair]
    c[cloth]*=.94
    rough[cloth]+=.065
    # Preserve moderate dirt near the ground and make the coarse fabric less reflective.
    rough+=.058*cl((.44-z)*3)
    base[yy,xx]=cl(c)
    orm[yy,xx,0]=interp(ao[:,None])[:,0]
    orm[yy,xx,1]=np.clip(rough,.255,.85);orm[yy,xx,2]=0
    height[yy,xx]=.86*c.mean(1)+.12*nail+.073*fibre*hair+.06*ridge*(cloth|denim)
    normal[yy[lock],xx[lock]]=[.5,.5,1.]
valid=rasterId>=0
for layer in (base,orm,height):fill(layer,valid,6)
dy,dx=np.gradient(height)
nt=normal*2-1
nt[:,:,0]-=dx*.81;nt[:,:,1]-=dy*.81
nt/=np.maximum(np.linalg.norm(nt,axis=2)[:,:,None],1e-6)
normal=fill(.5+.5*nt,valid,6)
mat=obj.data.materials[0]
mat.name='NORTHLINE | private wet charcoal study'
for name,buffer in (('color',base),('orm',orm),('normal',normal)):
    file=out/('v23_'+name+'.png')
    png(file,buffer)
    node=next(n for n in mat.node_tree.nodes if n.type=='TEX_IMAGE' and n.image.name=='visitor_'+name+'.png')
    img=bpy.data.images.load(str(file),check_existing=False)
    if name!='color':img.colorspace_settings.name='Non-Color'
    img.pack();img.filepath='//../textures/v23/'+img.name;node.image=img
print('MATERIAL',len(Y),'texels',orm[valid,2].max(),flush=True)
