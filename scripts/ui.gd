class_name UI
extends CanvasLayer
## Every menu, the in-flight display, and the small reusable pieces they are built from.
const NAVY:=Color("#22305c"); const CORAL:=Color("#ff5a45"); const TEAL:=Color("#12a5a0"); const YEL:=Color("#ffc22e"); const CREAM:=Color("#fff6e6"); const GREEN:=Color("#37c26b"); const PURPLE:=Color("#7b4dff"); const GREY:=Color("#a9b0c6"); const SKYB:=Color("#2f8fe8")
const PRIVACY_URL:="https://example.com/privacy" # TODO before release: your own privacy policy page
const TERMS_URL:="https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"
var game; var root:Control; var home:Control; var hud:Control; var pop:Control; var top:Control; var toast_l:Label
var disp:Font=preload("res://fonts/Display.ttf"); var body:Font=preload("res://fonts/Body.ttf")
var coin_l:Label; var shown_coins:=0.0; var vig:TextureRect; var hint_l:Label; var hud_flash:={}; var badge_nodes:={}; var modal:=""
var cache:={}
func art(n:String)->Texture2D:
	if not cache.has(n): cache[n]=load("res://art/%s.png"%n)
	return cache[n]

# ---- pieces ----
func label(t:String,size:=26,c:=NAVY,f:Font=null,outline:=0,oc:=NAVY)->Label:
	var l:=Label.new(); l.text=t; var s:=LabelSettings.new(); s.font=f if f else disp; s.font_size=size; s.font_color=c
	if outline>0: s.outline_size=outline; s.outline_color=oc
	l.label_settings=s; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER; l.mouse_filter=Control.MOUSE_FILTER_IGNORE; return l
func box(c:Color,r:=22,pad:=14,edge:=0,ec:=NAVY,drop:=0)->StyleBoxFlat:
	var s:=StyleBoxFlat.new(); s.bg_color=c; s.set_corner_radius_all(r); s.corner_detail=10; s.set_content_margin_all(pad); s.anti_aliasing_size=1.2
	if edge>0: s.set_border_width_all(edge); s.border_color=ec
	if drop>0: s.shadow_color=Color(.05,.05,.2,.28); s.shadow_size=drop; s.shadow_offset=Vector2(0,drop*.5)
	return s
func card(c:Color=Color.WHITE,r:=22,pad:=14,edge:=0,ec:=NAVY)->PanelContainer:
	var p:=PanelContainer.new(); p.add_theme_stylebox_override("panel",box(c,r,pad,edge,ec)); p.mouse_filter=Control.MOUSE_FILTER_IGNORE; return p
func pic(t:Texture2D,w:float,h:float)->TextureRect:
	var r:=TextureRect.new(); r.texture=t; r.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED; r.custom_minimum_size=Vector2(w,h); r.mouse_filter=Control.MOUSE_FILTER_IGNORE; return r
func btn(t:String,c:Color,cb:Callable,mn:=Vector2(160,64),fs:=28,icon:Texture2D=null,tc:=Color.WHITE)->Button:
	var b:=Button.new(); b.custom_minimum_size=mn; b.focus_mode=Control.FOCUS_NONE; b.text=t; b.add_theme_font_override("font",disp); b.add_theme_font_size_override("font_size",fs)
	for k in ["font_color","font_pressed_color","font_hover_color","font_hover_pressed_color"]: b.add_theme_color_override(k,tc)
	b.add_theme_color_override("font_disabled_color",Color(1,1,1,.85)); if tc==Color.WHITE: b.add_theme_constant_override("outline_size",6); b.add_theme_color_override("font_outline_color",c.darkened(.38))
	for st in ["normal","hover","pressed","disabled"]:
		var cc:=GREY if st=="disabled" else c; var s:=box(cc,int(minf(mn.y*.32,26)),10); s.border_color=cc.darkened(.28); s.border_width_bottom=2 if st=="pressed" else 8; s.border_width_top=0
		if st=="pressed": s.expand_margin_top=-6
		s.shadow_color=Color(.05,.05,.2,.25); s.shadow_size=5; s.shadow_offset=Vector2(0,4); b.add_theme_stylebox_override(st,s)
	if icon: b.icon=icon; b.expand_icon=true; b.add_theme_constant_override("icon_max_width",int(mn.y*.75)); b.add_theme_constant_override("h_separation",8)
	b.pressed.connect(func(): Snd.play("click"); Snd.buzz(8); cb.call())
	b.button_down.connect(func(): b.pivot_offset=b.size*.5; b.create_tween().tween_property(b,"scale",Vector2.ONE*.95,.05))
	b.button_up.connect(func(): b.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(b,"scale",Vector2.ONE,.18)); return b
func row(gap:=14,al:=BoxContainer.ALIGNMENT_CENTER)->HBoxContainer: var h:=HBoxContainer.new(); h.add_theme_constant_override("separation",gap); h.alignment=al; h.mouse_filter=Control.MOUSE_FILTER_IGNORE; return h
func col(gap:=8,al:=BoxContainer.ALIGNMENT_CENTER)->VBoxContainer: var h:=VBoxContainer.new(); h.add_theme_constant_override("separation",gap); h.alignment=al; h.mouse_filter=Control.MOUSE_FILTER_IGNORE; return h
func kids(p:Node,a:Array)->Node:
	for c in a: if c: p.add_child(c)
	return p
