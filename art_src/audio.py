import numpy as np, subprocess, os
from scipy.io import wavfile
from scipy.signal import butter,lfilter
SR=44100; O=os.path.dirname(os.path.abspath(__file__))+'/../audio/'; rng=np.random.default_rng(1)
T=lambda d:np.arange(int(d*SR))/SR
def env(n,a=.003,k=6): t=np.arange(n)/SR; return np.minimum(1,t/a)*np.exp(-k*t)
def sweep(f0,f1,d,shape='sin',c=1): 
    t=T(d); f=f0+(f1-f0)*(t/d)**c; p=2*np.pi*np.cumsum(f)/SR
    return {'sin':np.sin(p),'tri':2/np.pi*np.arcsin(np.sin(p)),'sq':np.tanh(3*np.sin(p))}[shape]
def noise(d,lo,hi): b,a=butter(2,[lo/(SR/2),min(.99,hi/(SR/2))],'band'); return lfilter(b,a,rng.standard_normal(int(d*SR)))
def mix(*p):
    n=max(int(o*SR)+len(s) for o,s in p); r=np.zeros(n)
    for o,s in p: i=int(o*SR); r[i:i+len(s)]+=s
    return r
def save(n,s,g=.85): s=s/np.abs(s).max()*g; f=min(300,len(s)//4); s[-f:]*=np.linspace(1,0,f); wavfile.write(O+n+'.wav',SR,(s*32767).astype(np.int16))
def bell(f,d,k=5): t=T(d); return (np.sin(2*np.pi*f*t)+.4*np.sin(2*np.pi*f*2.76*t)*np.exp(-9*t)+.25*np.sin(2*np.pi*f*2*t))*env(len(t),.002,k)
def boing(f,d=.38): t=T(d); return np.sin(2*np.pi*np.cumsum(f*(1+.9*t/d)*(1+.13*np.sin(2*np.pi*19*t)))/SR)*env(len(t),.004,7)
save('bounce',mix((0,boing(210)),(0,.4*sweep(120,60,.1)*env(int(.1*SR),.002,25))))
save('perfect',mix((0,boing(280,.45)),(0,.8*sweep(180,45,.22)*env(int(.22*SR),.002,12)),(.02,.5*bell(1318,.5)),(.08,.5*bell(1976,.6)),(0,.3*noise(.12,800,6000)*env(int(.12*SR),.001,30))))
save('ground',mix((0,sweep(150,55,.16)*env(int(.16*SR),.001,18)),(0,.45*noise(.14,200,1800)*env(int(.14*SR),.001,28))))
save('ouch',mix((0,.7*sweep(420,140,.25,'sq')*env(int(.25*SR),.003,9)),(0,.5*noise(.1,1500,7000)*env(int(.1*SR),.001,35))))
save('coin',mix((0,bell(1568,.12,20)),(.055,bell(2093,.3,11))),.55)
save('stomp',mix((0,noise(.22,500,4500)*env(int(.22*SR),.02,10)),(0,.6*sweep(900,200,.2)*env(int(.2*SR),.005,9))),.6)
save('launch',mix((0,1.2*sweep(130,32,.5)*env(int(.5*SR),.001,6)),(0,.9*noise(.5,60,2500)*env(int(.5*SR),.001,8)),(.05,.4*noise(.7,900,6000)*env(int(.7*SR),.1,5))),.95)
save('rocket',mix((0,noise(.8,200,3500)*env(int(.8*SR),.03,4)),(0,.5*sweep(200,900,.6,'tri')*env(int(.6*SR),.02,4))),.8)
save('gate_break',mix((0,sweep(110,30,.5)*env(int(.5*SR),.001,6)),*[(rng.uniform(0,.35),rng.uniform(.2,.6)*noise(.15,300,5000)*env(int(.15*SR),.001,25)) for _ in range(16)],(.1,.4*bell(880,.6)),(.2,.4*bell(1318,.7))),.95)
save('gate_hit',mix((0,sweep(200,50,.35)*env(int(.35*SR),.001,9)),(0,.5*bell(240,.6,6)),(0,.6*noise(.2,300,3000)*env(int(.2*SR),.001,18))))
save('bark',mix(*[(o,sweep(420,260,.11,'sq')*env(int(.11*SR),.008,14)+.4*noise(.11,500,2500)*env(int(.11*SR),.005,20)) for o in(0,.16)]),.6)
save('honk',mix(*[(o,sum(np.tanh(2*np.sin(2*np.pi*f*T(.13))) for f in(392,494))*np.minimum(1,np.minimum(T(.13)/.01,(.13-T(.13))/.02))) for o in(0,.17)]),.4)
save('splash',mix((0,noise(.5,600,7000)*env(int(.5*SR),.01,9)),*[(rng.uniform(0,.3),.3*sweep(500,1400,.06)*env(int(.06*SR),.005,20)) for _ in range(6)]),.6)
save('pop',mix((0,noise(.05,800,8000)*env(int(.05*SR),.0005,60)),(0,sweep(700,200,.07)*env(int(.07*SR),.001,30))),.7)
save('click',mix((0,sweep(700,1050,.05)*env(int(.05*SR),.002,35))),.45)
save('buy',mix((0,bell(784,.2,12)),(.07,bell(1047,.2,12)),(.14,bell(1568,.5,7))),.6)
save('deny',mix((0,sweep(220,180,.1,'sq')*env(int(.1*SR),.004,14)),(.1,sweep(180,140,.14,'sq')*env(int(.14*SR),.004,12))),.4)
save('star',mix((0,bell(1047,.6,5)),(.05,bell(1568,.6,5)),(.1,bell(2093,.8,4))),.6)
br=lambda f,d:(sum(np.sin(2*np.pi*f*h*T(d))/h for h in(1,2,3,4,5)))*np.minimum(1,T(d)/.02)*np.exp(-2.2*T(d))
save('delivered',mix(*[(o,br(f,d)) for o,f,d in((0,523,.18),(.14,523,.18),(.28,523,.18),(.42,784,.9),(.42,659,.9),(.42,523,.9),(.42,1047,.9))],(.42,.6*noise(.9,3000,11000)*env(int(.9*SR),.005,4))),.8)
save('fail',mix(*[(i*.2,br(f,.35)*(1+.0*i)) for i,f in enumerate((392,370,349,330))]),.5)
save('fever',mix((0,sweep(300,1500,.6,'tri')*env(int(.6*SR),.05,2)),*[(.1*i,.6*bell(f,.5)) for i,f in enumerate((784,988,1175,1568,1976))]),.75)
# music: 16-bar marimba / uke groove, loops exactly
bpm=126; b=60/bpm; bars=16; N=int(bars*4*b*SR); L=np.zeros((N,2))
def put(s,at,pan=0,g=1):
    i=int(at*b*SR)%N; idx=(np.arange(len(s))+i)%N; np.add.at(L[:,0],idx,s*g*(1-pan)*.7); np.add.at(L[:,1],idx,s*g*(1+pan)*.7)
mf=lambda m:440*2**((m-69)/12)
def marimba(m,d=.5): f=mf(m); t=T(d); return (np.sin(2*np.pi*f*t)*np.exp(-7*t)+.35*np.sin(2*np.pi*f*4*t)*np.exp(-22*t)+.1*np.sin(2*np.pi*f*10*t)*np.exp(-60*t))*np.minimum(1,t/.002)
def uke(m,d=.35):
    f=mf(m); n=int(SR/f); buf=rng.uniform(-1,1,n); out=np.zeros(int(d*SR)); 
    for i in range(0,len(out),n): k=min(n,len(out)-i); out[i:i+k]=buf[:k]; buf=.5*(buf+np.roll(buf,1))*.995
    return out*np.minimum(1,T(d)/.002)*np.exp(-5*T(d))
def bass(m,d): t=T(d); f=mf(m); return (np.sin(2*np.pi*f*t)+.35*np.sin(4*np.pi*f*t))*np.minimum(1,t/.006)*np.exp(-3.2*t)
def whistle(m,d): t=T(d); f=mf(m)*(1+.006*np.sin(2*np.pi*5.5*t)*np.minimum(1,t/.15)); return np.sin(2*np.pi*np.cumsum(f)/SR)*np.minimum(1,np.minimum(t/.03,(d-t)/.05).clip(0))
ch=[(48,[60,64,67,72]),(45,[57,60,64,69]),(41,[60,65,69,72]),(43,[59,62,67,71])]*3+[(41,[60,65,69,72]),(43,[59,62,67,71]),(40,[59,64,67,71]),(43,[62,65,67,71])]
mel=[76,None,79,76,None,74,72,None, 72,None,76,72,None,71,69,None, 77,None,76,77,None,81,79,None, 74,None,76,74,71,None,67,None]
kick=sweep(150,42,.2)*env(int(.2*SR),.001,14); sn=noise(.13,1200,7000)*env(int(.13*SR),.001,24); sh=noise(.05,6000,14000)*env(int(.05*SR),.004,50); clap=mix(*[(o,noise(.09,900,4500)*env(int(.09*SR),.001,40)) for o in(0,.011,.023)])
for bar in range(bars):
    r,c=ch[bar]; o=bar*4
    for q,m,d in((0,r,.4),(1.5,r+12,.25),(2,r+7,.35),(3,r+12,.25),(3.5,r+7,.22)): put(bass(m-12 if m>47 else m,d),o+q,0,.55)
    for q in(.5,1.5,2.5,3.5):
        for i,m in enumerate(c): put(uke(m),o+q+i*.018,-.35,.13)
    for q in range(8):
        if (q*3+bar)%8<5: put(marimba(c[(q*3+bar)%4]+12,.4),o+q*.5+(.0 if q%2==0 else .04),.35,.16)
    for q in(0,2,2.75): put(kick,o+q,0,.55)
    for q in(1,3): put(sn,o+q,.05,.16); put(clap,o+q,-.1,.16)
    for q in range(8): put(sh,o+q*.5+(.04 if q%2 else 0),.25,.07 if q%2 else .045)
    if bar>=4:
        for q in range(8):
            m=mel[((bar%4)*8+q)]
            if m and bar<12: put(marimba(m,.5),o+q*.5,0,.3); 
            if m and 8<=bar<12: put(whistle(m+12,.24),o+q*.5,.1,.07)
    if bar>=12:
        for q,m in((0,c[2]+12),(1.5,c[3]+12),(3,c[1]+12)): put(whistle(m,.6),o+q,.1,.1); put(marimba(m,.6),o+q,0,.25)
L=np.tanh(L/np.abs(L).max()*1.5); L=L/np.abs(L).max()*.8; wavfile.write('/tmp/music.wav',SR,(L*32767).astype(np.int16))
subprocess.run(['ffmpeg','-y','-loglevel','error','-i','/tmp/music.wav','-c:a','libvorbis','-q:a','4',O+'music.ogg'])
