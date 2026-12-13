extends Node3D
const Archive=preload("res://scripts/archive.gd")
var h=preload("res://scripts/house.gd").new()
var view=preload("res://scripts/inspection.gd").new()
var film=preload("res://scripts/cinema.gd").new()
var p=preload("res://scripts/player.gd").new()
var ui=preload("res://scripts/interface.gd").new()
var sound=preload("res://scripts/audio.gd").new()
var visitor=preload("res://scripts/visitor.gd").new()
var director=preload("res://scripts/director.gd").new()
var lens=Camera3D.new()
var fill=OmniLight3D.new()
var s=Archive.fresh()
var opt=Archive.settings()
var lines=Archive.read_json("res://resources/lines.json")
var stories=Archive.read_json("res://resources/stories.json")
var guest=Archive.read_json("res://resources/neighbor.json")
var playing=false
var timer=0.
var caption_time=0.
var lock=""
var waiting=[]
var focus=""
const REELS=["","calendar","diary","call","original","mirror","sideB"]
const CLUES=["","Гал тогооны хуанли","Эмээгийн дэвтэр","Хар утас","Зургийн эх хувь","Угаалгын өрөөний толь","Хуурцгийн Б тал"]
var rebind=""

var stress=0.
var look_time=0.
var frozen_tweens=[]
var qa=false
var show_task=0.
var visitor_line="hello"
var log_page=0
var call_due=-1.
var title_yaw=0.

func _ready():
	lines.merge(Archive.read_json("res://resources/archive.json"))
	for n in [h,p,lens,sound,visitor,ui]: add_child(n)
	h.solid(Vector3(0,1,11.33),Vector3(2.16,2,.16),"fence",2)
	
	lens.add_child(fill)
	fill.visible=false
	fill.omni_range=2.3
	fill.light_color=Color("ffe3be")
	fill.light_volumetric_fog_energy=0.
	fill.position=Vector3(-.1,.13,.03)
	lens.near=.027
	lens.position=Vector3(-8.1,2.04,15.35)
	lens.look_at(Vector3(-4.9,2.14,4.5))
	lens.fov=55
	lens.current=true
	h.apply_state(s)
	p.footfall.connect(sound.step)
	ui.picked.connect(action)
	visitor.contact.connect(foley)
	apply_options()
	title()

const NAMES={
	"door":"Үүдний хаалга","window":"Цонх, хөшиг","small_window":"Жижиг цонх","note":"Эмээгийн захиа","radio":"Радио","photo":"Гэрэл зураг","portrait":"Гэр бүлийн зураг","phone":"Суурин утас","tv":"Зурагт","stove":"Зуух","chair":"Сандал","wardrobe":"Хувцасны шүүгээ","diary":"Эмээгийн дэвтэр","tape":"Хуурцаг","mirror":"Толь","fridge":"Хөргөгч","calendar":"Хуанли","clock":"Цаг","fuse":"Цахилгааны самбар","cells":"Гар чийдэнгийн зай","fence":"Хашаа","dorj":"Дорж гуай"}
const HINTS=[
	"Үүдэнд очоод хаалгаа тайл.",
	"Ширээн дээрх захиаг унш.",
	"Радиогоо 96.0 МГц дээр тааруулаад «Сонсох» дээр дар.",
	"Үүдэнд хүн ирлээ. Хаалганы дурангаар хар.",
	"Тог тасарлаа. Үүдний хажуугийн агуулахад самбар бий.",
	"Хэн нэгэн цонх тогшлоо. Үүдний хажуугийн цонхоор хар.",
	"Зурагтын дэргэдэх гэр бүлийн зургаа сайн хар.",
	"Радио дахиад асчихлаа. 96.0 МГц дээр юу ярьж байна?",
	"Унтлагын өрөөний хувцасны шүүгээг шалга.",
	"Үүр цайлаа."]
const TIMES=["23:41","23:53","00:00","00:12","00:24","00:36","00:37","01:11","03:03","07:19"]
const ENDINGS={
	"dawn":["ҮҮР","Нар тусахад зураг дээр бид дөрвүүлхнээ байлаа. Харин шүүгээнээс Дорж гуайн хуучин аппарат олдов.\n\nХальсыг нь угаалгатал ганцхан зураг гарсан юм. Би шүүгээний хаалганд чихээ наагаад зогсож байлаа. Зургийг дотроос нь авчээ."],
	"host":["ШИНЭ ХӨТЛӨГЧ","Өглөө Дорж гуай цайгаа уучихаад харив. Миний өмнөх аяга дүүрэн хэвээрээ.\n\nТэгтэл радиогоор миний дуу гарлаа. «Шөнийн мэнд. Улаанбаатарын цагаар шөнийн арван хоёр болж байна.» Би амаа хамхив. Дуу минь үргэлжилсээр л байлаа."],
	"empty":["ЭЗГҮЙ БАЙШИН","Өглөө ээж залгалаа. «Миний хүү, хаана яваа юм бэ? Эмээгийнд чинь ирчихээд байна. Энд хүн алга.»\n\nБи ээжийн өөдөөс хараад сууж байсан юм. «Ээж ээ» гэж дуудтал утсаа тавиад радионы дууг чангаллаа."]}
