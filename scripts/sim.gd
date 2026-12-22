class_name Sim
extends RefCounted
## The whole flight, with no graphics: the game screen draws it, and the test bots play it headless.
## Units are metres and seconds. y is up; the road is y = 0.

const R := 1.0
const W := {"trampoline":1.75,"truck":2.6,"dog":1.5,"pool":1.7,"hydrant":.9,"snowman":1.2,"alien":1.2,"pirate":1.0,"hedgehog":1.0,"cactus":.9,"icespike":1.2,"crystal":1.2,"pigeon":1.3,"drone":1.8,"balloon":1.3,"coin":.7,"rocket":1.1,"tape":.9,"stamp":1.0}
const TOP := {"trampoline":1.2,"truck":3.1,"dog":2.2,"pool":.9,"hydrant":1.8,"snowman":3.4,"alien":2.7,"pirate":2.8,"hedgehog":1.4,"cactus":2.6,"icespike":1.9,"crystal":2.1}
## up-speed, forward push
const KICK := {"trampoline":[24.0,1.5],"truck":[20.0,3.5],"dog":[15.0,5.0],"pool":[18.0,.5],"hydrant":[29.0,0.0],"snowman":[19.0,2.5],"alien":[22.0,3.0],"pirate":[18.0,2.0],"pigeon":[13.0,1.0],"drone":[21.0,4.0],"balloon":[12.0,.5]}
const AIR := ["pigeon","drone","balloon"]

var rng := RandomNumberGenerator.new()
var route := 0; var tier := 0; var goal := 450.0; var rd := {}
var x := 0.0; var y := 3.4; var vx := 0.0; var vy := 0.0
var hp := 100.0; var max_hp := 100.0
var stomps := 2; var max_stomps := 2; var fuel := 0.0; var max_fuel := 0.0; var rockets := 0
var fever := 0.0; var fever_t := 0.0; var fever_len := 4.0
var combo := 0; var best_combo := 0
var coins := 0.0; var stomping := false; var gliding := false
var state := "ready" # ready, fly, deliver, done
var result := "" # delivered, stopped, customs, broken
var ents: Array = []; var events: Array = []; var t := 0.0
var gx := 26.0; var ax := 40.0
var gate_list: Array = [] # {x,hp,max,open}
var stat := {"spots":0,"pirates":0,"perfect":0,"coins":0,"priority":0,"air":0,"bull":0}
var stamp_ok := true; var stamps := 0; var revived := false
var m := {} # modifiers

static func mods(up:Dictionary,box:String,club:=false,album:=0)->Dictionary:
	var o := {}
	o.launch = 27.5+up.get("cannon",0)*1.95
	if box=="pizza": o.launch *= 1.12
	o.keep = .725+up.get("bounce",0)*.0118; o.boost = 1.0+up.get("bounce",0)*.025
	o.hp = 62.0+up.get("wrap",0)*12.5
	if box=="cooler": o.hp *= 1.4
	o.heal = 2.0 if box=="cooler" else 1.0
	o.stomps = 2+up.get("stomp",0); o.stomp_pow = 1.25 if box=="crate" else 1.0
	if box=="safe": o.boost *= 1.15
	o.hurt = .5 if box=="safe" else 1.0
	o.fuel = 0.0 if up.get("wings",0)==0 else .8+up.get("wings",0)*.28
	o.rocket = 0.0 if up.get("rocket",0)==0 else 15.0+up.get("rocket",0)*2.2
	o.magnet = 1.6+up.get("magnet",0)*.75
	o.coin = (1.0+up.get("tips",0)*.1)*(1.25 if box=="gift" else (1.5 if box=="gold" else 1.0))*(1.0+album*.1)*(1.5 if club else 1.0)
	o.fever = 3.2+up.get("priority",0)*.35; o.start = .5 if box=="gold" else 0.0
	return o

func setup(r:int,ti:int,mod:Dictionary,gate_hp_left:Array,seed_:int=-1)->void:
	if seed_>=0: rng.seed=seed_
	else: rng.randomize()
	route=r; tier=ti; m=mod; rd=D.ROUTES[r]; goal=rd.dist[ti]
	max_hp=m.hp; hp=max_hp; stomps=m.stomps; max_stomps=stomps; fuel=m.fuel; max_fuel=fuel
	rockets=1 if m.rocket>0 else 0; fever=m.start; fever_len=m.fever
	var g:=D.gates(r,ti); var full:=D.gate_hp(r,ti)
	for i in g.size():
		var left:float=gate_hp_left[i] if i<gate_hp_left.size() else full
		gate_list.append({"x":g[i],"hp":left,"max":full,"open":left<=0.0,"i":i})
	spawn()

func ev(n:String,a=0.0,b=0.0,c=0.0)->void: events.append([n,a,b,c])

