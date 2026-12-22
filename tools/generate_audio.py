"""Original score and Foley for Vale Toy Factory. Rebuild with Python 3 + NumPy.
No samples, recordings, fonts, external services or network access.
Run from the project root. Playback only needs the included wave files."""
import math, wave, pathlib
import numpy as np

RATE = 22050
OUT = pathlib.Path("assets/audio")
OUT.mkdir(parents=True,exist_ok=True)
rng = np.random.default_rng(120726)
tau = math.tau
sin = lambda phase: np.sin(tau * phase)
def pitch(note): return 440 * 2 ** ((note - 69) / 12)
def clock(seconds): return np.arange(round(seconds * RATE)) / RATE
def silence(seconds): return np.zeros(round(seconds * RATE))
def env(t, attack=.003, decay=.25):
    return (1 - np.exp(-t / attack)) * np.exp(-t / decay)
def end(y, sec=.02):
    k = min(round(sec*RATE), len(y))
    if k: y[-k:] *= np.linspace(1,0,k)
    return y
def spray(t, freq=1900, broadness=900):
    """Shape an independent burst of white noise in frequency space."""
    hz = np.fft.rfftfreq(len(t), 1/RATE)
    freq_curve = np.exp(-0.5 * ((hz-freq)/broadness)**2)
    freq_curve[0] = 0
    y = np.fft.irfft(np.fft.rfft(rng.normal(size=len(t))) * freq_curve,n=len(t))
    return y / max(y.std(),1e-9)
def add(y, at, x, gain=1, loop=False):
    i = round(at*RATE)
    if loop:i %= len(y)
    n=min(len(x),len(y)-i)
    if n<=0:return
    y[i:i+n] += gain*x[:n]
    if loop and n<len(x):y[:len(x)-n] += gain*x[n:]
def hall(x,length=.6,amount=.28,loop=False):
    tails = x.copy()
    for i in range(24):
        delay = (.03 + (.97*i+rng.uniform(0,.45))/24)*length
        add(tails, delay, x, amount*np.exp(-2.8*delay/length)*rng.choice([-1.,1.]), loop)
    return tails
def write(name,x,peak=.8,loop=False):
    x -= np.mean(x)
    if not loop:
        x[:36] *= np.linspace(0,1,36)
        end(x)
    x *= peak/max(1e-9,np.max(np.abs(x)))
    samples = np.round(x*32766).astype('<i2')
    assert np.sqrt(np.mean(x*x)) > .01 and samples.min()>-32768 and samples.max()<32767
    with wave.open(str(OUT/f'{name}.wav'),'wb') as f:
        f.setframerate(RATE)
        f.setnchannels(1)
        f.setsampwidth(2)
        f.writeframes(samples.tobytes())
def strike(f, sec=1.2, partials=(1.,2.009,3.003,4.02), decay=.35):
    t = clock(sec)
    y = np.zeros_like(t)
    for k,r in enumerate(partials):
        if f*r < RATE*.46:
            y += sin(f*t*r) * env(t,.0018,decay/(1+k*.42)) / (1+k*1.6)
    return end(y)
def bell(f, sec=2):
    return strike(f,sec,(1,2.012,2.69,3.01,4.22,5.5,6.18),sec*.26)
def swipe(sec,f=600):
    t=clock(sec)
    return spray(t,f,f*.48) * np.sin(np.pi*t/sec)**3
def thud(f=100,sec=.35):
    t=clock(sec)
    y=sin(f*t + 8.0*(1-np.exp(-24*t))) + .34*spray(t,220,180)+.13*spray(t)
    return end(env(t,.001,sec/6)*y)
def drag(f, sec, shift):
    t=clock(sec)
    s = sin(f*t+shift*t*t+1.3*sin(11*t))
    return end((.4*spray(t,f*2,f*1.3)+s+.27*np.sign(s))*env(t,.025,sec*.5))
def shiver(sec):
    t=clock(sec)
    return end((.35*spray(t,1250,340)+.15*spray(t,3950,1100)+spray(t,470,170))*env(t,.07,sec/2)*(.77+.23*sin(16*t)))
def clatter(sec,count,base=1680,shape=(1.,1.43,2.17,2.95)):
    y=silence(sec)
    for t in sorted(rng.uniform(.0,sec*.8,size=count)):
        add(y,t,strike(base*rng.uniform(.8,1.5),.23,shape,.04),rng.uniform(.3,1.0))
    return y
