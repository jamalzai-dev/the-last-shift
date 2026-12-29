"""Offline originals for Milestone A. Run in a staging copy from project root."""
from PIL import Image,ImageDraw,ImageFont,ImageFilter
from pathlib import Path
import numpy as np
import wave
out=Path('assets/textures/expanded')
out.mkdir(exist_ok=True)
rng=np.random.default_rng(939)
def text(d,x,y,s,h,c='#fff8df',anchor='mm'):
    d.text((x,y),s,font=ImageFont.truetype('assets/fonts/BarlowCondensed-Bold.ttf',h),fill=c,anchor=anchor)

labels=Image.new('RGB',(1024,1024))
for i,(name,flavor,c,t) in enumerate([
    ('RUSH','SOUR CHERRY','8b2121','edb455'),('PINETOP','SPRING WATER','134369','61abbd'),
    ('GLADE','GREEN TEA','314c26','abb358'),('PUNCH','SUN ORANGE','c84f26','ffcc46'),
    ('VALE','BERRY JAM','582538','d95447'),('ROOTS','DILL PICKLES','315c45','aabc46'),
    ('BIG RED','TOMATO SALSA','9d2b1a','e26a21'),('BEE BOX','WILD HONEY','b56d23','fbd136'),
    ('BITE','SEA SALT','235673','fbc35c'),('CRUNCH','HOT PEPPER','a42d25','edb455'),
    ('TWIST','PRETZELS','55311b','db963e'),('WAVE','SOUR CREAM','287d66','d6d05f'),
    ('PUFFS','CORN & RICE','c25829','ffc24d'),('BARN','OAT CRISPS','613228','cc9862'),
    ('NORTH','COFFEE','163932','b2864e'),('SNOW','POWDER WASH','316b94','5ebdcc')]):
    a=Image.new('RGB',(256,256),'#'+c)
    d=ImageDraw.Draw(a)
    d.polygon([(0,160),(256,103),(256,208),(0,248)],'#'+t)
    for y in [9,14,235,240]:d.line((0,y,256,y),'#fdecb9',2)
    d.ellipse((82,110,174,201),'#ffefc0')
    for j in range(4):
        x=95+j*13
        d.ellipse((x,129+j%2*20,x+32,160+j%2*20),'#'+c,outline='#'+t,width=5)
    text(d,128,34,'•    SINCE  1978    •',16)
    text(d,128,74,name,50)
    text(d,128,216,flavor,19)
    for x in range(196,235,3):d.line((x,165,x,190),'#292823',int(rng.integers(1,3)))
    labels.paste(a,(i%4*256,i//4*256))
labels.save(out/'labels.png')
tv=Image.new('RGB',(512,768),'#122339')
for i in range(2):
    a=Image.new('RGB',(512,384),'#152c46')
    d=ImageDraw.Draw(a)
    for x in range(0,512,32):d.line((x,0,x,384),'#204056')
    for y in range(0,384,32):d.line((0,y,512,y),'#204056')
    d.rectangle((0,0,512,61),'#c84124')
    text(d,24,29,'TRAFFIC   /   HWY 9' if i else 'SEVERE STORM ALERT',39,anchor='lm')
    text(d,452,29,'TV 8',32)
    if not i:
        for j,c in enumerate(['#318472','#a1ad38','#e49633','#cf4726']):
            for y in range(81,286,6):
                x=238-y*.5+rng.integers(-22,21)
                r=(5-j)*12
                d.ellipse((x-r,y-10,x+r,y+14),c)
    d.line([(0,102),(131,207),(235,199),(285,284)],'#f2e9c7',6)
    for x,y,n in [(72,160,'LOWELL'),(238,199,'HOLT')]:
        d.ellipse((x-6,y-6,x+6,y+6),'white')
        text(d,x,y-21,n,20)
    text(d,398,105,'DETOUR' if i else 'WATCH',37,'#f3c343')
    for j,line in enumerate(['East bridge','closed until','06:00 AM'] if i else ['Flash flood','risk through','03:30 AM']):
        text(d,398,157+j*42,line,31)
    d.rectangle((0,298,512,358),'#f3c343')
    text(d,256,328,'USE COUNTY ROAD 17' if i else 'STAY OFF LOW ROADS',36,'#20263f')
    tv.paste(a,(0,i*384))
tv.save(out/'bulletin.png')
# AO follows world x and Godot triplanar -z.
ao=Image.new('L',(1000,700),255)
d=ImageDraw.Draw(ao)
for x in [-7,-4.7,-2.4,-.1,2.2,4.5]:
    for a,b in [(-2.15,.46),(2.03,4.64 if x in [-4.7,2.2] else 5.95)]:
        d.rectangle((500+x*50-28,475-b*50,500+x*50+28,475-a*50),55)
for x,z,w,h in [(7.34,.66,.86,3.73),(8.87,2.11,2.24,.9),(-9.43,1.62,1.15,7.6),(9.48,6.5,1.1,4.1)]:
    d.rectangle((500+50*x-w*25,475-z*50-h*25,500+50*x+w*25,475-z*50+h*25),40)
d.rectangle((0,0,999,699),outline=80,width=7)
ao.filter(ImageFilter.GaussianBlur(10)).save(out/'contact.png')
def noise(size):
    return np.asarray(Image.fromarray(rng.normal(128,32,(size,size)).clip(0,255).astype('uint8')).resize((512,512),Image.Resampling.BICUBIC),float)-128
grain=noise(512)*.5+noise(145)*.27+noise(32)*.22+noise(7)*.35
def save(n,v):Image.fromarray(v.clip(0,255).astype('uint8')).save(out/(n+'.png'))
save('patina',219+grain*.68)
save('earth',(grain[:,:,None]+118)*np.array([.73,.615,.46]))
y,x=np.gradient(grain)
save('relief',np.stack([128-x,128+y,255-(x*x+y*y)/256],2))
# Quiet receiver noise, 9 s between retuning bursts.
with wave.open('assets/audio/receiver.wav','wb') as f:
    f.setparams((1,2,22050,0,'NONE','NONE'))
    t=np.arange(9*22050)/22050
    w=np.convolve(rng.normal(size=len(t)),[.15,.26,.18,0,-.1,-.25,-.15],mode='same')
    f.writeframes((w*(1100+np.where(t>8.56,4700,0))+480*np.sin(2*np.pi*119*t)).astype('<i2').tobytes())