func apply_options():
	p.bindings=opt.bindings
	ui.size=opt.size
	h.quality(opt.quality,opt.distortion)
	get_viewport().scaling_3d_scale=[.55,.78,1.][opt.quality]
	ui.post.set_shader_parameter("amount",opt.distortion)
	ui.post.set_shader_parameter("light",opt.light)
	sound.configure(opt)
func title():
	playing=false
	for t in frozen_tweens:
		if t.is_valid(): t.kill()
	frozen_tweens.clear()
	reset_transients()
	s=Archive.fresh()
	h.apply_state(s)
	lens.position=Vector3(-8.1,2.04,15.35)
	lens.look_at(Vector3(-4.9,2.14,4.5))
	title_yaw=lens.rotation.y
	lens.fov=55
	lens.current=true
	ui.main(Archive.resume()!=null)
func reset_transients():
	view.leave(self)
	film.finish(self)
	for id in ["fridge","wardrobe"]: h.swing(id,false,true)
	timer=0.
	stress=0.
	look_time=0.
	caption_time=0.
	call_due=-1.

	sound.pause_all(false)
	sound.stop_voice()
	visitor.visible=false
	if h.bodies.has("dorj"): h.bodies.dorj.collision_layer=0
	visitor.frozen=false
	visitor.behavior.mood="neutral"
	visitor.behavior.fear=.03
	visitor.rotation.y=PI
	visitor_line="hello"
	p.torch.visible=false
	h.door.rotation.y=0.
	p.velocity=Vector3.ZERO
	ui.caption("")
	ui.prompt.text=""
	ui.post.set_shader_parameter("flash",0.)
	lock=""
	waiting.clear()
	director=preload("res://scripts/director.gd").new()
func start(resuming=false):
	reset_transients()
	s=Archive.resume() if resuming else Archive.fresh()
	if s==null:
		title()
		return
	playing=true
	p.position=Vector3(s.pos[0],s.pos[1],s.pos[2])
	p.rotation.y=s.yaw
	p.cam.rotation.x=s.pitch
	h.apply_state(s)
	visitor.behavior.trust=s.trust
	if s.phase==3:
		visitor.position=Vector3(0,0,5.65)
		visitor.visible=true
	elif s.choice=="in": seat_guest()
	play()
	if s.phase==9: ending(s.result)
	else:
		notify("Эмээг өөд болсноос хойш би энд анх удаа ирж байна." if not resuming else hint(),5)
		if not resuming:
			save()
			if not qa: film.begin(self,"opening")
func seat_guest():
	visitor.visible=true
	visitor.position=Vector3(-1.18,0,3.07)
	visitor.rotation.y=2.5
	h.points.dorj=visitor.position+Vector3.UP
	if h.bodies.has("dorj"): h.bodies.dorj.collision_layer=2
	else: h.solid(h.points.dorj,Vector3(.56,1.82,.44),"dorj",2)
func save():
	if qa or not playing or lock!="": return
	s.pos=[p.position.x,max(.02,p.position.y),p.position.z]
	s.pitch=p.cam.rotation.x
	s.yaw=p.rotation.y
	if not Archive.write(s): notify("Хадгалах боломжгүй байна.")
func play():
	view.leave(self)
	for t in frozen_tweens:
		if t.is_valid(): t.play()
	frozen_tweens.clear()
	visitor.animation.speed_scale=1.
	if ui.layout=="visitor":
		sound.stop_voice()
		visitor.spoken=0
	p.cam.current=true
	ui.clear("play")
	sound.pause_all(false)
	visitor.frozen=false
	show_task=7.
func target_id():
	var id=["door","note","radio","door","fuse","window","portrait","radio","wardrobe","door"][s.phase]
	if s.phase==1 and "note" in s.flags: id="stove" if "stove" not in s.flags else "window"
	return id
func hint():
	if s.phase==1:
		if "note" not in s.flags: return "Радионы дэргэд эмээгийн захиа байна. Очоод унш."
		if "stove" not in s.flags: return "Гал бөхөх нь. Зуухандаа нүүрс нэм."
		return "Үүдний хажуугийн цонхоор гадагш хар."
	if s.phase==4: return "Тог тасарлаа. [%s] Гар чийдэнгээ асаагаад агуулах руу ор."%keytext("light") if not p.torch.visible else "Агуулахын ханан дээрх цахилгааны самбарыг шалга."
	return HINTS[s.phase]
func notify(message,duration=4.):
	ui.caption(message)
	caption_time=duration
func remember(key):
	if key not in s.evidence: s.evidence.append(key)
func flag(key):
	if key not in s.flags: s.flags.append(key)
func advance(phase):
	s.phase=phase
	director.wait=randf_range(21,39)
	h.apply_state(s)
	show_task=9.
	save()
func prepare():
	if s.phase==1 and "note" in s.flags and "stove" in s.flags and "window" in s.flags:
		s.on=true
		s.freq=94
		advance(2)
		sound.play("click",h.points.radio)
		notify("00:00     •     Радио өөрөө аслаа. Хэн нэгэн ярьж байх шиг байна.",6.)
		stress=.53
	else: save()
func keytext(k):
	return OS.get_keycode_string(int(opt.bindings[k]))
func _physics_process(d):
	if ui.layout=="play" and film.shot=="" and lock not in ["cross","arrive","end"]:
		p.walk(d,opt)
