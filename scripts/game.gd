extends Node2D
## Runs the show: home -> aim -> fly -> results, and turns what happens in the Sim into sound and effects.
var sim:Sim; var world:World; var ui:UI; var mode:="home"
var aim_t:=0.0; var guard:=0.0; var freeze:=0.0; var slow:=1.0; var slow_t:=0.0; var after:=0.0; var glide_i:=-1; var glide_key:=false
var dl:={}; var hint:=""; var was_coins:=0; var offered:=false; var settled:=false; var auto=null
func _ready()->void:
	randomize(); world=World.new(); add_child(world); ui=UI.new(); ui.game=self; add_child(ui)
	apply_box(); to_home()
	var n:=S.night_shift(); if n>=20: ui.night_panel(n)
	S.store()
func apply_box()->void: world.box_id=S.d.box if S.owns(S.d.box) else "card"
func new_sim()->void:
	after=0.0; sim=Sim.new(); var r:=int(S.d.route); var t:=int(S.d.tier); sim.setup(r,t,S.mods_for(r,t),S.d.gates.get(S.key(r,t),[])); world.bind_sim(sim); world.show_box=false; dl={}; offered=false; settled=false
func to_home()->void: mode="home"; get_tree().paused=false; new_sim(); world.aim=false; ui.close(); ui.build_home()
func to_aim()->void:
	mode="aim"; aim_t=randf()*1.5; guard=.12; world.aim=true; ui.home.visible=false; ui.close(); ui.hud.visible=true; ui.hint_l.text="Tap when the arrow hits green!" if S.d.runs<3 else ("" if S.d.best.has(S.key(int(S.d.route),0)) else sim.rd.trick)
func again()->void: new_sim(); to_aim()
func pause()->void:
	if mode=="fly" and not get_tree().paused: get_tree().paused=true; ui.pause_panel()
func unpause()->void: get_tree().paused=false; ui.close(); guard=.1
func _notification(w:int)->void: if w==NOTIFICATION_APPLICATION_PAUSED or w==NOTIFICATION_WM_GO_BACK_REQUEST: pause()

func launch()->void:
	mode="fly"; world.aim=false; world.show_box=true; world.recoil=1.0; ui.hint_l.text=""; hint=""; sim.launch(clampf(1.0-absf(world.needle),0.0,1.0)); drain()
func _unhandled_input(e:InputEvent)->void:
	if e is InputEventScreenTouch:
		if not e.pressed:
			if e.index==glide_i: glide_i=-1
			return
		if guard>0.0: return
		if mode=="aim": launch(); return
		if mode!="fly": return
		var p:Vector2=e.position-ui.root.global_position; var s:=ui.hud.size
		if sim.m.rocket>0 and p.distance_to(ui.rocket_pos())<66: do_rocket()
		elif sim.max_fuel>0 and p.x<s.x*.4:
			glide_i=e.index
			if hint=="glide": end_hint(3)
		else: do_stomp()
	elif e is InputEventKey and not e.echo:
		if e.keycode==KEY_SHIFT: glide_key=e.pressed
		elif e.pressed and e.keycode==KEY_SPACE:
			if mode=="aim": launch()
			elif mode=="fly": do_stomp()
		elif e.pressed and e.keycode==KEY_R and mode=="fly": do_rocket()
func do_stomp()->void:
	if hint=="stomp": end_hint(1)
	if sim.stomp(): ui.flash("stomp")
	drain()
func do_rocket()->void:
	if sim.rocket(): ui.flash("rocket")
	drain()
func end_hint(n:int)->void: hint=""; ui.hint_l.text=""; S.d.tut=maxi(int(S.d.tut),n)

func _process(d:float)->void:
	var real:=minf(d,.05); guard=maxf(0.0,guard-real)
	if mode=="aim": aim_t+=real; world.needle=sin(aim_t*3.1)
	freeze=maxf(0.0,freeze-real); slow_t=maxf(0.0,slow_t-real); var ts:=.04 if freeze>0.0 else (slow if slow_t>0.0 else 1.0)
	if hint!="": ts=.03
	var dt:=real*ts
	if mode=="fly" and sim.state=="fly":
		if auto: auto.call(self)
		var n:=ceili(dt/.0125); for i in n: sim.step(dt/n,glide_i>=0 or glide_key); 
		drain(); tutorial()
	if mode=="fly" and sim.state in["done","deliver"]: outro(real)
	world.tick(dt,real)
