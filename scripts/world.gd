class_name World
extends Node2D
## Draws a Sim: sky, parallax, props, the box, particles and pop-up words. No rules live here.
var sim:Sim; var W:=1280.0; var H:=720.0; var px:=40.0; var cam:=0.0; var base:=600.0; var anchor:=.3
var T:={}; var time:=0.0; var off_far:=0.0; var off_mid:=0.0; var cam_last:=0.0
var parts: Array=[]; var pops: Array=[]; var trail: Array=[]; var spots: Array=[]
var ang:=0.0; var spin:=0.0; var sq:=0.0; var sqv:=0.0; var face_t:=0.0; var face:="smile"
var shake:=0.0; var show_box:=true; var box_id:="card"; var bx:=0.0; var by:=0.0; var bscale:=1.0
var recoil:=0.0; var aim:=false; var needle:=0.0; var clouds: Array=[]; var stars: Array=[]
var low: Node2D; var high: Node2D; var add: Node2D; var sky: ColorRect; var far: Node2D; var mid: Node2D
var font: Font=preload("res://fonts/Display.ttf")
const DEBRIS := [Color("#e8402f"),Color.WHITE,Color("#ffc22e")]
const GATE_BITS := {"":DEBRIS,"_city":[Color("#ffc21f"),Color("#23263a"),Color.WHITE],"_desert":[Color("#b9783e"),Color("#8d5428"),Color("#e3bd92")],"_snow":[Color("#bfefff"),Color("#8fdcff"),Color.WHITE],"_moon":[Color("#c9d2ea"),Color("#6c5ce7"),Color("#8a94b8")]}
const SKY := "shader_type canvas_item; uniform vec4 a:source_color; uniform vec4 b:source_color; uniform float sun=1.0; uniform float ar=1.78;
void fragment(){ vec2 p=UV; vec3 c=mix(a.rgb,b.rgb,smoothstep(0.0,0.82,p.y)); float d=length((p-vec2(.78,.2))*vec2(ar,1.0)); c+=sun*vec3(1.0,.93,.72)*(.55*exp(-d*3.2)+.9*smoothstep(.085,.07,d)); COLOR=vec4(c,1.0);} "
const HAZE := "shader_type canvas_item; uniform vec4 haze:source_color; uniform float k=.4; void fragment(){ vec4 t=texture(TEXTURE,UV)*COLOR; t.rgb=mix(t.rgb,haze.rgb,k*(.55+.45*UV.y)); COLOR=t; }"

func tex(n:String)->Texture2D:
	if not T.has(n): T[n]=load("res://art/%s.png"%n)
	return T[n]
func layer(cb:Callable,haze:=-1.0)->Node2D:
	var n:=Node2D.new(); add_child(n); n.draw.connect(cb.bind(n)); n.texture_repeat=CanvasItem.TEXTURE_REPEAT_DISABLED
	if haze>=0.0: var m:=ShaderMaterial.new(); m.shader=Shader.new(); m.shader.code=HAZE; m.set_shader_parameter("k",haze); n.material=m
	return n
func _ready()->void:
	sky=ColorRect.new(); sky.mouse_filter=Control.MOUSE_FILTER_IGNORE; add_child(sky); var sm:=ShaderMaterial.new(); sm.shader=Shader.new(); sm.shader.code=SKY; sky.material=sm
	layer(draw_clouds); far=layer(draw_far,.5); mid=layer(draw_mid,.13); low=layer(draw_low)
	add=layer(draw_add); var cm:=CanvasItemMaterial.new(); cm.blend_mode=CanvasItemMaterial.BLEND_MODE_ADD; add.material=cm
	high=layer(draw_high)
	for i in 9: clouds.append([randf(),randf_range(.05,.45),randf_range(.35,1.0),randi()%3])
	for i in 90: stars.append([randf(),randf()*.7,randf_range(1,3.2),randf()*6])
func bind_sim(s:Sim)->void:
	sim=s; parts.clear(); pops.clear(); trail.clear(); spots.clear(); ang=0; spin=0; show_box=false; bscale=1.0; face="smile"; face_t=0; cam=1.8; cam_last=1.8; off_far=0; off_mid=0; bx=s.x; by=s.y
	theme()
