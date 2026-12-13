extends RefCounted
# Each framing is a real world camera. Input controls yaw, pitch and optical zoom.
const ANGLES={
	"entry":[Vector3(.25,1.56,5.35),Vector3(.05,1.39,4.605),79.,24.,.5],
	"door":[Vector3(0,1.575,4.716),Vector3(0,1.51,6.),85.,24.,1.],
	"window":[Vector3(2.161,1.539,4.317),Vector3(.838,1.433,7.73),73.,24.,.98],
	"small_window":[Vector3(-2.838,1.534,4.211),Vector3(-2.71,1.36,9.),69.,24.,.98],
	"portrait":[Vector3(1.51,1.57,-4.018),Vector3(1.51,1.57,-4.75),83.,19.,.32],
	"fridge":[Vector3(4.06,1.233,-2.73),Vector3(4.254,.99,-4.26),74.,26.,.47],
	"wardrobe":[Vector3(-4.7,1.31,-2.613),Vector3(-4.74,1.179,-4.32),81.,24.,.6],
	"radio":[Vector3(-.825,1.268,-2.022),Vector3(-1.05,1.072,-2.96),38.,16.,.34],
	"note":[Vector3(-1.72,1.399,-2.626),Vector3(-1.72,.86,-2.646),42.,19.,.22],
	"diary":[Vector3(-5.239,1.565,.295),Vector3(-5.239,.95,.325),42.,19.,.29],
	"phone":[Vector3(1.072,1.365,-3.445),Vector3(1.201,.829,-4.116),37.,19.,.31],
	"tv":[Vector3(2.367,1.263,-3.046),Vector3(2.445,1.094,-4.177),50.,23.,.36],
	"stove":[Vector3(1.31,1.102,1.347),Vector3(2.683,.703,.36),57.,22.,.58],
	"calendar":[Vector3(4.49,1.54,-.24),Vector3(4.49,1.535,.66),56.,23.,.23],
	"tape":[Vector3(-4.48,1.258,-.346),Vector3(-4.664,.97,.32),42.,18.,.39],
	"mirror":[Vector3(-4.659,1.574,2.55),Vector3(-5.796,1.573,2.55),53.,25.,.38],
	"fuse":[Vector3(4.929,1.49,2.553),Vector3(5.754,1.481,2.56),57.,24.,.36],
	"cells":[Vector3(5.131,1.325,1.877),Vector3(5.14,.937,1.24),41.,17.,.42],
	"clock":[Vector3(2.498,2.16,3.281),Vector3(2.498,2.217,4.08),45.,22.,.34],
	"fence":[Vector3(.05,1.733,9.173),Vector3(0,1.46,11.5),62.,25.,1.2],
	"dorj":[Vector3(-.64,1.599,2.278),Vector3(-1.18,1.52,3.07),41.,24.,.52]}