func tutorial()->void:
	if hint!="" or sim.state!="fly": return
	if int(S.d.tut)<1 and sim.vy<2.0 and sim.y>4.0 and sim.stomps>0:
		var land:=sim.x+sim.vx*(sim.y-2.0)/46.0
		for e in sim.ents: if not e.dead and not e.air and not e.k in Sim.HAZ and absf(e.x-land)<1.1: hint="stomp"; ui.hint_l.text="TAP to stomp on it!"; return
	elif int(S.d.tut)<3 and sim.max_fuel>0.0 and sim.vy<-4.0 and sim.y<7.0 and sim.y>2.5: hint="glide"; ui.hint_l.text="HOLD the left side to glide!"

func drain()->void:
	for e in sim.events: on(e[0],e[1],e[2],e[3])
	sim.events.clear()
func on(n:String,a:float,b:float,c:float)->void:
	var w:=world; var pos:=Vector2(sim.x,sim.y)
	match n:
		"launch":
			Snd.play("launch"); Snd.buzz(40); w.shake=1.0; w.spin=7.0; w.burst(sim.x,sim.y,Color("#ffb43d"),18,1.7); for i in 14: w.puff("puff",sim.x,sim.y,randf_range(4,22),randf_range(0,16),randf_range(1.5,3.2),randf_range(.4,.9),Color(1,1,1,.8),false,0,0,2.0)
			if sim.revived and sim.t>1.0: pass
			elif a>.86: w.say("PERFECT LAUNCH!",sim.x+5,sim.y+3,60,Color("#7dffa0"),1.1); Snd.play("star"); freeze=.07
			elif a>.6: w.say("Nice!",sim.x+4,sim.y+3,48)
		"bounce","perfect":
			var p:=n=="perfect"; Snd.play(n,1.0+minf(.5,sim.combo*.045)); Snd.buzz(24 if p else 12); w.squash(9.0 if p else 6.0); w.spin=randf_range(5,9); w.burst(a,b,Color("#ffd94a") if p else Color("#bfe8ff"),16 if p else 7,1.35 if p else .8); w.dust(a,5); ui.flash("combo")
			if p: freeze=.065; w.shake=maxf(w.shake,.62); w.say("PERFECT!" if sim.combo<5 else ["AMAZING!","SPECIAL DELIVERY!","UNSTOPPABLE!"][sim.combo%3],a,b+4.2,54,Color("#ffe14d"))
			w.say("+%d"%maxi(1,int(c)),a+2,b+1.8,32,Color.WHITE,.7)
		"ground": Snd.play("ground",randf_range(.9,1.1)); w.dust(a,int(7*b+3 if b else 7),clampf(c,.5,1.3)); w.squash(7.0*c); w.shake=maxf(w.shake,.22*c); w.spin=randf_range(3,8)*(1.0 if randf()<.8 else -1.0); if sim.fever_t<=0.0: w.face="ouch"; w.face_t=.28
		"hurt":
			if c>=10.0: w.face="ouch"; w.face_t=.7
			w.debris(a,b,3 if c<10 else 10,[Color("#d99a55"),Color("#f7e2b5"),Color("#b9783e")],.7)
		"ouch": Snd.play("ouch"); Snd.buzz(45); w.shake=maxf(w.shake,.7); w.spin=-9; w.burst(a,b,Color("#ff5a45"),10); w.say("OUCH!",a,b+3,46,Color("#ff8a75"))
		"stomp": Snd.play("stomp"); w.puff("ring",a,b,0,0,2.4,.25,Color(1,1,1,.8),true,0,0,2.2)
		"empty": Snd.play("deny"); ui.flash("stomp")
		"coin": Snd.play("coin",1.0+fposmod(sim.stat.coins*.03,.35),-3); w.puff("spark",a,b,0,3,1.7,.28,Color("#ffd94a"),true)
		"stamp": Snd.play("star"); w.burst(a,b,Color("#ff7fb0"),20,1.4); w.say("STAMP!",a,b+2.5,56,Color("#ff9ac4"),1.1); S.add_stamp(sim.route)
		"heal": Snd.play("buy"); w.burst(a,b,Color("#49e38a"),12); w.say("Patched up!",a,b+2,38,Color("#a8ffc8"))
		"pickup","rocket": Snd.play("rocket"); Snd.buzz(30); w.shake=maxf(w.shake,.6); w.burst(a,b,Color("#ff8a2e"),16,1.5); w.squash(-9.0); w.spin=5; w.say("WHOOSH!",a,b+2.5,46,Color("#ffb46a"))
		"fever": Snd.play("fever"); Snd.buzz(60); w.shake=.8; freeze=.12; w.burst(a,b,Color("#ffb02e"),30,2.4); w.say("PRIORITY MODE!",a+4,b+4,66,Color("#ffd94a"),1.3)
		"smash": Snd.play("pop"); w.debris(a,b,10,[Color("#8a6a55"),Color.WHITE,Color("#ffb43d")]); w.say("SMASH!",a,b+3,40,Color("#ffb46a"))
		"gate_break": Snd.play("gate_break"); Snd.buzz(80); w.shake=1.15; freeze=.11; w.debris(a,3,40,World.GATE_BITS[sim.rd.gate],1.7); w.debris(a,6,16,World.GATE_BITS[sim.rd.gate],1.4); w.burst(a,b,Color.WHITE,24,2.2); w.say({"":"CLEARED CUSTOMS!","_city":"TOLL PAID!","_desert":"YEEHAW!","_snow":"ICE BREAKER!","_moon":"AIRLOCK OPEN!"}[sim.rd.gate],a+4,8,60,Color("#7dffa0"),1.2)
		"gate_hit": Snd.play("gate_hit"); Snd.buzz(60); w.shake=1.0; w.debris(a-1,b,14,World.GATE_BITS[sim.rd.gate]); w.burst(a-1,b,Color("#ff5a45"),14,1.5); w.face="ouch"; w.face_t=3; w.spin=-6; w.say("%d%% LEFT"%int(ceil(c*100)),a-3,b+4,56,Color("#ffb0a5"),1.4)
		"kind_dog": Snd.play("bark",randf_range(.9,1.15))
		"kind_truck": Snd.play("honk")
		"kind_pool","kind_hydrant": Snd.play("splash"); for i in 14: w.puff("puff",a+randf_range(-1,1),b,randf_range(-9,9),randf_range(6,18),randf_range(.4,1.0),.7,Color(.45,.8,1.0,.9),false,28)
		"kind_thief": w.say("GOTCHA!",a,b+3.4,40,Color("#d9b8ff")); w.debris(a,1.5,8,[Color("#d99a55"),Color("#f7e2b5"),Color("#ffc22e")])
		"kind_taxi": Snd.play("honk",1.25); w.say("TAXI!",a,b+4.0,44,Color("#ffd94a"))
		"kind_hotdog": Snd.play("pop"); w.say("YUM!",a,b+4.2,42,Color("#ffd94a")); w.debris(a,b+2.4,10,[Color("#ffd21f"),Color("#e5392f"),Color("#e9a45a")],.7)
		"kind_manhole":
			Snd.play("rocket",1.4,-4.0); w.say("STEAMED!",a,b+3.0,44)
			for i in 12: w.puff("puff",a+randf_range(-.6,.6),.5,randf_range(-3,3),randf_range(10,24),randf_range(1.0,2.2),.8,Color(1,1,1,.8),false,0,0,1.8)
		"kind_awning": Snd.play("stomp",1.3)
		"kind_armadillo": w.say("ROLL OUT!",a,b+3.0,40,Color("#ffe0b0")); w.dust(a,10,1.3)
		"kind_ramp": Snd.play("rocket",1.2,-3.0); w.say("RAMP IT!",a,b+4.0,48,Color("#ffb46a")); w.dust(a,10,1.2)
		"kind_barrel": Snd.play("gate_hit",.8); Snd.buzz(60); w.shake=1.0; w.burst(a,b+1.0,Color("#ff8a2e"),26,2.3); w.debris(a,1.5,18,[Color("#e5392f"),Color("#4a3a30"),Color("#ffc22e")]); w.say("KABOOM!",a,b+4.6,60,Color("#ffb46a"),1.0)
		"kind_tumbleweed": w.debris(a,b+1.0,14,[Color("#c79a55"),Color("#a87a3c"),Color("#dcb670")],.5)
		"kind_seal": Snd.play("bark",1.5); w.say("ARF!",a,b+4.4,42,Color("#cfe6ff"))
		"kind_penguin": Snd.play("pop",1.0+minf(.6,sim.combo*.06)); w.puff("rect",a,1.0,randf_range(8,20),randf_range(12,22),.9,1.2,Color("#2a3150"),false,28,9); w.dust(a,4)
		"strike": Snd.play("delivered",1.3,-4.0); Snd.buzz(50); w.shake=.7; w.confetti(a,b,40); w.say("STRIKE! +%d"%int(c),a+3,b+4.0,68,Color("#ffe14d"),1.3)
		"kind_chair": Snd.play("star",.8,-6.0)
		"kind_goo": Snd.play("splash",.7); w.debris(a,b+.8,14,[Color("#ff5fd2"),Color("#ff9ae6")],.7); w.say("BOING!",a,b+3.0,48,Color("#ffb0ee"))
		"kind_rover": Snd.play("honk",.8)
		"kind_alien": w.say("BLORP!",a,b+4.0,38,Color("#b8ff9a"))
		"kind_owl","kind_vulture":
			for i in 7: w.puff("puff",a,b,randf_range(-6,6),randf_range(-2,6),.8,.8,Color("#f4f8ff") if n=="kind_owl" else Color("#5a4a58"),false,5)
		"kind_satellite": Snd.play("gate_hit",1.8,-8.0); w.debris(a,b,12,[Color("#ffb81f"),Color("#2f5fd6"),Color("#e8ecf8")],.8)
		"kind_snowball": w.debris(a,1.2,18,[Color.WHITE,Color("#d3e4f5")],1.0); w.dust(a,12,1.4)
		"kind_meteor","crater": Snd.play("gate_hit",.9,-2.0); w.shake=maxf(w.shake,.5); w.burst(a,b+.5,Color("#ff8a2e"),12,1.4); w.debris(a,b+.5,12,[Color("#5a4a66"),Color("#ff8a2a")])
		"meteor": Snd.play("rocket",.7,-6.0); w.say("INCOMING!",a-4,14,44,Color("#ff9a7a"),.7)
		"ride": Snd.play("star"); w.squash(-6.0); w.spin=0; w.say("HITCHED A RIDE! +%d"%int(c),a,b+2.5,46,Color("#9fe8ff"),1.2)
		"drop": Snd.play("stomp",1.2,-3.0); w.spin=6
		"portal":
			Snd.play("fever",1.4,-4.0); Snd.buzz(40); w.burst(a,b,Color("#7ac8ff"),18,1.8); w.burst(c,b,Color("#c58bff"),22,2.2); w.trail.clear(); w.cam=c-6.0; w.cam_last=w.cam; freeze=.05; w.say("WARP! +%d m"%int(c-a),c,b+3.5,58,Color("#c9b8ff"),1.2)
		"lift_twister": Snd.play("rocket",.8,-3.0); w.spin=18; w.say("TWISTER!",a,b+4.0,52,Color("#ffd9a0"),1.0)
		"lift_ufo": Snd.play("fever",1.7,-7.0); w.spin=4; w.say("BEAM ME UP!",a,b+4.0,50,Color("#b8ff9a"),1.0)
		"slide":
			for i in 3: w.puff("spark",a,.2,randf_range(-8,-2),randf_range(1,5),.9,.3,Color("#d4f5ff"),true)
		"kind_balloon": Snd.play("pop"); w.confetti(a,b,12)
		"kind_pigeon": for i in 7: w.puff("puff",a,b,randf_range(-6,6),randf_range(-2,6),.7,.8,Color("#c4cee8"),false,5)
		"kind_snowman": w.dust(a,14,1.5)

