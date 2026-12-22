extends Node
## Ads and the Priority Club subscription. The game only ever talks to this file.
## On a phone with the plugins installed it loads money_native.gd. In debug builds without them it shows
## a clearly marked test ad, so every flow can be played. Release builds without plugins show no ad buttons.
signal club_changed
signal test_ad(kind:String,done:Callable)
signal test_buy(plan:String,done:Callable)
signal message(text:String)
var native:Node=null
var session:=0.0; var last_inter:=-9999.0; var last_reward:=-9999.0; var showing:=false
var prices:={"monthly":D.CLUB.monthly.price,"yearly":D.CLUB.yearly.price}

func _ready()->void:
	process_mode=PROCESS_MODE_ALWAYS
	if OS.has_feature("mobile") and (ResourceLoader.exists("res://addons/admob/gdscript/src/api/MobileAds.gd") or ResourceLoader.exists("res://addons/godot-iap/godot_iap.gd")):
		native=load("res://scripts/money_native.gd").new(); native.money=self; add_child(native)
	elif not testing() and S.d.club: S.d.club=false
func _process(dt:float)->void: session+=minf(dt,.25)
func club()->bool: return S.d.club
func set_club(on:bool)->void:
	if S.d.club==on: return
	S.d.club=on
	if not on and S.d.box=="gold": S.d.box="card"
	S.store(); S.changed.emit(); club_changed.emit()
func testing()->bool: return native==null and (OS.is_debug_build() or OS.has_feature("web"))
func can_reward()->bool: return club() or (native.reward_ready() if native else testing())
## done.call(true) only when the player really earned it. Club members skip the video.
func reward(done:Callable)->void:
	if club(): done.call(true); return
	if showing or not can_reward(): done.call(false); return
	showing=true; Snd.hold(true)
	var fin:=func(ok:bool): showing=false; Snd.hold(false); last_reward=session; done.call(ok)
	if native: native.show_reward(fin)
	else: test_ad.emit("reward",fin)
## Full-screen ads: never for members, never early, never close together, never right after a rewarded one.
func interstitial_due()->bool:
	if club() or showing or S.d.runs<D.ADS.first_run or session<D.ADS.session_secs: return false
	if session-last_inter<D.ADS.gap_secs or session-last_reward<D.ADS.after_rewarded_secs: return false
	return native.inter_ready() if native else testing()
func between_runs(done:Callable)->void:
	if not interstitial_due(): done.call(); return
	showing=true; last_inter=session; Snd.hold(true)
	var fin:=func(_ok:bool): showing=false; Snd.hold(false); done.call()
	if native: native.show_inter(fin)
	else: test_ad.emit("inter",fin)
func can_subscribe()->bool: return native.store_ready() if native else testing()
func subscribe(plan:String)->void:
	if native: native.buy(D.CLUB[plan].id)
	elif testing(): test_buy.emit(plan,bought)
	else: message.emit("The store isn't available right now.")
func bought(ok:bool)->void:
	if ok: set_club(true)
func restore()->void:
	if native: native.restore()
	else: message.emit("Nothing to restore in a test build.")
func manage()->void: OS.shell_open("https://apps.apple.com/account/subscriptions" if OS.get_name()=="iOS" else "https://play.google.com/store/account/subscriptions")
func privacy_choices()->void:
	if native: native.privacy_form()
	else: message.emit("The ad consent form appears here on a phone.")
