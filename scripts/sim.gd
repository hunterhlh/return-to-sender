class_name Sim
extends RefCounted
## The whole flight, with no graphics: the game screen draws it, and the test bots play it headless.
## Units are metres and seconds. y is up; the road is y = 0.

const R := 1.0
const W := {"trampoline":1.75,"truck":2.6,"dog":1.5,"pool":1.7,"hydrant":.9,"taxi":2.2,"hotdog":1.5,"manhole":1.3,"awning":2.3,"armadillo":1.3,"ramp":2.0,"barrel":1.0,"tumbleweed":1.1,"snowman":1.2,"seal":1.6,"penguin":.8,"chair":1.7,"alien":1.2,"goo":1.7,"rover":1.9,
	"thief":1.0,"hedgehog":1.0,"mower":1.2,"barricade":1.3,"cactus":.9,"snake":1.1,"icespike":1.2,"snowball":1.2,"crystal":1.2,"meteor":1.1,"pigeon":1.3,"heli":1.7,"balloon":1.3,"vulture":1.4,"owl":1.4,"satellite":1.9,"portal":1.4,"coin":.7,"rocket":1.1,"tape":.9,"stamp":1.0}
const TOP := {"trampoline":1.2,"truck":3.1,"dog":2.2,"pool":.9,"hydrant":1.8,"taxi":2.8,"hotdog":2.8,"manhole":.5,"armadillo":1.7,"ramp":1.6,"barrel":2.1,"tumbleweed":2.1,"snowman":3.4,"seal":3.0,"penguin":2.2,"alien":2.7,"goo":1.5,"rover":2.3,"thief":2.8,
	"hedgehog":1.4,"mower":1.6,"barricade":1.8,"cactus":2.6,"snake":2.4,"icespike":1.9,"snowball":2.3,"crystal":2.1}
## up-speed, forward push. A few things below do something special instead (see `special`).
const KICK := {"trampoline":[24.0,1.5],"truck":[20.0,3.5],"dog":[15.0,5.0],"pool":[18.0,.5],"hydrant":[29.0,0.0],
	"taxi":[18.0,6.0],"hotdog":[23.0,1.5],"manhole":[31.0,1.0],"awning":[17.0,3.0],
	"armadillo":[13.0,7.5],"ramp":[18.0,5.0],"barrel":[25.0,6.0],"tumbleweed":[19.0,3.0],
	"snowman":[19.0,2.5],"seal":[27.0,2.5],"penguin":[13.0,1.4],"chair":[17.0,3.0],
	"alien":[22.0,3.0],"goo":[17.0,2.0],"rover":[18.0,5.0],
	"thief":[18.0,2.0],"pigeon":[13.0,1.0],"vulture":[17.0,2.5],"owl":[15.0,3.5],"satellite":[16.0,4.5],"balloon":[12.0,.5]}
## how fast things travel along the road (m/s)
const DRIVE := {"taxi":8.0,"rover":5.0,"tumbleweed":-4.5,"thief":2.2,"mower":-2.2,"snowball":-6.5,"pigeon":-2.0,"vulture":-3.0,"owl":-2.5,"satellite":2.0,"chair":3.0,"heli":3.0,"meteor":-7.0}
const AIR := ["pigeon","vulture","owl","satellite","balloon"]
## platforms hanging in the air: they only catch you on the way down
const PLAT := ["awning","chair"]
const HAZ := ["hedgehog","mower","barricade","cactus","snake","icespike","snowball","crystal","meteor"]
const TWIST_H := 13.0
const UFO_H := 12.0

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
var pins := 0; var carry := 0.0; var carry_e = null; var ices: Array = [] # helicopter ride; icy patches as [from, to]

## Steam vents blow in bursts: true while one is worth landing on.
func steaming(e:Dictionary)->bool: return sin(t*2.6+e.ph)>-.25
func on_ice()->bool:
	for p in ices:
		if x>=p[0] and x<=p[1]: return true
	return false
