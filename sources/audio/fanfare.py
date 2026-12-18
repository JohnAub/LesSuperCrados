"""Fabrique tous les timbres et partitions de Montcrottin. Rien à télécharger.
Python + NumPy (ceux de Blender conviennent), ffmpeg, espeak-ng. Voir LISEZMOI.md.
Les mélodies sont saisies en numéros MIDI, sans banque de sons ni échantillons externes.
"""
from pathlib import Path
import math, io, subprocess, wave
import numpy as np
from numpy import pi, exp, sin, cos

ROOT = Path(__file__).resolve().parents[2] / "son"
SR = 32000
rng = np.random.default_rng(4113)
TAU = 2*pi

def time(d):
    return np.arange(round(d*SR))/SR

def osc(f):
    return np.cumsum(f)*(TAU/SR)

def noise(t,cut=0):
    a = rng.standard_normal(t.shape)
    if cut > 0:
        k = np.hanning(max(3,int(SR/cut)*2+1))
        a = np.convolve(a, k, 'same')/np.linalg.norm(k)
    return a

def env(t,atk=.003,dec=.1):
    return np.minimum(t/atk,1)*np.minimum((t[-1]-t)/dec,1)

def normalized(a,vol=.84):
    return a*vol/max(.001,np.max(np.abs(a)))

def encode(name,a,music=False):
    target = ROOT / ('musiques' if music else 'effets')
    target.mkdir(exist_ok=True,parents=True)
    stereo = a.ndim == 2
    data = np.ascontiguousarray(np.clip(a,-1,1)*32765,dtype='<i2').tobytes()
    if music:
        # Le format Vorbis préserve les points de boucle à l'échantillon près.
        subprocess.run(["ffmpeg","-v","error","-nostdin","-y","-f","s16le","-ar",str(SR),"-ac",
            "2" if stereo else "1","-i","pipe:0","-c:a","libvorbis","-q:a","5",
            str(target/(name+".ogg"))], input=data, timeout=30, check=True)
    else:
        with wave.open(str(target/(name+".wav")),'wb') as w:
            w.setparams((2 if stereo else 1,2,SR,0,'NONE',''))
            w.writeframes(data)

def effect(name,source,vol=.8):
    encode(name,normalized(source,vol))

def put(track,at,source):
    offset = int(at*SR)
    if offset >= len(track): return
    track[offset:offset+len(source)] += source[:len(track)-offset]

def ping(d,hz0,hz1,vol=1,decay=5):
    t = time(d)
    f = hz1+(hz0-hz1)*exp(-t/d*4)
    ph = osc(f)
    return vol*env(t,.001,min(.022,d/3))*exp(-decay*t/d)*(sin(ph)+.12*sin(2*ph))

def air(d,hz,vol=.12,fade=.025):
    t = time(d)
    return noise(t,hz)*env(t,fade,fade)*vol

def speech():
    """eSpeak sert de synthétiseur de formants, sous-mixé à la manière d'un jouet parlant."""
    phrases = [
        ("Beurk ! Ça pue !","f3",74,190),
        ("Pas dans les cheveux !","f4",77,205),
        ("Je viens de me laver !","f2",78,200),
        ("Maman !","f5",68,136),
        ("Oh ! La grosse crotte !","m5",84,188),
        ("Ah ! C'est dégueulasse !","f3",78,202),
        ("Tu vas me le payer !","m3",81,174),
    ]
    for n,(words,voice,pitch,speed) in enumerate(phrases):
        proc = subprocess.run(["espeak-ng","--stdout","-v","fr-fr+"+voice,"-p",str(pitch),
            "-s",str(speed),"-g","1",words],capture_output=True,timeout=8,check=True)
        with wave.open(io.BytesIO(proc.stdout)) as source:
            sr = source.getframerate()
            data = np.frombuffer(source.readframes(source.getnframes()),dtype="<i2").astype(float)/32768
        i = np.where(np.abs(data)>.01)[0]
        if len(i) < 10: continue
        data = data[max(0,i[0]-400):i[-1]+500]
        t = time(len(data)/sr/1.065)
        # Petits écarts de débit et adoucissement des consonnes synthétiques.
        sample = np.interp(t*sr*1.065+4*sin(27*t),np.arange(len(data)),data)
        sample = np.convolve(np.tanh(sample*3.1),np.hanning(7)/3,'same')
        out = np.zeros(len(sample)+int(.11*SR))
        put(out,0,sample)
        put(out,.052,sample*.085)
        put(out,.095,sample*.055)
        effect("beurk"+str(n),out,.70)

