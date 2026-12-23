extends RefCounted
## A simple autopilot for screenshots and soak tests.
var next:=0.0
func fly(g)->void:
	var s=g.sim; if s.t<next: return
	next=s.t+.05; if s.t<.1: next=0
	var land:float=s.x+s.vx*maxf(0.0,(s.y-2.2)/46.0)
	for e in s.ents:
		if e.dead or (e.air and not e.k in s.PLAT) or e.k in s.HAZ or e.hit>=0.0 or s.carry>0.0: continue
		if absf(e.x-land)<1.2 and s.vy<4.0 and s.y>4.5:
			if g.hint!="" : g.end_hint(3)
			g.do_stomp(); return
	if g.hint!="": g.end_hint(3)
