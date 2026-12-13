extends SceneTree
func _initialize():
	call_deferred("run")
func shot(id):
	for i in 7: await process_frame
	await RenderingServer.frame_post_draw
	var dest=ProjectSettings.globalize_path("res://../../work/"+id+".jpg")
	root.get_texture().get_image().save_jpg(dest,.91)
func run():
	var game=load("res://scenes/night.tscn").instantiate()
	game.qa=true
	root.add_child(game)
	await shot("title")
	game.action("new")
	await shot("start")
	game.start()
	await shot("yard")
	game.ui.clear("play")
	game.lens.current=true
	game.lens.position=Vector3(.1,1.61,.91)
	game.lens.look_at(Vector3(-.65,1.1,-3.1))
	game.lens.fov=69
	await shot("room")
	game.interact("door")
	await shot("entry")
	game.interact("note")
	await shot("note")
	game.action("back")
	game.interact("stove")
	game.interact("window")
	game.s.freq=96
	game.broadcast()
	await shot("caption")
	game.lock=""
	game.timer=0
	game.waiting.clear()
	game.visitor.visible=true
	game.visitor.position=Vector3(0,0,5.57)
	game.visitor_menu("hello")
	await shot("man")
	game.action("ask_badge")
	game.action("ask_why")
	game.s.evidence=["sideA","fence"]
	game.action("ask_tape")
	await shot("questions")
	game.s.phase=6
	game.inspect("portrait")
	await shot("changed")
	game.radio()
	await shot("radio")
	game.settings_menu()
	await shot("settings")
	game.queue_free()
	for i in 12: await process_frame
	quit()