## Which third of the route we are in: each stretch between gates has its own mix.
func seg_at(px:float)->int:
	var n:=0
	for g in gate_list:
		if px>g.x: n+=1
	return mini(n,2)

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
		var late:=clampf(x/2500.0,0.0,1.0); var used:=0.0
		if not near_gate(gx,8.0):
			var r:=rng.randf(); var haz:float=.16+.07*tier+.015*route
			if gx<60.0: haz=0.0
			if r<haz: hazard(gx)
			elif r<haz+.16: add("thief",gx,0.0)
			else:
				var list:Array=rd.segs[seg_at(gx)]; used=place(list[rng.randi()%list.size()],gx)
		gx+=used+rng.randf_range(9.0,(14.0 if route==0 and tier==0 else 16.5)+4.5*late)
	while ax<x+110.0 and ax<goal+20.0:
		if not near_gate(ax,7.0):
			var r:=rng.randf(); var h:=rng.randf_range(5.0,15.0)
			if r<.40: coin_group(ax,h)
			elif r<.83:
				var k:String=rd.air[rng.randi()%rd.air.size()]
				if (k!="portal" and k!="heli") or rng.randf()<.6: add(k,ax,h+(1.0 if k=="heli" else 0.0))
				else: coin_group(ax,h)
			elif r<.90: add("rocket",ax,h)
			elif r<.965: add("tape",ax,h)
			elif stamp_ok: add("stamp",ax,h); stamp_ok=false
			else: coin_group(ax,h)
		ax+=rng.randf_range(11.0,20.0)
func hazard(px:float)->void:
	var k:String=rd.haz[rng.randi()%rd.haz.size()]
	if k=="meteor": add(k,px+12.0,24.0,{"wait":true})
	else: add(k,px,0.0)
## Puts one bouncer (or a whole set piece) on the road and returns how much extra room it took.
func place(k:String,px:float)->float:
	match k:
		"penguins":
			for i in 5: add("penguin",px+i*2.3,0.0,{"pin":i})
			return 9.0
		"ice":
			if near_gate(px+9.0,14.0): add("snowman",px,0.0); return 0.0
			ices.append([px-2.0,px+22.0]); add("seal",px+10.0,0.0)
			for i in 6: add("coin",px+1.0+i*3.0,1.3)
			return 20.0
		"awning":
			var n:=2+rng.randi()%2; var h:=rng.randf_range(5.0,7.0)
			for i in n: add("awning",px+i*9.5,h+(i%2)*2.0)
			return (n-1)*9.5
		"chair":
			for i in 3: add("chair",px+i*9.0,6.0+i*1.3)
			return 14.0
		"twister":
			add("twister",px,0.0)
			for i in 5: add("coin",px+sin(i*1.6)*1.4,3.0+i*2.2)
			return 3.0
		"ufo":
			add("ufo",px,UFO_H)
			for i in 4: add("coin",px,2.5+i*2.2)
			return 4.0
	add(k,px,0.0); return 0.0
func coin_group(px:float,h:float)->void:
	match rng.randi()%3:
		0: for i in 7: add("coin",px+i*1.7,h+sin(i/6.0*PI)*2.6)
		1: for i in 8: add("coin",px+(i%4)*1.7,h+(i/4)*1.7)
		2: for i in 6: add("coin",px+i*1.7,h-i*1.1+3.0)

func stomp()->bool:
	if state!="fly" or stomping or y<R+1.0: return false
	if stomps<=0: ev("empty"); return false
	if carry>0.0: drop()
	stomps-=1; stomping=true; gliding=false; vy=-46.0; ev("stomp",x,y); return true
func rocket()->bool:
	if state!="fly" or rockets<=0: return false
	if carry>0.0: drop()
	rockets-=1; vx+=m.rocket; vy=maxf(vy,15.0); stomping=false; ev("rocket",x,y); return true