var item=""
var origin
var initial
var angles=Vector2.ZERO
var goal=Vector2.ZERO
var fov=60.
var target_fov=60.
var framing
var art
var reading=0.
var latch=false
func enter(game,id):
	item=id
	framing=ANGLES[id]
	var cam=game.lens
	game.ui.clear("inspect")
	angles=Vector2.ZERO
	goal=Vector2.ZERO
	reading=0.
	var window=id in ["window","small_window"]
	if window:
		for c in game.h.curtains: c.visible=false
		game.h.materials.glass.set_shader_parameter("frost",.34)
	cam.position=framing[0]
	cam.look_at(framing[1])
	if id=="window" and game.s.phase==3:
		cam.position=Vector3(2.212,1.544,4.421)
		cam.look_at(Vector3(.29,1.32,5.78))
	if id=="window" and game.s.phase>=5:
		cam.position=Vector3(2.048,1.554,4.275)
		cam.look_at(Vector3(1.983,1.568,4.493))
	game.fill.visible=id not in ["window","small_window","door","note","mirror","tv"]
	game.fill.light_energy=.28 if id=="fridge" else .62
	if id=="diary": game.fill.light_energy=.39
	initial=cam.basis
	origin=cam.position
	target_fov=framing[2]
	fov=target_fov+(5. if game.opt.motion else 0.)
	cam.fov=fov
	cam.current=true
	if id=="door": game.ui.post.set_shader_parameter("eye",1.)
	if id=="mirror": game.h.reflection.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	if id in ["window","small_window","door"] and game.s.phase==3:
		game.visitor.target=cam.position
	if id=="fridge" or id=="wardrobe":
		latch=not (id=="wardrobe" and game.s.phase==8)
		game.h.swing(id,latch)
		game.sound.play("creak",game.h.points[id],-25,"Foley",1.17 if id=="fridge" else .84)
	var keys=""
	if id=="door" and game.s.phase==3: keys=game.keytext("use")+"   Ярих       "
	if id in ["fridge","wardrobe"]: keys=game.keytext("use")+"   Нээх / хаах       "
	if id=="wardrobe" and game.s.phase==8: keys=game.keytext("use")+"   Чагнах       "
	if id=="window": keys=game.keytext("use")+"   Хөшиг хаах       "
	if id=="portrait" and game.s.phase>=5: keys="Space   Хуучин зураг       "
	art=game.ui.label(keys+"Хулганы хүрд   Ойртуулах / холдуулах       Esc   Буцах",50,661,1180,35,18,"f7e6c9")
	art.horizontal_alignment=1
	game.ui.shadow(art)
func leave(game):
	if item=="": return
	if item in ["fridge","wardrobe"]: game.h.swing(item,false)
	game.fill.visible=false
	game.h.materials.glass.set_shader_parameter("frost",.6)
	game.h.reflection.render_target_update_mode=SubViewport.UPDATE_DISABLED
	game.h.apply_state(game.s)
	item=""
func steer(movement,sens):
	var lim=framing[4]
	goal+=movement*.00225*sens
	goal.x=clamp(goal.x,-lim,lim)
	goal.y=clamp(goal.y,-min(.61,lim),min(.61,lim))
func zoom(direction):
	target_fov=clamp(target_fov+direction*5.,framing[3],framing[2])
func tick(game,d):
	reading+=d
	angles=angles.lerp(goal,1.-exp(-d*17.))
	fov=lerpf(fov,target_fov,1.-exp(-d*14.))
	game.lens.fov=fov
	game.lens.basis=initial*Basis(Vector3.UP,-angles.x)*Basis(Vector3.RIGHT,-angles.y)
	if item=="mirror":
		game.h.mirror_cam.rotation=Vector3(-angles.y*.46,-PI/2+angles.x*.67,0)
	if item=="portrait" and game.s.phase>=5:
		game.h.materials.photo.set_shader_parameter("changed",0. if Input.is_physical_key_pressed(KEY_SPACE) else 1.)
	art.modulate.a=clamp(3.6-reading,.36,1.)
func input(game,e):
	if e is InputEventMouseMotion: steer(e.relative,game.opt.sensitivity)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_WHEEL_UP: zoom(-1)
		if e.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom(1)
		if e.button_index==MOUSE_BUTTON_RIGHT: game.action("back")
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k=e.physical_keycode if e.physical_keycode else e.keycode
	if k in [KEY_ESCAPE,game.opt.bindings.inspect]:
		game.action("back")
	elif k==game.opt.bindings.use:
		if item=="door" and game.s.phase==3:
			leave(game)
			game.visitor_menu(game.visitor_line)
		elif item=="window":
			game.s.curtain=true
			game.action("back")
		elif item in ["wardrobe","fridge"]:
			if item=="wardrobe" and game.s.phase==8:
				game.play()
				game.interact("wardrobe")
			else:
				latch=not latch
				game.h.swing(item,latch)
				game.sound.play("click",game.h.points[item],-24)
		else: game.action("back")