def voice(f, sec, laugh=False):
    """Hummed vowel envelope with changing formants, breath and slight vibrato."""
    t=clock(sec)
    phase=f*(t+.04*sin(3.5*t)/22 + (.15 if laugh else -.07)*(t*t/sec - .42*t))
    y=np.zeros_like(t)
    for n in range(1, min(26,int(.45*RATE/f))):
        power=.47/n + .82*np.exp(-((f*n-680)/230)**2)+.49*np.exp(-((f*n-1250)/260)**2)+.23*np.exp(-((f*n-2740)/480)**2)
        y+=power*sin(phase*n)
    y+=.15*spray(t,1600,800)
    return end(y*np.sin(np.pi*t/sec)**1.45)
def giggle(bright):
    out=silence(3)
    for t,f,d in [(0,393,.16),(.18,455,.2),(.37,392,.3),(.78,406,.16),(.96,358,.31)]:
        f*=1.06 if bright else .92
        add(out,t,voice(f,d,True))
        if bright:add(out,t+.28,voice(f*1.22,d*.93,True),.55)
    return hall(out,1.35,.42)
def pulse(sec, f):
    t=clock(sec)
    return end((sin(f*t)*.65+sin(f*t*2.011)*.23+sin(f*t*3)*.12)*np.sin(np.pi*t/sec)**2)

def effects():
    def mix(name,sec,*layers,space=.15):
        data=silence(sec)
        for x in layers: add(data,*x)
        write(name, hall(data,.55,space))
    mix('pickup',.65,(0, bell(783,.43)),(.06,bell(1175,.4),.72))
    mix('unlock',1.1,(0, thud(175,.17)),(.1,thud(80),.83),(.15,bell(392,.76),.55),(.23,bell(587,.76),.37))
    mix('step',.31,(0,thud(98,.16)),(.05,swipe(.14,1190),.16),(.09,thud(118,.15),.3),space=.055)
    mix('wrong',.6,(0,drag(243,.18,-130),.75),(.1,drag(199,.25,-50)),(.0,swipe(.19,3100),.14))
    mix('door',1.65,(0,thud()),(.06,drag(169,1.02,29),.68),(.35,drag(131,.85,-10),.39),(1.07,thud(58,.62),1.3))
    mix('throw',.47,(0,swipe(.34,870)),(.06,swipe(.25,2440),.28))
    drops=[(t,strike(rng.uniform(120,690),.13,(1,1.9),.022),rng.uniform(.45,1.0)) for t in rng.uniform(.07,.73,size=42)]
    mix('glue',1.0,(0,swipe(.8,510),.33),*drops,(.63,thud(184,.2),.5))
    mix('light',1.12,(0,clatter(.11,3)),(.08,swipe(.73,420),.6),(.08,swipe(.40,2350),.25),(.24,bell(988,.64),.28))
    mix('shot',.52,(0,strike(284,.25,(1,3.01,5.15),.03)),(.01,swipe(.24,1060),.4),(.032,drag(406,.17,-680),.6))
    mix('cannon',1.62,(0,thud(52,1.2),1.6),(0,swipe(.19,1000),.59),(.04,swipe(.77,174),.59),(.02,bell(880,1.1),.42),(.07,bell(1174,1.1),.36),space=.21)
    mix('hurt',1.4,(0,thud(72,.58)),(.09,voice(174,.32),.6),(.17,shiver(1.1),.4))
    mix('cold',1.5,(0,shiver(1.3)),(.39,bell(2380,.44),.36),(.66,bell(2310,.46),.4))
    write('laugh',giggle(False))
    write('warm',giggle(True))
    mix('voice',1.4,(0,shiver(1.16)),(.08,voice(251,.86),.26),space=.2)
    mix('lift',2.25,(0,thud(72,.6)),(.08,drag(82,1.72,4),.32),(.05,swipe(1.75,144),.26),(1.41,thud(64,.57)),(1.43,bell(932,.8),.5))
    mix('wood',.73,(0,thud(128,.29)),(.045,strike(480,.29,(1,1.87,2.88),.05)),(.23,thud(187,.23),.7))
    mix('paper',.94,(0,swipe(.31,2860)),(.17,swipe(.43,2240),.78),(.3,swipe(.52,3680),.81),(.55,swipe(.24,960),.75))
    mix('crackle',1.16,(0,clatter(.82,18,1820)),(0,swipe(.91,3800),.22),(.03,bell(880,.83),.7),(.18,bell(1318,.86),.53))
    mix('clink',.57,(0,strike(1741,.38,(1,1.48,2.4),.068)),(.086,strike(1042,.34,(1,2.17,4.1),.05),.52))
    mix('growl',1.52,(0,voice(55,1.19),.73),(.07,voice(43,1.26),.58),(.14,voice(61,1.06),.41),(.09,drag(77,1.21,-13),.74),(.02,swipe(1.31,157)))
    mix('eat',1.27,*[(d,thud(124,.23)) for d in [0,.26,.57,.8]],*[(d,swipe(.18,1090),.5) for d in [0,.26,.57,.8]],(.03,voice(93,.89),.16))
    mix('snow',.97,(0,swipe(.56,2780)),(.16,swipe(.56,1420),.72),(.37,swipe(.36,2890),.63),(.59,thud(245,.21),.58))
    mix('sleigh',1.54,(0,clatter(.98,15,2200)),(.06,swipe(1.26,270),.66),(.03,bell(660,1.14),.8),(.12,bell(977,1.09),.48))
    mix('dive',1.91,(0,drag(356,1.49,-68)),(.11,drag(711,1.5,-129),.64),(.4,swipe(1.33,455),1.1),(1.3,thud(82,.46)))
    mix('crash',2.45,(0,drag(190,1.53,-39)),(.3,clatter(1.37,25,1190),.5),(.49,thud(74,.8),1.28),(1.23,thud(48,1.17),1.64),(1.04,swipe(1.24,355),.81),(1.26,clatter(1.13,17,757),.59),space=.19)
    mix('impact',.88,(0,thud(89,.48)),(.01,swipe(.29,410),.51),(.06,swipe(.48,2270),.42))
    mix('chain',1.72,(0,clatter(.78,9,1420)),(.23,clatter(.92,11,2350),.8),(.12,drag(224,.44,-58),.24))
    mix('bang',1.35,(0,thud(73,.67)),(.19,thud(67,.48),.47),(0,strike(221,1.2,(1,1.24,1.86),.29),.48),space=.45)
    mix('toy',.94,*[(t,thud(f,.11),v) for t,f,v in [(0,284,1),(.22,305,.65),(.37,287,.58),(.46,294,.34),(.51,243,.29)]],(.05,clatter(.52,6,1620),.47))
    mix('wind',1.91,(0,swipe(1.8,458)),(.11,swipe(1.5,1845),.2))
    mix('hum',1.25,(0,pulse(1.1,76)),(.14,pulse(.94,115),.48))
    mix('bell',1.57,(0,bell(1108,1.56)))
    mix('chime',1.94,*[(i*.11,bell(f,1.25),1-i*.12) for i,f in enumerate([392,587,783,987,1175])])
    mix('flame',1.32,(0,swipe(1.27,186)),(.1,swipe(.77,1260),.24))
    mix('heavy',1.5,(0,thud(61,1.2)),(.05,drag(78,1.18,-14),.36),(.25,swipe(1.15,123),.7))
    mix('melt',1.72,(0,swipe(1.54,630),.5),*[(.2+d, x, v) for d,x,v in drops],(.3,bell(1318,1.23),.78),(.48,bell(2093,.82),.46))
    mix('music',1.21,(0,thud(240,.21)),(.08,bell(590,.82),.75),(.2,bell(741,.81),.74))


