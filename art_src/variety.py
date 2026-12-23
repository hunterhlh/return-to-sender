import sys,os; sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
from sprites import *
DK='#23263a'
def eyes(x,y,z,s=.13,gap=.3,look=-.05):
    for d in(-1,1): sph(s,W(),(x+d*gap/2,y,z),(1,.5,1.1)); sph(s*.55,K(),(x+d*gap/2+look,y-s*.5,z),(1,.4,1.1))
def wheel(x,r=.45,ys=(-.8,.8)):
    for y in ys: cyl(r,.34,mat('#20202c',.7),(x,y,r),(90,0,0),bev=.08); cyl(r*.5,.38,mat('#e5e9f5',.2,metal=.8),(x,y-.01,r),(90,0,0))
# ---- Maple Street
def mower():
    r=mat('#ff4335',.3,coat=.9); d=mat(DK,.5); box((2.2,1.5,.6),r,(0,0,.65),bev=.18); box((.9,1.0,.55),mat('#3a4364',.4,metal=.4),(-.25,0,1.15),bev=.14); cyl(.2,.2,mat(YEL,.3,coat=.7),(-.25,0,1.5)); 
    for x in(-.8,.8): wheel(x,.32,(-.7,.7))
    limb((.9,-.4,.9),(2.0,-.4,1.9),.06,d); limb((.9,.4,.9),(2.0,.4,1.9),.06,d); limb((2.0,-.4,1.9),(2.0,.4,1.9),.08,r); eyes(-1.0,-.45,.85,.17,.34); 
    for i in range(5): cyl(.13,.42,W(),(-1.15,-.5+i*.25,.42),(0,-90,0),r2=.01,bev=0,seg=8)
# ---- Downtown
def taxi():
    y=mat('#ffc21f',.25,coat=1); g=mat('#9be8ff',.05,coat=1); box((4.4,1.8,.95),y,(0,0,.95),bev=.28); box((2.4,1.6,.9),y,(-.15,0,1.75),bev=.3); box((2.1,1.66,.6),g,(-.15,0,1.78),bev=.16); box((.16,1.7,.7),y,(-.1,0,1.78),bev=.05)
    for i in range(12): box((.18,.03,.18),mat(DK if i%2 else '#ffffff',.4),(-1.1+i*.2,-.905,1.0),bev=.005); box((.18,.03,.18),mat('#ffffff' if i%2 else DK,.4),(-1.1+i*.2,-.905,.82),bev=.005)
    wheel(-1.35); wheel(1.35); sph(.17,mat('#fff3a8',.3,emit=2.5),(2.18,-.55,1.05),(.5,1,1)); sph(.13,mat('#ff3b30',.3,emit=1.5),(-2.18,-.55,1.05),(.5,1,1)); box((.12,1.7,.2),mat('#cfd7ea',.25,metal=.8),(2.2,0,.6),bev=.04)
    box((1.15,.55,.42),mat('#fff6d8',.3,emit=.5),(-.15,0,2.42),bev=.1); text('TAXI',.32,mat(DK,.5),(-.15,-.72,2.36)); box((1.05,.1,.4),mat('#fff6d8',.3,emit=.5),(-.15,-.66,2.36),bev=.03); tor(1.0,.12,mat(CORAL,.35,coat=.6),(-.15,0,2.68),scl=(1.05,.62,1)); cyl(.95,.08,mat(DK,.5),(-.15,0,2.66),scl=(1.05,.62,1))
def hotdog():
    r=mat('#e5392f',.35,coat=.6); w=W(); b=mat('#e9a45a',.55); s=mat('#c9492e',.35,coat=.6); box((2.5,1.4,1.3),r,(0,0,1.1),bev=.1); box((2.6,1.5,.16),mat('#dfe6f5',.2,metal=.8),(0,0,1.8),bev=.04); wheel(-.7,.42,(-.7,.7)); wheel(.7,.42,(-.7,.7))
    box((1.5,.04,.6),w,(0,-.72,1.15),bev=.01); text('HOT DOGS',.3,mat('#e5392f',.5),(0,-.76,1.15)); tube([(-1.25,0,2.3),(0,0,2.18),(1.25,0,2.3)],.36,b); tube([(-1.5,0,2.62),(0,0,2.42),(1.5,0,2.62)],.27,s); sph(.27,s,(-1.5,0,2.62)); sph(.27,s,(1.5,0,2.62))
    tube([(-1.2+i*.27,-.1,2.72-.12*math.sin((i+.0)*.36)+.1*(-1)**i) for i in range(10)],.06,mat('#ffd21f',.3,coat=.8))