func full()->Control: var c:=Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter=Control.MOUSE_FILTER_IGNORE; return c
func at(c:Control,preset:int,l:float,t:float,r:float,b:float)->Control:
	c.set_anchors_preset(preset); c.offset_left=l; c.offset_top=t; c.offset_right=r; c.offset_bottom=b; return c
func coins_tag(n:float,fs:=26,c:=NAVY)->HBoxContainer: return kids(row(6),[pic(art("coin"),fs*1.25,fs*1.25),label(D.money(n),fs,c)])
func meter(v:float,w:float,h:float,c:Color)->Control:
	var m:=Control.new(); m.custom_minimum_size=Vector2(w,h); m.mouse_filter=Control.MOUSE_FILTER_IGNORE; m.size_flags_vertical=Control.SIZE_SHRINK_CENTER; m.draw.connect(draw_meter.bind(m,v,w,h,c)); return m
func draw_meter(m:Control,v:float,w:float,h:float,c:Color)->void:
	m.draw_style_box(box(Color("#dfe3ef"),int(h/2),0),Rect2(0,0,w,h))
	if v>0.0: m.draw_style_box(box(c,int(h/2),0),Rect2(0,0,maxf(h,w*clampf(v,0,1)),h))

func _ready()->void:
	layer=10; process_mode=PROCESS_MODE_ALWAYS
	vig=TextureRect.new(); vig.texture=art("ui/vignette"); vig.set_anchors_preset(Control.PRESET_FULL_RECT); vig.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; vig.mouse_filter=Control.MOUSE_FILTER_IGNORE; vig.modulate=Color(1,1,1,0); add_child(vig)
	root=full(); add_child(root); safe()
	hud=full(); hud.draw.connect(draw_hud); root.add_child(hud); hud.visible=false
	var ps:=btn("",Color(NAVY,.75),func(): game.pause(),Vector2(64,60),26); ps.draw.connect(func(): ps.draw_rect(Rect2(21,16,8,24),Color.WHITE); ps.draw_rect(Rect2(35,16,8,24),Color.WHITE)); hud.add_child(at(ps,Control.PRESET_TOP_RIGHT,-76,12,-12,72))
	hint_l=label("",44,Color.WHITE,null,14); hud.add_child(at(hint_l,Control.PRESET_CENTER_TOP,-620,112,620,190))
	home=full(); root.add_child(home); pop=full(); root.add_child(pop); top=full(); root.add_child(top)
	toast_l=label("",30,Color.WHITE,null,12); top.add_child(at(toast_l,Control.PRESET_CENTER_TOP,-500,86,500,140)); toast_l.modulate.a=0
	S.changed.connect(refresh); Money.club_changed.connect(refresh); Money.message.connect(toast); Money.test_ad.connect(show_test_ad); Money.test_buy.connect(show_test_buy)
	shown_coins=S.d.coins; get_viewport().size_changed.connect(safe)
func safe()->void:
	if not OS.has_feature("mobile"): return
	var a:=DisplayServer.get_display_safe_area(); var s:=DisplayServer.screen_get_size(); if s.x<=0: return
	var k:=root.get_viewport_rect().size.x/s.x; root.offset_left=a.position.x*k; root.offset_right=-(s.x-a.end.x)*k; root.offset_bottom=-(s.y-a.end.y)*k*.6
func toast(t:String)->void: toast_l.text=t; toast_l.modulate.a=1; var w:=create_tween(); w.tween_interval(1.7); w.tween_property(toast_l,"modulate:a",0.0,.4)
func _process(dt:float)->void:
	shown_coins=lerpf(shown_coins,S.d.coins,1.0-exp(-dt*9.0)); if absf(shown_coins-S.d.coins)<1.0: shown_coins=S.d.coins
	if is_instance_valid(coin_l): coin_l.text=D.money(shown_coins)
	if hud.visible: hud.queue_redraw()
	for k in hud_flash: hud_flash[k]=maxf(0.0,hud_flash[k]-dt*3.0)
	var s:Sim=game.sim; var c:=Color(1,.6,.1,.75) if s and s.fever_t>0 else (Color(1,.1,.1,.35+.25*sin(Time.get_ticks_msec()*.008)) if s and s.state=="fly" and s.hp<s.max_hp*.3 else Color(1,1,1,0)); vig.modulate=vig.modulate.lerp(c,1.0-exp(-dt*8.0))
func flash(k:String)->void: hud_flash[k]=1.0

# ---- home ----
func coin_pill()->Control:
	var p:=card(NAVY,26,8); coin_l=label(D.money(S.d.coins),30,Color.WHITE); coin_l.custom_minimum_size.x=92; p.add_child(kids(row(8),[pic(art("coin"),40,40),coin_l])); return p
func tile(name_:String,tx:String,c:Color,cb:Callable,badge:="")->Control:
	var b:=btn("",c,cb,Vector2(104,96)); var p:=pic(art(tx),72,58); b.add_child(at(p,Control.PRESET_CENTER,-38,-40,38,20)); var l:=label(name_,21,Color.WHITE,null,8); b.add_child(at(l,Control.PRESET_BOTTOM_WIDE,-10,-36,10,-6))
	if badge!="":
		var g:=card(CORAL,16,2,3,Color.WHITE); g.add_child(label(badge,20,Color.WHITE)); g.custom_minimum_size=Vector2(34,34); b.add_child(at(g,Control.PRESET_TOP_RIGHT,-24,-10,10,24)); var t:=g.create_tween().set_loops(); g.pivot_offset=Vector2(17,17); t.tween_property(g,"scale",Vector2.ONE*1.14,.45); t.tween_property(g,"scale",Vector2.ONE,.45)
	return b
