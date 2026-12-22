import bpy, math, json, os, sys, random
from mathutils import Vector, Matrix, noise
OUT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','art')
FONT=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','fonts','Display.ttf')
ELEV=math.radians(12)
def lin(h):
    h=h.lstrip('#'); c=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple((x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4) for x in c)+(1,)
def reset():
    bpy.ops.wm.read_factory_settings(use_empty=True); mats.clear()
    s=bpy.context.scene; s.render.engine='CYCLES'; s.cycles.device='CPU'
    s.cycles.use_denoising=True; s.cycles.denoiser='OPENIMAGEDENOISE'
    s.cycles.max_bounces=5; s.cycles.diffuse_bounces=3; s.cycles.glossy_bounces=2; s.cycles.transmission_bounces=3; s.cycles.transparent_max_bounces=6
    s.cycles.caustics_reflective=False; s.cycles.caustics_refractive=False
    s.render.film_transparent=True; s.view_settings.view_transform='Standard'
    s.render.image_settings.file_format='PNG'; s.render.image_settings.color_mode='RGBA'
    s.render.use_persistent_data=True
mats={}
def mat(col,rough=.5,metal=0,emit=0,sss=0,coat=0,noise_amt=0,scale=6,col2=None,bump=0,alpha=1):
    k=(col,rough,metal,emit,sss,coat,noise_amt,scale,col2,bump,alpha)
    if k in mats: return mats[k]
    m=bpy.data.materials.new('m'); m.use_nodes=True; nt=m.node_tree; b=nt.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value=lin(col); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    if emit: b.inputs['Emission Color'].default_value=lin(col); b.inputs['Emission Strength'].default_value=emit
    if sss: b.inputs['Subsurface Weight'].default_value=sss; b.inputs['Subsurface Radius'].default_value=(.3,.15,.1)
    if coat: b.inputs['Coat Weight'].default_value=coat
    if alpha<1: b.inputs['Alpha'].default_value=alpha
    if col2 or bump:
        tc=nt.nodes.new('ShaderNodeTexCoord'); n=nt.nodes.new('ShaderNodeTexNoise'); n.inputs['Scale'].default_value=scale; n.inputs['Detail'].default_value=5
        nt.links.new(tc.outputs['Object'],n.inputs['Vector'])
        if col2:
            r=nt.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position=.38; r.color_ramp.elements[1].position=.62
            r.color_ramp.elements[0].color=lin(col); r.color_ramp.elements[1].color=lin(col2)
            nt.links.new(n.outputs['Fac'],r.inputs['Fac']); nt.links.new(r.outputs['Color'],b.inputs['Base Color'])
        if bump:
            bp=nt.nodes.new('ShaderNodeBump'); bp.inputs['Strength'].default_value=bump; bp.inputs['Distance'].default_value=.1
            nt.links.new(n.outputs['Fac'],bp.inputs['Height']); nt.links.new(bp.outputs['Normal'],b.inputs['Normal'])
    mats[k]=m; return m
_par=[None]
def fin(o,m,loc,rot,scl,smooth=True):
    o.location=loc; o.rotation_euler=[math.radians(a) for a in rot]; o.scale=scl if hasattr(scl,'__len__') else (scl,)*3
    if m: o.data.materials.append(m)
    if smooth and o.type=='MESH':
        for p in o.data.polygons: p.use_smooth=True
    if _par[0]: o.parent=_par[0]
    return o
def grp(loc=(0,0,0),rot=(0,0,0),scl=1):
    e=bpy.data.objects.new('g',None); bpy.context.collection.objects.link(e)
    e.location=loc; e.rotation_euler=[math.radians(a) for a in rot]; e.scale=(scl,)*3 if not hasattr(scl,'__len__') else scl
    if _par[0]: e.parent=_par[0]
    return e
class G:
    def __init__(s,*a,**k): s.a=(a,k)
    def __enter__(s): s.old=_par[0]; s.e=grp(*s.a[0],**s.a[1]); _par[0]=s.e; return s.e
    def __exit__(s,*x): _par[0]=s.old
def box(sz,m,loc=(0,0,0),rot=(0,0,0),bev=.06,seg=4):
    x,y,z=[a/2 for a in sz]
    v=[(-x,-y,-z),(x,-y,-z),(x,y,-z),(-x,y,-z),(-x,-y,z),(x,-y,z),(x,y,z),(-x,y,z)]
    f=[(0,3,2,1),(4,5,6,7),(0,1,5,4),(1,2,6,5),(2,3,7,6),(3,0,4,7)]
    return mesh(v,f,m,loc,rot,bev=min(bev,min(sz)*.49),seg=seg)
def mesh(v,f,m,loc=(0,0,0),rot=(0,0,0),bev=0,seg=3,smooth=True,scl=1):
    me=bpy.data.meshes.new('x'); me.from_pydata(v,[],f); me.update()
    o=bpy.data.objects.new('x',me); bpy.context.collection.objects.link(o); fin(o,m,loc,rot,scl,smooth and bev>0)
    if bev:
        b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=seg; b.limit_method='ANGLE'; b.harden_normals=False
        w=o.modifiers.new('w','WEIGHTED_NORMAL'); w.keep_sharp=False
    return o