def manhole():
    d=mat('#5b6684',.35,metal=.7); cyl(1.15,.16,d,(0,0,.08),scl=(1,.62,1)); tor(1.15,.12,mat(YEL,.4,coat=.5),(0,0,.12),scl=(1,.62,1))
    for i in range(5): box((.14,.9 if i in(1,2,3) else .55,.08),mat(DK,.6),(-.6+i*.3,0,.18),bev=.02)
def awning():
    for i in range(8): box((.55,1.6,.14),mat(CORAL if i%2 else '#ffffff',.55),(-1.93+i*.55,0,.1),(16,0,0),bev=.04); sph(.28,mat(CORAL if i%2 else '#ffffff',.55),(-1.93+i*.55,-.78,-.14),(1,.35,1))
    box((4.6,.18,.2),mat('#dfe6f5',.2,metal=.8),(0,.75,.36),bev=.05)
    for x in(-2.0,2.0): limb((x,.75,.36),(x,.75,-9.5),.07,mat('#3a4364',.4,metal=.5))
def barricade():
    o=mat('#ff8a1e',.4,coat=.5); w=W(); d=mat(DK,.5)
    for x in(-.95,.95): limb((x,-.4,0),(x,0,1.5),.07,d); limb((x,.4,0),(x,0,1.5),.07,d)
    for z in(.65,1.25): 
        box((2.6,.16,.42),w,(0,-.18,z),bev=.05)
        for i in range(4): box((.3,.18,.44),o,(-.95+i*.63,-.18,z),(0,28,0),bev=.02)
    for x in(-.95,.95): sph(.2,mat('#ff3b30',.2,emit=3),(x,-.1,1.72))
    for x in(-1.6,1.6): cyl(.32,.9,o,(x,-.3,.5),r2=.05,bev=.02); cyl(.24,.2,w,(x,-.3,.55),r2=.17,bev=.01); box((.8,.8,.1),o,(x,-.3,.05),bev=.03)
def heli():
    r=mat('#ff4335',.28,coat=1); d=mat(DK,.4); sph(1.0,r,(0,0,0),(1.25,.9,.95)); sph(.86,mat('#9be8ff',.05,coat=1),(.45,-.1,.1),(1.05,.88,.85)); tube([(-.9,0,.15),(-2.0,0,.35),(-3.0,0,.6)],.24,r,taper=[1.3,.9,.6]); box((.5,.1,.9),r,(-3.0,0,.9),(0,-20,0),bev=.05); cyl(.5,.03,mat('#cfe9ff',.3,alpha=.5),(-3.05,-.2,.8),(90,0,0),bev=0)
    cyl(.1,.6,d,(0,0,1.15)); cyl(3.0,.03,mat('#cfe9ff',.3,alpha=.42),(0,0,1.45),scl=(1,.35,1),bev=0); box((5.6,.16,.05),d,(0,0,1.45),(0,0,12),bev=.02)
    for y in(-.5,.5): limb((-.9,y,-1.2),(1.0,y,-1.2),.07,d); limb((-.4,y,-1.2),(-.3,y*.8,-.75),.05,d); limb((.5,y,-1.2),(.4,y*.8,-.75),.05,d)
    text('NEWS',.42,W(),(-.55,-.9,-.35)); limb((.0,0,-.9),(0,0,-2.1),.045,d); tor(.3,.09,mat(YEL,.3,coat=.7),(0,0,-2.35),(90,0,0))
