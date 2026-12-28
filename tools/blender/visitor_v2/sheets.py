"""Private review boards from the rendered frames and actual shader inputs."""
import bpy,numpy as np,sys
from pathlib import Path
folder=Path(sys.argv[-1])
def board(name,paths,size,cols):
    x,y=size
    buf=np.ones((y*(len(paths)//cols),x*cols,4),np.float32)
    for j,file in enumerate(paths):
        im=bpy.data.images.load(str(folder/(file+'.png')))
        im.colorspace_settings.name='Non-Color'
        im.scale(x,y)
        arr=np.empty(x*y*4,np.float32)
        im.pixels.foreach_get(arr)
        a=(len(paths)//cols-1-j//cols)*y;b=(j%cols)*x
        buf[a:a+y,b:b+x]=arr.reshape(y,x,4)
        bpy.data.images.remove(im)
    image=bpy.data.images.new(name,width=buf.shape[1],height=buf.shape[0],alpha=False,float_buffer=True)
    image.colorspace_settings.name='Non-Color'
    image.pixels.foreach_set(buf.ravel())
    image.filepath_raw=str(folder/(name+'.png'));image.file_format='PNG';image.save()
board('maps',['visitor_color','visitor_normal','visitor_orm','uv'],(768,768),2)
board('light_sweep',['material_left','material_right'],(645,715),2)
