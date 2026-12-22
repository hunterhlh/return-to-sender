import sys,glob
from PIL import Image
n=int(sys.argv[1]); fs=[]
for p in sys.argv[2:]: fs+=sorted(glob.glob('/tmp/shots/'+p+'*.jpg'))
ims=[Image.open(f) for f in fs]; w=2000//n; h=int(w*ims[0].height/ims[0].width); o=Image.new('RGB',(w*n,h*((len(fs)+n-1)//n)))
for i,m in enumerate(ims): o.paste(m.resize((w-4,h-4)),(i%n*w,i//n*h))
o.save('/tmp/c.jpg',quality=88); print(fs)