# ---- Cactus Highway
def armadillo():
    s=mat('#b98a62',.55,coat=.2); l=mat('#e3bd92',.7)
    for i in range(6): x=-.75+i*.32; r=.88*math.sqrt(max(.1,1-((x-.05)/1.15)**2)); cyl(r,.3,s if i%2 else mat('#9c7150',.55),(x,0,.85),(0,90,0),bev=.09)
    sph(.36,l,(-1.2,-.05,.75),(1.3,.85,.8)); cyl(.17,.5,l,(-1.6,-.05,.62),(0,-100,0),r2=.08,bev=.03); eyes(-1.25,-.35,.92,.09,.16); 
    for y in(-.18,.18): cyl(.12,.42,l,(-1.0,y,1.2),(0,-14,0),r2=.03,bev=.02)
    for x in(-.5,.55): sph(.2,l,(x,-.45,.16),(1.2,1,.8))
    tube([(1.0,0,.6),(1.5,0,.4),(1.95,0,.55)],.14,l,taper=[1.2,.8,.2])
def ramp():
    b=mat('#b9783e',.7,bump=.2); y=mat('#ff4335',.35,coat=.6); 
    mesh([(-2.2,-.9,0),(2.0,-.9,0),(2.0,-.9,2.0),(-2.2,.9,0),(2.0,.9,0),(2.0,.9,2.0)],[(0,1,2),(5,4,3),(0,3,4,1),(1,4,5,2),(0,2,5,3)],b,bev=.05)
    L=math.hypot(4.2,2.0); a=-math.degrees(math.atan2(2.0,4.2)); box((L,1.95,.14),y,(-.1,0,1.05),(0,a,0),bev=.05)
    for i in range(3): 
        with G((-1.1+i*1.0,0,.6+i*.475),(0,a,0)): box((.24,.95,.05),W(),(.12,-.3,.09),(0,0,42),bev=.01); box((.24,.95,.05),W(),(.12,.3,.09),(0,0,-42),bev=.01)
    for z in(.6,1.3): box((.1,1.6,.18),mat('#8d5428',.7),(2.05,0,z),bev=.03)
def barrel():
    r=mat('#e5392f',.35,coat=.6,metal=.2); cyl(.78,2.0,r,(0,0,1.0),bev=.08)
    for z in(.35,1.0,1.65): tor(.79,.07,mat('#b8241c',.35,metal=.3),(0,0,z))
    box((.9,.1,.75),mat(YEL,.4),(0,-.77,1.0),(0,45,0),bev=.04); text('!',.75,mat(DK,.5),(0,-.86,1.0)); cyl(.12,.14,mat('#cfd7ea',.2,metal=.8),(.3,0,2.05)); tube([(.3,0,2.05),(.35,0,2.4),(.6,0,2.45)],.04,mat('#4a3a30',.8)); sph(.15,mat('#ffd24a',.3,emit=6),(.65,0,2.5))
def tumbleweed():
    rg=random.Random(3); m=[mat('#c79a55',.9),mat('#a87a3c',.9),mat('#dcb670',.9)]
    for i in range(34):
        ax=Vector((rg.uniform(-1,1),rg.uniform(-1,1),rg.uniform(-1,1))).normalized(); q=ax.to_track_quat('Z','Y').to_euler(); tor(rg.uniform(.7,1.05),.035,m[i%3],(rg.uniform(-.15,.15),rg.uniform(-.15,.15),rg.uniform(-.15,.15)),[math.degrees(a) for a in q])
def snake():
    g=mat('#7fae3f',.45,coat=.4); y=mat('#e8d85a',.5)
    tor(.72,.25,g,(.2,0,.26),scl=(1,.7,1)); tor(.45,.23,y,(.2,0,.62),scl=(1,.7,1)); tube([(.2,-.1,.8),(-.1,-.15,1.4),(.1,-.15,1.9),(-.35,-.2,2.15)],.21,g); sph(.36,g,(-.5,-.2,2.15),(1.3,1,.75)); eyes(-.55,-.5,2.3,.11,.22); tube([(-.9,-.2,2.05),(-1.25,-.2,2.0),(-1.4,-.2,2.12)],.03,mat('#ff3b5a',.4)); 
    for s in(-1,1): cyl(.05,.22,W(),(-.78+s*.09,-.36,1.88),(180,0,0),r2=.005,bev=0)
    for i in range(4): sph(.2-.03*i,mat('#f3dcae',.5),(1.05+i*.1,-.1,.5+i*.24))
