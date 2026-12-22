from sprites import *
from lib import _par
# Tileable parallax layers. Everything is duplicated at +-W so edges match.
def scatter(W,f,items):
    for it in items:
        x=it[0]
        for dx in(-W,0,W):
            with G((x+dx,0,0)): f(*it[1:])
def tree(y,s,c,kind='round'):
    with G((0,y,0),scl=s):
        cyl(.28,2,mat('#8a5a3a',.8),(0,0,1),r2=.2)
        if kind=='round':
            m=mat(c,.8,bump=.7,scale=5); 
            for x,z,r in((0,3,1.25),(-.8,2.6,.85),(.85,2.7,.9),(.15,3.9,.85)): sph(r,m,(x,0,z),seg=28)
        else:
            for i,(z,r) in enumerate(((1.7,1.5),(2.8,1.2),(3.8,.85))): cyl(r,1.7,mat(c,.8),(0,0,z),r2=.08,bev=.05,seg=18); cyl(r*.72,1.05,mat('#f4faff',.6),(0,0,z+.42),r2=.05,bev=.04,seg=18)
def hill(y,rx,rz,c): sph(1,mat(c,.9,bump=.3,scale=8),(0,y,-.3),(rx,3,rz),seg=48)
def house(y,w,h,c,r,s=1):
    with G((0,y,0),scl=s):
        t=W_(); g=mat('#bfe9ff',.1,coat=1,emit=.15); rm=mat(r,.65)
        box((w,4,h),mat(c,.7),(0,2,h/2),bev=.06)
        mesh([(-w/2,0,h),(w/2,0,h),(0,0,h+w*.36),(-w/2,4,h),(w/2,4,h),(0,4,h+w*.36)],[(0,1,2),(5,4,3),(0,3,4,1),(1,4,5,2),(2,5,3,0)],mat(c,.7),bev=.02)
        L=math.hypot(w/2,w*.36)+.5; a=math.degrees(math.atan2(w*.36,w/2))
        for sx in(-1,1): box((L,4.8,.28),rm,(sx*(w/4+.1),2,h+w*.18+.08),(0,sx*a,0),bev=.09)
        box((1,.2,1.9),t,(-w*.22,0,1),bev=.04); box((.78,.26,1.7),mat(('#ff5a45','#12a5a0','#3f6fe0')[int(w*7)%3],.4),(-w*.22,-.02,.95),bev=.04)
        for x in(w*.08,w*.32): box((1,.2,1.1),t,(x,0,1.75),bev=.04); box((.8,.26,.9),g,(x,-.02,1.75),bev=.03)
        cyl(.36,.2,t,(0,-.02,h+w*.13),(90,0,0)); cyl(.27,.26,g,(0,-.04,h+w*.13),(90,0,0))
        for x in(w*.08,w*.32): sph(.45,mat('#4bb35f',.85,bump=.6,scale=8),(x,-.4,.35),(1.4,.8,.9),seg=24)
def W_(): return mat('#ffffff',.5)
def fence():
    for i in range(6): box((.22,.1,1.05),W_(),(i*.42,-.9,.52),bev=.05)
    for z in(.35,.75): box((2.5,.06,.13),W_(),(1.05,-.84,z),bev=.02)
def tower(y,w,h,c,wc,seed,emit=.5):
    rng=random.Random(seed)
    with G((0,y,0)):
        box((w,w,h),mat(c,.6,coat=.2),(0,w/2,h/2),bev=.1); box((w+.3,w+.3,.35),mat('#ffffff',.6),(0,w/2,h),bev=.08)
        if seed%3==0: box((w*.5,w*.5,1.2),mat(c,.6),(0,w/2,h+.7),bev=.06); limb((0,w/2,h+1),(0,w/2,h+3.2),.05,mat('#dfe6f5',.3)); sph(.13,mat('#ff4a3d',.3,emit=3),(0,w/2,h+3.2))
        elif seed%3==1: cyl(.7,1.4,mat('#b5744a',.8),(w*.15,w/2,h+1.2)); cyl(.8,.7,mat('#7a4a34',.8),(w*.15,w/2,h+2.2),r2=.05)
        n=max(2,int(w/1.1)); step=w/n
        for i in range(n):
            for j in range(int((h-1)/1.35)):
                lit=rng.random()<.55
                box((step*.6,.08,.8),mat(wc if lit else '#5d86b8',.15,coat=.8,emit=emit if lit else 0),(-w/2+step*(i+.5),0,1.2+j*1.35),bev=.03,seg=2)