func theme()->void:
	var r:Dictionary=sim.rd; var m:ShaderMaterial=sky.material; m.set_shader_parameter("a",Color(r.sky[0])); m.set_shader_parameter("b",Color(r.sky[1])); m.set_shader_parameter("sun",0.0 if r.id=="moon" else (.55 if r.id=="city" else 1.0))
	for n in [far,mid]: n.material.set_shader_parameter("haze",Color(r.haze))
func sx(x:float)->float: return W*anchor+(x-cam)*px
func sy(y:float)->float: return base-y*px

func tick(dt:float,real:float)->void:
	time+=real; var s:=get_viewport_rect().size; W=s.x; H=s.y; sky.size=s; sky.material.set_shader_parameter("ar",W/H)
	base=H*.83
	var want:=H*.80/13.0; var tc:=1.8; var an:=.33
	if sim.state!="ready":
		tc=bx; an=.27
		if sim.state=="fly": want=H*.80/clampf(maxf(by+10.5,15.0+sim.vx*.12),16.0,38.0)
		else: want=H*.80/14.0; an=.4
	var k:=1.0-exp(-real*(2.6 if want<px else 1.3)); px=lerpf(px,want,k); anchor=lerpf(anchor,an,1.0-exp(-real*2.0)); cam=lerpf(cam,tc,1.0-exp(-real*(16.0 if sim.state=="fly" else 5.0)))
	var dc:=cam-cam_last; cam_last=cam; off_far+=dc*.10; off_mid+=dc*.42
	shake=maxf(0.0,shake-real*2.6); position=Vector2(sin(time*71.0),cos(time*57.0))*shake*shake*16.0
	recoil=maxf(0.0,recoil-real*3.0); face_t-=real
	# squash spring
	sqv+=(-sq*260.0-sqv*13.0)*real; sq+=sqv*real
	if sim.state=="fly":
		bx=sim.x; by=sim.y
		if sim.stomping: ang=lerp_angle(ang,0.0,1.0-exp(-dt*22.0)); spin=0.0
		elif sim.gliding: ang=lerp_angle(ang,.12,1.0-exp(-dt*12.0)); spin=0.0
		else: ang+=spin*dt
		trail.append(Vector2(bx,by)); if trail.size()>22: trail.pop_front()
		if face_t<=0.0: face="whee" if sim.vy>7.0 or sim.stomping or sim.fever_t>0.0 else "smile"
		if sim.fever_t>0.0: for i in 2: puff("glow",bx+randf_range(-1,.2),by+randf_range(-.8,.8),-sim.vx*.25,randf_range(-2,2),randf_range(1.0,2.0),.45,Color(1,randf_range(.45,.8),.12),true)
		elif sim.vx>38.0 and randf()<.4: puff("puff",bx-1,by+randf_range(-.6,.6),0,0,.8,.35,Color(1,1,1,.4))
	elif trail.size()>0: trail.pop_front()
	var i:=parts.size()-1
	while i>=0:
		var p:Dictionary=parts[i]; p.t+=dt
		if p.t>=p.l: parts[i]=parts[-1]; parts.pop_back()
		else: p.v.y-=p.g*dt; p.p+=p.v*dt; p.r+=p.w*dt; if p.g>0.0 and p.p.y<.1: p.p.y=.1; p.v*=Vector2(.6,-.35)
		i-=1
	i=pops.size()-1
	while i>=0:
		pops[i].t+=real; if pops[i].t>pops[i].l: pops.remove_at(i)
		i-=1
	for n in [far,mid,low,add,high,get_child(1)]: n.queue_redraw()

# ---- effects ----
func puff(t:String,x:float,y:float,vx:float,vy:float,size:float,life:float,col:Color,glow:=false,g:=0.0,rot:=0.0,grow:=1.0)->void:
	if parts.size()>260: return
	parts.append({"k":t,"p":Vector2(x,y),"v":Vector2(vx,vy),"s":size,"l":life,"t":0.0,"c":col,"a":glow,"g":g,"r":randf()*TAU if t!="ring" else 0.0,"w":rot,"gr":grow})
