extends SceneTree
## godot --headless --path . -s tools/bots.gd    plays whole careers and prints pacing.
var D
func _init()->void: call_deferred("go")
func go()->void:
	D=root.get_node("D")
	for skill in [["new player",.15],["average",.5],["skilled",.9]]:
		var hist:={}; var tot:={"stopped":0,"customs":0,"broken":0,"delivered":0}; var near:=0; var runs_all:=0; var durs:=[]; var buys_gap:=[]; var first:=[]
		for c in 3: 
			var r:=career(skill[1],c*97+3); runs_all+=r.runs; near+=r.near
			for k in tot: tot[k]+=r.tot[k]
			durs.append_array(r.durs); buys_gap.append_array(r.dry); first.append(r.d10)
			for k in r.when:
				if not hist.has(k): hist[k]=[]
				hist[k].append(r.when[k])
		durs.sort(); print("\n== ",skill[0],"  runs/career ",runs_all/3," median run ",snappedf(durs[durs.size()/2],.1),"s  p90 ",snappedf(durs[int(durs.size()*.9)],.1),"s  near-miss ",roundi(100.0*near/runs_all),"%  ends ",tot,"  longest run streak without an affordable upgrade ",buys_gap.max(),"  first 10 run dists ",first[0])
		for k in hist: hist[k].sort(); print("  ",k," runs ",hist[k][hist[k].size()/2]," (",hist[k].size(),"/3)")
	quit()
func career(skill:float,seed_:int)->Dictionary:
	var up:={}; var coins:=0.0; var box:="card"; var owned:=["card"]; var rt:=0; var ti:=0; var gates:={}; var when:={}; var o:={"runs":0,"near":0,"tot":{"stopped":0,"customs":0,"broken":0,"delivered":0},"durs":[],"dry":[0],"d10":[]}
	var rng:=RandomNumberGenerator.new(); rng.seed=seed_; var S=root.get_node("S"); S.d=S.blank(); S.fill_goals(); var secs:=0.0; var fails:=0; var dry:=0
	while o.runs<420:
		o.runs+=1
		var s=load("res://scripts/sim.gd").new(); var key:="%d_%d"%[rt,ti]
		var mm:Dictionary=s.mods(up,box); mm.launch*=D.tailwind(fails); s.setup(rt,ti,mm,gates.get(key,[]),rng.randi())
		s.launch(clampf(1.0-absf(rng.randfn(0.0,.45-.35*skill)),0.0,1.0)); play(s,skill,rng)
		var left:=[]; 
		for g in s.gate_list: left.append(maxf(0.0,g.hp))
		gates[key]=left; coins+=s.payout().total; var run:Dictionary=s.stat.duplicate(); run.dist=int(s.x); run.combo=s.best_combo; run.deliver=int(s.result=="delivered"); S.d.coins=0; S.goal_progress(run); S.fresh_goals.clear(); coins+=int(S.d.coins); o.tot[s.result]+=1; o.durs.append(s.t); secs+=s.t+12.0
		if o.runs<=10: o.d10.append(int(s.x))
		if s.result!="delivered" and s.x>s.goal*.8: o.near+=1
		fails+=1
		if s.result=="delivered":
			fails=0
			S.d.done["%d_%d"%[rt,ti]]=1; when["%s %s"%[D.ROUTES[rt].name,D.TIERS[ti]]]=o.runs; ti+=1
			if ti>2: ti=0; rt+=1
			if rt>4: when["hours x100"]=int(secs/36.0); break
		var bought:=false
		while true:
			var best:=""; var bc:=1e18
			for u in D.UPGRADES:
				if u.id=="depot" or (u.id=="magnet" and up.get("cannon",0)<3): continue
				var l:int=up.get(u.id,0)
				if l>=u.max: continue
				var c:float=D.cost(u.id,l)
				if u.id in["magnet","tips","priority"]: c*=1.6
				if c<bc: bc=c; best=u.id
			for b in D.BOXES:
				if b.cost>0 and not b.id in owned and b.cost*1.0<bc*1.5: bc=b.cost; best="box:"+b.id
			if best=="": bought=true; break
			var real:float=D.box(best.substr(4)).cost if best.begins_with("box:") else D.cost(best,up.get(best,0))
			if coins<real: break
			coins-=real; bought=true
			if best.begins_with("box:"): box=best.substr(4); owned.append(box)
			else: up[best]=up.get(best,0)+1
		if bought: dry=0
		else: dry+=1; o.dry.append(dry)
	o.when=when; return o
func play(s,skill:float,rng:RandomNumberGenerator)->void:
	var dt:=1.0/40.0; var think:=0.0; var glide:=false; var want:=rng.randf_range(.5,2.0)
	while s.state=="fly" and s.t<240.0:
		think-=dt; want-=dt
		if think<=0.0:
			think=lerpf(.22,.05,skill); glide=false
			if rng.randf()<skill:
				# where would a stomp land?
				var land:float=s.x+s.vx*maxf(0.0,(s.y-2.2)/46.0)+rng.randfn(0.0,1.4*(1.0-skill)+.3)
				var good:=false; var bad:=false; var natural:=1e9
				var g:float=s.rd.g; var tt:float=(s.vy+sqrt(s.vy*s.vy+2.0*g*maxf(0.1,s.y-2.0)))/g; natural=s.x+s.vx*tt
				for e in s.ents:
					if e.dead or (e.air and not e.k in s.PLAT): continue
					if e.k in s.HAZ and absf(e.x-natural)<3.0: bad=true
					if not e.k in s.HAZ and e.hit<0.0 and (e.k!="manhole" or s.steaming(e)):
						if absf(e.x-natural)<2.2: good=true
						if absf(e.x-land)<1.5 and s.vy<8.0 and s.y>4.0 and s.stomps>0 and (s.stomps>1 or not good): s.stomp(); break
				if not s.stomping and s.vy<0.0 and s.y<4.0 and not good: glide=true
				if s.rockets>0 and s.vx<16.0: s.rocket()
			elif want<=0.0: want=rng.randf_range(1.0,3.0); s.stomp(); if s.vx<18.0: s.rocket()
		s.step(dt,glide); s.events.clear()
	if s.state=="deliver": s.x=s.goal
	if s.state=="fly": s.result="stopped"