def vulture():
    d=mat('#4a3a48',.8); f=mat('#efe4d8',.9); p=mat('#ff9a8a',.6,sss=.2); sph(.7,d,(0,0,0),(1.2,.9,.9)); tor(.32,.16,f,(-.6,0,.35),(0,50,0)); tube([(-.6,0,.35),(-1.0,0,.75),(-1.0,-.05,1.0)],.13,p); sph(.29,p,(-1.05,-.05,1.05)); cyl(.12,.42,mat('#ffc22e',.4),(-1.4,-.08,.95),(0,-110,0),r2=.02); eyes(-1.12,-.3,1.14,.09,.16); box((.9,.6,.1),d,(1.0,0,.02),(0,-10,0),bev=.05)
    for y,r in((-1,-20),(1,20)): sph(.62,d,(.15,y*.4,.75),(.8,.16,1.4),(r,12,0)); [sph(.2,d,(-.12+i*.22,y*.72,1.75-.12*i),(.55,.3,1.7),(r,14+8*i,0)) for i in range(4)]
# ---- Frostbite Pass
def seal():
    g=mat('#6c7fa3',.3,coat=.8,sss=.1); l=mat('#cfd9ec',.45,coat=.4); tube([(1.5,0,.35),(.6,0,.6),(-.3,0,.95),(-.7,0,1.8),(-.75,0,2.1)],.55,g,taper=[.4,1.2,1.3,1,.9]); sph(.52,g,(-.78,0,2.2),(1.1,.95,.95)); sph(.27,l,(-1.2,-.12,2.1),(1,1,.8)); sph(.27,l,(-1.2,.12,2.1),(1,1,.8)); sph(.1,K(),(-1.45,0,2.22)); eyes(-.95,-.42,2.42,.1,.26); sph(.55,l,(-.55,-.28,1.25),(.75,.5,1.3))
    for s in(-1,1): sph(.42,g,(-.25,s*.65,.35),(1.4,.9,.28),(0,20,s*-25)); sph(.36,g,(1.75,s*.25,.35),(1.2,.6,.25),(0,-20,s*25))
    sph(.42,mat('#ff5a45',.35,coat=.8),(-1.3,0,2.95)); tor(.42,.05,W(),(-1.3,0,2.95),(60,20,0))
def penguin():
    d=mat('#2a3150',.45,coat=.3); w=mat('#ffffff',.6); o=mat('#ffa52e',.45); sph(.62,d,(0,0,.85),(1,.92,1.3)); sph(.5,w,(-.14,-.2,.78),(.95,.85,1.25)); sph(.5,d,(0,0,1.75)); sph(.36,w,(-.17,-.2,1.7),(1,.85,.9)); cyl(.13,.35,o,(-.48,-.18,1.68),(0,-95,15),r2=.02,bev=.01); eyes(-.2,-.47,1.85,.09,.26)
    for s in(-1,1): sph(.2,o,(s*.24-.08,-.12,.1),(1.3,1.3,.5)); sph(.35,d,(s*.6,-.05,.95),(.3,.6,1.2),(0,s*-22,0))
    tor(.4,.1,mat(CORAL,.8),(-.03,-.03,1.36))
def chair():
    d=mat('#3a4364',.35,metal=.6); b=mat('#2f6fd6',.4,coat=.6); limb((0,.4,5.2),(0,.4,1.4),.08,d); limb((0,.4,1.4),(0,.4,.1),.08,d); cyl(.3,.3,mat(YEL,.3),(0,.4,5.2),(90,0,0)); box((3.0,1.3,.3),b,(0,0,0),bev=.1); box((3.0,.22,1.1),b,(0,.62,.65),bev=.09)
    for x in(-.75,.75): box((1.2,1.0,.16),mat('#ffd23f',.6),(x,-.08,.2),bev=.07)
    for x in(-1.5,1.5): limb((x,-.6,.35),(x,.6,.75),.07,d); limb((x*.9,-.6,-.2),(x*.9,-.85,-.75),.05,d)
    limb((-1.35,-.85,-.75),(1.35,-.85,-.75),.06,d)