func affordable()->int:
	var n:=0; for u in D.UPGRADES: if S.can_buy(u.id): n+=1
	return n
func new_box()->bool:
	for b in D.BOXES: if b.cost>0 and not S.owns(b.id) and S.d.coins>=b.cost: return true
	return false
func clear(n:Node)->void: for c in n.get_children(): n.remove_child(c); c.queue_free()
func refresh()->void:
	if game and game.mode=="home" and home.visible: build_home()
func build_home()->void:
	clear(home); home.visible=true; hud.visible=false
	var lg:=pic(art("ui/logo"),440,190); home.add_child(at(lg,Control.PRESET_CENTER_TOP,-80,14,400,222)); 
	home.add_child(at(kids(row(12,BoxContainer.ALIGNMENT_END),[coin_pill(),gear()]),Control.PRESET_TOP_RIGHT,-420,12,-16,76))
	var n:=affordable(); var sd:=0; for p in S.d.stamps: sd+=p.size()
	var left:=col(14,BoxContainer.ALIGNMENT_BEGIN); kids(left,[tile("Goals","pirate",PURPLE,goals_panel),tile("Stamps","stamp",SKYB,stamps_panel),tile("Daily","box_gift_smile",GREEN,daily_panel,"!" if S.daily_ready() else "")])
	home.add_child(at(left,Control.PRESET_CENTER_LEFT,16,-190,120,170))
	var right:=col(14,BoxContainer.ALIGNMENT_BEGIN); kids(right,[tile("Upgrades","rocket",CORAL,upgrades_panel,str(n) if n>0 else ""),tile("Boxes","box_%s_smile"%S.d.box,TEAL,boxes_panel,"!" if new_box() else ""),tile("Club","box_gold_smile",Color("#e09a10"),club_panel)])
	home.add_child(at(right,Control.PRESET_CENTER_RIGHT,-120,-190,-16,170))
	var r:=int(S.d.route); var t:=int(S.d.tier); var mid:=col(10)
	var rt:=btn("%s  -  %s  %dm"%[D.ROUTES[r].name,D.TIERS[t],D.ROUTES[r].dist[t]],Color.WHITE,routes_panel,Vector2(430,56),25,null,NAVY)
	var go:=btn("LAUNCH",YEL,func(): game.to_aim(),Vector2(360,104),58); go.name="Launch"
	mid.add_child(rt); mid.add_child(go); rt.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; go.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	home.add_child(at(mid,Control.PRESET_CENTER_BOTTOM,-100,-200,420,-18))
	if Money.can_reward() and S.gifts_left()>0 and S.d.runs>=4:
		var g:=btn("+%s free"%D.money(S.gift_value()),GREEN,free_gift,Vector2(196,60),24,art("coin")); home.add_child(at(g,Control.PRESET_BOTTOM_LEFT,16,-82,212,-20)); if not Money.club(): ad_mark(g)
func ad_mark(b:Control)->void: var g:=card(NAVY,9,2); g.add_child(label(" AD ",15,Color.WHITE)); b.add_child(at(g,Control.PRESET_TOP_LEFT,-6,-9,34,15))
func free_gift()->void: Money.reward(func(ok): 
	if ok: S.d.gifts=int(S.d.gifts)+1; S.add_coins(S.gift_value()); S.store(); Snd.play("buy"); toast("+%s coins"%D.money(S.gift_value()))
	refresh())
func gear()->Button:
	var b:=btn("",NAVY,settings_panel,Vector2(60,58)); b.draw.connect(draw_gear.bind(b)); return b
func draw_gear(b:Button)->void:
	var c:=b.size*.5+Vector2(0,-4)
	for i in 8: b.draw_line(c,c+Vector2.from_angle(i*PI/4)*18,Color.WHITE,7)
	b.draw_circle(c,13,Color.WHITE); b.draw_circle(c,6,NAVY)

# ---- panels ----
func close()->void:
	modal=""; clear(pop); pop.mouse_filter=Control.MOUSE_FILTER_IGNORE; refresh()