def shop(y,w,c,a):
    with G((0,y,0)):
        box((w,3,3.6),mat(c,.7),(0,1.5,1.8),bev=.08); box((w*.86,.1,1.7),mat('#ffe3a0',.15,emit=.5,coat=.8),(0,0,1.35),bev=.05); box((.12,.2,1.8),W_(),(0,-.03,1.35),bev=.02)
        n=int(w/.5)
        for i in range(n): box((w/n,1.1,.12),mat(a if i%2 else '#ffffff',.6),(-w/2+w/n*(i+.5),-.45,2.55),(24,0,0),bev=.03)
        box((w*.7,.2,.62),mat(a,.5),(0,-.05,3.15),bev=.08)
def lamp():
    limb((0,-1,0),(0,-1,3.6),.07,mat('#2b3350',.4)); limb((0,-1,3.6),(.6,-1,3.8),.06,mat('#2b3350',.4)); sph(.22,mat('#fff0b0',.3,emit=3),(.65,-1,3.7))
def mesa(y,w,h,c1,c2):
    with G((0,y,0)):
        for i in range(5):
            f=1-.13*i; cyl(w*f/2+.15*(i%2),h/5+.05,mat(c1 if i%2 else c2,.9,bump=.6,scale=2),(0,0,h/5*(i+.5)),r2=w*f/2-.2,bev=.12,seg=22,scl=(1,.6,1))
def scactus(s):
    with G((0,-.5,0),scl=s):
        g=mat('#3f9d54',.7); tube([(0,0,0),(0,0,1.5),(0,0,3)],.36,g); sph(.36,g,(0,0,3)); tube([(0,0,1.2),(.8,0,1.25),(.85,0,2.1)],.22,g); sph(.22,g,(.85,0,2.1)); tube([(0,0,1.5),(-.75,0,1.55),(-.8,0,2.5)],.2,g); sph(.2,g,(-.8,0,2.5))
def rock(y,s,c): 
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3,radius=1); o=fin(bpy.context.object,mat(c,.9,bump=.5),(0,y,0),(0,0,s*50),(s*1.3,s,s))
    for v in o.data.vertices: v.co*=1+.32*noise.noise(v.co*1.3+Vector((s*9,0,0)))
def peak(y,r,h,seed,snow='#f2f8ff',base='#7288c0'):
    rg=random.Random(seed); n=11; dip=[rg.uniform(-.09,.12)+(.1 if i%2 else -.06) for i in range(n)]; wob=[rg.uniform(.82,1.12) for _ in range(n)]
    with G((0,y,0)):
        def ring(t,k=1): return [(math.cos(2*math.pi*i/n)*r*(1-t[i])*wob[i]*k,math.sin(2*math.pi*i/n)*r*.7*(1-t[i])*wob[i]*k,h*t[i]) for i in range(n)]
        cut=[.52+d for d in dip]; lo=ring([0]*n); md=ring([.27+d*.4 for d in dip],1.03); hi=ring(cut); top=[(rg.uniform(-.3,.3),0,h)]
        q=lambda a,b:[(a+i,a+(i+1)%n,b+(i+1)%n,b+i) for i in range(n)]
        mesh(lo+md+hi,q(0,n)+q(n,2*n),mat(base,.9,bump=.3,scale=1.5),smooth=False)
        mesh(ring(cut,1.05)+top,[(i,(i+1)%n,n) for i in range(n)],mat(snow,.7),smooth=False)
def moondome(y,s,c):
    with G((0,y,0),scl=s):
        sph(1.8,mat('#e8ecf8',.3,coat=.6),(0,1,0),(1.1,1,1)); tor(1.98,.1,mat(c,.4),(0,1,.1)); box((.9,.6,1.3),mat(c,.4,coat=.5),(0,-.75,.6),bev=.15); 
        for x in(-1,1): sph(.35,mat('#ffe08a',.2,emit=1.6),(x*1.05,-.45,1.0),(1,.4,1))
        limb((.8,1,1.4),(.8,1,3),.05,W_()); sph(.13,mat('#ff4a3d',.3,emit=3),(.8,1,3))
def crater(y,s):
    with G((0,y,0),scl=s): tor(1.3,.3,mat('#a9a3c9',.9,bump=.5),(0,0,0),scl=(1,.8,1)); cyl(1.2,.1,mat('#5f5a85',.9),(0,0,.02),scl=(1,.8,1))
