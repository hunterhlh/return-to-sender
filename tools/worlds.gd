extends SceneTree
## Checks the special things in each world do what they should.
var bad:=0; var D; var SIM
func _init()->void: call_deferred("go")
func ok(n:String,v:bool)->void:
	print("PASS " if v else "FAIL ",n)
	if not v: bad+=1
func mk(r:int)->RefCounted:
	var s=SIM.new(); s.setup(r,0,SIM.mods({"wrap":15,"cannon":5},"card"),[],5); s.launch(.5); s.x=100; s.y=6; s.vx=20; s.vy=-1; s.ents.clear(); s.ices.clear(); s.gx=400; s.ax=400; s.events.clear(); s.combo=0; return s
func run(s,secs:float)->Array:
	var seen:=[]
	for i in int(secs*80):
		s.step(.0125)
		for e in s.events: seen.append(e[0])
		s.events.clear()
	return seen
func drop_on(s,k:String)->void: s.vx=10.0; s.add(k,s.x+4.0,0.0); s.vy=-18.0; s.y=8.0; s.x=s.ents[-1].x-3.2
func go()->void:
	D=root.get_node("D"); SIM=load("res://scripts/sim.gd"); var s
	for r in 5: # everything a route can spawn has art, a size and a kick
		var rd=D.ROUTES[r]; var ks:=[rd.thief,"gate"+rd.gate,"gatebroken"+rd.gate]; ks.append_array(rd.haz); ks.append_array(rd.air)
		for g in rd.segs: ks.append_array(g)
		for k in ks: if not k in["penguins","ice","twister"] and (not ArtMeta.M.has(k) or not ResourceLoader.exists("res://art/%s.png"%k)): ok("art for "+k,false)
		for k in D.STAMP_ART[r]: if not ArtMeta.M.has(k): ok("stamp art "+k,false)
	s=mk(1); s.add("heli",106,9.0); s.y=6.5; s.vy=2; var e:=run(s,1.0); ok("helicopter carries you",e.has("ride") and s.carry>0.0 and s.y>4.0); s.stomp(); ok("stomp lets go of it",s.carry==0.0 and s.stomping)
	s=mk(1); drop_on(s,"manhole"); s.ents[-1].ph=PI*.5-s.t*2.6; e=run(s,.5); ok("steam launches you",e.has("kind_manhole") and s.y>6.0)
	s=mk(1); drop_on(s,"manhole"); s.ents[-1].ph=PI*1.5-s.t*2.6-1.0; e=run(s,.4); ok("a quiet vent does nothing",not e.has("kind_manhole"))
	s=mk(1); s.add("awning",103,5.0); s.y=2.5; s.vy=16; e=run(s,.15); ok("awnings let you up through them",not e.has("kind_awning")); s.vy=-6; s.y=7.4; s.x=102.5; s.vx=4; e=run(s,.5); ok("and catch you coming down",e.has("kind_awning"))
	s=mk(2); drop_on(s,"ramp"); s.vx=40; s.x=s.ents[-1].x-9; e=run(s,.45); ok("fast into a ramp goes high",e.has("kind_ramp") and s.vy>5.0)
	s=mk(2); drop_on(s,"barrel"); s.add("cactus",s.ents[0].x+8,0.0); e=run(s,.5); ok("barrels clear the spikes",e.has("kind_barrel") and e.has("smash"))
	s=mk(2); s.add("twister",104,0.0); s.y=3; s.vy=-3; e=run(s,.45); ok("twisters lift",e.has("lift_twister") and s.y>6.0)
	s=mk(3); s.place("penguins",104.0); s.y=2.0; s.vy=-2; s.vx=20; e=run(s,1.0); ok("penguins: strike",e.has("strike") and e.count("kind_penguin")==5)
	s=mk(3); s.ices.append([95.0,140.0]); s.y=1.5; s.vy=-4; var hp:float=s.hp; var v0:float=s.vx; e=run(s,1.0); ok("ice keeps speed and does no damage",e.has("slide") and s.hp==hp and s.vx>v0*.93)
	s=mk(4); drop_on(s,"goo"); s.vy=-30; e=run(s,.45); ok("goo throws you back up",e.has("kind_goo") and s.y>6.0)
	s=mk(4); s.add("portal",104,6.0); s.vy=0; e=run(s,.4); ok("portal warps ahead",e.has("portal") and s.x>135.0)
	s=mk(4); var g0:float=s.gate_list[0].x; s.x=g0-20; s.add("portal",s.x+4,6.0); s.vy=0; e=run(s,.25); ok("but never past a closed gate",e.has("portal") and s.x<g0 and not s.gate_list[0].open)
	s=mk(4); s.add("ufo",104,12.0); s.y=4; s.vy=-3; e=run(s,.5); ok("tractor beam lifts",e.has("lift_ufo") and s.y>7.0)
	s=mk(4); s.add("meteor",150,24.0,{"wait":true}); s.y=20; s.vy=5; e=run(s,3.0); ok("meteors fall",e.has("meteor") and (e.has("crater") or e.has("kind_meteor")))
	print("failures: ",bad); quit()