func panel(title:String,w:float,h:float,closable:=true)->VBoxContainer:
	clear(pop); modal=title; var sh:=ColorRect.new(); sh.color=Color(.06,.05,.2,.62); sh.set_anchors_preset(Control.PRESET_FULL_RECT); sh.offset_left=-200; sh.offset_right=200; sh.offset_bottom=100; pop.add_child(sh)
	var p:=PanelContainer.new(); p.add_theme_stylebox_override("panel",box(CREAM,34,22,0,NAVY,18)); pop.add_child(at(p,Control.PRESET_CENTER,-w/2,-h/2+16,w/2,h/2+16)); p.pivot_offset=Vector2(w/2,h/2)
	var v:=col(12,BoxContainer.ALIGNMENT_BEGIN); p.add_child(v)
	var st:=TextureRect.new(); st.texture=art("ui/airmail"); st.expand_mode=TextureRect.EXPAND_IGNORE_SIZE; st.texture_repeat=CanvasItem.TEXTURE_REPEAT_ENABLED; st.stretch_mode=TextureRect.STRETCH_TILE; st.custom_minimum_size=Vector2(0,18); st.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if title!="":
		var hd:=PanelContainer.new(); hd.add_theme_stylebox_override("panel",box(NAVY,24,8,5,Color.WHITE,8)); var tl:=label(title,38,Color.WHITE); hd.add_child(tl); var tw:=maxf(280,disp.get_string_size(title,0,-1,38).x+80); pop.add_child(at(hd,Control.PRESET_CENTER,-tw/2,-h/2-22,tw/2,-h/2+44)); hd.mouse_filter=Control.MOUSE_FILTER_IGNORE; var sp:=Control.new(); sp.custom_minimum_size.y=16; v.add_child(sp)
	v.add_child(st)
	if closable: 
		var x:=btn("X",CORAL,close,Vector2(66,62),32); pop.add_child(at(x,Control.PRESET_CENTER,w/2-46,-h/2-14,w/2+20,-h/2+48))
	if closable and title not in["Paused"]: var cp:=coin_pill(); pop.add_child(at(cp,Control.PRESET_CENTER,-w/2-6,-h/2-18,-w/2+160,-h/2+38))
	p.scale=Vector2.ONE*.86; p.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(p,"scale",Vector2.ONE,.22); return v
func grid(c:int,gap:=12)->GridContainer: var g:=GridContainer.new(); g.columns=c; g.add_theme_constant_override("h_separation",gap); g.add_theme_constant_override("v_separation",gap); g.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; g.mouse_filter=Control.MOUSE_FILTER_IGNORE; return g
func pips(l:int,m:int,w:float)->Control: return meter(float(l)/m,w,12,GREEN)
func upgrade_card(u:Dictionary,w:float,after:Callable)->Control:
	var l:=S.lvl(u.id); var c:=card(Color.WHITE,22,10,3,Color("#e6dcc8")); c.custom_minimum_size=Vector2(w,0); var v:=col(3); c.add_child(v)
	var d:=label(u.desc,16,Color("#6b7494"),body); d.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; d.custom_minimum_size=Vector2(w-24,42)
	var b:Button
	if S.maxed(u.id): b=btn("MAX",GREY,func(): pass,Vector2(w-24,52),26); b.disabled=true
	else:
		b=btn(D.money(S.price(u.id)),GREEN if S.can_buy(u.id) else GREY,try_buy.bind(u.id,after),Vector2(w-24,52),27,art("coin"))
	return fill(c,v,[pic(art(u.icon),84,60),label(u.name,21),kids(row(8),[pips(l,u.max,w*.5),label("%d"%l,18)]),d,b])
func fill(c:Control,v:Control,a:Array)->Control: kids(v,a); return c
func upgrades_panel()->void:
	var v:=panel("Upgrades",1200,650); var g:=grid(5,12); for u in D.UPGRADES: g.add_child(upgrade_card(u,218,upgrades_panel_quiet))
	v.add_child(g)
func upgrades_panel_quiet()->void: upgrades_panel(); pop.get_child(1).scale=Vector2.ONE
func boxes_panel()->void:
	var v:=panel("Boxes",1200,640); var g:=grid(4,14); v.add_child(g)
	for b in D.BOXES:
		var own:bool=S.owns(b.id); var on:bool=S.d.box==b.id and own; var c:=card(Color("#fff0c4") if on else Color.WHITE,22,10,4,YEL if on else Color("#e6dcc8")); var x:=col(2); var w:=246.0
		var a:Button
		if on: a=btn("Riding",GREY,func(): pass,Vector2(w,50),24); a.disabled=true
		elif own: a=btn("Pick",TEAL,func(): S.d.box=b.id; S.store(); game.apply_box(); Snd.play("star"); boxes_panel(),Vector2(w,50),26)
		elif b.cost<0: a=btn("Priority Club",Color("#e09a10"),club_panel,Vector2(w,50),24)
		else: a=btn(D.money(b.cost),GREEN if S.d.coins>=b.cost else GREY,try_box.bind(b.id),Vector2(w,50),26,art("coin"))
		g.add_child(fill(c,x,[pic(art("box_%s_%s"%[b.id,"whee" if on else "smile"]),150,124),label(b.name,24),label(b.perk,16,Color("#6b7494"),body),a])); c.add_child(x)
func routes_panel()->void:
	var v:=panel("Routes",1190,600); var h:=row(12); v.add_child(h)
	for r in 5:
		var R0:Dictionary=D.ROUTES[r]; var ok:=S.open(r,0); var c:=card(Color.WHITE,22,10,3,Color("#e6dcc8")); c.custom_minimum_size=Vector2(212,450); var x:=col(7,BoxContainer.ALIGNMENT_BEGIN); c.add_child(x)
		var th:=card(Color(R0.sky[0]).lerp(Color(R0.sky[1]),.45),16,4); th.add_child(pic(art("dest_"+R0.id),190,122)); if not ok: th.modulate=Color(.45,.45,.6)
		kids(x,[th,label(R0.name,23)])
		for t in 3:
			var o:=S.open(r,t); var st:=S.stars(r,t); var b:=btn("",(YEL if int(S.d.route)==r and int(S.d.tier)==t else TEAL) if o else GREY,func(): S.d.route=r; S.d.tier=t; S.store(); game.new_sim(); close(),Vector2(200,72)); b.disabled=not o
			var l:=label("%s  %dm"%[D.TIERS[t],R0.dist[t]],20,Color.WHITE,null,6,NAVY); b.add_child(at(l,Control.PRESET_TOP_WIDE,0,6,0,34)); b.add_child(at(stars_row(st,20) if o else label("Locked",18,Color.WHITE,body),Control.PRESET_BOTTOM_WIDE,0,-40,0,-12)); x.add_child(b)
		h.add_child(c)
	v.add_child(label("Stars: deliver it, then keep it 40% and 75% intact.  Fragile parcels take extra damage.",19,Color("#6b7494"),body))