func _process(d):
	look_time+=d
	stress=move_toward(stress,0.,d*.32)
	ui.post.set_shader_parameter("stress",stress+(.11*s.tension if playing else 0.))
	visitor.lip=sound.amplitude()
	visitor.watching=ui.layout=="visitor"
	if visitor.watching:
		var mouse=get_viewport().get_mouse_position()
		visitor.pointer=((mouse-Vector2(332,245))/Vector2(550,324)).clamp(Vector2(-1,-1),Vector2.ONE)
	h.reflection.render_target_update_mode=SubViewport.UPDATE_ALWAYS if view.item=="mirror" or p.room()=="bath" else SubViewport.UPDATE_DISABLED
	visitor.target=lens.global_position if lens.current else p.cam.global_position
	if ui.layout=="visitor" and opt.motion:
		lens.position.y=1.57+.0025*sin(look_time*1.26)
	if not playing and ui.layout=="title":
		lens.rotation.y=title_yaw+(.005*sin(look_time*.23) if opt.motion else 0.)
	if ui.layout in ["pause","settings","keys","rebind","restart"]: return
	sound.mix_scene(d,s,p.room(),ui.layout=="play" and p.held("listen"),timer>0 or ui.layout=="visitor",not playing,director.at_rest>0)
	if ui.layout=="inspect":
		view.tick(self,d)
		return
	if ui.layout!="play": return
	if film.shot!="":
		var intro=film.shot=="opening"
		film.tick(self,d)
		if intro: return
	s.time+=d
	s.fuel=max(0.,s.fuel-d*.045)
	s.temp=move_toward(s.temp,19. if s.fuel>0 else 6.,d*.037)
	if p.torch.visible:
		s.battery=max(0.,s.battery-d*.19)
		if s.battery<=0:
			p.torch.visible=false
			notify("Гар чийдэнгийн зай дууслаа. Агуулахад нөөц зай бий.")
	if caption_time>0:
		caption_time-=d
		if caption_time<=0: ui.caption("")
	if call_due>0 and lock=="":
		call_due-=d
		if call_due<=0 and "call" not in s.evidence:
			sound.play("ring",h.points.phone,-9,"Foley")
			notify("Утас дуугарч байна. Зурагтын хажууд байгаа утсыг ав.",6)
	show_task-=d
	focus=p.subject()
	if focus=="dorj" and not visitor.visible: focus=""
	var listen=p.held("listen")
	ui.task.text=hint() if lock=="" else ""
	ui.marker.text=("2007.01.%s    "%("13" if s.phase<2 else "14"))+TIMES[s.phase]
	ui.prompt.text=""
	if lock=="" and focus!="":
		var act={"window":"Цонхоор харах","small_window":"Цонхоор харах","note":"Захиа унших","diary":"Дэвтэр дэлгэх","stove":"Нүүрс нэмэх","fridge":"Хөргөгч онгойлгох","wardrobe":"Чагнах" if s.phase==8 else "Шүүгээ нээх","radio":"Радио тааруулах","tape":"Хуурцаг сонсох","tv":"Зурагт унтраах" if s.television else "Зурагт асаах","phone":"Утас авах","cells":"Зай солих","dorj":"Ярилцах","fuse":"Самбар шалгах"}
		act.door="Гэрт орох" if s.phase==0 else ("Ярилцах" if s.phase==3 else ("Түгжээ тайлах" if s.locked else "Хаалга түгжих"))
		var right="Дурангаар харах" if focus=="door" and s.phase!=0 else ("Цонхоор харах" if focus in ["window","small_window"] else "Ойроос харах")
		ui.prompt.text="[ %s ]   %s     ·     [ %s ]   %s"%[keytext("use"),act.get(focus,NAMES.get(focus,focus)),keytext("inspect"),right]
		if focus in ["window","small_window"]: ui.prompt.text="[ %s / %s ]   Цонхоор харах"%[keytext("use"),keytext("inspect")]
	elif lock=="archive": ui.prompt.text="[ Space ]   Цааш      [ "+keytext("use")+" ]   Зогсоох"
	elif lock!="" and waiting.size()>0: ui.prompt.text="[ Space ]   Цааш"
	elif listen: ui.prompt.text="Чимээ чагнах     ·     "+direction()
	var where=h.points[target_id()]
	if s.phase==4 and p.room()!="store": where=Vector3(3.57,1.35,2.47)
	if s.phase==8 and p.room()!="bed": where=Vector3(-3.57,1.35,-1.6)
	ui.frame_hud(keytext("listen"),lock=="" and (opt.waypoint or listen),p.cam,where,listen,keytext("journal"))
	if timer>0:
		timer-=d
		if timer<=0: progress()
	var ev=director.tick(d,s,p.room(),lock!="" or caption_time>0)
	if ev!="": scare(ev)
	if opt.flicker and s.power: h.bulb.light_energy=1.31+.034*sin(look_time*16.)+stress*.16*sin(look_time*9.)
	else: h.bulb.light_energy=1.31
func direction():
	var id=["door","note","radio","door","fuse","window","portrait","radio","wardrobe","door"][s.phase]
	if s.phase==1 and "note" in s.flags: id="stove" if "stove" not in s.flags else "window"
	var rel=p.to_local(h.points[id])
	if rel.z>abs(rel.x): return "Ард"
	if abs(rel.x)>abs(rel.z)*.54: return "Зүүн талд" if rel.x<0 else "Баруун талд"
	return "Урд"