def sph(r,m,loc=(0,0,0),scl=(1,1,1),rot=(0,0,0),seg=40):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=r,segments=seg,ring_count=seg//2); return fin(bpy.context.object,m,loc,rot,scl)
def cyl(r,h,m,loc=(0,0,0),rot=(0,0,0),r2=None,bev=.03,seg=40,scl=1):
    bpy.ops.mesh.primitive_cone_add(vertices=seg,radius1=r,radius2=r if r2 is None else r2,depth=h); o=fin(bpy.context.object,m,loc,rot,scl)
    if bev:
        b=o.modifiers.new('b','BEVEL'); b.width=bev; b.segments=3; b.limit_method='ANGLE'; b.angle_limit=.7
        w=o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def tor(R,r,m,loc=(0,0,0),rot=(0,0,0),scl=1):
    bpy.ops.mesh.primitive_torus_add(major_radius=R,minor_radius=r,major_segments=56,minor_segments=18); return fin(bpy.context.object,m,loc,rot,scl)
def tube(pts,r,m,loc=(0,0,0),rot=(0,0,0),taper=None):
    c=bpy.data.curves.new('c','CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=6; c.use_fill_caps=True
    s=c.splines.new('NURBS'); s.points.add(len(pts)-1); s.order_u=3; s.use_endpoint_u=True
    for i,p in enumerate(pts): s.points[i].co=(*p,1); s.points[i].radius=taper[i] if taper else 1
    o=bpy.data.objects.new('c',c); bpy.context.collection.objects.link(o); return fin(o,m,loc,rot,1,False)
def limb(a,b,r,m,mid=None):
    tube([a,mid or tuple((x+y)/2 for x,y in zip(a,b)),b],r,m); sph(r,m,a,seg=16); sph(r,m,b,seg=16)
def text(t,size,m,loc,rot=(90,0,0),ext=.02):
    c=bpy.data.curves.new('t','FONT'); c.body=t; c.size=size; c.extrude=ext; c.bevel_depth=.005; c.align_x='CENTER'; c.align_y='CENTER'
    try: c.font=bpy.data.fonts.load(FONT,check_existing=True)
    except Exception: pass
    o=bpy.data.objects.new('t',c); bpy.context.collection.objects.link(o); return fin(o,m,loc,rot,1,False)
def light(kind,energy,col,rot=(0,0,0),loc=(0,0,0),size=5,angle=.1):
    l=bpy.data.lights.new('l',kind); l.energy=energy; l.color=lin(col)[:3]
    if kind=='AREA': l.size=size
    if kind=='SUN': l.angle=angle
    o=bpy.data.objects.new('l',l); bpy.context.collection.objects.link(o); o.location=loc; o.rotation_euler=[math.radians(a) for a in rot]
def rig(amb='#9db8ff',ambs=.55,key='#fff0d8',keys=3.6,rim='#ffd9a0',rims=2.6):
    w=bpy.data.worlds.new('w'); bpy.context.scene.world=w; w.use_nodes=True
    w.node_tree.nodes['Background'].inputs[0].default_value=lin(amb); w.node_tree.nodes['Background'].inputs[1].default_value=ambs
    light('SUN',keys,key,rot=(48,-32,0),angle=.25)
    light('SUN',rims,rim,rot=(-62,35,0),angle=.2)
    light('SUN',.7,'#ff9d7a',rot=(100,60,0),angle=.8)
META={}
def render(name,ppm=110,pad=.12,samples=40,frame=None,elev=ELEV,maxpx=1024,res=None):
    """frame=(x0,x1,z0,z1) in camera plane units (origin = world origin)."""
    s=bpy.context.scene; bpy.context.view_layer.update()
    right=Vector((1,0,0)); up=Vector((0,math.sin(elev),math.cos(elev))); fwd=Vector((0,math.cos(elev),-math.sin(elev)))
    if frame is None:
        dg=bpy.context.evaluated_depsgraph_get(); xs=[];zs=[]
        for o in s.objects:
            if o.type in('MESH','CURVE','FONT') and not o.hide_render:
                e=o.evaluated_get(dg)
                try: me=e.to_mesh()
                except Exception: continue
                if me is None: continue
                for v in me.vertices:
                    p=o.matrix_world@v.co; xs.append(p.dot(right)); zs.append(p.dot(up))
                e.to_mesh_clear()
        frame=(min(xs)-pad,max(xs)+pad,min(zs)-pad,max(zs)+pad)
    x0,x1,z0,z1=frame; w,h=x1-x0,z1-z0
    if max(w,h)*ppm>maxpx and not res: ppm=maxpx/max(w,h)
    W,H=res or (max(8,round(w*ppm)),max(8,round(h*ppm)))
    cam=bpy.data.cameras.new('c'); cam.type='ORTHO'; cam.ortho_scale=max(w,h); cam.clip_end=1000
    co=bpy.data.objects.new('c',cam); bpy.context.collection.objects.link(co)
    co.location=right*((x0+x1)/2)+up*((z0+z1)/2)-fwd*200; co.rotation_euler=(math.pi/2-elev,0,0); s.camera=co
    s.render.resolution_x=W; s.render.resolution_y=H; s.render.resolution_percentage=100; s.cycles.samples=samples
    s.render.filepath=os.path.join(OUT,name+'.png'); bpy.ops.render.render(write_still=True)
    META[name]={'ppm':W/w,'ox':-x0*W/w,'oy':z1*H/h,'w':W,'h':H}
    p=os.path.join(OUT,'meta_%s.json'%name.replace('/','_')); json.dump(META[name],open(p,'w')); print('RENDERED',name,W,H,flush=True)
