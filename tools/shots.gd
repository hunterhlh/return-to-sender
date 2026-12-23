extends SceneTree
## xvfb-run godot --path . -s tools/shots.gd -- outdir   plays the real game and saves pictures of every screen.
var g; var out:="/tmp/shots/"
func _init()->void: call_deferred("go")
func snap(n:String)->void: await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg(out+n+".jpg",.88); print("shot ",n)
func wait(s:float)->void: await create_timer(s).timeout
func go()->void:
	DirAccess.make_dir_recursive_absolute(out); var S=root.get_node("S"); S.d=S.blank(); S.fill_goals()
	g=load("res://main.tscn").instantiate(); root.add_child(g); await wait(.6); await snap("01_home")
	var B=load("res://tools/pilot.gd").new(); g.auto=B.fly
	g.to_aim(); await wait(.7); await snap("02_aim"); g.world.needle=0.0; g.launch(); 
	for i in 4: await wait(.55); await snap("03_fly%d"%i)
	S.d.coins=5400; S.d.up={"cannon":7,"bounce":6,"wrap":6,"stomp":2,"wings":4,"rocket":2,"magnet":3,"tips":4}; S.d.runs=9; S.d.tut=9; S.d.owned=["card","gift","pizza"]
	for r in 5: for t in 3: if r<4 or t<1: S.d.done["%d_%d"%[r,t]]=1+(r+t)%3
	S.d.stamps=[[0,1,2,3,4,5],[0,2,5],[1],[],[]]
	var i:=0
	for r in [1,2,3,4,0]:
		S.d.route=r; S.d.tier=0; g.new_sim(); g.to_aim(); await wait(.3); g.world.needle=0.02; g.launch(); await wait(1.4); await snap("04_%d_a"%r)
		if r==1: g.sim.x=D_goal(r)*.38-34; g.sim.ents.clear(); g.sim.gx=g.sim.x+10; g.sim.vx=60; g.sim.gate_list[0].hp=20; g.sim.y=6; g.sim.vy=6; await wait(.42); await snap("05_gate_a"); await wait(.22); await snap("05_gate_b")
		if r==2: g.sim.fever=.99; await wait(1.6); await snap("06_fever")
		if r in[0,3]: g.sim.x=g.sim.goal-40; for q in g.sim.gate_list: q.open=true
		if r in[0,3]:
			g.sim.y=8; g.sim.vx=30; g.sim.vy=3; await wait(2.7); await snap("07_deliver_%d"%r); await wait(2.2); await snap("08_results_win_%d"%r); 
		else:
			g.sim.finish(["stopped","customs","broken"][i%3]); await wait(.25); await snap("08b_end_%d"%r); await wait(2.4); if g.mode=="ask": g.settle(); await wait(1.0)
			await snap("08_results_%d"%r)
		g.ui.close(); i+=1
	g.to_home(); await wait(.7); await snap("09_home2"); S.d.owned.append("gold")
	for p in ["upgrades_panel","boxes_panel","routes_panel","stamps_panel","goals_panel","daily_panel","club_panel","settings_panel"]: g.ui.call(p); await wait(.4); await snap("10_"+p)
	g.ui.night_panel(420); await wait(.4); await snap("11_night"); g.ui.revive_panel(84,func():pass,func():pass); await wait(.4); await snap("12_revive"); quit()
func D_goal(r)->float: return root.get_node("D").ROUTES[r].dist[0]