def sfx():
    # Pistons, ressorts, membranes et cliquets d'ustensiles de cuisine.
    for i,(dur,start,end,flutter) in enumerate([
        (.32,580,105,19),(.17,770,145,35),(.55,305,52,14),(.48,1420,295,4),(.77,235,75,8)
    ]):
        t = time(dur)
        pitch = end+(start-end)*exp(-t*9/dur) + 32*sin(t*TAU*flutter)*exp(-t*3)
        if i == 4:
            pitch += 235*t/dur
        ph = osc(pitch)
        body = np.tanh((sin(ph)+.29*sin(2*ph)+.23*sin(3*ph))*(1.9 if i==2 else 1))
        squelch = (1+.42*sin(TAU*t*flutter))*body*exp(-t/dur*4)
        shot = env(t,.001,.025)*(squelch+noise(t,2300)*exp(-t*26)*.20)
        put(shot,.004,ping(.070,1830,610,.35))
        if i == 4:
            put(shot,.18,ping(.31,75,428,.41,2))
            put(shot,.25,ping(.27,110,525,.40,3))
        if i == 3:
            put(shot,.028,ping(.20,390,1275,.36))
        effect("tir"+str(i),shot)
    # Impacts et bulles.
    for name,dur,scale,count,vol in [('ploc',.49,1,16,.91),('bulle',.25,4,5,.61),('eau',1.72,2,84,.58),('rince',.98,2,57,.7)]:
        t = time(dur)
        a = noise(t,3060)*(.1 if name in ['eau','rince'] else .26)*env(t,.01,.23)
        if name in ['ploc','bulle']:
            a *= exp(-t*14)
            put(a,0,ping(.23,310*scale,57*scale,1.3))
        for _ in range(count):
            at = rng.uniform(.002,max(.01,dur-.06))
            base = rng.uniform(105,530)*scale
            put(a,at,ping(rng.uniform(.034,.12),base*.63,base*1.35,
                (.15 if name in ['eau','rince'] else .44)*(1-at/dur*.57),2.8))
        effect(name,a,vol)
    for name,pattern in {
        'clic':[(0,830),(.030,1300)],
        'choix':[(0,660),(.061,988),(.12,1320)],
        'recharge':[(0,168),(.083,575),(.22,285),(.335,910),(.375,1210)],
        'point':[(0,524),(.075,663),(.15,783),(.26,1047),(.305,1320)],
        'robinet':[(0,276),(.065,416),(.132,650)],
        'verrou':[(0,214),(.052,1710),(.150,820)],
        'eponge':[(0,690),(.071,978),(.141,745)],
        'savon':[(0,521),(.051,1042),(.103,1564)],
    }.items():
        a = np.zeros_like(time(pattern[-1][0]+(.32 if name=='point' else .18)))
        for at,h in pattern:
            put(a,at,ping(.32 if name=='point' else .17,h*1.08,h,.85,4.2))
            if name in ['robinet','verrou','recharge']:
                put(a,at,air(.039,3400,.48,.005))
        effect(name,a,.53 if name=='clic' else .68)
    t = time(1.13)
    curve = (1-exp(-t*9))*(1-exp(-(t[-1]-t)*7))
    ph = osc(72+282*curve+8*sin(t*46))
    a = (.67*sin(ph)+.5*sin(2.03*ph)+noise(t,2840)*.46)*curve
    put(a,.017,ping(.104,256,99,.8))
    for pos in (.23,.50,.84): put(a,pos,ping(.16,390,810,.86,2.4))
    effect("aspire",a,.71)
    t = time(.34)
    effect("saut",env(t,.003,.075)*sin(osc(184+493*(1-exp(-10*t))+.1*sin(t*30)))*exp(-t*5))
    for name,note,hiss,dur,vol in [('pas',108,.28,.134,.53),('herbe',145,.64,.20,.58),('atterri',78,.36,.25,.73),('roule',81,.39,.45,.65)]:
        t = time(dur)
        a = noise(t,2180)*hiss*env(t,.006,.08)*exp(-t/dur*3)
        put(a,.002,ping(dur*.79,note*2,note,.80))
        put(a,dur*.32,ping(dur*.64,note*2.7,note*1.27,.39))
        if name=='roule':
            put(a,.19,ping(.25,161,70,.6))
            put(a,.11,air(.30,1300,.17,.074))
        effect(name,a,vol)
    # Cloches désaccordées, deux variétés de chants d'oiseaux.
    t = time(4.5)
    partials = [(.5,.31,1.35),(1,1,1.20),(1.2,.37,1.55),(1.5,.20,2.3),(2.01,.44,2.42),(2.65,.21,2.65),(3,.13,2.76),(4.1,.19,3.8)]
    a = sum(gain*exp(-t*d)*sin(TAU*ratio*392*t) for ratio,gain,d in partials)
    effect("cloche",a*env(t,.005,.12),.72)
    for n in range(3):
        a = np.zeros_like(time(1.6))
        for i in range(2+n):
            t = time(.18+rng.random()*.16)
            ph = osc(2020+rng.random()*350+350*sin(21*t+.1*i)+91*sin((74+n*18)*t))
            put(a,i*.358,env(t,.039,.126)*(sin(ph)+.1*sin(1.7*ph)))
        effect('oiseau'+str(n),a,.36)
    t = time(3.0)
    a = noise(t,620)*.08+noise(t,176)*.24+noise(t,2400)*.022
    effect("brise",a*env(t,.74,.98),.36)
    a = np.zeros_like(time(1.10))
    for at,f in [(0,160),(.39,195),(.68,152)]:
        t = time(.20)
        ph = osc(f*(1+.87*sin(t*19+.23))+noise(t,170)*14)
        sound = np.tanh((sin(ph)+.78*sin(ph*2)+.55*sin(ph*3)+noise(t,1750)*.18)*1.6)
        put(a,at,sound*env(t,.019,.12))
    effect("chien",a,.53)
    t = time(1.75)
    a = (sin(osc(825+220*np.sign(sin(29*t))))*.85+sin(osc(685+140*sin(25*t)))*.25)*env(t,.02,.22)
    effect("alarme",a*.65*(1+sin(t*16)),.58)
    t = time(.56)
    a = (sin(osc(450+180*sin(t*8)+38*sin(t*122)))+.24*noise(t,710))*env(t,.017,.23)*.3
    put(a,.35,ping(.18,270,95,1))
    put(a,.355,air(.10,1200,.22,.006))
    effect('porte',a,.71)
    a = np.zeros_like(time(.99))
    for i in range(5):
        t = time(.16)
        p = osc(362+91*sin(t*24)+31*sin(i*1.22))
        put(a,i*.169,(sin(p)+.5*sin(2*p)+.49*sin(3*p)+.1*noise(t,1300))*env(t,.025,.095)*(1-i*.11))
    effect('rire',a,.63)
    a = np.zeros_like(time(.35))
    for i in range(2):
        t = time(.16)
        p = osc(1120+235*sin(t*37+i)+26*noise(t,140))
        put(a,i*.16,(sin(p)*.16+noise(t,1900)*.35)*env(t,.023,.079))
    effect('frotte',a,.49)
    for n in range(3):
        t = time(1.60)
        a = np.zeros_like(t)
        for k in range(12):
            b = time(.22)
            ph = osc(rng.uniform(165,285)+18*np.sin(b*35))
            put(a,k*.105,(sin(ph)+.63*sin(ph*2)+.34*sin(ph*3))*env(b,.04,.143)*rng.uniform(.22,.96))
        effect('bavardage'+str(n),a,.29)
    # La membrane de la pompe se dégonfle avec emphase.
    t = time(.67)
    f = 112 - 51*t + 21*sin(31*t) + 35*exp(-t*23) + 2.5*noise(t,240)
    p = osc(f)
    flap = np.maximum(0.,sin(osc(24 - 19*t + 6*sin(27*t))))
    buzz = np.tanh(2.2*(sin(p)+.43*sin(2*p)+.37*sin(3*p))) + noise(t,910)*.19
    effect('prout',env(t,.014,.23)*(.35+.65*flap)*buzz*exp(-t*.95),.71)
    speech()