func foley(k):
	if k=="step": sound.step(visitor.position,"yard" if visitor.position.z>4.5 else "living")
	elif k=="knock": sound.play("knock0",h.points.door,-4,"Horror")
	else: sound.play("cloth",visitor.position,-13)
func scare(k):
	var pos=p.global_position+p.basis.z*1.16+Vector3.UP*1.45
	match k:
		"dog": sound.play("dog",Vector3(-7,1,8),-7,"Ambience")
		"creak": sound.play("creak",h.points.wardrobe,-14,"Horror")
		"scratch": sound.play("scratch",h.points.window,-15,"Horror")
		"breath": sound.play("breath",pos,-21,"Horror")
		"wire": stress=.43
		"steps":
			var a=sound.play("step2",pos,-12,"Horror",.72)
			if a: create_tween().tween_property(a,"position",pos+p.basis.x*2.,.72)
func _input(e):
	if film.shot=="opening":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_SPACE,KEY_ESCAPE,KEY_ENTER]: film.finish(self)
		return
	if ui.layout=="inspect":
		view.input(self,e)
		return
	if e is InputEventMouseMotion and ui.layout=="play" and lock not in ["cross","arrive","end"]:
		p.aim(e.relative,opt.sensitivity)
	if not e is InputEventKey or not e.pressed or e.echo: return
	var k=e.physical_keycode if e.physical_keycode else e.keycode
	if rebind!="":
		if k!=KEY_ESCAPE and k not in [KEY_ENTER,KEY_SPACE]:
			for name1 in opt.bindings:
				if opt.bindings[name1]==k: opt.bindings[name1]=opt.bindings[rebind]
			opt.bindings[rebind]=k
		rebind=""
		key_menu()
		return
	if k==KEY_F11:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
		return
	if k==KEY_ESCAPE:
		if ui.layout=="play":
			if film.shot!="": film.finish(self)
			pause_menu()
		elif ui.layout=="pause": play()
		elif ui.layout not in ["title","ending"]: action("back")
		return
	if ui.layout!="play":
		if k==KEY_UP: ui.nav(-1)
		if k==KEY_DOWN: ui.nav(1)
		if k in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: ui.accept()
		if ui.layout=="journal" and k==opt.bindings.journal: play()
		elif ui.layout=="radio" and k in [KEY_A,KEY_D]: adjust("tune",-1 if k==KEY_A else 1)
		elif k in [KEY_LEFT,KEY_RIGHT] and ui.selected>=0: adjust(ui.entries[ui.selected][1],-1 if k==KEY_LEFT else 1)
		return
	if k==opt.bindings.light:
		p.torch.visible=not p.torch.visible and s.battery>0
		sound.play("click",null,-19,"UI")
	if lock!="":
		if k==opt.bindings.use and lock=="archive":
			waiting.clear()
			progress()
		if k==KEY_SPACE and lock in ["first","second","audio","final","archive"]: progress()
		return
	if k==opt.bindings.journal:
		log_page=0
		journal()
	elif k==opt.bindings.use and focus!="": interact(focus)
	elif k==opt.bindings.inspect and focus!="": inspect(focus)

func inspect(id):
	if not view.ANGLES.has(id): return
	if id=="portrait":
		remember("original")
		if s.phase==6:
			s.on=true
			s.freq=96
			advance(7)
			stress=.49
	elif id=="note":
		flag("note")
		if "Захиа" not in s.inventory: s.inventory.append("Захиа")
	elif id=="window":
		s.curtain=false
		flag("window")
		remember("fence")
		if s.phase==5: advance(6)
	elif id=="door":
		s.checks+=1
	elif id in ["diary","fence","calendar","mirror","clock"]: remember(id)
	view.enter(self,"entry" if id=="door" and s.phase==0 else id)
	save()