def rng_items(W,n,seed,f): r=random.Random(seed); return [((i+.5+r.uniform(-.25,.25))*W/n,*f(r,i)) for i in range(n)]
LW=48; H=12   # 48m x 12m tiles at 42.67 px/m -> 2048x512
def layer(name,W=LW,H=H,res=(2048,512),samples=28,z0=0): render(name,frame=(0,W,z0,z0+H),res=res,elev=math.radians(4),samples=samples)
def far(k):
    W=LW
    if k=='suburb': scatter(W,hill,rng_items(W,7,3,lambda r,i:(6+i%2*4,r.uniform(6,9),r.uniform(3.5,7),('#8fd07a','#7cc474','#a2d982')[i%3]))); scatter(W,tree,rng_items(W,16,5,lambda r,i:(1.5,r.uniform(.5,.9),('#5fb56a','#78c465')[i%2])))
    if k=='city': scatter(W,tower,rng_items(W,13,7,lambda r,i:(r.uniform(2,8),r.uniform(2.8,4.4),r.uniform(4.5,8.8),('#7d8fd6','#9a86d8','#6fa8dc','#c08bc9')[i%4],'#ffe6a3',i+1,.35)))
    if k=='desert': scatter(W,mesa,[(5,5,9,7.5,'#d9774a','#eb9a5e'),(15,7,5,5,'#e08a58','#f0ab72'),(26,5,11,6,'#d9774a','#eb9a5e'),(37,6,5,9.2,'#cf6b45','#e58f58'),(44,8,6,4.5,'#e08a58','#f0ab72')])
    if k=='snow': scatter(W,peak,[(4,8,6.5,8,1),(13,6,5,6,2),(22,8,7.5,10.5,3),(32,6,5.5,7,4),(41,8,6.5,9,5)])
    if k=='moon': scatter(W,peak,[(4,8,7,4.5,6,'#b9b2dd','#8d86b8'),(14,6,6,3,7,'#b9b2dd','#8d86b8'),(24,8,8,6,8,'#b9b2dd','#8d86b8'),(35,6,6,3.6,9,'#b9b2dd','#8d86b8'),(43,8,6,5,10,'#b9b2dd','#8d86b8')])
def mid(k):
    W=LW
    if k=='suburb':
        cs=[('#ffd9a0','#e0604c'),('#bfe3ff','#4a6fb5'),('#ffc4c4','#8a5bb0'),('#fff0c4','#2f9d94'),('#d5f0c0','#d07a3c'),('#f3d3ff','#4a5a8f')]
        scatter(W,house,[(4+i*8,1.5,5+(i%3)*.5,3.2+(i%2)*.8,*cs[i],1.12) for i in range(6)]); scatter(W,tree,[(i*8+.1,(.6 if i%2 else 2),.95+.2*(i%3),('#3fae5a','#57bd55','#ffa83d')[i%3]) for i in range(6)]); scatter(W,fence,[(6.8+i*8,) for i in range(6)])
    if k=='city':
        scatter(W,tower,rng_items(W,8,21,lambda r,i:(4.5,r.uniform(3.4,4.6),r.uniform(5.5,8.8),('#ef7f5a','#3fa9b8','#f2b04a','#8a6fd1')[i%4],'#fff0b0',i+2,.6)))
        scatter(W,shop,[(3+i*8,1,4.8,('#ffe0b0','#b5e3e8','#ffc9c0')[i%3],('#ff5a45','#12a5a0','#7b4dff')[i%3]) for i in range(6)]); scatter(W,tree,[(7+i*8,.2,.72,'#4fb35e') for i in range(6)]); scatter(W,lamp,[(.3+i*8,) for i in range(6)])
    if k=='desert':
        scatter(W,rock,rng_items(W,9,4,lambda r,i:(r.uniform(1,3),r.uniform(.8,1.9),('#e0925c','#d07d4c')[i%2]))); scatter(W,scactus,rng_items(W,8,8,lambda r,i:(r.uniform(.8,1.35),)))
        def sign(c): limb((-1.6,1,0),(-1.6,1,3.6),.12,mat('#8a6a50',.8)); limb((1.6,1,0),(1.6,1,3.6),.12,mat('#8a6a50',.8)); box((5,.25,2.4),W_(),(0,.8,4.4),bev=.08); box((4.7,.27,2.1),mat(c,.5),(0,.75,4.4),bev=.05); envelope(.95,(0,.55,4.4),W_(),mat(CORAL,.4))
        scatter(W,sign,[(11,TEAL),(35,'#ffb52e')])
    if k=='snow':
        scatter(W,hill,rng_items(W,6,9,lambda r,i:(6,r.uniform(5,8),r.uniform(1.6,3),'#e6f3ff'))); scatter(W,tree,rng_items(W,17,12,lambda r,i:(r.uniform(.5,4),r.uniform(1,1.75),('#2f8a66','#26775a')[i%2],'pine')))
        scatter(W,house,[(12,1,5.5,3,'#b06f40','#f5faff',1),(36,1,6,3,'#96593a','#f5faff',1.1)])
    if k=='moon':
        scatter(W,crater,rng_items(W,7,2,lambda r,i:(r.uniform(0,3),r.uniform(.8,1.5)))); scatter(W,rock,rng_items(W,8,14,lambda r,i:(r.uniform(1,4),r.uniform(.5,1.4),'#9c95c4'))); scatter(W,moondome,[(8,2,1.25,'#ff8a2a'),(24,3,1.6,'#6c5ce7'),(41,2,1.2,TEAL)])