def freq(midi):
    return 440*2**((midi-69)/12)

def instrument(kind,note,dur):
    """Petit orchestre mécanique : anche, sifflet, cordes pincées et percussions."""
    hz = freq(note)
    t = time(dur)
    p = TAU*hz*t
    if kind=='pizz':
        tone = sin(p)+.31*sin(2.01*p)+.17*sin(3.005*p)+.09*sin(4.025*p)
        return (tone + .13*noise(t,3100)*exp(-t*140))*exp(-7.3*t)*env(t,.003,.09)
    if kind=='tuba':
        p -= 1.32*exp(-t*50)
        return (.8*sin(p)+.32*sin(p*2)+.13*sin(3*p))*env(t,.026,.13)*exp(-3*t)
    if kind=='bois':
        p = osc(hz*(1+.008*sin(t*33)*(1-exp(-t*11))-.038*exp(-t*100)))
        return (sin(p)+.245*sin(3*p)+.11*sin(5*p)+.055*sin(2*p))*env(t,.028,.060)*(.81+.19*exp(-t*28))
    if kind=='sifflet':
        p = osc(hz*(1+.006*sin(t*39)-.09*exp(-t*66)))
        return (sin(p)+.08*sin(p*2)+.017*noise(t,2800))*env(t,.039,.098)
    if kind=='xylo':
        return (sin(p)+.32*sin(p*3.005)*exp(-t*6)+.14*sin(p*5.79)*exp(-t*9))*exp(-6*t)*env(t,.003,.084)
    if kind=='valse':
        p = osc(hz*(1+.003*sin(t*21)))
        return (sin(p)+.48*sin(2.005*p)+.18*sin(3*p))*env(t,.054,.14)*(.82+.18*cos(t*25))
    if kind=='poum':
        return ping(dur,178,53,1,5)+noise(t,2000)*.085*exp(-t*75)
    if kind=='tchak':
        return (noise(t,5900)*.42+sin(TAU*211*t)*.59)*exp(-t*29)*env(t,.001,.024)
    if kind=='charley':
        a = noise(t)
        return (a-np.roll(a,1))*.23*exp(-t*33)*env(t,.002,.025)
    raise ValueError(kind)

