"""Deterministic original mono stems. Run with NumPy and SciPy."""
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt, sawtooth
from scipy.io.wavfile import write
root=Path(__file__).resolve().parents[1]/'assets'/'audio'
root.mkdir(exist_ok=True)
rng=np.random.default_rng(137)
sr=22050
pi=np.pi
def band(v,a,b):
    return sosfilt(butter(2,[a,b],fs=sr,btype='bandpass',output='sos'),v)
def clock(d):
    global t,n
    t=np.arange(round(sr*d))/sr
    n=rng.normal(size=t.size)
def tone(f):
    return np.sin(2*pi*f*t)
def sweep(f):
    return np.sin(np.cumsum(f*2*pi/sr))
def bump(c,w):
    return np.exp(-((t-c)/w)**2)
def save(name,x):
    x=x*np.minimum(1,t*500)*np.minimum(1,(t[-1]-t)*80)
    write(root/(name+'.wav'),sr,(np.tanh(x/np.max(abs(x))*1.45)*22500).astype('<i2'))
clock(8)
save('wind',band(n,75,390)*(.6+.26*tone(.25))+.35*band(n,800,1050)*(.6+.4*tone(.375))+.016*sweep(313+13*tone(.25)))
save('ember',band(n,65,240)+band(n*(n>3.12),300,4600)*1.8)
save('drone',tone(73.5)+tone(74.125)+.3*tone(147.25)+.18*tone(220.5)*tone(.25)+.12*tone(294))
save('wire',sum(tone(f)*bump(c,1.2) for c,f in [(2,441),(3.2,442.25),(4.8,658.75),(5.8,587.25)])+.43*tone(110))
song=t*0
for i,f in enumerate([293.66,440,391.99,329.63,293.66,220,246.94,293.66,329.63,293.66,220,196]):
    dt=t-i*.61-.12
    song+=(dt>0)*np.exp(-3.5*abs(dt))*(sweep(f+1.3*tone(5))+.4*tone(f*2.002)+.23*tone(f*3))
save('song',song+.25*tone(146.875)*tone(.125))
clock(2)
save('hiss',band(n,600,5700)*(.75+.13*tone(3)))
save('buzz',tone(100)+.34*tone(200)+.15*band(n,350,690))
save('ring',sum(tone(f) for f in (805,843,1277,1599))*(.56+.44*tone(21))*bump(.48,.4))
save('breath',band(n,500,1380)*(bump(.34,.19)+.6*bump(1.22,.33)))
save('dog',sum(bump(c,.084)*(sweep(300+195*bump(c-.04,.06))+.5*band(n,620,1640)+.32*sweep(605+310*bump(c-.04,.06))) for c in (.35,.7,1.55)))
save('creak',sweep(218+51*tone(.84)+5*tone(17))*bump(.74,.45)*(.6+.3*tone(12))+.26*band(n,260,930)*bump(.71,.5))
save('scratch',band(n,1430,3430)*(bump(.4,.11)+bump(1,.24))+.08*sweep(1220+200*tone(.8))*bump(.83,.34))
for i in range(3):
    clock(.57)
    save('knock'+str(i),np.exp(-t*15)*(tone(112+i*6)+.55*tone(241-i*8)+.29*tone(421)+.18*tone(652)+band(n,110,750)*2)+np.exp(-t*130)*n*.43)
    save('step'+str(i),band(n,60,255)*(bump(.06,.042)+.7*bump(.21,.072))+.038*band(n,320,3300)*bump(.12,.1)+tone(85+i*5)*bump(.06,.05)*.12)
    save('snow'+str(i),band(n,170,2150)*(bump(.09,.06)+bump(.22,.09)*.63)+.4*band(n,60,175)*bump(.14,.1))
clock(.52)
save('cloth',band(n,670,3200)*bump(.19,.1))
save('click',band(n,900,3800)*(bump(.012,.009)+.4*bump(.076,.01))+.25*tone(324)*bump(.019,.019))
save('glass',(tone(987)+.6*tone(1442)+tone(623)) * np.exp(-t*11)+n*np.exp(-t*100))
for idx,f0 in enumerate([98,116,163]):
    clock(6)
    # Breath and variable formants supply a muffled, deliberately unintelligible guide.
    v=t*0
    for j in range(22):
        c=.15+j*.255+rng.uniform(-.045,.045)
        if j in (6,15,16): continue
        p=f0*(1+.083*tone(1.18)+.026*tone(6.11)+rng.uniform(-.14,.11))
        glot=sawtooth(np.cumsum(2*pi*p/sr),.78)+n*.19
        a,b=rng.choice([(400,900),(660,1170),(390,1790),(540,1460)])
        v+=bump(c,.109)*(band(glot,a-105,a+105)+.5*band(glot,b-140,b+140)+.06*band(n,1400,3050))
    save('guide'+str(idx),band(v,180,2140))