func interact(id):
	director.record(id)
	sound.play("click",null,-24,"UI")
	match id:
		"door":
			s.checks+=1
			if s.phase==0:
				ui.post.set_shader_parameter("flash",1.)
				create_tween().tween_method(func(v):ui.post.set_shader_parameter("flash",v),1.,0.,.67)
				p.position=Vector3(0,.02,3.42)
				p.rotation.y=0
				p.cam.rotation.x=-.087
				s.locked=true
				advance(1)
				stress=.13
				sound.play("creak",h.points.door,-12)
				notify("Хаалгаа түгжлээ.   •   %s  Тэмдэглэл     %s  Гар чийдэн     %s  Чагнах"%[keytext("journal"),keytext("light"),keytext("listen")],7)
			elif s.phase==3:
				visitor_menu(visitor_line)
			else:
				s.locked=not s.locked
				notify("Түгжлээ." if s.locked else "Түгжээг тайлав. Гадаа хүн алга.")
		"stove":
			s.fuel=100.
			flag("stove")
			sound.play("ember",h.points.stove,-12)
			h.apply_state(s)
			notify("Зуухандаа нүүрс нэмлээ.")
			prepare()
		"window","small_window":
			sound.play("cloth",h.points[id],-24)
			inspect(id)
		"dorj": sequence(["inside"],"audio")
		"fuse":
			if s.power: inspect(id)
			else:
				ui.card("fuse","Цахилгааны самбар","Самбар дээр эмээгийн бичсэн зурвас байна.\n«Захын хоёрыг нь эхэлж өргөөрэй. Дараа нь голын улааныг нь.»")
				ui.row=390
				for key in ["left","right","main"]:
					ui.option(("✓   " if key in s.flags else "      ")+{"left":"Зүүн  /  Залгуур","right":"Баруун  /  Үүд","main":"Гол  /  Улаан"}[key],"switch_"+key)
				ui.option("Буцах","back")
		"radio": radio()
		"phone":
			remember("call")
			sequence(["call"],"audio")
		"tv":
			s.television=not s.television
			h.apply_state(s)
			notify("Суваг алга." if s.television else "Зурагтаа унтраалаа.")
		"cells":
			s.battery=100.
			notify("Гар чийдэнгийн зайг солив.")
			save()
		"tape":
			ui.card("tape","Соронзон хальс","Хуурцаг дээр эмээгийн бичгээр «Манай дөрөв» гэжээ. Нөгөө талд нь миний бичиг байна.")
			ui.option("А   /   Манай дөрөв","sideA")
			ui.option("Б   /   Маргааш","sideB","sideA" in s.evidence)
			ui.option("Буцах","back")
		"wardrobe":
			if s.phase==8: sequence(["last" if s.choice=="in" else "lastOut"],"final")
			else: inspect(id)
		_: inspect(id)
func radio(index=0):
	var desc="Зөвхөн шуугиан сонсогдоно."
	if s.freq==90: desc="Намуухан хөгжим эгшиглэнэ."
	if s.freq==96: desc="Шөнө дундын яриа   /   Дохио тод байна." if s.phase>=2 else "Нэвтрүүлэг шөнө дунд эхэлнэ."
	if s.freq==101: desc="Хуучин нэвтрүүлгүүдийн сан. Гэр дотроос сэжүүр олбол зарим бичлэгийг сонсох боломжтой."
	if s.freq==103: desc="Зар мэдээ   /   Дэнжийн эцэс"
	ui.tune(s,desc if s.on else "Радио унтарсан байна.")
	ui.choose(index)
func broadcast():
	play()
	if s.freq==101:
		archive_menu()
	elif s.freq==103:
		remember("signal")
		sequence(["news"],"audio")
	elif s.freq==96 and s.phase==2: sequence(series("first"),"first")
	elif s.freq==96 and s.phase==7:
		var ids=["insideRadio" if s.choice=="in" else "outsideRadio"]
		if s.checks>=3: ids.push_front("checks")
		sequence(ids+series("second"),"second")
	elif s.freq==96 and s.phase>=3: sequence(series("first"),"audio")
	else: notify("Аялгуу нь танил юм." if s.freq==90 else "Нэвтрүүлэг алга.   •   96.0 MHz")
func series(prefix):
	var result=[]
	for id in lines:
		if id.begins_with(prefix+"_"): result.append(id)
	return result
func sequence(ids,after):
	lock=after
	waiting=ids.duplicate()
	progress()
func progress():
	sound.stop_voice()
	timer=0.
	if waiting.size()>0:
		var id=waiting.pop_front()
		var line=lines[id]
		var pos=h.points.radio
		var vol=s.volume
		if id in ["last","lastOut","call","inside"] or id.begins_with("side"):
			pos=h.points.wardrobe if lock=="final" else (h.points.phone if id=="call" else (visitor.position+Vector3.UP if id=="inside" else h.points.tape))
			vol=1.
		if id=="inside": visitor.speak(line.mood,line.seconds)
		sound.say(line,pos,false,vol)
		timer=line.seconds+.61
		if is_instance_valid(sound.voice) and sound.stream(id)!=null: timer=max(timer,sound.voice.stream.get_length()+.31)
		notify(line.speaker+"   /   "+line.text,timer-.29)
		s.history.append(id)
		return
	var was=lock
	if film.shot!="": film.finish(self)
	lock=""
	ui.caption("")
	match was:
		"first":
			visitor.travel(Vector3(0,0,10.93),Vector3(0,0,5.39),4.2,"arrive")
			director.at_rest=3.6
			lock="arrive"
			timer=5.18
			film.begin(self,"arrive")
			notify("Цасан дээр хөлийн чимээ гарлаа.",3.7)
		"arrive":
			visitor.travel(visitor.position,Vector3(0,0,5.65),.62,"step_back")
			s.locked=true
			call_due=9.
			advance(3)
			notify("Хаалга тогшлоо. Үүдэнд хүн байна.",5)
		"cross":
			h.door.rotation.y=0
			s.locked=true
			if s.choice=="in": seat_guest()
			else: visitor.visible=false
			s.power=false
			s.on=false
			advance(4)
			sound.play("buzz",h.points.fuse,-10,"Horror",.68)
			stress=.86
			notify("Тог тасрав.   [ %s ]   Гар чийдэн     •     Үүдний дэргэдэх агуулахыг шалга."%keytext("light"),6)
		"second":
			advance(8)
			director.at_rest=4.
			sound.play("knock2",h.points.wardrobe,-3,"Horror",.78)
			notify("Гурав дахь удаагаа тогшлоо. Унтлагын өрөөний шүүгээн дотроос…",7)
			stress=.9
			if visitor.visible: visitor.behavior.mood="wrong"
		"final":
			ui.card("choice","Шүүгээний цаана",lines.last.text if s.choice=="in" else lines.lastOut.text)
			ui.row=390
			ui.option("Шүүгээний хаалгыг нээх","open")
			ui.option("Дуугүй сууж, үүр цайхыг хүлээх","wait")
			ui.option("Холдох","back")
		"archive":
			save()
			archive_menu()
		"end": ending(s.result)
		_: save()