func star(sz:float,on:bool)->Control:
	var s:=Control.new(); s.custom_minimum_size=Vector2(sz,sz); s.mouse_filter=Control.MOUSE_FILTER_IGNORE
	s.draw.connect(draw_star.bind(s,sz,on)); return s
func draw_star(s:Control,sz:float,on:bool)->void:
	var p:=PackedVector2Array()
	for i in 10: p.append(Vector2(sz,sz)*.5+Vector2.from_angle(-PI/2+i*PI/5)*sz*(.56 if i%2==0 else .27))
	s.draw_colored_polygon(p,YEL if on else Color(.1,.12,.3,.28)); p.append(p[0]); s.draw_polyline(p,Color("#b06a00") if on else Color(1,1,1,.4),maxf(1.5,sz*.06),true)
func try_buy(id:String,after:Callable)->void:
	if S.buy(id): Snd.play("buy"); Snd.buzz(15); after.call()
	else: Snd.play("deny"); toast("Need %s more coins"%D.money(S.price(id)-S.d.coins))
func try_box(id:String)->void:
	if S.buy_box(id): Snd.play("star"); game.apply_box(); boxes_panel()
	else: Snd.play("deny"); toast("Need %s more coins"%D.money(D.box(id).cost-S.d.coins))
func stars_row(n:int,sz:float)->HBoxContainer:
	var h:=row(int(sz*.25)); for i in 3: h.add_child(star(sz,i<n))
	return h
func stamps_panel()->void:
	var v:=panel("Stamp Album",1080,640); v.add_theme_constant_override("separation",8); v.add_child(label("Catch stamps mid-flight, or earn one for every 3 goals. Each full page: +10% coins forever.",19,Color("#6b7494"),body))
	for r in 5:
		var h:=row(10); var n:int=S.d.stamps[r].size(); var full_:=n>=6; var c:=card(Color("#fff0c4") if full_ else Color.WHITE,16,6,3,YEL if full_ else Color("#e6dcc8")); c.add_child(h)
		var l:=label(D.ROUTES[r].name,23); l.custom_minimum_size.x=210; h.add_child(l)
		for i in 6:
			var on:=S.is_stamped(r,i); var s:=card([CORAL,PURPLE,Color("#ff9a3d"),SKYB,Color("#5a3fb0")][r].lightened(.35) if on else Color("#e9e4da"),8,4,4,Color.WHITE if on else Color("#d8d2c4")); s.custom_minimum_size=Vector2(82,82); var q:=pic(art(D.STAMP_ART[r][i]),70,70); if not on: q.modulate=Color(.35,.35,.45,.22)
			s.add_child(q); h.add_child(s)
		var e:=label("+10%" if full_ else "%d / 6"%n,24,GREEN if full_ else GREY); e.custom_minimum_size.x=110; h.add_child(e); v.add_child(c)
func goal_row(g:Dictionary,w:float)->Control:
	var t:=S.goal_target(g.id); var c:=card(Color.WHITE,18,10,3,Color("#e6dcc8")); var h:=row(14); c.add_child(h); var x:=col(6); var l:=label(S.goal_text(g.id),22); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT; l.custom_minimum_size.x=w
	return fill(c,h,[fill(x,x,[l,kids(row(10,BoxContainer.ALIGNMENT_BEGIN),[meter(float(g.p)/t,w-110,16,GREEN),label("%s/%s"%[D.money(g.p),D.money(t)],18,Color("#6b7494"),body)])]),coins_tag(S.goal_pay(g.id),24)])
func goals_panel()->void:
	var v:=panel("Goals",820,470); for g in S.d.goals: v.add_child(goal_row(g,520))
	v.add_child(label("%d finished. Next stamp in %d."%[int(S.d.goals_done),3-int(S.d.goals_done)%3],20,Color("#6b7494"),body))
func daily_panel()->void:
	var v:=panel("Daily Delivery",1060,430); var h:=row(10); v.add_child(h); var i0:=int(S.d.daily_i)%7; var rd:=S.daily_ready()
	for i in 7:
		var past:=i<i0 ; var now:=i==i0 and rd; var c:=card(Color("#fff0c4") if now else (Color("#dff5e6") if past else Color.WHITE),18,8,4,YEL if now else Color("#e6dcc8")); c.custom_minimum_size=Vector2(132,176); var x:=col(6); var val:int=D.DAILY[i]
		h.add_child(fill(c,x,[label("Day %d"%(i+1),20),pic(art("stamp" if val==0 else "coin"),74,74),label("Got it" if past else ("Stamp" if val==0 else D.money(val*D.ROUTES[S.top_route()].pay)),21,GREEN if past else NAVY)])); c.add_child(x)
	var b:=btn("Collect" if rd else "Back tomorrow",GREEN if rd else GREY,func(): var o:=S.claim_daily(); Snd.play("delivered"); toast("New stamp!" if o.has("stamp") else "+%s coins"%D.money(o.coins)); daily_panel(),Vector2(300,74),32); b.disabled=not rd; b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b); v.add_child(label("Miss a day? No problem, your place is saved.",19,Color("#6b7494"),body))
