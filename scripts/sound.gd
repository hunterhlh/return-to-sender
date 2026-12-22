extends Node
var pool: Array=[]; var bank:={}; var i:=0; var mus:AudioStreamPlayer; var last:={}
func _ready()->void:
	process_mode=PROCESS_MODE_ALWAYS
	for n in ["bounce","perfect","ground","ouch","coin","stomp","launch","rocket","gate_break","gate_hit","bark","honk","splash","pop","click","buy","deny","star","delivered","fail","fever"]: bank[n]=load("res://audio/%s.wav"%n)
	for k in 14: var p:=AudioStreamPlayer.new(); add_child(p); pool.append(p)
	mus=AudioStreamPlayer.new(); add_child(mus); var m:AudioStreamOggVorbis=load("res://audio/music.ogg"); m.loop=true; mus.stream=m; mus.volume_db=-13.0
	refresh.call_deferred()
func refresh()->void:
	if S.d.music and not mus.playing and DisplayServer.get_name()!="headless": mus.play()
	elif not S.d.music: mus.stop()
func play(n:String,pitch:=1.0,db:=0.0)->void:
	if not S.d.sfx or not bank.has(n): return
	var now:=Time.get_ticks_msec(); if now-last.get(n,-999)<35: return
	last[n]=now; var p:AudioStreamPlayer=pool[i]; i=(i+1)%pool.size(); p.stream=bank[n]; p.pitch_scale=pitch; p.volume_db=db-4.0; p.play()
func hold(on:bool)->void: AudioServer.set_bus_mute(0,on)
func buzz(ms:int)->void: if S.d.buzz and OS.has_feature("mobile"): Input.vibrate_handheld(ms)
