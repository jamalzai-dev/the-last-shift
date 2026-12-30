"""Original non-musical station effects. Run from the repo root with a new output folder."""
import sys, wave
from pathlib import Path
import numpy as np

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=False)
rate = 24000
rng = np.random.default_rng(31)
t = np.arange(rate * 3) / rate
freq = np.fft.rfftfreq(t.size, 1 / rate)


def air(c, w):
    spectrum = np.fft.rfft(rng.standard_normal(t.size))
    a = np.fft.irfft(spectrum * np.exp(-((freq-c)/w)**2))
    return a / a.std()


def hit(start, tail, pitch, fall=0., attack=.003):
    x = np.maximum(t - start, 0)
    return (1-np.exp(-x/attack))*np.exp(-x/tail)*np.sin(2*np.pi*(pitch*x + fall*x*x/2))


def save(name, signal, duration, peak=.59):
    v = signal[:round(duration*rate)].copy()
    v *= np.clip(np.minimum(t[:len(v)]/.004, (duration-t[:len(v)])/.06), 0, 1)
    v *= peak / np.max(np.abs(v))
    with wave.open(str(out / (name+'.wav')), 'wb') as f:
        f.setparams((1,2,rate,0,'NONE','NONE'))
        f.writeframes((32767*v).astype('<i2').tobytes())


def swell(start, w):
    return np.exp(-((t-start)/w)**2)


throat = (air(490,240)+.29*air(1460,620))*(.83+.17*np.sin(49*t+np.sin(13*t)))
breath = throat*(swell(.41,.21)+.7*swell(.85,.11)+.43*swell(1.21,.19))
joint = hit(.03,.026,1210,-750)+.53*hit(.067,.04,387)+.41*hit(.23,.047,637,-510)+air(2420,1130)*swell(.038,.009)*.32
steps = sum(g*(hit(a,.08,92,-144)+.35*air(430,360)*swell(a+.04,.043)+.12*air(2140,1710)*swell(a+.1,.064)) for a,g in [(.05,1),(.82,.67)])
steel = sum(hit(.08+i*.029,.25,f,-f*.18,.024) for i,f in enumerate((414,821,1572,1730)))
line = air(1600,890)*(.08+swell(.07,.03)+.32*swell(.53,.17))
save('inhale',breath,1.72)
save('joint',joint,.51)
save('treads',steps,1.29)
save('bracket',steel*(.54+.46*np.sin(103*t+15*t*t))+.3*joint,1.25)
save('hiss',(.22*air(760,520)+air(2820,1340))*swell(.54,.33),1.58,.43)
save('line',line+hit(.06,.12,510),.93,.42)
save('impact',1.45*hit(.014,.14,139,-241)+.74*steel+.26*breath+.73*joint+.18*line,1.14,.76)
with wave.open('assets/audio/investigation/night_call.wav') as f:
    assert (f.getframerate(), f.getnchannels(), f.getsampwidth()) == (rate,1,2)
    f.setpos(round(4.37*rate))
    voice = np.frombuffer(f.readframes(len(t)), '<i2') / 32768
save('carrier',voice+.023*line+.008*air(2170,1400)*swell(2.82,.09),2.95,.64)