def carillon():
    # Twelve bars of the Elf's clockwork waltz. Last motif lands on the tonic.
    score=[
      ([50,57,66],[78,81,83,85]), ([55,62,71],[86,83,81,None]),
      ([52,59,67],[79,78,76,74]), ([57,64,73],[76,None,73,69]),
      ([50,57,66],[74,81,78,76]), ([47,54,62],[74,78,83,None]),
      ([55,62,71],[79,83,86,90]), ([57,64,73],[88,None,85,81]),
      ([52,59,67],[83,79,76,83]), ([55,62,71],[86,83,79,None]),
      ([57,64,73],[81,79,76,73]), ([50,57,66],[74,None,86,None])]
    beat=30/48
    takes=silence(30)
    for bar,(chord,pitches) in enumerate(score):
        for i,note in enumerate(pitches):
            at=(4*bar+i)*beat
            add(takes,at,clatter(.23,4,2400),.058,True)
            if note is not None:
                add(takes,at,bell(pitch(note),1.35),.72,True)
                add(takes,at+.012,strike(pitch(note-12),.96),.46,True)
            bass=chord[0] if i==0 else chord[1]
            if i%2==0:
                add(takes,at,pulse(.61,pitch(bass-12)),.82,True)
                add(takes,at,thud(150,.21),.18,True)
            for c in chord:
                add(takes,at+beat*.5,strike(pitch(c),.33,decay=.1),.25,True)
            add(takes,at+beat*.76,bell(pitch(chord[i%3]+12),.46),.13,True)
    write("carol",hall(takes,.6,.14,True),.63,True)

