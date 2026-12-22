from sprites import *
import lib
def logo():
    for t,s,z,x,c,r in(('RETURN',2.3,2.1,0,CORAL,2),('TO',1.0,.42,-3.35,TEAL,8),('SENDER',2.0,.1,.75,YEL,-2)):
        for col,off,y,e in(('#22305c',.17,.32,.12),('#ffffff',.09,.12,.14),(c,0,-.12,.16)):
            o=text(t,s,mat(col,.28,coat=.9),(x,y,z),(90,-r,0),ext=e); o.data.offset=off*.42; o.data.bevel_depth=.035; o.data.bevel_resolution=3
    with G((4.55,-.2,2.75),(0,14,-10)): envelope(.72,(0,0,0),W(),mat(CORAL,.35,coat=.6))
reset(); rig(); logo(); render('ui/logo',ppm=110,samples=64)
reset(); rig(keys=4); parcel('card','whee'); render('ui/icon_box',frame=(-1.7,1.7,-1.75,1.65),res=(1024,1024),samples=64)
