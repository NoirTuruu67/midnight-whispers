extends SceneTree
# Run on a real display. Check timed transitions without fast-forwarding the visitor.
var contacts=[]
var errors=[]
func _initialize(): call_deferred("run")
func verify(value,title):
	if not value: errors.append(title)
func run():
	var g=load("res://scenes/night.tscn").instantiate()
	g.qa=true
	root.add_child(g)
	g.start()
	g.interact("door")
	g.visitor.contact.connect(func(k):contacts.append(k))
	g.lock="first"
	g.progress()
	await create_timer(5.95).timeout
	verify(g.lock=="" and g.s.phase==3,"arrival")
	verify(contacts.count("knock")==1,"single contact")
	verify(contacts.count("step")>4,"footsteps")
	g.interact("door")
	var max_jaw=0.
	var until=Time.get_ticks_msec()+1800
	while Time.get_ticks_msec()<until:
		await process_frame
		max_jaw=max(max_jaw,float(g.visitor.face.get_shader_parameter("jaw")))
	verify(max_jaw>.16,"voice drives jaw")
	g.action("ask_why")
	g.action("ask_photo")
	g.action("admit")
	g.action("cross")
	await create_timer(4.3).timeout
	verify(g.s.phase==4 and not g.s.power and g.visitor.position.z<4.,"guest inside")
	verify(g.h.door.rotation.y==0.,"door closed")
	print("TIMED CHECK | ", contacts," | jaw peak ",max_jaw," | errors ",errors)
	g.queue_free()
	for i in 12: await process_frame
	quit(int(not errors.is_empty()))
