#!/usr/bin/env python3
"""Original, deterministic synthesized *non-musical* sound effects; no samples."""
import math, random, struct, wave
from pathlib import Path
root=Path(__file__).resolve().parents[1]/"assets/audio"
root.mkdir(exist_ok=True)
sr=22050
def write(name, data):
    with wave.open(str(root/(name+".wav")),"wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(sr)
        w.writeframes(b"".join(struct.pack("<h",int(max(-1,min(1,x))*32767)) for x in data))
def effect(name,duration,seed,f1,f2,texture,amp):
    rand=random.Random(seed); a=b=0.; out=[]
    for i in range(int(sr*duration)):
        t=i/sr
        n=rand.uniform(-1,1); a+=.18*(n-a); b+=.014*(n-b)
        env=min(1,t/.018)*math.exp(-t/(duration*.23))*min(1,(duration-t)/.022)
        # Short resonant impact plus softened bandpass cloth/wood noise, not melody.
        x=(.06*math.sin(2*math.pi*f1*t)+.027*math.sin(2*math.pi*f2*t))*math.exp(-t/(duration*.12))
        out.append(amp*env*(x+texture*(a-b)))
    write(name,out)
effect("pet",.32,41,180,302,.45,.8)
effect("place",.19,48,132,281,.35,1.)
effect("select",.105,53,245,390,.25,.7)
effect("invalid",.16,71,110,159,.18,.48)
# Long seamless cyclical filtered noise. Settles into quiet window breeze.
r=random.Random(67); n=sr*6; raw=[r.uniform(-1,1) for _ in range(n)]; a=b=0.; tmp=[]
for _ in range(2):
    tmp=[]
    for x in raw:
        a+=.045*(x-a); b+=.0018*(x-b)
        tmp.append((a-b)*.18)
# crossfade ends while preserving sample length (muted 20 ms subtly).
for i in range(440):
    w=(1-math.cos(math.pi*i/440))/2
    tmp[i]*=w; tmp[-1-i]*=w
write("breeze",tmp)