# Cadence principale « Le bal des ventouses ». 8 divisions par mesure, notes tenues par '-'.
A = [
 '67 69 72 - 76 74 72 -', '71 - 67 - 64 - - .', '69 72 76 - 79 76 72 -', '74 - - . 71 72 74 -',
 '76 76 77 79 - - 76 .', '81 - 79 77 76 - 72 .', '74 76 74 72 71 - 69 71', '72 - - - . . 67 69',
]
B = [
 '72 - 72 76 79 - - .', '81 - 76 - 79 - 76 .', '77 76 74 - 72 - 69 .', '71 - - . . 67 69 71',
 '72 - 74 76 77 - - 76', '74 - 69 - 72 - 69 .', '71 74 77 - 76 74 71 -', '72 - - - . . . .'
]
C = [
 '76 - 79 - 81 79 76 .', '74 - - 71 67 - 69 71', '72 - 76 - 79 76 72 .', '69 - - - . 69 71 72',
 '74 72 74 76 77 - 76 -', '74 72 69 - 65 - - .', '67 - 71 - 74 71 67 71', '72 - . 67 72 - . .'
]
D = [
 '60 64 67 . 72 . 76 .', '71 - 67 - . 64 67 71', '69 72 76 72 69 - . 67', '65 - 67 - 71 - 74 -',
 '72 - . 64 67 72 76 .', '77 - 72 - 69 67 65 .', '67 . 71 74 77 74 71 .', '72 - - - - . . .'
]
E = [
 '79 . 79 . 76 74 72 -', '71 - 67 64 67 71 74 -', '72 - . 76 79 76 72 .', '71 69 67 - 74 - - .',
 '76 79 84 79 76 - 72 .', '77 76 74 72 69 . 72 .', '74 - 71 67 71 . 74 .', '72 - - . 67 69 71 .'
]
F = [
 '. . 67 - 72 - . .', '. . 71 . 67 . . .', '69 72 76 - . . . .', '. . . . 67 - 71 .',
 '72 - . . . . 67 72', '69 - - . 65 . . .', '. 67 71 74 . . . .', '72 - - . . . . .'
]
CHORDS = [
    (36,52,55,60),(40,52,55,59),(33,52,57,60),(31,53,55,59),
    (36,52,55,60),(29,53,57,60),(31,53,55,59),(36,52,55,60),
    (36,52,55,60),(33,52,57,60),(29,53,57,60),(31,53,55,59),
    (36,52,55,60),(38,53,57,60),(31,53,55,59),(36,52,55,60),
]
def score(name,bpm,transpose,melody,lead,drive):
    beat = 60/bpm
    bars = len(melody)
    out = np.zeros((round(bars*4*beat*SR),2))
    def note(voice,start,n,d,g,pan=0):
        a = instrument(voice,n+transpose,d*beat)*g
        i = round(start*beat*SR)
        b = a[:,None]*np.array([[math.sqrt(.5-pan*.5),math.sqrt(.5+pan*.5)]])
        end = min(i+len(a),len(out))
        out[i:end] += b[:end-i]
        if end-i < len(a):
            out[:len(a)-(end-i)] += b[end-i:]
    for bar,mel in enumerate(melody):
        at = bar*4
        # Le trio central allège les contretemps, avec un solo de xylophone.
        trio = 16 <= bar < 24
        chord = CHORDS[bar%len(CHORDS)]
        if name=='victoire': chord=CHORDS[[0,5,6,7][bar]]
        if name=='defaite': chord=CHORDS[[2,6,5,2][bar]]
        root = chord[0]
        for q in (0,2):
            note('tuba',at+q,root+(7 if q==2 and bar%4!=3 else 0),1.20,.47,-.075)
        for q in (1,3):
            for j,n in enumerate(chord[1:]):
                note('pizz',at+q+j*.031,n+12,.80,.149,-.33)
                if drive>1 and not trio:
                    note('valse',at+q+.04,n,.48,.081,.31)
        if drive==0:
            for j,n in enumerate(chord[1:]):
                note('valse',at+.07*j,n,3.81,.049,.4)
        for q in range(4):
            if drive>0 and not trio:
                note('poum' if q%2==0 else 'tchak',at+q,40,.44,.28 if q%2==0 else .19,.03)
                note('charley',at+q+.56,50,.29,.145,.55)
            if drive>1 and not trio:
                note('charley',at+q,50,.31,.162,.38)
                note('pizz',at+q+.56,chord[(bar+q)%3+1]+12,.35,.091,.54)
        seq = mel.split()
        assert len(seq)==8
        for j,s in enumerate(seq):
            if s in ('-','.'): continue
            end = j+1
            while end<len(seq) and seq[end]=='-': end+=1
            start = at+j*.5+(.065 if j%2 else 0)
            d = max(.22,(end-j)*.46-(start-at-j*.5))
            active = lead if bar%8 < 4 else ('bois' if lead=='sifflet' else 'sifflet')
            if name=='balade' and bar%16 in [1,3,7,9,13,15]: active='xylo'
            if trio: active = 'xylo' if bar%2==0 else 'bois'
            note(active,start,int(s),d if active!='xylo' else d+.4,.265,-.10)
            if j in [0,4] or drive>1 and j%2==0:
                note('xylo',start+.018,int(s)+(12 if drive else 0),.78,.084,.31)
        if drive>0 and bar%4 == 3:
            for j in range(3):
                note('tchak',at+3.26+j*.24,64,.28,.13+j*.03,.08)
    # Réverbération stéréo finie, calculée modulo la longueur de la boucle.
    signal = out.copy()
    for delay,g in [(.047,.094),(.091,.071),(.152,.054),(.236,.043),(.347,.031),(.49,.019)]:
        out += np.roll(signal[:,::-1],round(SR*delay),axis=0)*g
    out = np.tanh(out*1.17)
    encode(name,normalized(out,.78),True)

if __name__ == "__main__":
    sfx()
    score("menu",121,2,A+B+D+E,'bois',1)
    score("balade",101,-2,C+F+D+F,'sifflet',0)
    score("bataille",144,4,B+A+E+D,'bois',2)
    score("victoire",132,5,[
        '72 76 79 - 84 - - .','81 79 77 76 77 - 81 .','79 77 74 71 74 - 79 .','84 - - - - . . .'
    ],"bois",2)
    score("defaite",94,-5,[
        '76 - 72 - 69 - - .','74 - 71 - 67 - - .','69 72 69 65 - - . .','69 - . 64 69 - - .'
    ],"bois",1)