func dust(x:float,n:int,pow_:=1.0)->void:
	var c:=Color(sim.rd.dust); for i in n: puff("puff",x+randf_range(-1,1),.25,randf_range(-7,7)*pow_+sim.vx*.25,randf_range(1,6)*pow_,randf_range(.8,1.9),randf_range(.35,.7),Color(c,.8),false,3.0,0,1.8)
func burst(x:float,y:float,c:Color,n:=10,size:=1.0)->void:
	puff("ring",x,y,0,0,2.0*size,.32,c,true,0,0,4.0); puff("glow",x,y,0,0,4.5*size,.18,Color(c,.9),true)
	for i in n: var a:=randf()*TAU; var v:=randf_range(6,19)*size; puff("spark",x,y,cos(a)*v,sin(a)*v,randf_range(.7,1.5)*size,randf_range(.25,.55),c.lightened(randf()*.5),true)
func confetti(x:float,y:float,n:int)->void:
	for i in n: puff("rect",x+randf_range(-3,3),y,randf_range(-13,13),randf_range(8,24),randf_range(.28,.55),randf_range(1.2,2.4),[Color("#ff5a45"),Color("#ffc22e"),Color("#12a5a0"),Color("#7b4dff"),Color("#ff7fb0"),Color.WHITE].pick_random(),false,17.0,randf_range(-9,9))
func debris(x:float,y:float,n:int,cols:Array,sz:=1.0)->void:
	for i in n: puff("rect",x+randf_range(-.8,.8),y+randf_range(-1,1),randf_range(2,22),randf_range(-2,20),randf_range(.35,1.0)*sz,randf_range(.8,1.6),cols.pick_random(),false,28.0,randf_range(-12,12))
func say(t:String,x:float,y:float,size:=44.0,c:=Color.WHITE,life:=.8)->void:
	if pops.size()>7: pops.pop_front()
	pops.append({"x":x,"y":y,"s":t,"z":size,"c":c,"t":0.0,"l":life,"a":randf_range(-.1,.1)})
func squash(v:float)->void: sqv=v

# ---- drawing ----
func tiles(n:Node2D,t:Texture2D,w:float,bottom:float,off:float)->void:
	var h:=w*t.get_height()/t.get_width(); var x:=-fposmod(off*px,w)
	while x<W+20.0: n.draw_texture_rect(t,Rect2(x,bottom-h,w+1.0,h),false); x+=w
func draw_clouds(n:Node2D)->void:
	if sim==null: return
	if sim.rd.id=="moon":
		for s in stars: n.draw_circle(Vector2(s[0]*W,s[1]*H),s[2]*.6,Color(1,1,1,.45+.45*sin(time*2.0+s[3])))
		var e:=tex("earth"); var z:=H*.3; n.draw_texture_rect(e,Rect2(W*.70-off_far*2.0,H*.08,z,z),false); return
	var a:float={"city":.45,"desert":.6}.get(sim.rd.id,.95)
	for c in clouds:
		var t:=tex("cloud%d"%c[3]); var w:float=c[2]*H*.42; var x:=fposmod(c[0]*W*1.4-off_far*px*.35*c[2]-time*6.0*c[2],W+w*2.0)-w
		n.draw_texture_rect(t,Rect2(x,c[1]*H,w,w*t.get_height()/t.get_width()),false,Color(1,1,1,a))
func draw_far(n:Node2D)->void: if sim: tiles(n,tex("far_"+sim.rd.id),48.0*lerpf(px,34.0,.6)*.95,sy(2.0),off_far)
func draw_mid(n:Node2D)->void: if sim: tiles(n,tex("mid_"+sim.rd.id),48.0*px*.80,sy(2.15),off_mid)

func sprite(n:Node2D,name:String,x:float,y:float,scl:=1.0,rot:=0.0,sq_:=Vector2.ONE,mod:=Color.WHITE)->void:
	var m:Dictionary=ArtMeta.M[name]; var s:float=px/m.ppm*scl; var p:=Vector2(sx(x),sy(y))
	if p.x<-m.w*s-60 or p.x>W+m.w*s+60: return
	n.draw_set_transform(p,rot,sq_*s); n.draw_texture(tex(name),Vector2(-m.ox,-m.oy),mod); n.draw_set_transform(Vector2.ZERO)
