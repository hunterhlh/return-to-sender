from PIL import Image; import glob,sys,os
A=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art','')
fs=[]
for p in sys.argv[2:]: fs+=sorted(glob.glob(A+p+'.png'))
n=int(sys.argv[1]); c=1800//n; im=Image.new('RGB',(1800,c*((len(fs)+n-1)//n)),'#8fd0f5')
for i,f in enumerate(fs):
    a=Image.open(f).convert('RGBA'); a.thumbnail((c-8,c-8)); im.paste(a,(i%n*c+4,i//n*c+4),a)
im.save('/tmp/s.png')