func drop()->void: carry=0.0; carry_e=null; ev("drop",x,y)
func revive()->void:
	carry=0.0; carry_e=null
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
	if k in HAZ:
		if fever_t>0.0: e.dead=true; ev("smash",e.x,maxf(1.0,e.y),earn(3.0)); return
		if k in["snowball","meteor","mower"]: e.dead=k!="mower"; ev("kind_"+k,e.x,e.y)
		vx*=.62; vy=13.0; combo=0; stomping=false; ev("ouch",e.x,TOP.get(k,e.y)); hurt(16.0); return
	if k=="heli": # hang on for a ride
		carry=1.7; carry_e=e; stomping=false; combo+=1; best_combo=maxi(best_combo,combo); stat.spots+=1; stat.air+=1; vx=maxf(vx,24.0+m.launch*.12); charge(.1); ev("ride",e.x,e.y,earn(6.0+combo*.5)); return
	if k=="portal":
		e.dead=true; var to:=minf(x+rng.randf_range(38.0,52.0),goal-24.0)
		for g in gate_list:
			if not g.open and g.x>x: to=minf(to,g.x-9.0)
		var from:=x; x=maxf(x,to); vy=maxf(vy,12.0); vx+=2.0; stomping=false; stat.air+=1; combo+=1; best_combo=maxi(best_combo,combo); charge(.12); ev("portal",from,y,x); earn(8.0); return
	# a bouncer
	combo+=1; best_combo=maxi(best_combo,combo); stat.spots+=1
	var kick:Array=KICK[k]; var perfect:=stomping; var fall:=-vy; var fast:=vx
	var p:float=(1.32*m.stomp_pow if perfect else 1.0)
	vy=maxf(vy if vy>0 else 0.0,kick[0]*minf(p,1.4)*lerpf(1.0,m.boost,.35)); vx+=kick[1]*m.boost*(1.8*m.stomp_pow if perfect else 1.0)
	if not perfect and k!="penguin" and k!="ramp": vx*=.93
	match k:
		"ramp": vy=clampf(fast*.55*(1.2 if perfect else 1.0),16.0,33.0) # speed turns into height
		"penguin": # keep low so the whole row goes down; the last one throws you clear
			pins=pins+1 if e.pin>0 else 1
			vy=5.0
			if e.pin==4:
				vy=21.0
				if pins>=5: ev("strike",e.x,3.0,earn(20.0))
		"goo": vy=clampf(fall*(.98 if perfect else 1.12),17.0,36.0) # the harder you land, the higher you go
	stomping=false
	if perfect: stat.perfect+=1; stomps=mini(max_stomps,stomps+1)
	var pay:float=1.0+combo*.5
	if k in AIR: stat.air+=1; e.dead=true
	if k=="thief": stat.pirates+=1; pay+=9.0*(2.0 if perfect else 1.0); e.dead=true
	if k=="balloon": pay+=8.0
	if k=="barrel": e.dead=true; blast(e.x,14.0)
	if k=="penguin" or k=="tumbleweed": e.dead=true
	if k=="pool" or k=="hotdog": hp=minf(max_hp,hp+4.0*m.heal)
	var v:=earn(pay)
	charge((.04 if k=="penguin" else .115) if not perfect else .18)
	ev("perfect" if perfect else "bounce",e.x,maxf(y-R,.5),v); ev("kind_"+k,e.x,e.y)

func charge(a:float)->void:
	if fever_t>0.0: return
	fever+=a
	if fever>=1.0: fever=0.0; fever_t=fever_len; stat.priority+=1; vx+=5.0; ev("fever",x,y)