func visitor_menu(id,voice=true):
	visitor_line=id
	var line=lines[id]
	lens.position=Vector3(0,1.57,4.735)
	lens.look_at(Vector3(0,1.574,5.65))
	lens.fov=49
	lens.current=true
	ui.card("visitor","Дорж гуай",line.text,"Х А А Л Г А Н Ы   Д У Р А Н     /     00:12")
	if voice:
		sound.say(line,visitor.position+Vector3.UP*1.5,true)
		visitor.speak(line.mood,line.seconds)
		s.history.append(id)
	ui.row=342
	ui.pitch=35
	for k in guest.questions:
		if guest.requires.has(k) and guest.requires[k] not in s.evidence: continue
		ui.option(("✓  " if k in s.questions else "")+guest.questions[k],"ask_"+k)
	if s.questions.size()>=2:
		ui.option("Хаалгаа тайлж оруулах","admit")
		ui.option("Уучлаарай, та буцсан нь дээр байх.","reject")
	else: ui.option("Шийдэхээсээ өмнө хоёр зүйл лавлая.","",false)
	ui.option("Түр хүлээгээрэй.   /   Гэрээ шалгах","back")
func decide(key):
	visitor.behavior.trust+=1 if key=="admit" else -1
	s.choice="in" if key=="admit" else "out"
	s.trust=visitor.behavior.trust
	var line=lines[key]
	ui.card("visitor","Дорж гуай",line.text,"Ү Ү Д     /     00:13")
	sound.say(line,visitor.position+Vector3.UP*1.5,true)
	visitor.speak(line.mood,line.seconds)
	s.history.append(key)
	ui.row=540
	ui.option("Хаалга нээх" if key=="admit" else "Холдох","cross")
func crossing():
	play()
	lock="cross"
	timer=3.9
	p.position=Vector3(.93,.02,2.38)
	p.look_at(Vector3(0,p.position.y,4.8))
	p.cam.rotation.y=0
	p.cam.rotation.z=0
	p.cam.rotation.x=-.073
	if s.choice=="in":
		sound.play("creak",h.points.door,-12)
		var t=create_tween()
		t.tween_property(h.door,"rotation:y",1.56,.48)
		t.tween_interval(2.85)
		t.tween_property(h.door,"rotation:y",0.,.47)
		visitor.travel(visitor.position,Vector3(-.04,0,3.5),2.58,"enter")
		var move=create_tween()
		move.tween_interval(2.59)
		move.tween_property(visitor,"position",Vector3(-1.18,0,3.07),1.15)
	else:
		visitor.rotation.y=0.
		film.begin(self,"out")
		visitor.travel(visitor.position,Vector3(0,0,10.97),3.6,"leave")
func ending(id):
	film.finish(self)
	playing=false
	if id not in ENDINGS: id="empty"
	if id not in opt.endings:
		opt.endings.append(id)
		if not qa: Archive.write(opt,Archive.PREFS)
	ui.post.set_shader_parameter("flash",.68)
	ui.card("ending",ENDINGS[id][0],ENDINGS[id][1],"2007.01.14     /     07:19     •     НЭГДҮГЭЭР ШӨНӨ ДУУСАВ")
	ui.label("Дараагийн өгүүллэг     /     Хоосон суудал",121,477,750,42,22,ui.gold)
	ui.row=552
	ui.option("Нээсэн төгсгөл   •   %d / 3"%opt.endings.size(),"nights")
	ui.option("Үндсэн цэс","title")

const OPTION_LABELS={"volume":"Ерөнхий дуу","voices":"Ярианы дуу","effects":"Орчны чимээ, хөгжим","guides":"Яриаг дуурайсан авиа","compress":"Огцом чангардаг дууг намсгах","waypoint":"Зорилгын тэмдэг харуулах","sensitivity":"Хулганы мэдрэмж","size":"Хадмалын үсгийн хэмжээ","quality":"Дүрсний чанар","light":"Гэрэлтүүлэг","distortion":"Дүрсний гажилт","motion":"Камерын хөдөлгөөн, завсрын үзэгдэл","flicker":"Гэрэл анивчих"}
const KEY_LABELS=["Урагш","Хойш","Зүүн","Баруун","Хурдан алхах","Суух","Ашиглах","Гар чийдэн","Ойроос харах","Тэмдэглэл","Чагнах"]
func settings_menu(index=0):
	ui.card("settings","Тохиргоо","","◀   /   ▶     ӨӨРЧЛӨХ      •      ENTER     СОНГОХ")
	ui.pitch=32
	ui.row=172
	for k in OPTION_LABELS:
		var val=opt[k]
		var show=""
		if val is bool: show="Асаалттай" if val else "Унтраалттай"
		elif k=="quality": show=["Бага","Дунд","Өндөр"][val]
		elif k=="size": show=str(val)
		else: show="%d %%"%roundi(val*100)
		ui.setting(OPTION_LABELS[k],k,show,opt[k])
	ui.option("Удирдлагын товч солих","keys")
	ui.option("Хадгалаад буцах","back")
	ui.choose(index)
