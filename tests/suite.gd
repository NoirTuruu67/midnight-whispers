extends SceneTree
const Archive=preload("res://scripts/archive.gd")
var g
var failures=[]
var checks=0
func _initialize(): call_deferred("run")
func check(ok,id):
	checks+=1
	if not ok:
		push_error("FAILED "+str(id))
		failures.append(id)
func drain():
	for i in range(30):
		if g.lock=="": return
		g.progress()
	check(false,"sequence loop "+g.lock)
func run():
	g=load("res://scenes/night.tscn").instantiate()
	g.qa=true
	root.add_child(g)
	await physics_frame
	await physics_frame
	check(g.ui.layout=="title","title")
	g.action("new")
	g.action("start")
	await physics_frame
	var probe={
		"door":[0.,6.2],"radio":[-1.,-1.52],"note":[-1.58,-1.6],"stove":[1.42,.3],
		"fuse":[4.41,2.56],"cells":[5.,2.46],"wardrobe":[-4.59,-3.12],
		"window":[2.24,3.1],"portrait":[1.51,-2.91],"phone":[1.15,-2.9],"tape":[-4.26,-.79],
		"diary":[-4.5,-.59],"mirror":[-4.65,2.65],"tv":[2.52,-2.87],"fridge":[4.32,-3.06],
		"calendar":[4.68,-.48],"fence":[0.,9.56]}
	for id in probe:
		var pt=probe[id]
		g.p.position=Vector3(pt[0],.02,pt[1])
		g.p.cam.look_at(g.h.points[id])
		var hit=g.p.subject()
		check(hit==id,"ray "+id+" got "+hit)
	g.p.cam.rotation=Vector3.ZERO
	g.p.position=Vector3(0,.02,5.31)
	check(g.p.test_move(g.p.global_transform,Vector3(0,0,-1.1)),"door collision")
	g.p.position=Vector3(0,.02,1.2)
	check(not g.p.test_move(g.p.global_transform,Vector3(0,0,-1.32)),"clear aisle")
	for side in [-1,1]:
		for z in [-1.58,2.46]:
			g.p.position=Vector3(side*3.06,.02,z)
			check(not g.p.test_move(g.p.global_transform,Vector3(side*1.03,0,0)),"passage "+str([side,z]))
	var k=InputEventKey.new()
	k.physical_keycode=KEY_W
	k.pressed=true
	Input.parse_input_event(k)
	await process_frame
	var prev=g.p.position.z
	for i in range(8): await physics_frame
	check(g.p.position.z<prev,"walk")
	k.pressed=false
	Input.parse_input_event(k)
	g.pause_menu()
	var before=g.s.time
	await physics_frame
	check(g.s.time==before,"pause")
	g.action("settings")
	var level=g.opt.quality
	g.adjust("opt_quality",1)
	check(g.opt.quality!=level,"graphics")
	g.action("back")
	g.action("play")
	check(g.sound.stream("no_file")==null,"missing clip")
	check(g.sound.loops.size()==7,"sound beds")
	for b in ["Master","Radio","Behind","Voices","Horror","Foley","Music","Ambience","UI"]:
		check(AudioServer.get_bus_index(b)>=0,b)
	var save_path="user://mw_test_slot.json"
	check(Archive.write(g.s,save_path),"save")
	g.s.phase=4
	check(Archive.write(g.s,save_path) and Archive.resume(save_path).phase==4,"replace save")
	var f=FileAccess.open(save_path,FileAccess.WRITE)
	f.store_string("{")
	f.close()
	check(Archive.resume(save_path).phase==0,"recover previous save")
	DirAccess.remove_absolute(save_path)
	DirAccess.remove_absolute(save_path+".bak")
	check(Archive.resume(save_path)==null and not Archive.valid({"phase":2}),"missing and invalid save")
	for i in range(30):
		g.director.wait=0
		var previous=g.director.last.duplicate()
		var event=g.director.tick(.2,g.s,"hall",false)
		check(event not in previous and event!="" and g.director.tick(.4,g.s,"hall",false)=="","director cooldown")
	g.director.wait=0
	check(g.director.tick(1,g.s,"hall",true)=="","protected moments")
	for choice in ["admit","reject","evidence"]:
		g.start()
		g.interact("door")
		check(g.s.phase==1 and g.s.locked,"entry")
		g.interact("note")
		g.action("back")
		g.interact("window")
		g.interact("stove")
		check(g.s.phase==2 and g.s.on,"midnight")
		g.interact("radio")
		g.adjust("tune",1)
		g.adjust("tune",1)
		check(g.s.freq==96,"dial")
		g.action("listen")
		check(g.lock=="first" and g.waiting.size()==8,"broadcast")
		drain()
		check(g.s.phase==3 and g.visitor.visible,"arrival")
		g.interact("door")
		g.action("ask_badge")
		g.action("ask_photo")
		check(g.visitor.behavior.mood=="sad" and g.s.questions.size()==2,"questions")
		g.action("back")
		if choice=="evidence":
			g.interact("tape")
			g.action("sideA")
			drain()
			g.interact("phone")
			drain()
		g.interact("door")
		g.action("admit" if choice=="admit" else "reject")
		g.action("cross")
		drain()
		check(not g.s.power and g.s.phase==4,"outage")
		g.interact("fuse")
		g.action("switch_main")
		check(not g.s.power,"incorrect breaker sequence")
		g.action("fuse")
		g.action("switch_left")
		g.action("switch_right")
		g.action("switch_main")
		check(g.s.phase==5 and g.s.power and g.h.materials.photo.get_shader_parameter("changed")==1.,"mutation")
		g.interact("window")
		g.interact("portrait")
		g.action("back")
		check(g.s.phase==7 and g.s.on,"changed photo")
		g.interact("radio")
		g.action("listen")
		drain()
		check(g.s.phase==8,"third knock")
		g.interact("wardrobe")
		drain()
		g.action("wait" if choice=="evidence" else "open")
		drain()
		check(g.ui.layout=="ending" and g.s.result=={"admit":"host","reject":"empty","evidence":"dawn"}[choice],"ending "+choice)
		g.action("title")
		await process_frame
	g.start()
	g.s.on=true
	g.s.freq=101
	g.broadcast()
	check(g.ui.layout=="archive" and g.ui.entries[0][0].disabled,"unopened recording")
	g.s.evidence=["calendar","diary","call","original","mirror","sideB"]
	g.archive_menu()
	for i in range(1,7):
		var key="reel"+str(i)
		g.action(key)
		check(g.lock=="archive" and g.waiting.size()>=2 and g.sound.samples.size()>0,"reel "+key)
		drain()
		check(g.ui.layout=="archive" and key in g.s.flags,"reel end "+key)
	g.action("back")
	check(g.ui.layout=="radio","back from archive")
	g.action("back")
	g.visitor.visible=true
	g.visitor.blink_in=.02
	g.visitor._process(.1)
	check(g.visitor.face.get_shader_parameter("blink")>.92,"blink")
	g.visitor.speak("fear",2.)
	g.visitor.lip=.5
	g.visitor._process(.14)
	check(g.visitor.pose.z>.32 and g.visitor.face.get_shader_parameter("jaw")>.4,"jaw and expression")
	g.visitor.target=Vector3(1,1.6,1)
	g.visitor._process(.14)
	check(abs(g.visitor.gaze.x)>.006,"eye tracking")
	g.visitor.travel(Vector3.ZERO,Vector3(1,0,1),1.,"enter")
	g.pause_menu()
	var start_pos=g.visitor.position
	for i in 3: await process_frame
	check(g.visitor.position==start_pos,"freeze visitor during pause")
	g.action("play")
	g.sound.mix_scene(.1,g.s,"bed",false,false,false,false)
	check(g.sound.loops.hiss.attenuation_filter_cutoff_hz==980,"occlusion")
	g.sound.mix_scene(.1,g.s,"living",false,false,false,false)
	check(g.sound.loops.hiss.attenuation_filter_cutoff_hz>4000,"clear radio")
	print("MIDNIGHT QA | ",checks," checks | ",failures.size()," failures")
	g.queue_free()
	for i in 5: await process_frame
	quit(0 if failures.is_empty() else 1)
