extends Node
## All tunable numbers live here: upgrades, boxes, routes, prices, goals.

const UPGRADES := [
	{"id":"cannon","name":"Cannon Power","desc":"Launch faster and farther","icon":"cannon_barrel","base":40,"grow":1.42,"max":20},
	{"id":"bounce","name":"Bouncy Soles","desc":"Keep more speed on every bounce","icon":"trampoline","base":50,"grow":1.5,"max":15},
	{"id":"wrap","name":"Bubble Wrap","desc":"Survive more bumps","icon":"tape","base":45,"grow":1.46,"max":15},
	{"id":"stomp","name":"Extra Stomps","desc":"+1 stomp every run","icon":"pirate","base":180,"grow":3.4,"max":5},
	{"id":"wings","name":"Pop-Up Wings","desc":"Hold to glide over trouble","icon":"drone","base":150,"grow":1.72,"max":10},
	{"id":"rocket","name":"Rocket Booster","desc":"A big mid-air shove, once per run","icon":"rocket","base":400,"grow":1.8,"max":10},
	{"id":"magnet","name":"Coin Magnet","desc":"Pull in coins from farther away","icon":"coin","base":80,"grow":1.7,"max":8},
	{"id":"tips","name":"Tip Jar","desc":"+10% coins from everything","icon":"balloon","base":90,"grow":1.5,"max":20},
	{"id":"priority","name":"Priority Handling","desc":"Priority Mode lasts longer","icon":"stamp","base":200,"grow":1.75,"max":8},
	{"id":"depot","name":"Night Shift","desc":"Earn coins while you're away","icon":"truck","base":120,"grow":1.7,"max":10},
]
const BOXES := [
	{"id":"card","name":"Boxley","perk":"Balanced and brave","cost":0},
	{"id":"gift","name":"Surprise","perk":"+25% coins","cost":1500},
	{"id":"pizza","name":"Hot Slice","perk":"+12% launch speed","cost":5000},
	{"id":"cooler","name":"Chilly","perk":"+40% condition, heals more","cost":14000},
	{"id":"crate","name":"Splinter","perk":"Stomps hit 25% harder","cost":40000},
	{"id":"safe","name":"Vaultina","perk":"+15% bounce speed, half damage","cost":120000},
	{"id":"gold","name":"His Majesty","perk":"+50% coins, starts half-charged","cost":-1},
]
## g gravity, pay coin multiplier, spots = ground bouncers, haz = hazard, dist = the three deliveries (metres)
const ROUTES := [
	{"id":"suburb","name":"Maple Street","g":30.0,"pay":1.0,"spots":["trampoline","dog","pool","hydrant","truck"],"haz":"hedgehog","dist":[350,600,950],"sky":["#37a4f2","#c9efff"],"haze":"#bfe8ff","dust":"#b9e29a"},
	{"id":"city","name":"Downtown","g":30.0,"pay":2.0,"spots":["truck","trampoline","hydrant","dog","truck"],"haz":"hedgehog","dist":[1150,1600,2050],"sky":["#5546c9","#ffb9ae"],"haze":"#e3a9c9","dust":"#d9d3ea"},
	{"id":"desert","name":"Cactus Highway","g":30.0,"pay":3.7,"spots":["truck","trampoline","pool","truck"],"haz":"cactus","dist":[2100,2600,3150],"sky":["#ff7f50","#ffe6a6"],"haze":"#ffd094","dust":"#f3c088"},
	{"id":"snow","name":"Frostbite Pass","g":30.0,"pay":7.0,"spots":["snowman","truck","trampoline","snowman"],"haz":"icespike","dist":[3000,3500,4100],"sky":["#3d86e8","#e4f5ff"],"haze":"#d8ecff","dust":"#ffffff"},
	{"id":"moon","name":"Moon Base","g":21.0,"pay":12.5,"spots":["alien","trampoline","alien","truck"],"haz":"crystal","dist":[4000,4700,5400],"sky":["#160d3d","#7a45b5"],"haze":"#8a62c9","dust":"#cfc6ee"},
]
const TIERS := ["Standard","Express","Fragile"]
const STAMPS_PER_ROUTE := 6
const STAMP_ART := [["dog","hydrant","pool","trampoline","hedgehog","dest_suburb"],["truck","pirate","pigeon","box_pizza_smile","coin","dest_city"],["cactus","balloon","rocket","box_crate_smile","tape","dest_desert"],["snowman","icespike","box_cooler_smile","box_gift_smile","drone","dest_snow"],["alien","crystal","earth","box_safe_smile","box_gold_whee","dest_moon"]]
const GOALS := [
	{"id":"dist","text":"Fly %d m in one run","base":[120,250,400,600,900,1200,1600,2100,2700,3400,4200]},
	{"id":"spots","text":"Hit %d bouncers","base":[8,15,30,50,80,120,180,250,350]},
	{"id":"pirates","text":"Stop %d porch pirates","base":[2,5,10,18,30,45,65,90,120]},
	{"id":"combo","text":"Reach a x%d combo","base":[3,4,5,6,8,10,12,15]},
	{"id":"perfect","text":"Land %d perfect stomps","base":[3,8,15,30,50,80,120,170]},
	{"id":"coins","text":"Grab %d coins mid-air","base":[20,60,150,300,500,800,1200,2000]},
	{"id":"priority","text":"Trigger Priority Mode %d times","base":[1,2,4,7,11,16,22,30]},
	{"id":"deliver","text":"Deliver %d parcels","base":[1,2,4,6,9,12,15,20,30]},
	{"id":"air","text":"Hit %d pigeons or drones","base":[3,8,15,25,40,60,90]},
	{"id":"bull","text":"Nail %d perfect launches","base":[1,3,6,10,16,24,35,50]},
]
const DAILY := [150,250,400,0,700,1000,0] # 0 = a stamp
const CLUB := {"monthly":{"id":"priority_club_monthly","price":"$4.99 / month"},"yearly":{"id":"priority_club_yearly","price":"$29.99 / year"}}
## Ad pacing. See docs/DESIGN.md for where these come from.
const ADS := {"first_run":8,"session_secs":180.0,"gap_secs":150.0,"after_rewarded_secs":120.0,"free_gifts_per_day":3}

func up(id:String)->Dictionary:
	for u in UPGRADES:
		if u.id==id: return u
	return {}
func cost(id:String,lvl:int)->int:
	var u:=up(id)
	var c:float=u.base*pow(u.grow,lvl)
	var step:=5.0 if c<500 else (50.0 if c<5000 else 500.0)
	return int(round(c/step)*step)
func box(id:String)->Dictionary:
	for b in BOXES:
		if b.id==id: return b
	return BOXES[0]
## A little tailwind after 6 misses in a row on the same delivery, so nobody hits a wall.
func tailwind(fails:int)->float: return 1.0+.018*clampi(fails-5,0,20)
func gates(route:int,tier:int)->Array:
	var d:float=ROUTES[route].dist[tier]
	return [d*.55] if route==0 and tier==0 else [d*.38,d*.72]
func gate_hp(route:int,tier:int)->float:
	return [24.0,44.0,60.0][tier] if route==0 else 62.0+route*17.0+tier*9.0
func money(n:float)->String:
	if n>=1e6: return "%.2fM"%(n/1e6)
	if n>=1e5: return "%dK"%int(n/1e3)
	if n>=1e4: return "%.1fK"%(n/1e3)
	return str(int(n))
