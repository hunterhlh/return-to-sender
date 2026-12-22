extends Node
## Everything the player owns. Saved to user://save.json with a backup copy.
signal changed
const PATH := "user://save.json"
var d := {}
var fresh_goals: Array = [] # finished goals waiting to be shown on the results screen

func blank()->Dictionary:
	return {"v":1,"coins":0,"up":{},"box":"card","owned":["card"],"route":0,"tier":0,"done":{},"gates":{},"fails":{},"best":{},"stamps":[[],[],[],[],[]],"spare":0,
	"goals":[],"goal_lvl":{},"goals_done":0,"runs":0,"last_seen":0,"daily_i":0,"daily_day":"","gift_day":"","gifts":0,"club":false,"club_day":"","sfx":true,"music":true,"buzz":true,"tut":0,"ad_runs":0}
func _ready()->void:
	d=blank()
	for p in [PATH,PATH+".bak"]:
		if FileAccess.file_exists(p):
			var j=JSON.parse_string(FileAccess.get_file_as_string(p))
			if j is Dictionary and j.has("coins"):
				for k in j: d[k]=j[k]
				break
	fill_goals()
func _notification(w:int)->void:
	if w==NOTIFICATION_APPLICATION_PAUSED or w==NOTIFICATION_WM_CLOSE_REQUEST: store()
func store()->void:
	d.last_seen=int(Time.get_unix_time_from_system())
	var s:=JSON.stringify(d)
	var f:=FileAccess.open(PATH+".tmp",FileAccess.WRITE)
	if f==null: return
	f.store_string(s); f.close()
	if FileAccess.file_exists(PATH): DirAccess.copy_absolute(PATH,PATH+".bak")
	DirAccess.rename_absolute(PATH+".tmp",PATH)
func wipe()->void:
	var keep:bool=d.club; d=blank(); d.club=keep; fill_goals(); store(); changed.emit()
func today()->String: return Time.get_date_string_from_system()
func lvl(id:String)->int: return int(d.up.get(id,0))
func add_coins(n:float)->void: d.coins=int(d.coins)+int(round(n)); changed.emit()
func price(id:String)->int: return D.cost(id,lvl(id))
func maxed(id:String)->bool: return lvl(id)>=D.up(id).max
func can_buy(id:String)->bool: return not maxed(id) and d.coins>=price(id)
func buy(id:String)->bool:
	if not can_buy(id): return false
	d.coins=int(d.coins)-price(id); d.up[id]=lvl(id)+1; store(); changed.emit(); return true
func buy_box(id:String)->bool:
	var b:=D.box(id)
	if id in d.owned or b.cost<0 or d.coins<b.cost: return false
	d.coins=int(d.coins)-b.cost; d.owned.append(id); d.box=id; store(); changed.emit(); return true
func owns(id:String)->bool: return id in d.owned or (id=="gold" and d.club)
func pages()->int:
	var n:=0
	for p in d.stamps: if p.size()>=D.STAMPS_PER_ROUTE: n+=1
	return n
func mods()->Dictionary: return Sim.mods(d.up,d.box if owns(d.box) else "card",d.club,pages())
func mods_for(r:int,t:int)->Dictionary: var m:=mods(); m.launch*=D.tailwind(int(d.fails.get(key(r,t),0))); return m
func key(r:int,t:int)->String: return "%d_%d"%[r,t]
func stars(r:int,t:int)->int: return int(d.done.get(key(r,t),0))
func open(r:int,t:int)->bool:
	if r==0 and t==0: return true
	return stars(r,t-1)>0 if t>0 else stars(r-1,2)>0
func top_route()->int:
	var r:=0
	while r<4 and open(r+1,0): r+=1
	return r
func add_stamp(r:int)->Dictionary:
	for k in [r,0,1,2,3,4]:
		if k>top_route(): continue
		var left:=[]
		for i in D.STAMPS_PER_ROUTE: if not is_stamped(k,i): left.append(i)
		if left.size()>0:
			var i:int=left.pick_random(); d.stamps[k].append(i); changed.emit(); return {"route":k,"i":i}
	add_coins(400.0*D.ROUTES[r].pay); return {}
func is_stamped(r:int,i:int)->bool:
	for s in d.stamps[r]: if int(s)==i: return true
	return false
# goals: three at a time, forever
func goal_target(id:String)->int:
	for g in D.GOALS:
		if g.id==id:
			var l:=int(d.goal_lvl.get(id,0)); var n:int=g.base.size()
			return g.base[l] if l<n else int(g.base[n-1]*pow(1.25,l-n+1))
	return 1
func goal_text(id:String)->String:
	for g in D.GOALS: if g.id==id: return (g.text%goal_target(id)).replace("1 parcels","1 parcel").replace("1 times","1 time").replace("1 perfect launches","1 perfect launch") if goal_target(id)==1 else g.text%goal_target(id)
	return ""
func goal_pay(id:String)->int: return int(round((60.0+45.0*int(d.goal_lvl.get(id,0)))*D.ROUTES[top_route()].pay/5.0)*5)
func fill_goals()->void:
	var first:=["spots","dist","pirates"]
	while d.goals.size()<3:
		var used:=[]; for g in d.goals: used.append(g.id)
		var pool:=[]; for g in D.GOALS: if not g.id in used: pool.append(g.id)
		pool.sort_custom(func(a,b): return d.goal_lvl.get(a,0)<d.goal_lvl.get(b,0))
		var id:String=pool[randi()%mini(3,pool.size())]
		if d.goals_done==0:
			for f in first: if not f in used: id=f; break
		d.goals.append({"id":id,"p":0})
func goal_progress(run:Dictionary)->void:
	var kept:=[]
	for g in d.goals:
		var v:=int(run.get(g.id,0))
		g.p=maxi(int(g.p),v) if g.id in["dist","combo"] else int(g.p)+v
		if g.p>=goal_target(g.id):
			var pay:=goal_pay(g.id); d.goals_done=int(d.goals_done)+1
			var st:=int(d.goals_done)%3==0
			fresh_goals.append({"text":goal_text(g.id),"pay":pay,"stamp":st}); add_coins(pay)
			if st: add_stamp(top_route())
			d.goal_lvl[g.id]=int(d.goal_lvl.get(g.id,0))+1
		else: kept.append(g)
	d.goals=kept; fill_goals()
# coming back
func night_shift()->int:
	var l:=lvl("depot"); if l==0 or int(d.last_seen)==0: return 0
	var h:=clampf((Time.get_unix_time_from_system()-float(d.last_seen))/3600.0,0.0,8.0)
	return int(h*(18.0+l*14.0)*D.ROUTES[top_route()].pay)
func daily_ready()->bool: return d.daily_day!=today()
func claim_daily()->Dictionary:
	var i:=int(d.daily_i)%7; d.daily_i=i+1; d.daily_day=today(); var v:int=D.DAILY[i]; var out:={}
	if v==0: out={"stamp":add_stamp(top_route())}
	else: var c:=int(v*D.ROUTES[top_route()].pay); add_coins(c); out={"coins":c}
	store(); return out
func gifts_left()->int:
	if d.gift_day!=today(): d.gift_day=today(); d.gifts=0
	return D.ADS.free_gifts_per_day-int(d.gifts)
func gift_value()->int: return int(120*D.ROUTES[top_route()].pay)