func outro(real:float)->void:
	if after<=0.0 and dl.is_empty():
		dl={"t":0.0,"from":Vector2(sim.x,sim.y),"sent":false}; after=1.15; glide_i=-1
		if sim.result=="delivered": slow=.35; slow_t=.5
		elif sim.result=="broken": 
			after=1.5; world.show_box=false; Snd.play("gate_hit"); world.shake=1.0; freeze=.1; world.debris(sim.x,sim.y,34,[Color("#d99a55"),Color("#f7e2b5"),Color("#b9783e")],1.4); world.confetti(sim.x,sim.y,16); world.burst(sim.x,sim.y,Color.WHITE,14,1.6)
			world.puff("puff",sim.x,sim.y,0,2,5,1.0,Color(1,1,1,.8),false,0,0,1.8)
		else: Snd.play("fail"); world.face="ouch"; world.face_t=5
	dl.t+=real
	if sim.result=="delivered":
		var f:=clampf(dl.t/.95,0,1); var to:=Vector2(sim.goal-.8,1.65); var p:Vector2=(dl.from as Vector2).lerp(to,f); p.y+=sin(f*PI)*3.2; world.bx=p.x; world.by=p.y; world.face="whee"; world.face_t=1; world.ang=lerpf(world.ang,round(world.ang/TAU)*TAU,.12+f*.2); world.bscale=lerpf(1.0,.85,f)
		if f>=1.0 and not dl.sent:
			dl.sent=true; after=1.7; world.squash(9); world.shake=.5; Snd.play("delivered"); Snd.buzz(70); world.confetti(sim.goal-1,3,90); world.burst(sim.goal-.8,2,Color("#ffd94a"),26,2.2); world.say("DELIVERED!",sim.goal-2,8.5,92,Color("#7dffa0"),1.9); sim.x=sim.goal
	elif sim.result in["stopped","customs"]:
		if sim.result=="customs": var f:=minf(1.0,dl.t/.6); world.bx=dl.from.x-4.5*f; world.by=maxf(1.0,lerpf(dl.from.y,1.0,f*f)+sin(f*PI)*1.6)
		world.ang=lerp_angle(world.ang,0.0,1.0-exp(-real*8.0))
	after-=real
	if after<=0.0 and mode=="fly":
		var left:=int(sim.goal-sim.x)
		if sim.result in["stopped","broken"] and not offered and not sim.revived and sim.x>sim.goal*.6 and S.d.runs>=2 and Money.can_reward():
			offered=true; mode="ask"; ui.revive_panel(left,func(): Money.reward(revive_paid),settle)
		else: settle()
