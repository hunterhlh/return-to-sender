extends Node
## Bridges money.gd to two free plugins (see docs/LAUNCH_GUIDE.md):
##   AdMob by Poing Studios 5.x   -> res://addons/admob
##   godot-iap by hyochan 1.2.x   -> res://addons/godot-iap
## Only loaded on a phone, and only when at least one plugin is installed. Classes are looked up at run time,
## so the project still opens and runs without them.
const AD := "res://addons/admob/gdscript/src/"
## Google's public TEST units. Swap in your own from the AdMob console before release.
const UNITS := {
	"Android":{"reward":"ca-app-pub-3940256099942544/5224354917","inter":"ca-app-pub-3940256099942544/1033173712"},
	"iOS":{"reward":"ca-app-pub-3940256099942544/1712485313","inter":"ca-app-pub-3940256099942544/4411468910"}}
var money:Node
var has_ads:=false; var rew=null; var inter=null; var keep:=[]
var iap:Node=null; var store_on:=false; var products:={}

func c(path:String): return load(AD+path+".gd")
func _ready()->void:
	process_mode=PROCESS_MODE_ALWAYS
	has_ads=ResourceLoader.exists(AD+"api/MobileAds.gd")
	if has_ads: ask_consent()
	if ResourceLoader.exists("res://addons/godot-iap/godot_iap.gd"): start_store.call_deferred()

# ---- ads ----
func ask_consent()->void:
	var info=c("ump/api/UserMessagingPlatform").consent_information
	info.update(c("ump/core/ConsentRequestParameters").new(),
		func():
			if info.get_is_consent_form_available() and info.get_consent_status()==2: show_form() # 2 = REQUIRED
			else: start_ads(),
		func(_e): start_ads())
func show_form()->void:
	c("ump/api/UserMessagingPlatform").load_consent_form(func(form): keep.append(form); form.show(func(_e): start_ads()),func(_e): start_ads())
func privacy_form()->void:
	if has_ads: c("ump/api/UserMessagingPlatform").show_privacy_options_form(func(_e): pass)
func start_ads()->void:
	var l=c("api/listeners/OnInitializationCompleteListener").new(); keep.append(l)
	l.on_initialization_complete=func(_s): load_reward(); load_inter()
	c("api/MobileAds").initialize(l)
func unit(k:String)->String: return UNITS["iOS" if OS.get_name()=="iOS" else "Android"][k]
func load_reward()->void:
	var cb=c("api/listeners/RewardedAdLoadCallback").new()
	cb.on_ad_loaded=func(ad): rew=ad
	cb.on_ad_failed_to_load=func(_e): retry(load_reward)
	c("api/RewardedAdLoader").new().load(unit("reward"),c("api/core/AdRequest").new(),cb)
func load_inter()->void:
	var cb=c("api/listeners/InterstitialAdLoadCallback").new()
	cb.on_ad_loaded=func(ad): inter=ad
	cb.on_ad_failed_to_load=func(_e): retry(load_inter)
	c("api/InterstitialAdLoader").new().load(unit("inter"),c("api/core/AdRequest").new(),cb)
func retry(f:Callable)->void: await get_tree().create_timer(30.0).timeout; f.call()
func reward_ready()->bool: return rew!=null
func inter_ready()->bool: return inter!=null
func show_reward(done:Callable)->void:
	var ad=rew; rew=null; var got:=[false]; var shut:=[false]
	var end:=func():
		if shut[0]: return
		shut[0]=true; await get_tree().create_timer(.25).timeout; ad.destroy(); load_reward(); done.call(got[0])
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content=end
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content=func(_e): end.call()
	var l=c("api/listeners/OnUserEarnedRewardListener").new(); l.on_user_earned_reward=func(_i): got[0]=true
	keep=[ad,l]; ad.show(l)
func show_inter(done:Callable)->void:
	var ad=inter; inter=null; var shut:=[false]
	var end:=func():
		if shut[0]: return
		shut[0]=true; ad.destroy(); load_inter(); done.call(true)
	ad.full_screen_content_callback.on_ad_dismissed_full_screen_content=end
	ad.full_screen_content_callback.on_ad_failed_to_show_full_screen_content=func(_e): end.call()
	keep=[ad]; ad.show()

# ---- subscription ----
func ids()->Array[String]: return [D.CLUB.monthly.id,D.CLUB.yearly.id]
func start_store()->void:
	iap=get_node_or_null("/root/GodotIapPlugin")
	if iap==null: return
	iap.purchase_updated.connect(_on_purchase); iap.products_fetched.connect(_on_products)
	iap.purchase_error.connect(func(e): 
		if not "cancel" in str(e.get("code","")).to_lower(): money.message.emit("The purchase didn't go through. You weren't charged by the game."))
	store_on=iap.init_connection()
	if not store_on: return
	await get_tree().create_timer(.6).timeout
	var T=load("res://addons/godot-iap/types.gd"); var r=T.ProductRequest.new(); r.skus=ids(); r.type=T.ProductQueryType.SUBS
	for p in iap.fetch_products(r): add_product(p.to_dict() if p is Object and p.has_method("to_dict") else p)
	check()
func _on_products(res:Dictionary)->void:
	for p in res.get("products",[]): if p is Dictionary: add_product(p)
func add_product(p:Dictionary)->void:
	products[p.get("id","")]=p
	for k in D.CLUB: if D.CLUB[k].id==p.get("id","") and p.get("displayPrice","")!="": money.prices[k]=str(p.displayPrice)+(" / month" if k=="monthly" else " / year")
	money.club_changed.emit()
func store_ready()->bool: return store_on
func check()->void: money.set_club(iap.has_active_subscriptions(ids()))
func buy(id:String)->void:
	if not store_on: money.message.emit("The store isn't available right now."); return
	var offers:=[]
	for o in products.get(id,{}).get("subscriptionOfferDetailsAndroid",[]) if products.get(id,{}).get("subscriptionOfferDetailsAndroid")!=null else []:
		if str(o.get("offerToken",""))!="": offers=[{"sku":id,"offerToken":o.offerToken}]; break
	iap._request_purchase_raw({"type":"subs","requestPurchase":{"google":{"skus":[id],"subscriptionOffers":offers},"apple":{"sku":id}}})
func _on_purchase(p:Dictionary)->void:
	if str(p.get("purchaseState","")).to_lower()!="purchased" or not p.get("productId","") in ids(): return
	iap.finish_transaction_dict(p,false); money.set_club(true); money.message.emit("Welcome to the Priority Club!")
func restore()->void:
	if not store_on: money.message.emit("The store isn't available right now."); return
	iap.restore_purchases(); await get_tree().create_timer(1.0).timeout; check()
	money.message.emit("Priority Club restored." if S.d.club else "No active subscription found.")
