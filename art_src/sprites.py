import sys; sys.path.insert(0,__import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from lib import *
CARD='#d99a55'; CORAL='#ff5a45'; TEAL='#12a5a0'; CREAM='#fff3dc'; NAVY='#22305c'; YEL='#ffc22e'
W=lambda:mat('#ffffff',.25,coat=.5)
K=lambda:mat('#1b1626',.15,coat=1)
def face(ex,y,s=1,z=0,x=0):
    """on the plane y (front is -Y)"""
    with G((x,y,z),scl=s):
        if ex=='ouch':
            for sx in(-1,1):
                tube([(sx*.5,-.03,.36),(sx*.2,-.05,.22),(sx*.5,-.03,.08)],.055,K())
            tube([(-.32,-.03,-.3),(-.16,-.05,-.2),(0,-.05,-.32),(.16,-.05,-.2),(.32,-.03,-.3)],.05,K())
        else:
            big=1.18 if ex=='whee' else 1
            for sx in(-1,1):
                sph(.27*big,W(),(sx*.33,-.0,.2),(1,.35,1.12))
                sph(.155*big,K(),(sx*.33+.05,-.085,.2+(.05 if ex=='whee' else 0)),(1,.3,1.15))
                sph(.055,mat('#ffffff',.2,emit=1),(sx*.33+.1,-.14,.31),(1,.4,1))
                tube([(sx*.52,-.05,.56 if ex!='whee' else .66),(sx*.33,-.08,.63 if ex!='whee' else .75),(sx*.16,-.05,.58 if ex!='whee' else .68)],.045,mat('#5a3218',.5))
            if ex=='whee':
                sph(.3,mat('#6d1326',.4),(0,-.0,-.3),(1.05,.25,.95)); sph(.17,mat('#ff6f7d',.35),(0,-.06,-.42),(1.15,.25,.6)); box((.36,.05,.09),W(),(0,-.075,-.09),bev=.03)
            else:
                tube([(-.3,-.02,-.17),(-.18,-.06,-.32),(0,-.07,-.37),(.18,-.06,-.32),(.3,-.02,-.17)],.05,K())
        for sx in(-1,1): sph(.13,mat('#ff8a75',.7),(sx*.66,.02,-.08),(1,.2,.7))
def limbs(ex,h=.9,w=.95):
    g=W(); sk=mat('#3a2a2a',.6); sh=mat(CORAL,.35,coat=.5)
    up=1 if ex=='whee' else (.2 if ex=='ouch' else -.5)
    for sx in(-1,1):
        a=(sx*w,-.1,-.05); b=(sx*(w+.42),-.35,-.05+up*.55); limb(a,b,.065,sk,(sx*(w+.35),-.2,-.12))
        sph(.17,g,b,(1,.85,1)); sph(.07,g,(b[0]-sx*.12,b[1]-.08,b[2]+.1))
        k=(sx*.42,-.1,-h); f=(sx*.5,-.2,-h-.34); limb(k,f,.075,sk)
        sph(.2,sh,(f[0]+.04,f[1]-.1,f[2]-.02),(1.25,1.3,.75)); box((.46,.5,.08),W(),(f[0]+.04,f[1]-.1,f[2]-.14),bev=.035)
def parcel(kind,ex):
    with G((0,0,0),(0,0,-24)):
        if kind=='card':
            m=mat(CARD,.75,col2='#cd8a45',scale=2.2,bump=.08); s=1.9
            box((s,s,s),m,bev=.09); tp=mat('#f7e2b5',.3,coat=.6)
            box((.42,s+.03,.02),tp,(0,0,s/2+.005),bev=.008); box((.42,.02,.5),tp,(0,-s/2-.005,s/2-.24),bev=.008)
            for sx in(-1,1): box((s*.49,s*.98,.05),m,(sx*s*.26,0,s/2+.05),(0,-sx*7,0),bev=.02)
            box((.02,.75,.5),mat('#ffffff',.5),(s/2+.005,.1,.35),bev=.008)
            for i in range(6): box((.02,.05+.03*(i%3),.2),K(),(s/2+.02,-.15+i*.1,.42),bev=.004)
            text('FRAGILE',.3,mat('#e23b2e',.5),(s/2+.02,.05,-.35),(90,0,90))
            face(ex,-s/2,1,-.12)
        elif kind=='gift':
            m=mat('#7b4dff',.35,coat=.6); r=mat(YEL,.25,coat=.8,metal=.2); s=1.85
            box((s,s,s*.86),m,(0,0,-.13),bev=.12); box((s+.16,s+.16,.42),mat('#8f66ff',.35,coat=.6),(0,0,.72),bev=.1)
            box((.34,s+.2,s+.07),r,(0,0,0),bev=.03); box((s+.2,.34,s+.07),r,(0,0,0),bev=.03)
            for sx in(-1,1): tor(.3,.11,r,(sx*.34,0,1.2),(90,0,0),(1.25,.8,1))
            sph(.18,r,(0,0,1.12)); box((s*.9,.05,.95),m,(0,-s/2-.05,-.24),bev=.02); face(ex,-s/2-.09,.95,-.2)
        elif kind=='pizza':
            m=mat('#fff1d6',.6); red=mat('#e5392f',.45,coat=.4); s=2.25
            box((s,s,.95),m,(0,0,-.1),bev=.09); box((s+.06,s+.06,.2),red,(0,0,.42),bev=.07)
            sph(.62,mat('#ffc44d',.6,bump=.4),(0,0,.5),(1,1,.16))
            for a in range(6): cyl(.13,.05,mat('#c62f22',.5),(.38*math.cos(a*1.05),.38*math.sin(a*1.05),.6),bev=.02)
            for i in range(3): tube([(-.5+i*.5,0,.75),(-.4+i*.5,0,.95),(-.6+i*.5,0,1.15),(-.5+i*.5,0,1.35)],.05,mat('#ffffff',.9,alpha=.6),taper=[.4,1,.9,.2])
            face(ex,-s/2,.86,-.1)
        elif kind=='cooler':
            m=mat('#1fb6e8',.3,coat=.7); s=1.9
            box((2.1,1.7,1.45),m,(0,0,-.2),bev=.2); box((2.16,1.76,.42),W(),(0,0,.7),bev=.16)
            tube([(-1.08,0,.35),(-1.15,0,1.2),(0,0,1.45),(1.15,0,1.2),(1.08,0,.35)],.08,W())
            for i,x in enumerate((-.55,0,.5)): box((.36,.36,.36),mat('#d8f6ff',.08,coat=1,alpha=.75),(x,-.1,1.0),(20*i,30,15*i),bev=.07)
            face(ex,-.86,.95,-.2)
        elif kind=='crate':
            m=mat('#b9783e',.7,col2='#a4652f',scale=3,bump=.25); d=mat('#8d5428',.7,bump=.2,scale=5); s=1.8
            box((s,s,s),m,bev=.04)
            for a in(-1,1):
                for b in(-1,1):
                    box((.26,.26,s+.16),d,(a*(s/2-.06),b*(s/2-.06),0),bev=.04); box((s+.16,.26,.26),d,(0,a*(s/2-.06),b*(s/2-.06)),bev=.04); box((.26,s+.16,.26),d,(a*(s/2-.06),0,b*(s/2-.06)),bev=.04)
                    for c in(-1,1): sph(.05,mat('#e8e8f0',.25,metal=1),(a*(s/2-.06),b*(s/2+.08),c*(s/2-.06)))
            face(ex,-s/2-.06,.92,0)
        elif kind=='safe':
            m=mat('#4c5b78',.3,metal=.75,coat=.4); s=1.9
            box((s,s,s),m,bev=.14); box((s*.84,.1,s*.84),mat('#6a7ba0',.28,metal=.8),(0,-s/2-.02,0),bev=.05)
            for a in(-1,1):
                for b in(-1,1): sph(.07,mat('#c9d3ea',.2,metal=1),(a*.84,-s/2,b*.84))
            with G((s/2+.06,.0,.1),(0,0,90)):
                tor(.36,.06,mat(YEL,.2,metal=1),rot=(90,0,0)); 
                for a in range(3): cyl(.045,.7,mat(YEL,.2,metal=1),rot=(0,a*60,0))
            face(ex,-s/2-.07,.92,0)
        elif kind=='gold':
            m=mat('#ffbe26',.22,metal=.3,coat=1); s=1.85
            box((s,s,s),m,bev=.14); box((.4,s+.05,.02),mat(CORAL,.3,coat=1),(0,0,s/2+.01),bev=.008); box((.4,.02,.42),mat(CORAL,.3,coat=1),(0,-s/2-.01,s/2-.2),bev=.008)
            for i,(x,h) in enumerate(((-.62,.45),(-.31,.32),(0,.58),(.31,.32),(.62,.45))): cyl(.17,h,m,(x,0,s/2+.1+h/2),r2=.02,bev=.01); sph(.09,mat(('#ff4c6a','#33d0ff')[i%2],.1,coat=1),(x,0,s/2+.15+h))
            box((1.5,.5,.2),m,(0,0,s/2+.1),bev=.06); face(ex,-s/2,.98,-.1)
        limbs(ex,{'pizza':.5,'cooler':.88}.get(kind,.9),{'pizza':1.12,'cooler':1.05}.get(kind,.95))
def coin():
    g=mat('#ffbe1f',.2,metal=.7,coat=1); 
    with G(rot=(0,0,-18)):
        cyl(.5,.16,g,rot=(90,0,0),bev=.05); tor(.42,.06,mat('#ffd960',.2,metal=.6,coat=1),(0,-.08,0),(90,0,0)); envelope(.36,(0,-.1,0),mat('#fff0b0',.25,metal=.4),mat('#e08a00',.3))
def envelope(s,loc,m,l):
    with G(loc,scl=s):
        box((1.6,.12,1.05),m,bev=.06); tube([(-.72,-.08,.44),(0,-.1,-.12),(.72,-.08,.44)],.06,l)
def stamp():
    m=W()
    with G(rot=(0,0,-14)):
        box((1.15,.08,1.4),m,bev=.02)
        for i in range(6):
            for z in(-1,1): sph(.09,m,(-.5+i*.2,0,z*.7),(1,.4,1))
        for i in range(7):
            for x in(-1,1): sph(.09,m,(x*.58,0,-.6+i*.2),(1,.4,1))
        box((.92,.06,1.16),mat('#ff4f7b',.35,coat=.5),(0,-.03,0),bev=.02); 
        pts=[];
        for i in range(10):
            r=.36 if i%2==0 else .17; a=math.pi/2+i*math.pi/5; pts.append((r*math.cos(a),r*math.sin(a)))
        v=[(x,-.05,z) for x,z in pts]+[(x,.05,z) for x,z in pts]; f=[tuple(range(9,-1,-1))[::-1],tuple(range(10,20))[::-1]]+[(i,(i+1)%10,10+(i+1)%10,10+i) for i in range(10)]
        mesh(v,f,mat('#ffe14d',.2,metal=.3,coat=1),(0,-.1,.02),bev=.02)
def rocket():
    with G(rot=(0,72,0)):
        r=mat('#ff4938',.25,coat=1); cyl(.36,1.0,W(),bev=.05); sph(.36,r,(0,0,.5),(1,1,1.6)); cyl(.38,.16,r,(0,0,-.35))
        for a in range(3):
            with G(rot=(0,0,a*120+30)): box((.5,.08,.5),r,(.45,0,-.45),(0,20,0),bev=.03)
        sph(.17,mat('#4fd6ff',.05,coat=1),(0,-.32,.2),(1,.5,1)); cyl(.2,.2,mat('#444a5e',.3,metal=1),(0,0,-.6),r2=.28); sph(.24,mat('#ffb02e',.5,emit=4),(0,0,-.95),(1,1,1.9)); sph(.13,mat('#fff6c0',.5,emit=6),(0,0,-.85),(1,1,1.6))
def tape():
    with G(rot=(0,0,-28)):
        tor(.42,.2,mat('#3fd17a',.3,coat=.8),rot=(90,0,0),scl=(1,1,1.4)); 
        box((.22,.12,.62),W(),(0,-.36,0),bev=.04); box((.62,.12,.22),W(),(0,-.36,0),bev=.04)
def trampoline():
    m=mat('#2a2d3f',.5); r=mat(CORAL,.35,coat=.6); st=mat('#dfe6f5',.2,metal=.9)
    for x,y in((-1.2,-.5),(1.2,-.5),(-1.2,.5),(1.2,.5)): limb((x,y,1),(x*1.08,y*1.2,.06),.07,st); 
    cyl(1.55,.08,m,(0,0,1.05),scl=(1,.62,1)); tor(1.55,.17,r,(0,0,1.07),scl=(1,.62,1))
    for i in range(12):
        a=i*math.pi/6; sph(.1,W(),(1.56*math.cos(a),.97*math.sin(a),1.2),(1,1,.5))
    with G((0,0,1.11)): 
        tor(.7,.05,mat(YEL,.4),scl=(1,.62,1)); cyl(.3,.03,mat(YEL,.4),scl=(1,.62,1))
def truck():
    c=mat(TEAL,.3,coat=.9); w=W(); d=mat('#23263a',.4)
    box((3.5,1.9,2.2),w,(.55,0,1.75),bev=.16); box((1.55,1.8,1.35),c,(-1.85,0,1.25),bev=.25); box((.95,1.6,.85),c,(-1.45,0,2.1),(0,-14,0),bev=.2)
    box((.1,1.3,.62),mat('#9be8ff',.05,coat=1),(-1.99,0,2.1),(0,-14,0),bev=.04); box((.62,.06,.55),mat('#9be8ff',.05,coat=1),(-1.45,-.82,2.12),bev=.05)
    box((3.52,1.94,.32),mat(CORAL,.3,coat=.8),(.55,0,1.02),bev=.05); envelope(.75,(.55,-.98,1.95),mat(CORAL,.35,coat=.6),w)
    box((5,1.7,.28),d,(-.1,0,.6),bev=.08)
    for x in(-1.75,1.35):
        for y in(-.85,.85): cyl(.52,.36,mat('#20202c',.7),(x,y,.52),(90,0,0),bev=.09); cyl(.25,.4,mat('#e5e9f5',.2,metal=.8),(x,y-.01,.52),(90,0,0))
    sph(.17,mat('#fff3a8',.3,emit=2.5),(-2.62,-.6,1.15),(.5,1,1)); box((.12,.5,.2),d,(-2.63,.1,.85),bev=.04)
    cyl(1.3,.14,d,(.6,0,2.95),scl=(1,.6,1)); tor(1.3,.14,mat(YEL,.3,coat=.7),(.6,0,3.0),scl=(1,.6,1))
def dog():
    f=mat('#e8944a',.8,sss=.1); w=mat('#fff4e4',.8,sss=.1)
    sph(.78,f,(.35,0,.95),(1.35,.85,.88)); sph(.6,w,(-.4,0,.88),(.85,.95,1.05)); 
    for x,y in((-.55,-.35),(-.5,.35),(.95,-.35),(1.0,.35)): limb((x,y,.7),(x-.05,y,.2),.17,w); sph(.2,w,(x-.12,y,.15),(1.25,1,.7))
    with G((-.75,0,1.72),(0,8,18)):
        sph(.62,f,(0,0,0),(1.02,.95,.92)); sph(.36,w,(-.48,-.05,-.18),(1.15,.95,.8)); sph(.13,K(),(-.88,-.05,-.06)); sph(.42,w,(-.22,-.12,.12),(.8,.8,1.1))
        for y in(-1,1):
            cyl(.27,.62,f,(.12,y*.36,.68),(-y*14,8,0),r2=.05,bev=.02); cyl(.17,.44,mat('#ffb8a0',.8),(.02,y*.38-.03,.66),(-y*14,8,0),r2=.03,bev=.02,seg=20)
            sph(.14,W(),(-.42,y*.27-.06,.16),(.6,1,1.1)); sph(.09,K(),(-.49,y*.27-.07,.16),(.5,1,1.1))
        sph(.17,mat('#6d1326',.5),(-.62,-.05,-.4),(1,1,.55)); sph(.12,mat('#ff7a88',.35),(-.72,-.05,-.48),(1.2,.9,.8))
    tor(.44,.09,mat(CORAL,.3,coat=1),(-.52,0,1.32),(0,-35,0),(1,1,1)); cyl(.13,.05,mat(YEL,.2,metal=.9),(-.85,-.12,1.1),(90,0,60)); sph(.2,w,(1.42,0,1.35),(1.1,.8,1))
def hedgehog():
    b=mat('#6b4a3a',.7); sp=mat('#3d2a2c',.45); t=mat('#f0c79a',.7)
    sph(.8,b,(.15,0,.75),(1.1,.95,.95)); sph(.42,t,(-.65,0,.58),(1.1,1,.9)); sph(.12,K(),(-1.13,0,.62)); 
    for y in(-1,1): sph(.12,W(),(-.88,y*.2-.05,.82),(.7,1,1)); sph(.07,K(),(-.95,y*.2-.07,.82)); box((.25,.05,.06),sp,(-.93,y*.2-.08,.97),(0,-25*1,0),bev=.02)
    rng=random.Random(4)
    for i in range(150):
        u=i/150; ph=math.acos(1-1.15*u); th=i*2.39996; d=Vector((math.sin(ph)*math.cos(th),math.sin(ph)*math.sin(th),math.cos(ph)))
        if d.x<-.62: continue
        p=Vector((.2,0,.8))+Vector((d.x*.85,d.y*.74,d.z*.74)); q=(d+Vector((.35,0,.1))).to_track_quat('Z','Y').to_euler()
        cyl(.085,.6,sp if i%3 else mat('#d8b48a',.5),p+d*.16,[math.degrees(a) for a in q],r2=.004,bev=0,seg=8)
    for x in(-.4,.6): sph(.17,t,(x,-.35,.12),(1.2,1,.7))
def cactus():
    g=mat('#3f9d54',.55,col2='#358a49',scale=3); 
    def arm(p,r): tube(p,r,g); sph(r*.99,g,p[-1])
    arm([(0,0,0),(0,0,1.4),(0,0,2.5)],.46); arm([(0,0,1),(.85,-.1,1.0),(.95,-.1,1.4),(.95,-.1,2.0)],.27); arm([(0,0,1.3),(-.8,-.1,1.35),(-.9,-.1,1.7),(-.9,-.1,2.25)],.25)
    for k in range(7):
        a=-math.pi*k/6
        for z in range(8): cyl(.03,.26,mat('#fff7d6',.5),(.52*math.cos(a),.52*math.sin(a),.3+z*.3),(90,0,math.degrees(a)+90),r2=.002,bev=0,seg=6)
    sph(.17,mat('#ff5c9a',.5),(.1,-.1,3.0),(1.3,1.3,.8)); 
    with G((0,-.44,1.9),scl=.55): face('mad' ,0) 
    cyl(.8,.2,mat('#d29a5c',.8),(0,0,.05),bev=.08)
def icespike():
    m=mat('#a9ecff',.08,coat=1,sss=.3); rng=random.Random(2)
    for i in range(9): x=-1+i*.25; h=1+1.4*(1-abs(x))*rng.uniform(.7,1.1); cyl(.32,h,m,(x,rng.uniform(-.3,.3),h/2-.05),(rng.uniform(-8,8),x*16,0),r2=.01,bev=.01,seg=6)
    sph(1.1,mat('#f4fbff',.7),(0,0,-.05),(1.2,.6,.28))
def crystal():
    rng=random.Random(5)
    for i in range(9): x=-1+i*.25; h=.9+1.6*(1-abs(x))*rng.uniform(.6,1.1); cyl(.27,h,mat(('#ff4fd8','#9b5cff')[i%2],.1,coat=1,emit=.5),(x,rng.uniform(-.3,.3),h/2-.05),(rng.uniform(-8,8),x*18,0),r2=.02,bev=.01,seg=5)
    sph(1.1,mat('#8c86a8',.9),(0,0,-.05),(1.2,.6,.25))
def pirate():
    h=mat('#5a3fb0',.75); sk=mat('#f2b48c',.6,sss=.15); d=mat('#2a2440',.7)
    for sx in(-1,1): limb((sx*.25,0,.8),(sx*.3+(-.25 if sx<0 else .2),0,.2),.17,d); sph(.22,mat('#e8edf7',.4),(sx*.3+(-.35 if sx<0 else .1),-.05,.13),(1.4,1,.65))
    sph(.62,h,(0,0,1.3),(1,.8,1.1)); sph(.55,sk,(-.05,-.05,2.25),(1,.95,1)); sph(.62,h,(.06,.12,2.32),(1.02,.95,1.06)); sph(.54,sk,(-.1,-.2,2.22),(.95,.85,.95))
    box((1.0,.2,.27),d,(-.12,-.58,2.3),bev=.1)
    for sx in(-1,1): sph(.13,W(),(-.14+sx*.2,-.68,2.31),(1,.4,1)); sph(.07,K(),(-.19+sx*.2,-.73,2.31),(1,.4,1))
    tube([(-.3,-.66,2.0),(-.12,-.7,1.95),(.1,-.64,2.03)],.035,K())
    with G((-.75,-.5,1.35),(0,-10,-15)): box((.85,.7,.7),mat(CARD,.7),bev=.05); box((.2,.72,.72),mat('#f7e2b5',.4),bev=.01)
    limb((-.5,-.15,1.6),(-1.1,-.72,1.1),.16,h,(-.95,-.3,1.2)); sph(.17,sk,(-1.1,-.78,1.1)); limb((.5,-.15,1.6),(-.4,-.9,1.12),.16,h,(.55,-.75,1.15)); sph(.17,sk,(-.42,-.94,1.12))
def snowman():
    m=mat('#f3f9ff',.65,sss=.2,bump=.1); sph(.95,m,(0,0,.8),(1,1,.92)); sph(.66,m,(0,0,1.95)); sph(.5,m,(0,0,2.75))
    cyl(.09,.6,mat('#ff8a2a',.5),(-.3,-.55,2.72),(90,0,-28),r2=.01,bev=0)
    for sx in(-1,1): sph(.07,K(),(-.08+sx*.17,-.47,2.88))
    for z in(1.75,2.05,1.0): sph(.075,K(),(-.05,-.66 if z>1.5 else -.94,z))
    tor(.44,.13,mat(CORAL,.8),(0,0,2.38)); box((.24,.1,.7),mat(CORAL,.8),(.2,-.6,2.05),(8,10,0),bev=.05); cyl(.58,.08,d:=mat('#2b2f49',.5),(0,0,3.12)); cyl(.38,.55,d,(0,0,3.4)); cyl(.395,.14,mat(YEL,.4),(0,0,3.22))
    for sx in(-1,1): tube([(sx*.6,0,2),(sx*1.0,-.05,2.25),(sx*1.35,-.1,2.6)],.045,mat('#6b4328',.8))
def hydrant():
    r=mat('#ff4335',.35,coat=.8); g=mat(YEL,.3,coat=.7)
    cyl(.55,.18,r,(0,0,.09)); cyl(.4,1.2,r,(0,0,.7)); cyl(.5,.14,g,(0,0,1.3)); sph(.4,r,(0,0,1.36),(1,1,.75)); cyl(.12,.2,g,(0,0,1.7),seg=6)
    for sx in(-1,1): cyl(.2,.3,r,(sx*.45,0,.9),(0,90,0)); cyl(.24,.1,g,(sx*.62,0,.9),(0,90,0),seg=8)
    cyl(.24,.24,g,(0,-.45,.85),(90,0,0),seg=8)
def pool():
    p=mat('#ff7fb0',.25,coat=1); w=mat('#41c9f2',.05,coat=1)
    tor(1.35,.36,p,(0,0,.4),scl=(1,.62,1)); cyl(1.2,.1,w,(0,0,.42),scl=(1,.62,1))
    tube([(-1.35,-.1,.5),(-1.75,-.1,1.1),(-1.3,-.1,1.7),(-1.65,-.1,2.25),(-1.95,-.1,2.15)],.2,p,taper=[1.3,1.1,1,1,1]); sph(.33,p,(-1.72,-.1,2.25),(1.15,.9,.9)); cyl(.17,.5,K(),(-2.13,-.1,2.05),(0,-125,0),r2=.03); sph(.08,W(),(-1.8,-.38,2.33)); sph(.045,K(),(-1.82,-.44,2.33))
def drone():
    b=W(); c=mat(TEAL,.3,coat=1); d=mat('#23263a',.4)
    sph(.62,b,(0,0,0),(1.15,.9,.6)); sph(.5,c,(0,0,.14),(1.1,.9,.6)); sph(.2,d,(-.55,-.2,-.05)); sph(.12,mat('#4fe0ff',.1,emit=3),(-.68,-.26,-.03))
    for sx in(-1,1):
        limb((sx*.4,0,.12),(sx*1.15,0,.35),.08,d); cyl(.12,.3,c,(sx*1.2,0,.42)); cyl(.75,.03,mat('#cfe9ff',.3,alpha=.45),(sx*1.2,0,.6),scl=(1,.8,1),bev=0); sph(.09,mat(CORAL,.3),(sx*1.2,0,.64))
        limb((sx*.35,-.2,-.25),(sx*.5,-.2,-.62),.045,d)
    tube([(-.7,-.2,-.62),(0,-.2,-.66),(.7,-.2,-.62)],.05,d)
def pigeon():
    g=mat('#8e9cc0',.7); d=mat('#5d6a94',.7)
    sph(.6,g,(.1,0,0),(1.25,.9,.85)); sph(.36,mat('#4fae9a',.4,metal=.4),(-.55,0,.35),(.9,.9,1.1)); sph(.33,g,(-.68,0,.66)); cyl(.1,.32,mat('#ffab3d',.4),(-1.06,-.02,.6),(0,-95,0),r2=.02)
    sph(.12,W(),(-.8,-.27,.74),(1,.5,1)); sph(.065,K(),(-.83,-.33,.74),(1,.5,1)); box((.8,.5,.1),d,(1.0,0,.08),(0,-8,0),bev=.05)
    sph(.55,d,(.25,-.35,.62),(.65,.18,1.25),(-22,14,0)); sph(.55,d,(.35,.35,.62),(.65,.18,1.25),(22,14,0))
def alien():
    g=mat('#7be05a',.35,sss=.2,coat=.6); sph(.7,g,(0,0,.85),(1,.85,1.1)); sph(.85,g,(0,0,2.0),(1.15,.9,.85))
    for sx in(-1,1): sph(.25,K(),(sx*.36-.1,-.68,2.05),(1,.4,1.3),(0,sx*14,0)); sph(.07,mat('#ffffff',.2,emit=1),(sx*.36-.03,-.8,2.2)); limb((sx*.4,0,2.65),(sx*.62,0,3.15),.05,g); sph(.14,mat('#ffe14d',.3,emit=1.5),(sx*.62,0,3.2)); limb((sx*.6,-.1,1.1),(sx*1.1,-.2,1.7),.12,g); sph(.17,g,(sx*1.1,-.2,1.75)); sph(.27,g,(sx*.32,-.1,.14),(1.1,1.2,.6))
    tube([(-.35,-.7,1.62),(-.1,-.78,1.52),(.18,-.72,1.64)],.04,K())
def balloon():
    for i,(x,z,c) in enumerate(((-.6,1.3,CORAL),(.6,1.35,TEAL),(0,1.85,YEL),(-.05,1.1,'#7b4dff'))): sph(.55,mat(c,.12,coat=1),(x,-.2 if i==3 else .1,z),(1,1,1.18)); tube([(x,0,z-.62),(x*.4,0,.1),(0,0,-.55)],.02,W())
    box((.95,.9,.8),mat('#ffb81f',.2,metal=.6,coat=1),(0,0,-.95),(0,0,-20),bev=.1); box((1.0,.95,.15),mat(CORAL,.3,coat=1),(0,0,-.95),(0,0,-20),bev=.03)
def gate():
    r=mat('#e8402f',.35,coat=.6); w=W(); st=mat('#5b6684',.3,metal=.6)
    for x in(-1.0,1.0): box((.9,2.2,9),st,(x*1.25,0,4.5),bev=.15); box((1.05,2.4,.5),mat(YEL,.4,coat=.5),(x*1.25,0,.25),bev=.1)
    for i in range(8): box((1.7,1.5,1.02),r if i%2 else w,(0,0,.6+i*1.03),bev=.1)
    box((4.4,2.6,1.3),mat(NAVY,.35,coat=.6),(0,0,9.3),bev=.2); text('CUSTOMS',.85,mat('#ffe08a',.4,emit=1.6),(0,-1.36,9.3))
    for x in(-1.6,1.6): cyl(.3,.12,st,(x,0,10.0)); sph(.32,mat('#ff3b30',.2,emit=2.5),(x,0,10.15))
def gatebroken():
    st=mat('#5b6684',.3,metal=.6)
    for x in(-1.0,1.0): box((.9,2.2,9),st,(x*1.25,1.0,4.5),bev=.15); box((1.05,2.4,.5),mat(YEL,.4,coat=.5),(x*1.25,1,.25),bev=.1)
    box((4.4,2.6,1.3),mat(NAVY,.35,coat=.6),(0,1,9.3),bev=.2); text('OPEN',.85,mat('#7dffa0',.4,emit=1.6),(0,-.36,9.3))
    for x in(-1.6,1.6): cyl(.3,.12,st,(x,1,10.0)); sph(.32,mat('#49e36e',.2,emit=2.5),(x,1,10.15))
def cannon_base():
    c=mat(TEAL,.3,coat=.9); y=mat(YEL,.3,coat=.7); box((3.2,2.2,.6),mat('#2b3350',.4,metal=.4),(0,0,.45),bev=.18)
    for x in(-1.0,1.0): 
        for yy in(-1,1): cyl(.5,.35,mat('#20202c',.7),(x,yy,.5),(90,0,0),bev=.08); cyl(.24,.4,y,(x,yy*1.02,.5),(90,0,0))
    mesh([(-1,-.95,.6),(1,-.95,.6),(.28,-.95,2.3),(-.28,-.95,2.3),(-1,-.65,.6),(1,-.65,.6),(.28,-.65,2.3),(-.28,-.65,2.3)],[(0,1,2,3),(7,6,5,4),(0,4,5,1),(1,5,6,2),(2,6,7,3),(3,7,4,0)],c,bev=.08); cyl(.4,.3,y,(0,-1.0,2.0),(90,0,0)); envelope(.2,(0,-1.18,2.0),W(),mat(CORAL,.4))
def cannon_barrel():
    c=mat(CORAL,.28,coat=1); y=mat(YEL,.25,coat=.8); d=mat('#1d1830',.6)
    with G(rot=(0,90,0)):
        cyl(1.0,3.6,c,(0,0,1.2),r2=1.15,bev=.08); sph(1.0,c,(0,0,-.6),(1,1,.8)); sph(.24,y,(0,0,-1.5)); cyl(1.25,.4,y,(0,0,3.0),r2=1.32,bev=.1); cyl(1.05,.05,d,(0,0,3.22),bev=0); cyl(1.08,.3,y,(0,0,.2),bev=.08); cyl(1.13,.18,W(),(0,0,1.7),bev=.05)
def warehouse():
    w=mat('#f5ead6',.6); t=mat(TEAL,.45,coat=.3); d=mat('#2b3350',.5)
    box((15,5,8),w,(0,3,4),bev=.12); box((15.5,5.6,.7),t,(0,3,8.2),bev=.15); box((15.1,5.1,1.0),mat(CORAL,.45),(0,3,.6),bev=.05)
    for x in(-4.6,0,4.6):
        box((3.4,.3,4.2),d,(x,.5,2.3),bev=.08)
        for i in range(6): box((3.1,.15,.55),mat('#93a1c4',.35,metal=.5),(x,.35,.7+i*.64),bev=.06)
        box((3.7,1.4,.18),mat(YEL,.4),(x,-.1,4.7),(14,0,0),bev=.05)
    text('RETURN TO SENDER',1.35,mat(CORAL,.4,coat=.5),(0,.42,6.4),ext=.09); 
    for i,(x,s) in enumerate(((-6.6,1.2),(-5.6,.9),(6.4,1.3),(7.2,.8))): box((s,s,s),mat(CARD,.75),(x,-1.2,s/2),(0,0,i*17),bev=.06); box((.24,s+.02,s+.02),mat('#f7e2b5',.4),(x,-1.2,s/2),(0,0,i*17),bev=.01)
    box((1.0,1.0,.8),mat(CARD,.75),(-6.3,-1.2,1.6),(0,0,12),bev=.05)
def dest(k):
    wall,roof,door={'suburb':('#ffe9b8','#d9533f','#1b8f8a'),'city':('#c56a4a','#4a4660','#2c5fd0'),'desert':('#f5b27a','#b5533c','#17a08f'),'snow':('#a8693c','#eef7ff','#d9402f'),'moon':('#e6eaf5','#6c5ce7','#ff8a2a')}[k]
    wm=mat(wall,.65,bump=.05); rm=mat(roof,.6); t=W(); glow=mat('#ffd98a',.3,emit=1.5)
    if k=='moon':
        sph(3.4,mat(wall,.3,coat=.6),(1.2,2.6,.6),(1.15,.9,1)); 
        for a in range(5): tor(3.42,.07,mat('#9aa4c4',.3,metal=.6),(1.2,2.6,.6),(90,0,a*36),(1.15,1,.9))
        cyl(1.25,2.2,mat(wall,.3,coat=.6),(-.8,.2,1.5),(90,0,0)); cyl(1.0,.2,mat(door,.35,coat=.7),(-.8,-.95,1.5),(90,0,0)); cyl(.35,.25,glow,(-.8,-1.0,1.8),(90,0,0)); limb((2.6,2,3.6),(2.6,2,5.4),.06,t); sph(.25,mat('#ff3b30',.2,emit=2.5),(2.6,2,5.5))
        for x in(2.1,3.4): sph(.55,glow,(x,-.35,1.7),(1,.3,1))
    else:
        h=6.4 if k=='city' else 3.6
        box((7,5,h),wm,(1,3,h/2),bev=.08)
        if k in('suburb','snow'):
            v=[(-3.1,.1,h-.1),(5.1,.1,h-.1),(1,.1,h+2.6),(-3.1,5.9,h-.1),(5.1,5.9,h-.1),(1,5.9,h+2.6)]
            mesh([(-2.5,.5,h),(4.5,.5,h),(1,.5,h+2.3),(-2.5,5.5,h),(4.5,5.5,h),(1,5.5,h+2.3)],[(0,1,2),(5,4,3),(0,3,4,1),(1,4,5,2),(2,5,3,0)],wm,bev=.02)
            for sx in(-1,1): box((4.9,6.2,.32 if k=='suburb' else .55),rm,(1+sx*2.02,3,h+1.12),(0,sx*33.5,0),bev=.12)
            cyl(.55,.2,t,(1,.42,h+1.0),(90,0,0)); cyl(.42,.24,glow,(1,.4,h+1.0),(90,0,0)); box((.9,.9,2),mat('#a5503d',.8),(3.4,3.6,h+2),bev=.05)
        else:
            box((7.5,5.5,.5),rm,(1,3,h+.2),bev=.1); box((7.3,5.3,.3),t,(1,3,h-.2),bev=.05)
        rows=[1.9] if h<5 else [1.9,4.7]
        for z in rows:
            for x in((2.4,3.7) if z<3 else(-1.2,1.0,3.2)): box((1.05,.2,1.4),t,(x,.45,z),bev=.05); box((.82,.24,1.15),glow,(x,.42,z),bev=.03); box((.07,.3,1.2),t,(x,.4,z),bev=.01); box((1.2,.4,.14),t,(x,.35,z-.75),bev=.03)
        box((1.7,.25,2.7),t,(-.8,.45,1.6),bev=.06); box((1.35,.3,2.4),mat(door,.35,coat=.7),(-.8,.36,1.5),bev=.06); sph(.1,mat(YEL,.2,metal=1),(-.35,.15,1.4)); box((.8,.32,.5),glow,(-.8,.34,2.25),bev=.05)
        box((4.0,2.6,.35),t,(-.8,-.9,.2),bev=.06); box((2,.7,.18),t,(-.8,-2.4,.1),bev=.04)
        for x in(-2.6,1.0): cyl(.13,3.0,t,(x,-1.95,1.8)); sph(.2,t,(x,-1.95,3.3))
        box((4.4,2.9,.25),rm,(-.8,-.8,3.35),(8,0,0),bev=.08)
        if k=='desert': limb((4.9,-.5,0),(4.9,-.5,4.6),.1,mat('#55607c',.4)); box((2.6,.3,1.1),mat('#ff4f7b',.4,coat=.5),(4.9,-.6,5),bev=.15); text('MOTEL',.72,mat('#fff3a8',.3,emit=2.5),(4.9,-.8,5))
    for sx in(-1,1): cyl(.28,.5,mat('#c96a45',.8),(-.8+sx*1.25,-1.6 if k!='moon' else -2,.6),r2=.36); sph(.46,mat({'desert':'#4ba35a','snow':'#2f7d55','moon':'#c05cff'}.get(k,'#49b35c'),.8,bump=.6,scale=8),(-.8+sx*1.25,-1.6 if k!='moon' else -2,1.15))
    box((1.5,.7,.08),mat(CORAL,.9),(-.8,-1.5 if k!='moon' else -1.8,.42 if k!='moon' else .1),bev=.03)
    limb((-3.9,-1.8,0),(-3.9,-1.8,1.5),.1,mat('#7a5236',.8)); box((1.2,.7,.65),mat(CORAL,.35,coat=.7),(-3.9,-1.8,1.75),bev=.2); box((.06,.1,.5),mat(YEL,.4),(-3.6,-2.2,2.1),bev=.02)
KINDS=['card','gift','pizza','cooler','crate','safe','gold']
JOBS={}
for k in KINDS:
    for e in('smile','whee','ouch'): JOBS[f'box_{k}_{e}']=(lambda k=k,e=e:parcel(k,e),dict(ppm=100,frame=(-1.75,1.75,-1.75,1.75)))
for n,f,p in(('coin',coin,110),('stamp',stamp,110),('rocket',rocket,100),('tape',tape,110),('trampoline',trampoline,90),('truck',truck,90),('dog',dog,100),('hedgehog',hedgehog,100),('cactus',cactus,90),('icespike',icespike,90),('crystal',crystal,90),('pirate',pirate,95),('snowman',snowman,85),('hydrant',hydrant,100),('pool',pool,90),('drone',drone,100),('pigeon',pigeon,100),('alien',alien,90),('balloon',balloon,95),('gate',gate,62),('gatebroken',gatebroken,62),('cannon_base',cannon_base,90),('cannon_barrel',cannon_barrel,90),('warehouse',warehouse,58)): JOBS[n]=(f,dict(ppm=p))
for k in('suburb','city','desert','snow','moon'): JOBS['dest_'+k]=(lambda k=k:dest(k),dict(ppm=62))
if __name__=='__main__':
    a=sys.argv[1:]; todo=[j for j in JOBS if not a or any(j.startswith(x) for x in a)]
    for j in todo:
        reset(); rig(); JOBS[j][0](); render(j,samples=48,**{**JOBS[j][1],"ppm":JOBS[j][1]["ppm"]*1.35})