func revive_paid(ok:bool)->void:
	if ok: relaunch()
	else: settle()
func relaunch()->void: ui.close(); mode="fly"; dl={}; after=0; world.show_box=true; world.face_t=0; sim.revive(); ui.hud.visible=true; drain()
func settle()->void:
	if settled: return
	settled=true; mode="results"; ui.close(); var r:=sim.route; var t:=sim.tier; var won:=sim.result=="delivered"; var pay:=sim.payout(); var k:=S.key(r,t)
	S.d.runs=int(S.d.runs)+1; var gl:=[]; var gh:=1.0
	for g in sim.gate_list: 
		gl.append(maxf(0.0,g.hp))
		if not g.open and gh==1.0: gh=g.hp/g.max
	S.d.fails[k]=0 if won else int(S.d.fails.get(k,0))+1; S.d.gates[k]=gl; var best:bool=not won and sim.x>float(S.d.best.get(k,0))+1; S.d.best[k]=maxf(sim.x,float(S.d.best.get(k,0)))
	var st:=0; var unlock:=""
	if won:
		st=1+int(sim.hp>=sim.max_hp*.4)+int(sim.hp>=sim.max_hp*.75); var fresh:=S.stars(r,t)==0; S.d.done[k]=maxi(st,S.stars(r,t))
		if fresh:
			if t<2: unlock="%s %s"%[D.TIERS[t+1],D.ROUTES[r].name]; S.d.tier=t+1
			elif r<4: unlock=D.ROUTES[r+1].name; S.d.route=r+1; S.d.tier=0
	S.add_coins(pay.total); var run:=sim.stat.duplicate(); run.dist=int(sim.x); run.combo=sim.best_combo; run.deliver=int(won); S.goal_progress(run); S.store()
	ui.results({"result":sim.result,"dist":int(minf(sim.x,sim.goal)),"left":int(sim.goal-sim.x),"hp":sim.hp/sim.max_hp,"stars":st,"unlock":unlock,"pay":pay,"best":best,"gate":gh})
