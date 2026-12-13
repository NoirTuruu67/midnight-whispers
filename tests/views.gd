extends SceneTree
var g
var full=false
func _initialize(): call_deferred("run")
func shot(id):
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	if not full: img.resize(736,414,Image.INTERPOLATE_LANCZOS)
	img.save_jpg(ProjectSettings.globalize_path("res://../../work/v2_"+id+".jpg"),.92)
func run():
	g=load("res://scenes/night.tscn").instantiate()
	g.qa=true
	root.add_child(g)
	full="full" in OS.get_cmdline_user_args()
	await shot("title")
	g.start()
	await shot("yard")
	g.interact("door")
	await create_timer(.74).timeout
	await shot("hall")
	g.p.position=Vector3(-.58,.02,-1.406)
	g.p.cam.look_at(g.h.points.note)
	await shot("task")
	for k in ["note","diary","portrait","calendar","stove","radio","tape","phone","tv","mirror","fuse","clock","cells","fridge","wardrobe","window","small_window","door"]:
		g.inspect(k)
		if k in ["fridge","wardrobe"]: await create_timer(.92).timeout
		g.view.tick(g,1.)
		await shot(k)
		g.action("back")
	g.s.phase=3
	g.visitor.visible=true
	g.visitor.position=Vector3(0,0,5.65)
	g.inspect("window")
	g.view.tick(g,1.)
	await shot("side")
	g.view.steer(Vector2(-320,0),1.)
	g.view.tick(g,1.)
	await shot("pan")
	g.action("back")
	g.inspect("door")
	g.view.tick(g,1.)
	await shot("peek")
	g.action("back")
	g.visitor_menu("hello")
	await shot("visitor")
	g.action("ask_badge")
	g.action("ask_photo")
	g.s.evidence=["sideA","fence"]
	g.action("ask_why")
	await shot("ask")
	g.action("back")
	g.visitor.visible=false
	g.s.phase=5
	g.h.apply_state(g.s)
	g.inspect("window")
	g.view.tick(g,1.)
	await shot("frost")
	g.action("back")
	g.inspect("portrait")
	g.view.tick(g,1.)
	await shot("photo")
	g.action("back")
	g.radio()
	await shot("tuner")
	g.action("back")
	g.journal()
	await shot("log")
	g.settings_menu()
	await shot("settings")
	g.action("new")
	await shot("restart")
	g.start()
	g.film.begin(g,"opening")
	g.film.tick(g,1.7)
	await shot("intro")
	g.queue_free()
	for j in 12: await process_frame
	quit()