func shadow(n:Node2D,x:float,w:float,a:=.5)->void:
	var z:=w*px; n.draw_texture_rect(tex("ui/shadow"),Rect2(sx(x)-z*.5,sy(-.05)-z*.13,z,z*.3),false,Color(.08,.05,.2,a))

func draw_low(n:Node2D)->void:
	if sim==null: return
	var id:String=sim.rd.id
	# ground
	var g:=tex("ground_"+id); var gw:=24.0*px; var k:=floori((cam-W*anchor/px)/24.0)
	while sx(k*24.0)<W: n.draw_texture_rect(g,Rect2(sx(k*24.0),sy(2.7),gw+1.0,gw*g.get_height()/g.get_width()),false); k+=1
	var gy:=sy(2.7)+gw*g.get_height()/g.get_width()-2.0; if gy<H+30.0: n.draw_texture_rect_region(g,Rect2(-40,gy,W+80,H+40.0-gy),Rect2(4,g.get_height()-6,1,3))
	# start and finish
	if sx(12.0)>-200.0: 
		sprite(n,"warehouse",-6.5,.9); shadow(n,0,4.6)
	if sx(sim.goal-8.0)<W: shadow(n,sim.goal,9.0,.4); sprite(n,"dest_"+id,sim.goal,.2)
	for gt in sim.gate_list:
		if absf(sx(gt.x)-W*.5)<W: sprite(n,("gatebroken" if gt.open else "gate")+sim.rd.gate,gt.x,-.2)
	for p in sim.ices: draw_ice(n,p[0],p[1])
	for e in sim.ents:
		if e.dead: continue
		var X:=sx(e.x); if X<-260.0 or X>W+260.0: continue
		var kd:String=e.k; var sc:=Vector2.ONE; var r:=0.0; var y:float=e.y; var ph:float=time*6.0+e.ph
		if e.hit>=0.0 and not e.air: var q:float=sim.t-e.hit; sc.y=1.0-.42*exp(-6.0*q)*cos(24.0*q); sc.x=2.0-sc.y
		match kd:
			"coin": sc.x=maxf(.12,absf(cos(time*3.4+e.x*.25))); sprite(n,kd,e.x,y,1.05,0,sc); continue
			"stamp","rocket","tape","balloon": y+=sin(ph*.4)*.25; r=sin(ph*.35)*.1
			"pigeon","vulture","owl": y+=sin(ph*.8)*.3; sc.y=1.0+.13*sin(ph*(2.6 if kd=="pigeon" else 1.5))
			"satellite": y+=sin(ph*.3)*.3; r=sin(ph*.25)*.35
			"heli": r=.1+sin(ph*.4)*.05; y+=sin(ph*.5)*.2
			"portal": sc=Vector2(1.0+.06*sin(ph*.6),1.0+.06*cos(ph*.6)); r=sin(ph*.2)*.08
			"tumbleweed": r=-e.x*.9; y=1.0+absf(sin(e.x*.6))*.9; sprite(n,kd,e.x,y,1.0,r); shadow(n,e.x,2.2); continue
			"snowball": r=-e.x*.8; sprite(n,kd,e.x,1.25,1.0,r); shadow(n,e.x,2.8); continue
			"meteor":
				if e.wait: continue
				r=0.0
			"twister": draw_twister(n,e); continue
			"awning": draw_awning(n,e,sc); continue
			"chair": draw_chair(n,e,sc); continue
			"taxi","rover","mower": y=absf(sin(ph*2.2))*.05; r=sin(ph*1.7)*.012
			"penguin": r=sin(ph*1.1)*.12; y=absf(sin(ph*1.1))*.12
			"armadillo","snake": sc.y*=1.0+.04*sin(ph*.8)
			"seal": r=sin(ph*.5)*.04
			"goo": sc=Vector2(sc.x*(1.0+.06*sin(ph*.7)),sc.y*(1.0-.06*sin(ph*.7)))
			"ufo": y+=sin(ph*.4)*.25; r=sin(ph*.3)*.08
			"barrel": r=sin(ph*3.0)*.015
			"thief": kd=sim.rd.thief; y=absf(sin(ph*1.6))*.22; r=sin(ph*1.6)*.07; sc.x=-1.0
			"dog": y=absf(sin(ph*.8))*.1; r=sin(ph*.8)*.02
			"alien","snowman": sc.y*=1.0+.03*sin(ph*.7)
		if y<1.0: shadow(n,e.x,2.0*Sim.W.get(kd,1.0))
		sprite(n,kd,e.x,y,1.0,r,sc)
		if kd=="heli" and e==sim.carry_e: n.draw_line(Vector2(X,sy(e.y-1.6)),Vector2(sx(bx),sy(by+.9)),Color("#3a4364"),maxf(3.0,.09*px))
	# cannon
	if sx(6.0)>-300.0:
		var a:=-deg_to_rad(40.0)+(sin(time*2.0)*.03 if sim.state=="ready" and not aim else 0.0); var kick:=recoil*recoil
		if not show_box and sim.state=="ready": 
			var lift:=.15*sin(time*5.0); sprite(n,"box_%s_%s"%[box_id,"whee" if aim else "smile"],4.0*cos(-a),2.0+4.0*sin(-a)+lift*.4,.8,.35)
		sprite(n,"cannon_barrel",-kick*.9*cos(a),2.0-kick*.6,1.0,a,Vector2(1.0-kick*.25,1.0+kick*.2)); sprite(n,"cannon_base",0,0,1.0,0,Vector2(1.0+kick*.08,1.0-kick*.08))
	# the box
	if show_box:
		var alt:=clampf(by/22.0,0.0,1.0); shadow(n,bx,lerpf(2.8,1.5,alt),lerpf(.6,.32,alt))
		if by>4.0 and sim.state=="fly": var c:=Color(1,1,1,.55); var p:=Vector2(sx(bx),sy(0.0)+6.0); n.draw_colored_polygon([p,p+Vector2(-9,13),p+Vector2(9,13)],c)
		if sim.gliding:
			for sd in [-1,1]: var f:=.55+.1*sin(time*26.0); var w0:=Vector2(sx(bx),sy(by+.35)); var L:=2.3*px; n.draw_colored_polygon([w0+Vector2(sd*.6*px,0),w0+Vector2(sd*(.6*px+L),-L*f*.6),w0+Vector2(sd*(.6*px+L*.8),-L*f*.1),w0+Vector2(sd*(.6*px+L*.45),L*.12)],Color("#fff3dc")); n.draw_polyline([w0+Vector2(sd*.6*px,0),w0+Vector2(sd*(.6*px+L),-L*f*.6)],Color("#ff5a45"),maxf(3.0,.13*px),true)
		var st:=Vector2(1.0+sq,1.0-sq); if sim.stomping: st=Vector2(.84,1.2)
		sprite(n,"box_%s_%s"%[box_id,face],bx,by,1.08*bscale,ang,st)
	for p in parts: if not p.a: draw_part(n,p)