## q: 0..1, how close to the middle of the launch gauge
func launch(q:float)->void:
	var k:=.82+.18*q
	if q>.86: k=1.14; stat.bull+=1
	var sp:float=m.launch*k; var a:=deg_to_rad(40.0)
	vx=sp*cos(a); vy=sp*sin(a); x=2.6; y=5.0; state="fly"
	ev("launch",q,sp)

func add(k:String,px:float,py:float,ex:={})->void:
	var e:={"k":k,"x":px,"y":py,"dead":false,"hit":-1.0,"ph":rng.randf()*TAU,"air":py>0.0}
	e.merge(ex); ents.append(e)
func near_gate(px:float,pad:float)->bool:
	for g in gate_list:
		if absf(px-g.x)<pad: return true
	return px>goal-14.0
func spawn()->void:
	while gx<x+110.0 and gx<goal+30.0:
		var late:=clampf(x/2500.0,0.0,1.0)
		if not near_gate(gx,8.0):
			var r:=rng.randf(); var haz:float=.16+.07*tier+.02*route
			if gx<60.0: haz=0.0
			if r<haz: add(rd.haz,gx,0.0)
			elif r<haz+.17: add("pirate",gx,0.0)
			else: add(rd.spots[rng.randi()%rd.spots.size()],gx,0.0)
		gx+=rng.randf_range(9.0,(14.0 if route==0 and tier==0 else 16.5)+4.5*late)
	while ax<x+110.0 and ax<goal+20.0:
		if not near_gate(ax,7.0):
			var r:=rng.randf(); var h:=rng.randf_range(5.0,15.0)
			if r<.40: coin_group(ax,h)
			elif r<.60: add("pigeon",ax,h)
			elif r<.71: add("drone",ax,h+1.0)
			elif r<.83: add("balloon",ax,h)
			elif r<.90: add("rocket",ax,h)
			elif r<.965: add("tape",ax,h)
			elif stamp_ok: add("stamp",ax,h); stamp_ok=false
			else: coin_group(ax,h)
		ax+=rng.randf_range(11.0,20.0)
func coin_group(px:float,h:float)->void:
	match rng.randi()%3:
		0: for i in 7: add("coin",px+i*1.7,h+sin(i/6.0*PI)*2.6)
		1: for i in 8: add("coin",px+(i%4)*1.7,h+(i/4)*1.7)
		2: for i in 6: add("coin",px+i*1.7,h-i*1.1+3.0)

func stomp()->bool:
	if state!="fly" or stomping or y<R+1.0: return false
	if stomps<=0: ev("empty"); return false
	stomps-=1; stomping=true; gliding=false; vy=-46.0; ev("stomp",x,y); return true
func rocket()->bool:
	if state!="fly" or rockets<=0: return false
	rockets-=1; vx+=m.rocket; vy=maxf(vy,15.0); stomping=false; ev("rocket",x,y); return true
func revive()->void:
	revived=true; state="fly"; result=""; hp=max_hp*.6; stomps=max_stomps; fuel=max_fuel; y=maxf(y,2.0)
	for g in gate_list:
		if absf(g.x-x)<12.0 and not g.open: g.open=true; g.hp=0.0
	vx=maxf(m.launch*.8,24.0); vy=25.0; combo=0; ev("launch",1.0,vx)

func earn(n:float)->float:
	var v:float=n*rd.pay*m.coin; coins+=v; return v
func hurt(d:float)->void:
	if fever_t>0.0: return
	hp-=d*m.hurt*(1.4 if tier==2 else 1.0)*(1.0+route*.22); ev("hurt",x,y,d)
	if hp<=0.0: hp=0.0; finish("broken")
func finish(r:String)->void:
	if state!="fly": return
	result=r; state="done"; ev("end",x,y)