func club_panel()->void:
	var v:=panel("Priority Club",1000,610); var h:=row(20); v.add_child(h); h.add_child(pic(art("box_gold_whee"),290,300)); var x:=col(9); h.add_child(x)
	for t in ["No more ads, ever","Ad rewards with one tap, no video","+50% coins on every run","His Majesty, the royal box"]:
		var l:=label(t,27); l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT; l.custom_minimum_size.x=520; x.add_child(kids(row(12,BoxContainer.ALIGNMENT_BEGIN),[star(34,true),l]))
	if Money.club(): 
		x.add_child(label("You're a member. Thank you!",26,GREEN)); x.add_child(btn("Manage subscription",TEAL,Money.manage,Vector2(420,62),25))
	else:
		var b:=row(14); x.add_child(b); b.add_child(btn(Money.prices.monthly,TEAL,func(): Money.subscribe("monthly"),Vector2(250,76),25)); b.add_child(btn(Money.prices.yearly,Color("#e09a10"),func(): Money.subscribe("yearly"),Vector2(270,76),25))
		if not Money.can_subscribe(): x.add_child(label("The store isn't available right now.",19,CORAL,body))
	var fine:=label("Payment is charged to your store account. The subscription renews automatically at the price shown until you cancel, at least 24 hours before the period ends, in your store account settings.",16,Color("#6b7494"),body); fine.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; fine.custom_minimum_size=Vector2(900,44); v.add_child(fine)
	v.add_child(kids(row(12),[btn("Restore",GREY,Money.restore,Vector2(150,48),20),btn("Terms",GREY,func(): OS.shell_open(TERMS_URL),Vector2(130,48),20),btn("Privacy",GREY,func(): OS.shell_open(PRIVACY_URL),Vector2(130,48),20)]))
func settings_panel()->void:
	var v:=panel("Settings",680,540); 
	for o in [["Sound","sfx"],["Music","music"],["Vibration","buzz"]]:
		var on:bool=S.d[o[1]]; var l:=label(o[0],28); l.custom_minimum_size.x=300; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT; v.add_child(kids(row(20),[l,btn("On" if on else "Off",GREEN if on else GREY,func(): S.d[o[1]]=not on; S.store(); Snd.refresh(); settings_panel(),Vector2(150,60),26)]))
	v.add_child(kids(row(12),[btn("Restore purchases",TEAL,Money.restore,Vector2(290,58),22),btn("Ad choices",TEAL,Money.privacy_choices,Vector2(200,58),22)]))
	v.add_child(kids(row(12),[btn("Privacy policy",GREY,func(): OS.shell_open(PRIVACY_URL),Vector2(220,54),20),btn("Erase progress",CORAL,wipe_panel,Vector2(220,54),20)])); v.add_child(label("Return to Sender %s"%ProjectSettings.get_setting("application/config/version"),17,GREY,body))
func wipe_panel()->void:
	var v:=panel("Erase progress?",640,300); v.add_child(label("Coins, upgrades, boxes and stamps will be gone for good.",21,NAVY,body)); v.add_child(kids(row(16),[btn("Keep playing",GREEN,settings_panel,Vector2(230,70),26),btn("Erase",CORAL,func(): S.wipe(); game.apply_box(); game.new_sim(); close(),Vector2(180,70),26)]))
func pause_panel()->void:
	var v:=panel("Paused",560,360,false); for a in [["Keep flying",GREEN,func(): game.unpause()],["Give up this run",GREY,func(): game.unpause(); game.sim.finish("stopped")]]: var b:=btn(a[0],a[1],a[2],Vector2(380,84),32); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b)
func night_panel(n:int)->void:
	var v:=panel("Night Shift",620,390,false); v.add_child(pic(art("truck"),260,130)); v.add_child(label("Your trucks kept working while you were out.",20,NAVY,body)); v.add_child(coins_tag(n,40)); var b:=btn("Collect",GREEN,func(): S.add_coins(n); S.store(); Snd.play("buy"); close(),Vector2(260,76),34); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(b)
func revive_panel(left:int,yes:Callable,no:Callable)->void:
	var v:=panel("So close!",640,440,false); v.add_child(pic(art("box_%s_ouch"%S.d.box),170,150)); v.add_child(label("Only %d m to the porch."%left,30)); var b:=btn("Relaunch from here",GREEN,yes,Vector2(400,86),32); b.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; if not Money.club(): ad_mark(b)
	v.add_child(b); var n:=btn("No thanks",GREY,no,Vector2(240,58),24); n.size_flags_horizontal=Control.SIZE_SHRINK_CENTER; v.add_child(n)