def snowball():
    m=mat('#eef6ff',.7,sss=.2,bump=.6,scale=3); sph(1.25,m); rg=random.Random(4)
    for i in range(16): a,b=rg.uniform(0,6.28),rg.uniform(-1,1); q=math.sqrt(1-b*b); sph(rg.uniform(.2,.4),m,(1.1*q*math.cos(a),-abs(1.1*q*math.sin(a)),1.1*b),seg=16)
    limb((.5,-1.05,.55),(1.25,-1.1,1.15),.07,mat('#6b4328',.8)); limb((-.7,-.9,-.3),(-1.35,-.9,-.5),.06,mat('#6b4328',.8)); tube([(-.4,-1.2,.35),(-.15,-1.28,.22)],.06,K()); tube([(.4,-1.2,.35),(.15,-1.28,.22)],.06,K()); tube([(-.35,-1.2,-.3),(0,-1.28,-.15),(.35,-1.2,-.3)],.06,K())
def owl():
    w=mat('#f4f8ff',.8); g=mat('#c3d0e6',.8); sph(.68,w,(0,0,0),(.95,.85,1.1)); sph(.55,w,(-.05,-.05,.85),(1.1,.95,.95))
    for s in(-1,1): sph(.27,g,(-.08+s*.24,-.42,.9),(1,.4,1)); sph(.17,mat('#ffc22e',.2,coat=1),(-.08+s*.24,-.53,.9),(1,.4,1)); sph(.09,K(),(-.1+s*.24,-.6,.9),(1,.4,1)); cyl(.13,.35,w,(s*.35,0,1.35),(0,s*20,0),r2=.02,bev=.01); sph(.75,g if 0 else w,(s*1.05,.1,.35),(1.2,.18,.6),(0,s*-28,0)); [box((.4,.06,.16),g,(s*(1.0+i*.3),0,.2+i*.16),(0,s*-28,0),bev=.03) for i in range(3)]; sph(.12,mat('#ffa52e',.5),(s*.2,-.35,-.72))
    cyl(.09,.24,mat('#ffa52e',.4),(-.08,-.6,.72),(150,0,0),r2=.01,bev=0)
# ---- Moon Base
def rover():
    w=mat('#e8ecf8',.3,coat=.7); o=mat('#ff8a2a',.35,coat=.6); d=mat(DK,.5); box((3.6,1.5,.5),w,(0,0,1.05),bev=.16); box((1.5,1.4,.9),o,(-.9,0,1.6),bev=.2); sph(.75,mat('#9be8ff',.05,coat=1),(.75,0,1.35),(1.1,.9,.95)); 
    for x in(-1.3,0,1.3): wheel(x,.5,(-.85,.85))
    limb((-1.5,.3,1.9),(-1.5,.3,3.2),.05,w); sph(.42,w,(-1.5,.2,3.3),(1,1,.45),(0,40,0)); tor(.85,.12,mat(YEL,.3,coat=.7),(-.7,0,2.18),scl=(1,.65,1)); cyl(.8,.08,mat('#6c5ce7',.4),(-.7,0,2.16),scl=(1,.65,1)); sph(.15,mat('#fff3a8',.3,emit=3),(1.8,-.5,1.1))
def goo():
    g=mat('#ff5fd2',.12,sss=.4,coat=1); sph(1.35,g,(0,0,.5),(1.2,.85,.85)); sph(.55,g,(-1.2,-.1,.25),(1.2,1,.7)); sph(.5,g,(1.25,-.1,.2),(1.2,1,.7)); eyes(-.1,-1.02,.95,.27,.66)
    tube([(-.4,-1.12,.45),(-.1,-1.2,.28),(.25,-1.12,.45)],.06,K()); 
    for x,z,r in((.7,1.35,.14),(-.75,1.25,.1),(.95,.8,.1)): sph(r,mat('#ffd6f5',.1,coat=1),(x,-.75,z))
