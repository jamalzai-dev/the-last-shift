"""Build mono game assets from the private dry 22 s voice WAV, in a fresh output directory."""
import sys, wave
from pathlib import Path
import numpy as np

out = Path(sys.argv[2])
out.mkdir(exist_ok=False)
rate = 24000
rng = np.random.default_rng(221)
with wave.open(sys.argv[1], 'rb') as f:
    assert (f.getframerate(), f.getsampwidth(), f.getnchannels()) == (48000, 2, 2)
    dry = np.frombuffer(f.readframes(f.getnframes()), '<i2').reshape(-1, 2).mean(1)/32768

def band(x, low, high, hz=rate):
    freq = np.fft.rfftfreq(len(x), 1/hz)
    weight = (1 - np.exp(-(freq/low)**4)) * np.exp(-(freq/high)**8)
    return np.fft.irfft(np.fft.rfft(x)*weight, len(x))

def noise(t, lo, hi):
    return band(rng.normal(size=len(t)), lo, hi)

def click(t, start, length, pitch):
    x = np.maximum(0, t-start)
    return (np.sin(x*pitch*6.28)+.6*np.sin(x*2.43*pitch*6.28)+noise(x,800,8400)*1.8)*np.exp(-x/length)*(x>0)

def save(name, x, peak=.65):
    x=x*peak/max(abs(x))
    x[:100]*=np.linspace(0,1,100)
    x[-350:]*=np.linspace(1,0,350)
    with wave.open(str(out/(name+'.wav')), 'wb') as f:
        f.setparams((1,2,rate,0,'NONE','NONE'))
        f.writeframes((x*32767).astype('<i2').tobytes())

v = band(dry,120,9600,48000)[::2]
v = np.tanh(v * 6/np.max(np.abs(v)))
t = np.arange(len(v))/rate
phone = band(v,320,3450)
phone += noise(t,300,4500)*(.021+.085*np.exp(-((t-14.6)/.55)**2))
phone += click(t,15.29,.164,664)*.084+click(t,15.36,.22,348)*.073
phone += .14*click(t,21.84,.025,900)
save('night_call',phone)
cam = v[int(rate*3.55):int(rate*10.13)].copy()
t = np.arange(len(cam))/rate
cam = band(cam,155,4850)*.73+noise(t,100,730)*.38+noise(t,1900,6900)*.063
cam += .16*click(t,3.21,.31,352)+.19*click(t,3.42,.07,635)
save('road_echo',cam)
t=np.arange(rate)/rate
save('relay',click(t,.02,.043,143)+click(t,.102,.08,96)*.7+np.sin(6.28*(109-31*t)*t)*np.exp(-t*6)*.72,.52)
save('tumbler',(.44*click(t,.03,.04,1850)+click(t,.16,.026,593)+.87*click(t,.29,.041,338))[:13200],.48)
save('hatch_latch',(click(t,.02,.023,920)+click(t,.088,.081,116)+.16*noise(t,380,1640)*np.exp(-((t-.31)/.18)**2))[:15120],.54)
save('paper_turn',(noise(t,850,6500)*(.58*np.exp(-((t-.12)/.065)**2)+np.exp(-((t-.27)/.073)**2)))[:12000],.38)