func draw_ice(n:Node2D,a:float,b:float)->void:
	if sx(b)<-20 or sx(a)>W+20: return
	var y0:=sy(.75); var y1:=sy(-.6); var s:=.8*px; var xa:=sx(a); var xb:=sx(b)
	n.draw_colored_polygon([Vector2(xa+s,y0),Vector2(xb+s*.4,y0),Vector2(xb-s*.4,y1),Vector2(xa-s,y1)],Color("#9fe4ff"))
	n.draw_colored_polygon([Vector2(xa+s,y0),Vector2(xb+s*.4,y0),Vector2(xb+s*.1,lerpf(y0,y1,.42)),Vector2(xa+s*.2,lerpf(y0,y1,.42))],Color("#d4f5ff"))
	var q:=a+1.0
	while q<b-1.0: n.draw_line(Vector2(sx(q),lerpf(y0,y1,.75)),Vector2(sx(q+.9),lerpf(y0,y1,.3)),Color(1,1,1,.75),maxf(2.0,.08*px)); q+=2.7
func draw_twister(n:Node2D,e:Dictionary)->void:
	shadow(n,e.x,5.0,.45)
	for i in 15:
		var f:=i/14.0; var w:=lerpf(.8,3.1,f*f*.6+f*.4)*px; var X:=sx(e.x)+sin(time*3.1+f*5.0+e.ph)*.5*px*f; var Y:=sy(.3+f*(Sim.TWIST_H-1.0)); var ph:=time*11.0-i*1.1
		n.draw_set_transform(Vector2(X,Y),sin(ph*.3)*.07,Vector2(1.0,.3)); n.draw_circle(Vector2.ZERO,w,Color(.80,.55,.34,.36)); n.draw_arc(Vector2.ZERO,w*.93,ph,ph+3.6,18,Color(1.0,.86,.62,.8),.3*px); n.draw_arc(Vector2.ZERO,w*.62,ph+2.2,ph+5.0,14,Color(.72,.45,.28,.6),.26*px)
	n.draw_set_transform(Vector2.ZERO)