func key_menu():
	ui.card("keys","Товчлуур солих")
	ui.row=185
	ui.pitch=36
	var i=0
	for key in Archive.KEYS:
		ui.option(KEY_LABELS[i]+"      /      "+keytext(key),"bind_"+key)
		i+=1
	ui.option("Буцах","settings")
func adjust(key,sign1):
	if key=="tune":
		s.freq=88+posmod(s.freq-88+sign1,21)
		h.apply_state(s)
		sound.play("click",null,-22,"UI")
		radio()
	if key=="gain":
		s.volume=clamp(s.volume+sign1*.1,0.,1.)

		radio(1)
	if key.begins_with("opt_"):
		var k=key.substr(4)
		if opt[k] is bool: opt[k]=not opt[k]
		elif k=="size": opt[k]=17+posmod(opt[k]-17+sign1,14)
		elif k=="quality": opt[k]=posmod(opt[k]+sign1,3)
		else:
			var low=.2 if k=="sensitivity" else (.65 if k=="light" else 0.)
			var high=3. if k=="sensitivity" else (1.6 if k=="light" else 1.)
			var v=snappedf(opt[k]+sign1*.05,.01)
			opt[k]=clampf(v,low,high)
		apply_options()
		settings_menu(ui.selected)
func pause_menu():
	ui.card("pause","Түр зогсоов")
	visitor.frozen=true
	visitor.animation.speed_scale=0.
	if frozen_tweens.is_empty(): frozen_tweens=get_tree().get_processed_tweens().filter(func(t):return t.is_running())
	for t in frozen_tweens: t.pause()
	sound.pause_all(true)
	ui.option("Үргэлжлүүлэх","play")
	ui.option("Тоглоомоо хадгалах","save",lock=="")
	ui.option("Сүүлд хадгалснаас эхлэх","load",Archive.resume()!=null and lock=="")
	ui.option("Тохиргоо","settings")
	ui.option("Шөнийг дахин эхлүүлэх","new",lock=="")
	ui.option("Үндсэн цэс","title",lock=="")
func journal():
	var evidence=[]
	for key in s.evidence:
		evidence.append({"sideA":"А тал","sideB":"Б тал","call":"Ээжийн дуудлага","signal":"Зар мэдээ","original":"Дөрвүүлээ авахуулсан зураг"}.get(key,NAMES.get(key,key)))
	var text=hint()+"\n\n"+", ".join(s.inventory)+"\nГэр  %d °C    /    Нүүрс  %d %%    /    Зай  %d %%"%[s.temp,s.fuel,s.battery]
	text+="\n\nОлсон сэжүүр\n"+("  ·  ".join(evidence) if evidence.size()>0 else "Одоогоор алга.")
	if "calendar" in s.evidence or "diary" in s.evidence: text+="\nАрхив   /   101.0 MHz"
	if "note" in s.flags: text+="\n\n«Шөнө дундаас хойш хүн тогшвол хаалгаа шууд тайлж болохгүй шүү.»"
	var pages=ceili(s.history.size()/2.)
	if log_page>0:
		text=""
		for id in s.history.slice((log_page-1)*2,log_page*2):
			if lines.has(id): text+=lines[id].speaker+"\n"+lines[id].text+"\n\n"
	ui.card("journal","Тэмдэглэл     /     "+TIMES[s.phase],text,"Т Э М Ү Ү Л Э Н      •      %02d   /   %02d"%[log_page+1,pages+1])
	ui.row=545
	ui.pitch=36
	if pages>0:
		ui.option("Дараагийн хуудас","next")
		ui.option("Өмнөх хуудас","prev")
	ui.option("Хаах","back")
func nights():
	ui.card("nights","Шөнүүд","","ТОГЛОХ БОЛОМЖТОЙ     /     01")
	for i in stories.size():
		ui.option("%02d       %s"%( [i+1,stories[i][0]] )+("     ·     Тун удахгүй" if i else ""),"new",i==0)
	var seen=[]
	for id in opt.endings: seen.append(ENDINGS[id][0].capitalize())
	ui.label("Төгсгөл    %d / 3      "%seen.size()+"    ·    ".join(seen),121,503,720,43,19,ui.gold)
	ui.row=589
	ui.option("Буцах","title")
