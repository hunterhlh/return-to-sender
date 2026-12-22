extends SceneTree
## Drives the game only through screen touches and real button presses, and checks each control does its job.
var g; var bad:=0
func _init()->void: call_deferred("go")
func ok(n:String,v:bool)->void:
	print("PASS " if v else "FAIL ",n)
	if not v: bad+=1
func touch(p:Vector2,down:=true,i:=0)->void: var e:=InputEventScreenTouch.new(); e.position=p; e.pressed=down; e.index=i; root.push_input(e,true)
func find(n:Node,t:String)->Button:
	if n is Button and n.text.begins_with(t) and not n.disabled: return n
	for c in n.get_children():
		var r:=find(c,t)
		if r: return r
	return null
func press(t:String)->bool: 
	var b:=find(g.ui.root,t)
	if b: b.pressed.emit()
	return b!=null
func frames(n:int)->void: for i in n: await process_frame
func go()->void:
	var S=root.get_node("S"); var M=root.get_node("Money"); S.d=S.blank(); S.fill_goals(); g=load("res://main.tscn").instantiate(); root.add_child(g); await frames(3)
	S.d.up={"wings":3,"rocket":3}; S.d.tut=0; g.new_sim(); await frames(2)
	ok("launch button starts aiming",press("LAUNCH") and g.mode=="aim"); g.guard=0; touch(Vector2(600,300)); ok("tap launches",g.mode=="fly" and g.sim.state=="fly")
	g.sim.y=12; g.sim.vy=0; g.sim.vx=5; g.hint="stomp"; var n:int=g.sim.stomps; touch(g.ui.stomp_pos()); ok("tap stomps and clears the hint",g.sim.stomping and g.sim.stomps==n-1 and g.hint=="")
	g.sim.stomping=false; touch(g.ui.rocket_pos()); ok("rocket button",g.sim.rockets==0)
	g.sim.y=14; g.sim.vy=-3; touch(Vector2(100,500),true,1); g.sim.step(.05,g.glide_i>=0); ok("holding left glides",g.sim.gliding); touch(Vector2(100,500),false,1); ok("letting go stops gliding",g.glide_i==-1)
	g.pause(); ok("pause",paused and press("Keep flying") and not paused)
	g.sim.x=g.sim.goal*.8; g.sim.stat.coins=30; g.sim.coins=100; S.d.runs=5; g.sim.finish("stopped"); for i in 60: g._process(.05)
	ok("near miss offers a relaunch",g.mode=="ask"); press("Relaunch"); await create_timer(2.6).timeout; ok("test ad then relaunch",g.mode=="fly" and g.sim.state=="fly" and g.sim.revived)
	g.sim.finish("stopped"); g.dl={}; g.after=0; for i in 60: g._process(.05)
	ok("second miss goes to results",g.mode=="results"); var c:int=S.d.coins; press("Double it"); await create_timer(2.6).timeout; ok("double pays out",S.d.coins>c)
	S.d.runs=20; M.session=9999; M.last_reward=9000; M.last_inter=-9999; ok("full-screen ad is due",M.interstitial_due()); press("AGAIN"); await create_timer(2.6).timeout; ok("ad closes into the next run",g.mode=="aim"); ok("no second ad right away",not M.interstitial_due())
	g.to_home(); g.ui.club_panel(); press("$4.99"); await frames(2); press("Pretend"); ok("test subscription joins the club",M.club()); M.last_inter=-9999; ok("members never see ads",not M.interstitial_due()); var hit:=[false]; M.reward(func(o): hit[0]=o); ok("members get rewards with no video",hit[0]); ok("members own the royal box",S.owns("gold"))
	g.ui.close(); g.ui.upgrades_panel(); S.d.coins=500; var l:int=S.lvl("cannon"); g.ui.try_buy("cannon",g.ui.upgrades_panel_quiet); ok("upgrade purchase",S.lvl("cannon")==l+1 and S.d.coins<500)
	S.d.up.depot=3; S.d.last_seen=Time.get_unix_time_from_system()-7200; ok("night shift pays",S.night_shift()>50); ok("daily once a day",S.daily_ready() and S.claim_daily().size()>0 and not S.daily_ready())
	print("failures: ",bad); quit()