def ufo():
    m=mat('#aab6d6',.2,metal=.7,coat=.7); sph(2.2,m,(0,0,0),(1,.65,.27)); sph(.95,mat('#9bffd0',.05,coat=1,alpha=.45),(0,0,.4),(1,.9,.95)); sph(.45,mat('#7be05a',.35,coat=.5),(0,-.1,.6)); eyes(0,-.55,.72,.12,.32); cyl(1.0,.25,mat('#6c5ce7',.3,metal=.4),(0,0,-.5),r2=1.3,scl=(1,.65,1)); cyl(.8,.1,mat('#fff6a8',.2,emit=4),(0,0,-.66),scl=(1,.65,1))
    for i in range(9): a=math.pi+i*math.pi/8; sph(.16,mat(('#ffd23a','#ff5fd2','#4fe0ff')[i%3],.2,emit=2.5),(2.0*math.cos(a),1.36*math.sin(a),-.12))
def portal():
    tor(1.7,.26,mat('#4fe0ff',.15,coat=1,emit=.8),rot=(90,0,0),scl=(.72,1,1)); tor(1.42,.12,mat('#c58bff',.2,emit=1.6),rot=(90,0,0),scl=(.72,1,1)); sph(1.35,mat('#5a2fd0',.3,emit=.9,alpha=.75),(0,.1,0),(.72,.05,1))
    for i in range(3): tube([((.2+.055*j)*.72*math.cos(j*.42+i*2.09),-.05,(.2+.055*j)*math.sin(j*.42+i*2.09)) for j in range(17)],.06,mat('#d6f6ff',.2,emit=2.5),taper=[.3+.05*j for j in range(17)])
def meteor():
    rg=random.Random(6); bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3,radius=1.0); o=fin(bpy.context.object,mat('#5a4a66',.85,bump=.5),(0,0,0),(0,0,0),1)
    for v in o.data.vertices: v.co*=1+.3*noise.noise(v.co*1.4)
    for i in range(9): a=i*.7; sph(rg.uniform(.12,.24),mat('#ff8a2a',.3,emit=4),(.75*math.cos(a)*rg.random(),-.86,.75*math.sin(a)*rg.random()),(1,.5,1))
    for i in range(7): q=.35+i*.24; sph(.62-.07*i,mat(('#ff5a1e','#ff9a2e','#ffd24a')[i%3],.5,emit=2.4,alpha=.8),(q*.8,.3,q*1.0),seg=20)
def satellite():
    w=mat('#e8ecf8',.3,metal=.3,coat=.6); box((1.1,.9,1.1),mat('#ffb81f',.25,metal=.6,coat=.8),bev=.1); b=mat('#2f5fd6',.15,metal=.4,coat=1)
    for s in(-1,1):
        limb((s*.55,0,0),(s*.95,0,0),.07,w); box((1.7,.08,.95),b,(s*1.8,0,0),(-14,0,0),bev=.03); [box((.04,.12,.97),w,(s*(1.2+i*.42),-.01,0),(-14,0,0),bev=.005) for i in range(4)]
    sph(.5,w,(0,-.35,.85),(1,1,.4),(35,0,0)); sph(.1,mat('#ff3b30',.2,emit=3),(0,-.6,1.05)); eyes(0,-.48,.1,.13,.36)