func hit(e:Dictionary)->void:
	var k:String=e.k; e.hit=t
	if k=="coin": e.dead=true; stat.coins+=1; earn(1.0); ev("coin",e.x,e.y); return
	if k=="stamp": e.dead=true; stamps+=1; ev("stamp",e.x,e.y); return
	if k=="tape": e.dead=true; hp=minf(max_hp,hp+max_hp*.25*m.heal); ev("heal",e.x,e.y); return
	if k=="rocket": e.dead=true; vx+=9.0; vy=maxf(vy,13.0); stomping=false; ev("pickup",e.x,e.y); return
	if k==rd.haz:
		if fever_t>0.0: e.dead=true; ev("smash",e.x,1.0,earn(3.0)); return
		vx*=.62; vy=13.0; combo=0; stomping=false; ev("ouch",e.x,TOP[k]); hurt(16.0); return
	# a bouncer
	combo+=1; best_combo=maxi(best_combo,combo); stat.spots+=1
	var kick:Array=KICK[k]; var perfect:=stomping
	var p:float=(1.32*m.stomp_pow if perfect else 1.0)
	vy=maxf(vy if vy>0 else 0.0,kick[0]*minf(p,1.4)*lerpf(1.0,m.boost,.35)); vx+=kick[1]*m.boost*(1.8*m.stomp_pow if perfect else 1.0)
	if not perfect: vx*=.93
	stomping=false
	if perfect: stat.perfect+=1; stomps=mini(max_stomps,stomps+1)
	var pay:float=1.0+combo*.5
	if k in AIR: stat.air+=1; e.dead=true
	if k=="pirate": stat.pirates+=1; pay+=9.0*(2.0 if perfect else 1.0); e.dead=true
	if k=="balloon": pay+=8.0
	if k=="pool": hp=minf(max_hp,hp+4.0*m.heal)
	var v:=earn(pay)
	if fever_t<=0.0:
		fever+=.115 if not perfect else .18
		if fever>=1.0: fever=0.0; fever_t=fever_len; stat.priority+=1; vx+=5.0; ev("fever",x,y)
	ev("perfect" if perfect else "bounce",e.x,maxf(y-R,.5),v); ev("kind_"+k,e.x,e.y)

func step(dt:float,glide:=false)->void:
	if state!="fly": return
	t+=dt
	if fever_t>0.0:
		fever_t-=dt; vx=maxf(vx,26.0)
		if fever_t<=0.0: ev("fever_end")
	gliding=glide and fuel>0.0 and not stomping and vy<4.0
	var g:float=rd.g
	if gliding: fuel-=dt; vy=lerpf(vy,-2.0,minf(1.0,dt*9.0)); vx+=1.5*dt
	else: vy-=g*dt
	var top:float=52.0+m.launch*.35
	vx-=vx*.045*dt+maxf(0.0,vx-top)*1.1*dt
	if y>26.0: vy-=(y-26.0)*5.0*dt
	vy=maxf(vy,-46.0)
	var px:=x; x+=vx*dt; y+=vy*dt
	# customs gates
	for gt in gate_list:
		if not gt.open and px<gt.x-R and x>=gt.x-R:
			var f:=vx*(1.25 if stomping else 1.0)
			if fever_t>0.0: f=9999.0
			gt.hp-=f
			if gt.hp<=0.0: gt.open=true; vx*=.9; ev("gate_break",gt.x,y,earn(20.0)); 
			else:
				x=gt.x-R-.05; vx=-7.0; vy=9.0; ev("gate_hit",gt.x,y,gt.hp/gt.max); combo=0; finish("customs"); return
	var mag:float=m.magnet*(2.2 if fever_t>0.0 else 1.0)
	for e in ents:
		if e.dead: continue
		var dx:float=e.x-x
		if dx>14.0: continue
		if e.k=="pirate" and e.x>x-20: e.x+=2.2*dt
		if e.k=="coin":
			var d:=Vector2(dx,e.y-y); var l:=d.length()
			if l<mag+R: 
				var n:=d.normalized()*(26.0+vx)*dt; e.x-=n.x; e.y-=n.y
			if l<R+.9: hit(e)
		elif e.y>0.0:
			if e.k in["pigeon"]: e.x-=2.0*dt
			if absf(dx)<W[e.k]+R*.8 and absf(e.y-y)<W[e.k]*.75+R*.8: hit(e)
		elif e.hit<0.0 and vy<=2.0 and y-R<TOP[e.k] and absf(dx)<W[e.k]+R*.55: hit(e)
		if state!="fly": return
	if y<=R and vy<0.0:
		y=R
		if fever_t>0.0: vy=19.0; ev("ground",x,0.0,1.0)
		else:
			var hard:=clampf(-vy/30.0,.3,1.4); var keep:float=m.keep
			vy=clampf(-vy*.52,0.0,15.0); vx*=keep; combo=0
			if stomping: vy=17.0
			stomping=false; ev("ground",x,0.0,hard); hurt(6.0*hard)
			if vx<7.0 and state=="fly": finish("stopped"); return
			if vy<5.0: vy=7.0
	if x>=goal-9.0: state="deliver"; result="delivered"; ev("deliver",x,y); return
	spawn()
	if ents.size()>60 and ents[0].x<x-30.0:
		ents=ents.filter(func(e): return e.x>x-30.0)

func payout()->Dictionary:
	var d:=minf(x,goal); var out:={"flight":coins,"dist":d*.1*rd.pay*m.coin,"bonus":0.0}
	if result=="delivered": out.bonus=goal*.35*rd.pay*m.coin*(.6+.4*hp/max_hp)
	out.total=out.flight+out.dist+out.bonus; return out
