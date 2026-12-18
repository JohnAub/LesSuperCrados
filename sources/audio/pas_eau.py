"""Pas dans le gué. Petit choc de semelle, bruissement puis gouttes non synchrones."""
import math, random, wave, struct
from pathlib import Path
rng = random.Random(4209)
rate = 32000
drops = [(rng.uniform(.014,.148), rng.uniform(460,1960)) for _ in range(14)]
data = bytearray()
filtre = 0.
for i in range(int(.34*rate)):
    t = i/rate
    filtre = .48*filtre+.52*rng.uniform(-1,1)
    s = .91*filtre*math.exp(-t*18)+.30*math.sin(2*math.pi*(152*t-205*t*t))*math.exp(-t*29)
    for start,f in drops:
        u = t-start
        if u>0:
            s += .13*math.sin(math.tau*f*u*(1+4*u))*math.exp(-70*u)
    data.extend(struct.pack('<h', int(30600*math.tanh(s)*min(1,t*900))))
dest = Path(__file__).resolve().parents[2]/'son'/'effets'/'gue.wav'
with wave.open(str(dest),'wb') as out:
    out.setparams((1,2,rate,0,'NONE',''))
    out.writeframes(data)