# ---- a different parcel thief in every world
def thief(k):
    H,SK,D_={'city':('#2b3046','#d99a72','#1b1e2e'),'desert':('#a8623a','#e0a070','#5a3420'),'snow':('#e8452f','#f4bfa0','#2a3150'),'moon':('#c9d2ea','#86e36a','#4a55a0')}[k]
    h=mat(H,.7 if k!='moon' else .3,coat=0 if k!='moon' else .7); sk=mat(SK,.6,sss=.15); d=mat(D_,.7)
    for s in(-1,1): limb((s*.25,0,.8),(s*.3+(-.25 if s<0 else .2),0,.2),.17,d); sph(.22,mat({'city':'#1b1e2e','desert':'#6b4328','snow':'#ffffff','moon':'#ffffff'}[k],.4),(s*.3+(-.35 if s<0 else .1),-.05,.13),(1.4,1,.65))
    sph(.62,h,(0,0,1.3),(1,.8,1.1)); sph(.56,sk,(-.08,-.08,2.22),(1,.95,1)); 
    if k!='moon': eyes(-.16,-.62,2.33,.12,.36)
    if k=='city':
        box((1.0,.2,.26),d,(-.12,-.52,2.32),bev=.1); eyes(-.16,-.62,2.33,.12,.36); sph(.13,sk,(-.6,-.35,2.15)); cyl(.85,.09,h,(0,0,2.62),(0,-6,0),bev=.03); cyl(.52,.5,h,(.03,0,2.9),(0,-6,0),r2=.44); cyl(.53,.13,mat(CORAL,.5),(.02,0,2.74),(0,-6,0),bev=.02); mesh([(-.1,-.55,1.75),(.1,-.55,1.75),(.14,-.62,1.2),(0,-.6,1.0),(-.14,-.62,1.2)],[(0,1,2,3,4)],mat(CORAL,.4)); 
    if k=='desert':
        sph(.57,mat('#e8452f',.7),(-.1,-.1,2.02),(1.02,1,.62)); cyl(.98,.09,mat('#8a5a34',.7),(0,0,2.6),bev=.03,scl=(1.1,.9,1)); sph(.52,mat('#8a5a34',.7),(0,0,2.8),(1,.85,.9)); cyl(.53,.1,mat(YEL,.4),(0,0,2.68),bev=.02,scl=(1,.86,1)); box((.75,.1,.9),mat('#6b4328',.6),(-.05,-.5,1.35),bev=.05); sph(.1,mat(YEL,.2,metal=.8),(-.25,-.6,1.5))
    if k=='snow':
        sph(.64,h,(.08,.12,2.3),(1.02,.95,1.06)); tor(.5,.16,mat('#fff6ea',.95),(-.1,-.3,2.22),(84,0,8)); sph(.5,sk,(-.12,-.26,2.2),(.92,.8,.92)); box((.86,.26,.34),mat('#23263a',.3,coat=.8),(-.16,-.62,2.36),bev=.13); box((.72,.1,.22),mat('#ff9a3d',.08,coat=1),(-.17,-.75,2.36),bev=.09); tor(.55,.14,mat('#fff6ea',.95),(0,0,.95),scl=(1,.8,1))
    if k=='moon':
        eyes(-.16,-.6,2.35,.17,.42); sph(.78,mat('#d9f2ff',.03,coat=1,alpha=.28),(-.05,-.05,2.3)); tor(.52,.12,mat('#8a94b8',.3,metal=.6),(0,0,1.78)); box((.6,.5,.8),mat('#8a94b8',.3,metal=.5),(.55,.2,1.45),bev=.1); box((.55,.1,.35),mat('#ff8a2a',.3,coat=.6),(-.1,-.52,1.45),bev=.05); limb((.1,0,2.95),(.15,0,3.35),.04,d); sph(.12,mat('#ffd23a',.3,emit=2),(.15,0,3.4))
    else: tube([(-.35,-.66,2.02),(-.14,-.72,1.96),(.08,-.66,2.04)],.035,K()) if k=='city' else None
    with G((-.75,-.5,1.35),(0,-10,-15)): box((.85,.7,.7),mat(CARD,.7),bev=.05); box((.2,.72,.72),mat('#f7e2b5',.4),bev=.01)
    limb((-.5,-.15,1.6),(-1.1,-.72,1.1),.16,h,(-.95,-.3,1.2)); sph(.17,sk,(-1.1,-.78,1.1)); limb((.5,-.15,1.6),(-.4,-.9,1.12),.16,h,(.55,-.75,1.15)); sph(.17,sk,(-.42,-.94,1.12))
