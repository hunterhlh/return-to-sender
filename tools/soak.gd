extends SceneTree
## Plays the real game end to end with random taps, purchases and menus, looking for crashes and stuck screens.
func _init()->void: call_deferred("go")
func go()->void:
	var S=root.get_node("S"); var D=root.get_node("D"); S.d=S.blank(); S.fill_goals(); var g=load("res://main.tscn").instantiate(); root.add_child(g); await process_frame
	Engine.time_scale=1.0; var pilot=load("res://tools/pilot.gd").new(); var runs:=0; var ends:={}; var stuck:=0; var last:=""; var gifts:=0
	g.auto=func(q): 
		if randf()<.5: pilot.fly(q)
		q.glide_key=q.sim.vy<-6 and q.sim.y<5; if randf()<.004: q.do_rocket()
	root.get_node("Money").session=9999.0
	for f in 60000:
		var m:String=g.mode; stuck=stuck+1 if m==last and m!="fly" else 0; last=m
		if stuck>600: print("STUCK in ",m," modal ",g.ui.modal); break
		match m:
			"home":
				if randf()<.3: g.ui.call(["upgrades_panel","boxes_panel","routes_panel","stamps_panel","goals_panel","daily_panel","club_panel","settings_panel"].pick_random()); g.ui.close()
				if S.daily_ready(): S.claim_daily()
				g.to_aim()
			"aim": if randf()<.05: g.launch()
			"ask": g.settle() if randf()<.5 else g.relaunch()
			"results":
				if stuck==20:
					runs+=1; ends[g.sim.result]=ends.get(g.sim.result,0)+1
					for u in D.UPGRADES: while S.can_buy(u.id): S.buy(u.id)
					for b in D.BOXES: if S.buy_box(b.id): g.apply_box()
					if runs%7==0: S.add_coins(20000)
					if runs%5==0: g.to_home()
					else: g.again()
		g._process(.03); if f%4==0: await process_frame
	print("runs ",runs," ends ",ends," route ",S.d.route,"-",S.d.tier," stamps ",S.d.stamps," goals ",S.d.goals_done," nodes ",Performance.get_monitor(Performance.OBJECT_NODE_COUNT)," orphans ",Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	S.store(); var c:int=S.d.coins; S.d=S.blank(); S._ready(); print("save reload ok: ",int(S.d.coins)==c); quit()