def drone(x, f, notes, gain):
    sec=len(x)/RATE
    t=clock(sec)
    for i,(r,level) in enumerate(notes):
        hz=round(sec*f*r)/sec
        wav=sin(hz*t+.16*sin(t*(3+i)/sec))
        x += gain * level * wav * (.64+.34*sin(t*(2+i)/sec+r))
def score():
    # Main suspended six-note motif and its floor-specific transformations.
    for name,base,shift,fig in [
        ('theme',45,0,[24,31,32,29,26,24]),
        ('warden',38,1,[31,24,20,19,24,None]),
        ('sugar',41,0,[36,35,31,32,24,26]),
        ('march',40,1,[24,12,24,25,19,20]),
        ('ribbon',43,0,[29,27,31,36,32,31]),
        ('frost',38,0,[36,31,32,27,24,26]),
        ('storm',40,1,[12,19,20,24,25,19]),
        ('peace',38,0,[24,31,33,28,26,24])]:
        sec=24
        x=silence(sec)
        drone(x,pitch(base-12),[(1,.6),(1.01,.28),(1.5,.3),(2,.58),(3,.16)],.5)
        changes=[0,-4,-7,-5] if name!='peace' else [0,5,7,0]
        for bar,change in enumerate(changes):
            at=bar*6
            root=base+change
            for k in [0,7,12,15 if name!='peace' else 16]:
                add(x,at-.8,pulse(7.4,pitch(root+k)),.52 if k<=7 else .22,True)
            for i,offset in enumerate([0,1.5,2.25,3.75,4.5,5.25]):
                note=fig[(i+int(bar in [1,2]))%6]
                if note is None or name=='warden' and i%2 or name=='frost' and bar in [1,3] and i in [2,5]:
                    continue
                at2=at+offset+.16*shift*(i%2)
                hz=pitch(root+note)
                no=2.2 if name=='warden' else 1.55
                add(x,at2,bell(hz,no),.52 if i else .7,True)
                add(x,at2+.05,bell(hz*1.004,no),.19,True)
                if name in ('sugar','ribbon','storm','theme'):
                    add(x,at2+.375,strike(hz*.5,.64,decay=.17),.21,True)
            if name in ('march','storm'):
                for i in range(16 if name=='storm' else 8):
                    at3=at+i*(.375 if name=='storm' else .75)
                    add(x,at3,thud(61,.51),.51 if i%4==0 else .23,True)
                    add(x,at3+.061,strike(pitch(root + (7 if i%2 else 0)),.44),.27,True)
                    if i%4==2:add(x,at3,swipe(.18,2510),.11,True)
            if name=='peace':
                add(x,at+1.5,voice(pitch(root+12),3),.08,True)
        write(name,hall(x,1.77 if name in ['frost','theme','warden'] else .9,.18,True),.59,True)
    carillon()

def beds():
    for name,bass in [('cells',49),('machinery',55),('wrap',68),('windbed',87),('embers',62),('hush',44)]:
        t=clock(16)
        y=silence(16)
        drone(y,bass,[(1,1),(1.02,.44),(2,.48),(3,.23)],.25)
        for i,f in enumerate([90,209,481,820,1330]):
            y += (.28 if name=='windbed' else .16)*spray(t,f,.49*f)*(.69+.29*sin(t*(i+2)/16))/(i+1)
        if name=='cells':
            add(y,2.4,clatter(.6,8,1880),.27,True)
            add(y,7.5,hall(thud(79,1.6),1.42,.37),.65,True)
            add(y,7.9,thud(75,.85),.38,True)
            add(y,11.1,drag(240,1.58,54),.22,True)
        elif name=='machinery':
            for i in range(18):
                add(y,rng.uniform(0,16),drag(rng.uniform(70,163),.91,40),.19,True)
                add(y,rng.uniform(0,16),thud(rng.uniform(126,275),.29),.4,True)
            for i in range(28):add(y,i*16/28,thud(129,.16),.13,True)
        elif name=='wrap':
            for i in range(12):add(y,rng.uniform(0,16),swipe(.8,2300),.15,True)
        elif name=='windbed':
            for i in range(5):add(y,rng.uniform(0,16),swipe(3.6,rng.uniform(166,510)),.33,True)
        elif name=='embers':
            for i in range(180):add(y,rng.uniform(0,16),swipe(.015,1450),rng.uniform(.05,.39),True)
        write(name,y,.6,True)

if __name__=='__main__':
    effects()
    score()
    beds()
    print(len(list(OUT.glob('*.wav'))),'original clips')

