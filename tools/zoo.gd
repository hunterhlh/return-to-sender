extends SceneTree
## xvfb-run godot --path . -s tools/zoo.gd     photographs every world's special things up close.
var g; var out:="/tmp/shots/"
func _init()->void: call_deferred("go")
func snap(n:String)->void: await process_frame; await RenderingServer.frame_post_draw; root.get_texture().get_image().save_jpg(out+n+".jpg",.88)
func go()->void:
	DirAccess.make_dir_recursive_absolute(out); var S=root.get_node("S"); S.d=S.blank(); S.fill_goals(); S.d.runs=9; S.d.tut=9; S.d.up={"cannon":8,"bounce":8,"wrap":15,"stomp":2}
	g=load("res://main.tscn").instantiate(); root.add_child(g); await create_timer(.4).timeout
	var show_:={0:[["hydrant","mower","truck","thief"]],1:[["taxi","manhole","thief","hotdog"],["awning","barricade"],["heli"]],2:[["armadillo","ramp","snake"],["twister","barrel"],["tumbleweed","thief","vulture"]],3:[["penguins"],["ice"],["chair","snowball"],["thief","owl","snowman"]],4:[["goo","rover","thief"],["ufo","alien"],["portal","meteor"],["satellite","crystal"]]}
	for r in show_:
		for k in show_[r].size():
			S.d.route=r; S.d.tier=0; g.new_sim(); g.to_aim(); if k==0: await create_timer(.4).timeout; await snap("zoo_%d_aim"%r)
			g.launch(); var s=g.sim; s.x=140; s.y=5; s.vx=20; s.vy=9; s.ents.clear(); s.ices.clear(); s.gx=s.x+60; s.ax=s.x+60; g.world.cam=140; g.world.trail.clear(); var px:float=s.x+15
			for n in show_[r][k]:
				if n in["heli","vulture","owl","satellite","portal"]: s.add(n,s.x+11 if n in["heli","portal"] else px,8.5 if n!="heli" else 9.0)
				elif n=="meteor": s.add(n,s.x+26,24.0,{"wait":true})
				else: px+=s.place(n,px)
				px+=8.5
			await create_timer(.55).timeout; await snap("zoo_%d_%d_a"%[r,k]); await create_timer(.45).timeout; await snap("zoo_%d_%d_b"%[r,k])
		var q=g.sim.gate_list[0]; g.sim.ents.clear(); g.sim.state="fly"; g.sim.x=q.x-9; g.sim.y=6; g.sim.vy=8; g.sim.vx=12; g.sim.carry=0; g.sim.gx=q.x+14; g.sim.ax=q.x+20; g.world.cam=g.sim.x; g.world.trail.clear(); await create_timer(.25).timeout; await snap("zoo_%d_gate"%r)
	quit()
