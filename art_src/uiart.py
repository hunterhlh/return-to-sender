from PIL import Image, ImageDraw, ImageFilter
import numpy as np, json, glob, os, math
A=os.path.dirname(os.path.abspath(__file__))+'/../art/'; U=A+'ui/'
def rad(n,f): y,x=np.mgrid[0:n,0:n]; r=np.hypot(x-n/2+.5,y-n/2+.5)/(n/2); return r,np.arctan2(y-n/2+.5,x-n/2+.5)
def white(a,p): 
    im=np.full((*a.shape,4),255,np.uint8); im[...,3]=(a.clip(0,1)*255).astype(np.uint8); Image.fromarray(im).save(U+p)
r,t=rad(128,0); white((1-r).clip(0)**2,'glow.png'); white(np.exp(-((r-.8)/.07)**2),'ring.png'); white((1-r).clip(0)**.8*.9,'puff.png')
white(((1-r).clip(0)**2)*(.25+np.abs(np.cos(2*t))**14),'spark.png')
y,x=np.mgrid[0:64,0:128]; white(np.exp(-(((x-64)/42)**2+((y-32)/20)**2)*1.6)*.6,'shadow.png')
r,t=rad(512,0); white((.5+.5*np.sign(np.sin(t*9)))*(1-r).clip(0)**.7,'rays.png')
y,x=np.mgrid[0:360,0:640]; d=np.maximum(np.abs(x-320)/320,np.abs(y-180)/180); white(((d-.72)/.28).clip(0)**2,'vignette.png')
n=96; im=Image.new('RGBA',(n*4,n),(255,255,255,255)); dr=ImageDraw.Draw(im)
for i in range(-2,6):
    for k,c in((0,'#ff5a45'),(1,'#2f6fd6')): x0=i*n+k*n/2; dr.polygon([(x0,n),(x0+n*.28,n),(x0+n*1.28,0),(x0+n,0)],fill=c)
im=im.crop((n,0,2*n,n)).resize((48,48),Image.LANCZOS); im.save(U+'airmail.png')
# icon + splash
N=1024; r,t=rad(N,0); a=(np.sin(t*10)>0); c1,c2=np.array([255,206,60]),np.array([255,176,38]); bg=np.where(a[...,None],c1,c2)*(1.06-.12*r[...,None]); bg=Image.fromarray(bg.clip(0,255).astype(np.uint8))
b=Image.open(A+'ui/icon_box.png'); b=b.resize((980,980)); sh=Image.new('RGBA',(N,N)); sh.paste((120,50,0,120),(22,56),b.split()[3]); bg=bg.convert('RGBA'); bg.alpha_composite(sh.filter(ImageFilter.GaussianBlur(22))); bg.alpha_composite(b,(22,26)); bg=bg.convert('RGB'); bg.save(U+'icon.png')
l=Image.open(A+'ui/logo.png'); s=Image.new('RGBA',(1280,720)); l.thumbnail((760,520)); s.alpha_composite(l,((1280-l.width)//2,(720-l.height)//2)); s.save(U+'splash.png')
m={}
for f in glob.glob(A+'meta_*.json'): m[os.path.basename(f)[5:-5]]={k:round(v,3) for k,v in json.load(open(f)).items()}
open(A+'../scripts/art_meta.gd','w').write('class_name ArtMeta\nconst M := '+json.dumps(m,separators=(',',':'))+'\n')
os.system('rm -f '+A+'meta_*.json.import')