# ---- results ----
func results(r:Dictionary)->void:
	hud.visible=false; var won:bool=r.result=="delivered"; var v:=panel({"delivered":"DELIVERED!","stopped":"Out of bounce!","customs":"Held at the gate!","broken":"Damaged in transit!"}[r.result],1180,596,false); v.add_theme_constant_override("separation",10)
	var h:=row(22); v.add_child(h); var a:=col(6); a.custom_minimum_size.x=470; h.add_child(a)
	if won: a.add_child(stars_row(r.stars,64))
	else: a.add_child(kids(row(14),[pic(art("box_%s_%s"%[S.d.box,"ouch"]),104,96),label("%d m"%r.dist,58)]))
	var sub:String=("Next stop unlocked: "+r.unlock if r.unlock!="" else "%d%% intact"%int(r.hp*100)) if won else (("Gate at %d%%. It stays damaged!"%int(ceil(r.gate*100))) if r.result=="customs" else ("New best!  " if r.best else "")+"%d m to the porch"%r.left)
	a.add_child(label(sub,23,CORAL if not won else GREEN))
	for q in [["Distance",r.pay.dist],["Coins and bounces",r.pay.flight]]+([["Delivery bonus",r.pay.bonus]] if won else []): var l:=label(q[0],21,Color("#6b7494"),body); l.custom_minimum_size.x=230; l.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT; a.add_child(kids(row(10),[l,coins_tag(q[1],22)]))
	var tot:=label("0",48); a.add_child(kids(row(10),[pic(art("coin"),56,56),tot])); var tw:=tot.create_tween(); tw.tween_method(func(x): tot.text="+"+D.money(x),0.0,float(r.pay.total),.7); tw.parallel().tween_callback(Snd.play.bind("coin",1.0)).set_delay(.1); tw.parallel().tween_callback(Snd.play.bind("coin",1.15)).set_delay(.3); tw.parallel().tween_callback(Snd.play.bind("coin",1.3)).set_delay(.5)
	var g:=col(8); g.custom_minimum_size.x=600; h.add_child(g)
	for f in S.fresh_goals.slice(0,2): var c:=card(GREEN,16,8); c.add_child(kids(row(10),[star(32,true),label("Goal done: "+f.text,21,Color.WHITE),coins_tag(f.pay,21,Color.WHITE)]+([pic(art("stamp"),30,34)] if f.stamp else []))); g.add_child(c)
	for q in S.d.goals.slice(0,3-mini(2,S.fresh_goals.size())): g.add_child(goal_row(q,420))
	S.fresh_goals.clear(); var qh:=row(10); v.add_child(qh); quick(qh)
	var b:=row(14); v.add_child(b)
	b.add_child(btn("Home",TEAL,func(): Money.between_runs(func(): game.to_home()),Vector2(150,86),28))
	if Money.can_reward() and r.pay.total>=20:
		var hold:=[null]; var x2:=btn("Double it  +%s"%D.money(r.pay.total),PURPLE,func(): Money.reward(func(ok): doubled(ok,r.pay.total,hold[0],qh)),Vector2(330,86),28,art("coin")); hold[0]=x2; if not Money.club(): ad_mark(x2)
		b.add_child(x2)
	b.add_child(btn("NEXT STOP" if won and r.unlock!="" else "AGAIN",YEL,func(): Money.between_runs(func(): game.again()),Vector2(330,92),44))
func doubled(ok:bool,n:float,b:Button,qh:HBoxContainer)->void:
	if not ok or not is_instance_valid(b): return
	S.add_coins(n); S.store(); Snd.play("buy"); b.disabled=true; b.text="Doubled!"; quick(qh)
func quick(h:HBoxContainer)->void:
	clear(h); var l:=D.UPGRADES.filter(func(u): return u.id!="depot" and not S.maxed(u.id)); l.sort_custom(func(a,b): return S.price(a.id)<S.price(b.id)); var show_:Array=l.slice(0,4)
	for u in show_:
		var c:=card(Color.WHITE,18,8,3,Color("#e6dcc8")); var x:=row(8); c.add_child(x); var t:=col(2); var n:=label(u.name,18); n.custom_minimum_size.x=142
		kids(t,[n,btn(D.money(S.price(u.id)),GREEN if S.can_buy(u.id) else GREY,try_buy.bind(u.id,quick.bind(h)),Vector2(142,50),23,art("coin"))]); h.add_child(fill(c,x,[pic(art(u.icon),66,66),t]))

# ---- stand-ins used only in test builds ----
func show_test_ad(kind:String,done:Callable)->void:
	var o:=ColorRect.new(); o.color=Color("#101426"); o.set_anchors_preset(Control.PRESET_FULL_RECT); o.offset_left=-200; o.offset_right=200; o.offset_bottom=100; top.add_child(o); o.move_to_front(); var v:=col(16); v.set_anchors_preset(Control.PRESET_FULL_RECT); o.add_child(v); var n:=label("3",90,YEL)
	kids(v,[label("TEST AD",64,Color.WHITE),label("A real %s plays here once AdMob is set up."%("rewarded video" if kind=="reward" else "full-screen ad"),24,Color("#b9c2e0"),body),n])
	for i in [3,2,1]: n.text=str(i); await get_tree().create_timer(.7).timeout
	o.queue_free(); done.call(true)
