from PIL import Image, ImageColor as C
im=Image.new('RGB',(1600,5*430)); sk={'suburb':('#4fb4f5','#d8f3ff'),'city':('#6a5bd6','#ffc3b0'),'desert':('#ff9a5e','#ffe5a8'),'snow':('#5a9df0','#e6f6ff'),'moon':('#1b1147','#6b3fa8')}
import os
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art','')
for i,k in enumerate(sk):
    a,b=[C.getrgb(x) for x in sk[k]]
    g=Image.new('RGB',(1,430)); [g.putpixel((0,y),tuple(int(a[j]+(b[j]-a[j])*y/430) for j in range(3))) for y in range(430)]
    T=g.resize((1600,430))
    f=Image.open(A+f'far_{k}.png').resize((1400,350)); 
    for x in(0,1400): T.paste(f,(x,-20),f)
    m=Image.open(A+f'mid_{k}.png').resize((1400,350))
    for x in(-300,1100): T.paste(m,(x,-5),m)
    q=Image.open(A+f'ground_{k}.png').resize((800,256))
    for x in(0,800): T.paste(q,(x,285),q)
    im.paste(T,(0,i*430))
im.save('/tmp/w.png')
