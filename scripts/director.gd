extends RefCounted
var last=[]
var wait=31.
var room=""
var dwell=0.
var recent=[]
var at_rest=0.
var exposure=0.
func tick(d,s,where,blocked):
	if room!=where:
		room=where
		dwell=0.
	dwell+=d
	at_rest=max(0.,at_rest-d)
	if blocked or s.phase<1: return ""
	wait-=d
	exposure+=d*(.002 if not s.power else .00012)
	s.tension=move_toward(s.tension,clamp(.085*s.phase+exposure+.04*s.checks,0.,1.),.024*d)
	if wait>0: return ""
	var pool=["dog","creak","creak","quiet","steps"]
	if s.phase>2: pool+=["breath","scratch","quiet","steps","wire"]
	if dwell>15: pool+=["scratch","creak"]
	if not s.power: pool+=["breath"]
	pool=pool.filter(func(k): return k not in last)
	if pool.is_empty(): return ""
	var k=pool.pick_random()
	last.push_front(k)
	last.resize(min(2,last.size()))
	wait=randf_range(27.,58.)-s.tension*9.
	if k=="quiet": at_rest=5.
	return k
func record(k):
	recent.push_front(k)
	if recent.size()>8: recent.pop_back()