func show_test_buy(plan:String,done:Callable)->void:
	var v:=panel("Test purchase",640,330,false); v.add_child(label("No money moves. This stands in for the App Store\nor Google Play sheet: "+D.CLUB[plan].price,21,NAVY,body)); v.add_child(kids(row(16),[btn("Cancel",GREY,club_panel,Vector2(180,70),26),btn("Pretend to buy",GREEN,func(): done.call(true); Snd.play("delivered"); club_panel(),Vector2(260,70),26)]))

# ---- flight display ----
func rocket_pos()->Vector2: return Vector2(hud.size.x-250,hud.size.y-86)
func stomp_pos()->Vector2: return Vector2(hud.size.x-104,hud.size.y-112)
func wing_pos()->Vector2: return Vector2(104,hud.size.y-104)
func text(t:String,p:Vector2,sz:int,c:=Color.WHITE,o:=10,al:=0)->void:
	var w:=disp.get_string_size(t,0,-1,sz).x; var q:=p-Vector2(w*.5 if al==0 else (0.0 if al<0 else w),0)
	if o>0: hud.draw_string_outline(disp,q,t,0,-1,sz,o,NAVY)
	hud.draw_string(disp,q,t,0,-1,sz,c)
func round_btn(p:Vector2,r:float,c:Color,ic:String,cap:String,f:float,ring:=-1.0)->void:
	r*=1.0+f*.12; hud.draw_circle(p+Vector2(0,7),r,Color(c.darkened(.4),.95)); hud.draw_circle(p,r,Color(c,.95)); hud.draw_circle(p+Vector2(0,-r*.1),r*.8,c.lightened(.16)); var t:=art(ic); var k:=r*1.25/maxf(t.get_width(),t.get_height()); hud.draw_texture_rect(t,Rect2(p-t.get_size()*k*.5+Vector2(0,-6),t.get_size()*k),false)
	if ring>=0.0: hud.draw_arc(p,r+8,-PI/2,-PI/2+TAU,40,Color(NAVY,.6),10); hud.draw_arc(p,r+8,-PI/2,-PI/2+TAU*ring,40,YEL,8)
	text(cap,p+Vector2(0,r*.92),int(r*.36))
func draw_hud()->void:
	var s:Sim=game.sim; if s==null or game.mode!="fly": return
	var w:=hud.size.x; var bw:=w*.42; var x0:=w*.5-bw*.5; var f:=clampf(s.x/s.goal,0,1)
	hud.draw_style_box(box(Color(NAVY,.8),14,0),Rect2(x0-6,30,bw+12,26)); hud.draw_style_box(box(YEL,10,0),Rect2(x0,36,maxf(18,bw*f),14))
	for g in s.gate_list: var gx:float=x0+bw*g.x/s.goal; hud.draw_rect(Rect2(gx-4,26,8,34),GREEN if g.open else CORAL)
	var hs:=art("dest_"+s.rd.id); hud.draw_texture_rect(hs,Rect2(x0+bw-10,4,66,62),false); var bt:=art("box_%s_smile"%game.world.box_id); hud.draw_texture_rect(bt,Rect2(x0+bw*f-28,14,56,56),false)
	text("%d m"%int(s.x),Vector2(w*.5,100),40); hud.draw_texture_rect(art("coin"),Rect2(16,14,42,42),false); text(D.money(s.coins),Vector2(66,48),36,Color.WHITE,10,-1)
	# condition and priority meters
	var hpf:=s.hp/s.max_hp; hud.draw_style_box(box(Color(NAVY,.8),13,0),Rect2(16,66,220,26)); hud.draw_style_box(box(GREEN if hpf>.5 else (YEL if hpf>.25 else CORAL),9,0),Rect2(20,70,maxf(18,212*hpf),18)); text("CONDITION",Vector2(126,86),15,Color.WHITE,5)
	var pf:float=s.fever_t/s.fever_len if s.fever_t>0 else s.fever; hud.draw_style_box(box(Color(NAVY,.8),13,0),Rect2(16,98,220,26)); if pf>.02: hud.draw_style_box(box(Color("#ff8a1e") if s.fever_t>0 or sin(Time.get_ticks_msec()*.02)<pf*2-1 else Color("#ffb43d"),9,0),Rect2(20,102,maxf(18,212*pf),18))
	text("PRIORITY",Vector2(126,118),15,Color.WHITE,5)
	if s.combo>1: text("x%d"%s.combo,Vector2(w-150,70),58+int(hud_flash.get("combo",0.0)*22),YEL,14)
	if s.state!="fly": return
	round_btn(stomp_pos(),78,CORAL if s.stomps>0 else GREY,"box_%s_whee"%game.world.box_id,"STOMP",hud_flash.get("stomp",0.0))
	for i in s.max_stomps: var a:=-PI*.5+(i-(s.max_stomps-1)*.5)*.36; hud.draw_circle(stomp_pos()+Vector2.from_angle(a)*96,11,NAVY); hud.draw_circle(stomp_pos()+Vector2.from_angle(a)*96,8,YEL if i<s.stomps else Color("#5a6488"))
	if s.m.rocket>0: round_btn(rocket_pos(),54,PURPLE if s.rockets>0 else GREY,"rocket","ROCKET",hud_flash.get("rocket",0.0))
	if s.max_fuel>0: round_btn(wing_pos(),66,SKYB if s.fuel>0 else GREY,"drone","HOLD",0.6 if s.gliding else 0.0,s.fuel/s.max_fuel)