func draw_awning(n:Node2D,e:Dictionary,_s:Vector2)->void:
	var q:float=sim.t-e.hit; var dip:float=.45*exp(-5.0*q)*cos(20.0*q) if e.hit>=0.0 else 0.0; var y:float=e.y-dip
	for sd in [-1,1]: n.draw_line(Vector2(sx(e.x+sd*2.0),sy(y+.2)),Vector2(sx(e.x+sd*2.0),sy(.3)),Color("#3a4364"),maxf(3.0,.14*px))
	shadow(n,e.x,4.6,.35)
	var m:Dictionary=ArtMeta.M["awning"]; var k:float=px/m.ppm; var h:float=m.oy+.62*m.ppm # the picture has long legs: use only its top
	n.draw_texture_rect_region(tex("awning"),Rect2(sx(e.x)-m.ox*k,sy(y)-m.oy*k,m.w*k,h*k),Rect2(0,0,m.w,h))
func draw_chair(n:Node2D,e:Dictionary,_s:Vector2)->void:
	var c0:=Vector2(sx(e.x),sy(e.y+5.2)); var q:float=sim.t-e.hit; var swing:float=.28*exp(-2.0*q)*sin(9.0*q) if e.hit>=0.0 else sin(time*1.6+e.ph)*.04
	n.draw_line(c0-Vector2(9.0,-1.3)*px,c0+Vector2(9.0,-1.3)*px,Color("#3a4364"),maxf(2.0,.07*px))
	var m:Dictionary=ArtMeta.M["chair"]; var k:float=px/m.ppm; n.draw_set_transform(c0,swing,Vector2(k,k)); n.draw_texture(tex("chair"),Vector2(-m.ox,-m.oy+5.2*m.ppm)); n.draw_set_transform(Vector2.ZERO)

func draw_part(n:Node2D,p:Dictionary)->void:
	var f:float=p.t/p.l; var X:=sx(p.p.x); if X<-80.0 or X>W+80.0: return
	var z:float=p.s*px*lerpf(1.0,p.gr,f); var c:Color=p.c; c.a*=1.0-f*f
	if p.k=="rect": n.draw_set_transform(Vector2(X,sy(p.p.y)),p.r,Vector2(1.0,cos(p.t*9.0+p.w)*.5+.6)); n.draw_rect(Rect2(-z*.5,-z*.35,z,z*.7),c)
	else: n.draw_set_transform(Vector2(X,sy(p.p.y)),p.r,Vector2.ONE); n.draw_texture_rect(tex("ui/"+p.k),Rect2(-z*.5,-z*.5,z,z),false,c)
	n.draw_set_transform(Vector2.ZERO)