# ---- gates
GT={'city':('TOLL','#ffc21f','#23263a','#4a4d66'),'desert':('RANCH','#b9783e','#8d5428','#7a4a2a'),'snow':('ICE WALL','#bfefff','#8fdcff','#6f9fd0'),'moon':('AIRLOCK','#c9d2ea','#6c5ce7','#5a5f8a')}
def gate(k,op):
    t,a,b,p=GT[k]; o=1 if op else 0; pm=mat(p,.35 if k!='desert' else .8,metal=.4 if k in('city','moon') else 0,bump=.3 if k=='desert' else 0); r=random.Random(3)
    for x in(-1.25,1.25):
        if k=='desert': cyl(.45,9,pm,(x,o,4.5),bev=.08); [tor(.47,.07,mat('#e3bd92',.8),(x,o,z)) for z in(2,5.5)]
        elif k=='snow': [cyl(.62-.04*i,1.9,mat('#d9f3ff',.12,coat=1,sss=.3),(x+r.uniform(-.06,.06),o,.9+i*1.7),bev=.12,seg=7) for i in range(5)]
        else: box((.9,2.2,9),pm,(x,o,4.5),bev=.15); box((1.05,2.4,.5),mat(YEL if k=='city' else '#ff8a2a',.4,coat=.5),(x,o,.25),bev=.1)
    if not op:
        if k=='city':
            for i in range(8): box((1.7,1.4,1.02),mat(a if i%2 else b,.35,coat=.6),(0,0,.6+i*1.03),bev=.1)
        if k=='desert':
            for i in range(6): box((2.0,.5,1.15),mat(a if i%2 else '#a4652f',.7,bump=.25),(0,0,.75+i*1.3),(0,r.uniform(-3,3),0),bev=.06)
            box((.4,.62,8.4),mat(b,.7),(0,-.05,4.3),(0,14,0),bev=.05)
        if k=='snow':
            for i in range(8): box((1.75,1.3,1.03),mat(a if i%2 else b,.08,coat=1,sss=.35),(r.uniform(-.06,.06),0,.6+i*1.03),bev=.09)
        if k=='moon':
            for s in(-1,1): box((.92,1.2,8.3),mat(a,.25,metal=.4,coat=.6),(s*.47,0,4.3),bev=.08)
            for i in range(6): [box((.5,1.24,.3),mat(b,.3,emit=.7),(s*.42,0,1.2+i*1.3),(0,s*32,0),bev=.03) for s in(-1,1)]
    hb=mat({'city':DK,'desert':'#6b3f22','snow':'#3f7fc4','moon':'#3a3f78'}[k],.4,coat=.5); box((4.9,2.4,1.3),hb,(0,o,9.3),bev=.2); text('OPEN' if op else t,.85 if len(t)<7 or op else .72,mat('#7dffa0' if op else '#ffe08a',.4,emit=1.6),(0,o-1.26,9.3))
    for x in(-1.7,1.7): sph(.32,mat('#49e36e' if op else '#ff3b30',.2,emit=2.5),(x,o,10.12))
    if k=='snow': [cyl(.16,r.uniform(.5,1.1),mat('#d9f3ff',.1,coat=1),(-2.2+i*.5,o-1.0,8.35),(180,0,0),r2=.01,bev=0,seg=8) for i in range(10)]; box((5.0,2.5,.25),W(),(0,o,10.0),bev=.12)
V={}
for n,f,p in(('mower',mower,95),('taxi',taxi,85),('hotdog',hotdog,95),('manhole',manhole,95),('awning',awning,80),('barricade',barricade,95),('heli',heli,80),('armadillo',armadillo,100),('ramp',ramp,85),('barrel',barrel,95),('tumbleweed',tumbleweed,95),('snake',snake,95),('vulture',vulture,95),('seal',seal,95),('penguin',penguin,105),('chair',chair,80),('snowball',snowball,90),('owl',owl,95),('rover',rover,85),('goo',goo,95),('ufo',ufo,85),('portal',portal,90),('meteor',meteor,95),('satellite',satellite,85)): V[n]=(f,p)
for k in('city','desert','snow','moon'):
    V['pirate_'+k]=(lambda k=k:thief(k),95)
    for o in(0,1): V[('gatebroken_' if o else 'gate_')+k]=(lambda k=k,o=o:gate(k,o),62)
if __name__=='__main__':
    a=sys.argv[1:]
    for j in V:
        if a and not any(j.startswith(x) for x in a): continue
        reset(); rig(); V[j][0](); render(j,samples=40,ppm=V[j][1]*1.35)