func action(key):
	var mode=ui.layout
	sound.play("click",null,-25,"UI",randf_range(.9,1.1))
	if key.begins_with("lower|"):
		adjust(key.substr(6),-1)
		return
	if key.begins_with("setbar|"):
		var bits=key.split("|")
		var k=bits[1]
		var amount=clampf(float(bits[2]),0.,1.)
		if opt[k] is bool: opt[k]=not opt[k]
		else:
			match k:
				"quality": opt[k]=roundi(amount*2.)
				"size": opt[k]=17+roundi(amount*13.)
				"sensitivity": opt[k]=snappedf(.2+2.8*amount,.05)
				"light": opt[k]=snappedf(.65+.95*amount,.05)
				_: opt[k]=snappedf(amount,.05)
		apply_options()
		settings_menu(ui.selected)
		return
	if key.begins_with("reel"):
		play()
		flag(key)
		sequence(series(key),"archive")
		return
	if key.begins_with("ask_"):
		var id=key.substr(4)
		if id not in s.questions:
			s.questions.append(id)
			s.trust+=-1 if id in ["badge","gate"] else 1
		visitor.behavior.trust=s.trust
		visitor.behavior.fear=min(.5,.07*s.questions.size())
		visitor_menu(id)
		return
	if key.begins_with("bind_"):
		rebind=key.substr(5)
		ui.card("rebind","Товчоо дарна уу","Esc   /   Цуцлах")
		return
	if key.begins_with("switch_"):
		var side=key.substr(7)
		if side=="main":
			if "left" in s.flags and "right" in s.flags:
				s.power=true
				play()
				advance(5)
				sound.play("glass",h.points.window,-4,"Horror")
				notify("Дахиад тогшлоо. Энэ удаа цонхны шил доргилоо.",5)
				stress=.73
			else:
				ui.card("info","Самбар","Захын хоёр бариулыг түрүүлж өргөх хэрэгтэй.")
				ui.option("Дахин үзэх","fuse")
		else:
			flag(side)
			interact("fuse")
		return
	if key.begins_with("opt_") or key in ["tune","gain"]:
		adjust(key,1)
		return
	match key:
		"new":
			ui.card("restart","Гурав дахь тогшилт","Улаанбаатар, 2007 оны өвөл. Тэмүүлэн талийгаач эмээгийнхээ гэрт ганц хонохоор иржээ.\n\nГашуудал, хагацлын тухай энэ түүхэд түгшүүр төрүүлэх чимээ гарч, дүрс үе үе гажна. Тохиргооноос дуу, дүрсний нөлөөг багасгаж болно.","Н Э Г Д Ү Г Э Э Р   Ш Ө Н Ө")
			ui.label("WASD   Алхах      E   Ашиглах      R   Ойроос харах      Tab   Тэмдэглэл\nF   Гар чийдэн      Q   Чагнах      Shift   Хурдлах      Ctrl   Суух",121,400,773,80,19,ui.gold)
			ui.row=538
			ui.option("Шинээр эхлэх   ·   Өмнөх хадгалалт устана" if Archive.resume()!=null else "Эхлэх","start")
			ui.option("Буцах","back")
		"start": start()
		"load": start(true)
		"play": play()
		"save":
			play()
			save()
			notify("Тоглоомыг хадгаллаа.")
		"title": title()
		"settings": settings_menu()
		"keys": key_menu()
		"credits":
			ui.card("credits","Бүтээгчид","MIDNIGHT WHISPERS    /    ШӨНӨ ДУНДЫН ЯРИА\n\nNoirTuruu67   •   Төслийн санаа\nCodex   •   Зохиол, код, дууны загвар\nOpenAI ImageGen   •   Зураг, хээ\nGodot Engine   •   MIT лиценз\n\nЭнэ хувилбарт түр дуу, монгол хадмал ашиглав.")
			ui.row=587
			ui.option("Буцах","back")
		"nights": nights()
		"exit":
			set_process(false)
			set_process_input(false)
			sound.queue_free()
			await get_tree().create_timer(.18).timeout
			get_tree().quit()
		"back":
			if mode=="archive": radio()
			elif mode=="keys": settings_menu()
			elif mode=="settings":
				if not qa: Archive.write(opt,Archive.PREFS)
				if playing: pause_menu()
				else: title()
			elif mode=="restart" and playing: pause_menu()
			elif mode=="visitor" and s.choice!="": crossing()
			elif playing:
				play()
				prepare()
			else: title()
		"next","prev":
			log_page=posmod(log_page+(1 if key=="next" else -1),ceili(s.history.size()/2.)+1)
			journal()
		"toggle":
			s.on=not s.on
			radio(2)
		"listen": broadcast()
		"fuse": interact("fuse")
		"sideA","sideB":
			play()
			remember(key)
			sequence(series("sideA") if key=="sideA" else ["sideB"],"audio")
		"admit","reject": decide(key)
		"cross": crossing()
		"open","wait":
			s.result=Archive.outcome(s,key=="open")
			play()
			advance(9)
			lock="end"
			timer=3.25
			director.at_rest=3.4
			sound.play("creak" if key=="open" else "breath",h.points.wardrobe,-16)
			if key=="open": h.swing("wardrobe",true)
			film.begin(self,"final")

func archive_menu():
	ui.card("archive","Шөнийн архив","Эмээ маань эдгээр нэвтрүүлгийг бичиж авчээ. Гэр дотроос сэжүүр олж, бичлэг бүрийг сонсож болно.","101.0   MHz     /     1990 — 2006")
	ui.row=309
	for i in range(1,7):
		var found=REELS[i] in s.evidence
		var key="reel"+str(i)
		var text=stories[i][0] if found else "Хайх зүйл    ·    "+CLUES[i]
		ui.option(("✓    " if key in s.flags else "%02d    "%i)+text,key,found)
	ui.option("Радио руу буцах","back")