func draw_add(n:Node2D)->void:
	if sim==null: return
	for gt in sim.gate_list:
		var X:=sx(gt.x); if gt.open or X<-100 or X>W+100: continue
		var a:=.35+.12*sin(time*7.0); n.draw_rect(Rect2(X-.55*px,-20,1.1*px,sy(9.8)+20),Color(1,.18,.12,a)); n.draw_rect(Rect2(X-.12*px,-20,.24*px,sy(9.8)+20),Color(1,.6,.5,a))
	if trail.size()>2 and show_box:
		var c:=Color(1.0,.55,.15) if sim.fever_t>0.0 or sim.stomping else Color(.6,.8,1.0)
		for i in trail.size()-1:
			var f:=float(i)/trail.size(); var f2:=float(i+1)/trail.size(); var a0:=Vector2(sx(trail[i].x),sy(trail[i].y)); var b0:=Vector2(sx(trail[i+1].x),sy(trail[i+1].y))
			if a0.distance_squared_to(b0)<4.0: continue
			var pa:Vector2=trail[maxi(i-1,0)]; var pb:Vector2=trail[mini(i+2,trail.size()-1)]
			var q0:=Vector2(sx(trail[i+1].x)-sx(pa.x),sy(trail[i+1].y)-sy(pa.y)).orthogonal().normalized()*px*.8*f; var q1:=Vector2(sx(pb.x)-a0.x,sy(pb.y)-a0.y).orthogonal().normalized()*px*.8*f2
			var c0:=Color(c,f*f*.45); var c1:=Color(c,f2*f2*.45); n.draw_primitive([a0+q0,b0+q1,b0-q1,a0-q0],[c0,c1,c1,c0],[])
	if show_box and sim.fever_t>0.0: var z:=px*(6.5+.6*sin(time*20.0)); n.draw_texture_rect(tex("ui/glow"),Rect2(sx(bx)-z*.5,sy(by)-z*.5,z,z),false,Color(1,.62,.15,.8))
	if sim.state=="fly" and (sim.vx>40.0 or sim.fever_t>0.0):
		for i in 12: var h:=fposmod(sin(i*91.7)*437.5,1.0); var x:=fposmod(h*W*3.0-time*(1900.0+h*1400.0),W*1.4)-W*.2; n.draw_line(Vector2(x,H*(.04+.74*fposmod(h*7.3,1.0))),Vector2(x+W*(.09+.12*h),H*(.04+.74*fposmod(h*7.3,1.0))),Color(1,1,1,.13),2.5)
	for e in sim.ents:
		if e.dead: continue
		if e.k in Sim.HAZ and e.k!="meteor":
			var zh:=px*4.6; n.draw_texture_rect(tex("ui/glow"),Rect2(sx(e.x)-zh*.5,sy(e.y+.6)-zh*.42,zh,zh*.84),false,Color(1,.12,.08,.38+.12*sin(time*6.0)))
		elif e.k in["stamp","rocket","tape","balloon"]:
			var z:=px*4.2; var X:=sx(e.x)
			if X>-100 and X<W+100: n.draw_texture_rect(tex("ui/glow"),Rect2(X-z*.5,sy(e.y)-z*.5,z,z),false,Color(1,.85,.4,.5))
		elif e.k=="manhole": # steam: thick when it will launch you, a wisp when it won't
			var on_:bool=sim.steaming(e); var top_:=7.0 if on_ else 1.6
			for j in 9: var f:=fposmod(j/9.0+time*(1.5 if on_ else .7)+e.ph,1.0); var z3:=px*(.9+f*2.0)*(1.0 if on_ else .5); n.draw_texture_rect(tex("ui/puff"),Rect2(sx(e.x)-z3*.5+sin(j*3.0+time*2.0)*px*.25*f,sy(.4+f*top_)-z3*.5,z3,z3),false,Color(1,.97,.92,(.42 if on_ else .16)*(1.0-f)))
		elif e.k=="ufo":
			var b0:=Vector2(sx(e.x),sy(Sim.UFO_H-.7)); var w0:=.75*px; var w1:=2.4*px; var a2:=.34+.1*sin(time*8.0)
			n.draw_polygon([b0+Vector2(-w0,0),b0+Vector2(w0,0),Vector2(b0.x+w1,sy(0)),Vector2(b0.x-w1,sy(0))],[Color(.75,1,.6,a2),Color(.75,1,.6,a2),Color(.5,1,.7,.08),Color(.5,1,.7,.08)])
			for j in 4: var f:=fposmod(j/4.0+time*.7,1.0); var ww:=lerpf(w1,w0,f); n.draw_line(Vector2(b0.x-ww,sy(f*(Sim.UFO_H-1.0))),Vector2(b0.x+ww,sy(f*(Sim.UFO_H-1.0))),Color(.8,1,.7,.3*(1.0-f)+.08),3.0)
		elif e.k=="portal" or e.k=="barrel" or e.k=="meteor":
			if e.k=="meteor" and e.wait: continue
			var z4:=px*(5.0 if e.k!="barrel" else 3.4); n.draw_texture_rect(tex("ui/glow"),Rect2(sx(e.x)-z4*.5,sy(e.y+(1.0 if e.k=="barrel" else 0.0))-z4*.5,z4,z4),false,Color(.4,.7,1,.6) if e.k=="portal" else Color(1,.4,.12,.4+.12*sin(time*9.0)))
		elif e.k=="hydrant" and e.hit>=0.0 and sim.t-e.hit<1.1: 
			for j in 7: var f:=fposmod(j/7.0+time*2.0,1.0); var z2:=px*(1.1+f*2.2); n.draw_texture_rect(tex("ui/puff"),Rect2(sx(e.x)-z2*.5+sin(j*3.0)*px*.3,sy(1.6+f*8.0)-z2*.5,z2,z2),false,Color(.35,.7,1.0,.55*(1.0-f)))
	for p in parts: if p.a: draw_part(n,p)