## Exploding barrels clear out spikes ahead.
func blast(px:float,r:float)->void:
	for e in ents:
		if not e.dead and e.k in HAZ and absf(e.x-px)<r: e.dead=true; ev("smash",e.x,maxf(1.0,e.y),earn(2.0))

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
	if carry>0.0:
		carry-=dt; vy=0.0; stomping=false; y=lerpf(y,carry_e.y-2.9,minf(1.0,dt*9.0)); carry_e.x=x+vx*dt; vx=maxf(vx,24.0)
		if carry<=0.0: vy=11.0; carry_e.hit=t; drop()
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
		if e.k=="meteor" and e.wait and dx<(vx+7.0)*1.15: e.wait=false; ev("meteor",e.x-4.0,e.y) # timed to come down across your path
		if dx>14.0 and (e.k!="meteor" or e.wait): continue
		if DRIVE.has(e.k) and e.x>x-25.0 and e!=carry_e:
			if e.k=="meteor":
				if not e.wait:
					e.x+=DRIVE.meteor*dt; e.y-=17.0*dt
					if e.y<.8: e.dead=true; ev("crater",e.x,0.0); continue
			else: e.x+=DRIVE[e.k]*dt
			dx=e.x-x
		if e.k=="coin":
			var d:=Vector2(dx,e.y-y); var l:=d.length()
			if l<mag+R:
				var n:=d.normalized()*(26.0+vx)*dt; e.x-=n.x; e.y-=n.y
			if l<R+.9: hit(e)
		elif e.k=="twister" or e.k=="ufo":
			# columns that sweep you upward
			var top_:float=TWIST_H if e.k=="twister" else UFO_H-1.5
			if absf(dx)<2.3 and y<top_ and carry<=0.0 and (vy<=4.0 or e.hit>=0.0):
				if e.hit<0.0:
					e.hit=t; var hot:=stomping; stomping=false; combo+=1; best_combo=maxi(best_combo,combo); stat.spots+=1; charge(.12)
					if hot: stat.perfect+=1; stomps=mini(max_stomps,stomps+1)
					vx=vx*.9+(5.0 if hot else 2.5)*m.boost; ev("lift_"+e.k,e.x,y,earn((3.0 if hot else 1.0)+combo*.5))
				vy=maxf(vy,23.0 if e.k=="twister" else 20.0)
		elif e.k in PLAT:
			if e.hit<0.0 and vy<0.0 and absf(dx)<W[e.k]+R*.5 and y-R<e.y+.5 and y-R>e.y-1.3-absf(vy)*dt: hit(e)
		elif e.y>0.0:
			if e.k=="heli" and (e.hit>=0.0 or carry>0.0): continue
			if absf(dx)<W[e.k]+R*.8 and absf(e.y-(2.0 if e.k=="heli" else 0.0)-y)<W[e.k]*.75+R*.8: hit(e)
		elif e.k=="penguin":
			if y-R<TOP.penguin and absf(dx)<W.penguin+R*.6 and vy<16.0: hit(e) # bowling: they never stop you
		elif e.hit<0.0 and vy<=2.0 and y-R<TOP[e.k] and absf(dx)<W[e.k]+R*.55:
			if e.k!="manhole" or steaming(e): hit(e)
		if state!="fly": return
	if y<=R and vy<0.0:
		y=R
		if fever_t>0.0: vy=19.0; ev("ground",x,0.0,1.0)
		elif on_ice() and not stomping: # ice: no bump, no slowdown
			vy=6.5 if vy<-9.0 else 3.5; vx=maxf(vx*.995,16.0); ev("slide",x,0.0)
		else:
			var hard:=clampf(-vy/30.0,.3,1.4); var keep:float=m.keep
			vy=clampf(-vy*.52,0.0,15.0); vx*=keep; combo=0
			if stomping: vy=17.0
			stomping=false; ev("ground",x,0.0,hard); hurt(6.0*hard)
			if vx<7.0 and state=="fly": finish("stopped"); return
			if vy<5.0: vy=7.0
	if x>=goal-9.0: state="deliver"; result="delivered"; ev("deliver",x,y); return
	spawn()
	if ices.size()>3: ices.pop_front()
	if ents.size()>60 and ents[0].x<x-30.0:
		ents=ents.filter(func(e): return e.x>x-30.0 or e==carry_e)

func payout()->Dictionary:
	var d:=minf(x,goal); var out:={"flight":coins,"dist":d*.1*rd.pay*m.coin,"bonus":0.0}
	if result=="delivered": out.bonus=goal*.35*rd.pay*m.coin*(.6+.4*hp/max_hp)
	out.total=out.flight+out.dist+out.bonus; return out