def ground(k):
    W=24; top,edge,dirt,peb,line={'suburb':('#5d6478','#7ccf5b','#a8714a','#c99569','#ffffff'),'city':('#565d73','#c9cede','#8b90a8','#aab0c6','#ffd23f'),'desert':('#6b6470','#f0b878','#d98d55','#f0b27c','#ffd23f'),'snow':('#a9c6e6','#d3e4f5','#7da3d0','#b0d0ee','#ffffff'),'moon':('#a69fc9','#bdb6dd','#6f688f','#8f88b3','#a69fc9')}[k]
    r=random.Random(9)
    box((W*3,9,.6),mat(top,.85,bump=.12,scale=3),(W/2,1.5,-.3),bev=.05); box((W*3,5,.8),mat(edge,.9,bump=.5,scale=5),(W/2,8.4,-.25),bev=.2)
    box((W*3,1.1,.62),mat(edge,.9,bump=.5,scale=4),(W/2,-3.3,-.16),bev=.2); box((W*3,2,9),mat(dirt,.95,col2=peb,scale=.7,bump=.5) if 0 else mat(dirt,.95),(W/2,-2.7,-5),bev=.05)
    def peb_(z,s,c): sph(s,mat(c,.9),(0,-3.72,z),(1.4,.35,1),(0,s*300,0),seg=20)
    scatter(W,peb_,[(r.uniform(0,W),r.uniform(-4.4,-1.1),r.uniform(.1,.34),peb) for i in range(46)])
    if k in('suburb','city','desert'):
        def dash(): box((1.6,.18,.03),mat(line,.6),(0,1.2,.01),bev=.01)
        scatter(W,dash,[(1.5+i*3,) for i in range(8)])
        def tuft(c): 
            for a in(-20,0,20): cyl(.09,.5,mat(c,.8),(a*.008,-3.45,.3),(0,a,0),r2=.01,bev=0,seg=8)
        scatter(W,tuft,[(r.uniform(0,W),edge if k!='desert' else '#b9a24f') for i in range(26 if k!='city' else 0)])
    else: scatter(W,rock,[(r.uniform(0,W),r.uniform(-1,5),r.uniform(.08,.25),edge) for i in range(12)])
    render('ground_'+k,frame=(0,W,-5,2.7),res=(2048,656),elev=ELEV,samples=24)
def cloud(seed):
    r=random.Random(seed); m=mat('#ffffff',.9,sss=.4)
    for i in range(9): x=-2.4+i*.6; sph(r.uniform(.6,1.05)*(1.25-abs(x)*.28),m,(x,r.uniform(-.3,.3),r.uniform(-.1,.5)*(1.4-abs(x)*.4)),seg=32)
def earth(): 
    sph(3,mat('#2f8fe8',.35,coat=.5,col2='#4fc46a',scale=.45)); sph(3.05,mat('#ffffff',.9,alpha=.18))
AMB={'suburb':{},'city':dict(amb='#c6a8ff',key='#ffe0c0',rim='#ff9ac0'),'desert':dict(amb='#ffc79a',key='#ffe2b0',rim='#ff9a5c'),'snow':dict(amb='#a8cfff',ambs=.75,key='#fff4e6',rim='#bfe0ff'),'moon':dict(amb='#8f7bff',ambs=.45,key='#f2ecff',rim='#ff8ad8')}
if __name__=='__main__':
    want=sys.argv[1:]
    for k in AMB:
        for n,f in(('far',far),('mid',mid),('ground',ground)):
            if want and f'{n}_{k}' not in want and k not in want: continue
            reset(); rig(**AMB[k]); f(k)
            if n!='ground': layer(f'{n}_{k}')
    if not want or 'extra' in want:
        for i in range(3): reset(); rig(ambs=.9); cloud(i+3); render(f'cloud{i}',ppm=80)
        reset(); rig(ambs=.2); earth(); render('earth',ppm=60)