func draw_high(n:Node2D)->void:
	if sim==null: return
	for gt in sim.gate_list:
		if gt.open: continue
		var X:=sx(gt.x); if X<-100 or X>W+100: continue
		var w:=3.4*px; var y:=sy(5.2); n.draw_style_box(bar(Color("#22305c")),Rect2(X-w*.5-5,y-5,w+10,.55*px+10)); n.draw_style_box(bar(Color("#ff5a45")),Rect2(X-w*.5,y,maxf(.55*px,w*gt.hp/gt.max),.55*px))
	if aim: draw_gauge(n)
	for p in pops:
		var f:float=p.t/p.l; var z:=1.0+.5*exp(-f*14.0)*cos(f*22.0); var c:Color=p.c; c.a=clampf((1.0-f)*3.0,0.0,1.0)
		var sz:=int(p.z); var w:=font.get_string_size(p.s,0,-1,sz).x; n.draw_set_transform(Vector2(clampf(sx(p.x),w*.5+20,W-w*.5-20),maxf(130.0,sy(p.y)-f*70.0)),p.a,Vector2(z,z))
		n.draw_string_outline(font,Vector2(-w*.5,sz*.35),p.s,0,-1,sz,int(sz*.32),Color(Color("#22305c"),c.a)); n.draw_string(font,Vector2(-w*.5,sz*.35),p.s,0,-1,sz,c); n.draw_set_transform(Vector2.ZERO)
func bar(c:Color)->StyleBoxFlat: var s:=StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(20); return s
func draw_gauge(n:Node2D)->void:
	var o:=Vector2(sx(0),sy(2.0)); var R0:=5.6*px; var mid_:=-deg_to_rad(40.0); var sp:=deg_to_rad(42.0)
	n.draw_arc(o,R0,mid_-sp-.05,mid_+sp+.05,48,Color("#22305c"),.95*px,true)
	for i in 40: 
		var u:=(i+.5)/40.0*2.0-1.0; var c:=Color("#ff5a45").lerp(Color("#ffc22e"),clampf((1.0-absf(u))*1.6,0,1)); if absf(u)<.34: c=Color("#ffd94a").lerp(Color("#8fe04a"),1.0-absf(u)/.34)
		if absf(u)<.15: c=Color("#2fe08a")
		n.draw_arc(o,R0,mid_+(u-.027)*sp,mid_+(u+.027)*sp,3,c,.66*px,false)
	var a:=mid_+needle*sp; var d:=Vector2.from_angle(a); var q:=d.orthogonal()
	n.draw_colored_polygon([o+d*(R0+.75*px),o+d*(R0-1.1*px)+q*.38*px,o+d*(R0-1.1*px)-q*.38*px],Color("#22305c")); n.draw_colored_polygon([o+d*(R0+.5*px),o+d*(R0-.95*px)+q*.22*px,o+d*(R0-.95*px)-q*.22*px],Color.WHITE)
