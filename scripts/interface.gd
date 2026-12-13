extends CanvasLayer
signal picked(action)
var post=ShaderMaterial.new()
var root=Control.new()
var panel=Control.new()
var hud=Control.new()
var prompt
var subtitle
var task
var center
var marker
var serif=SystemFont.new()
var plain=SystemFont.new()
var entries=[]
var selected=0
var generation=0
var layout=""
var row=0.
var x=0.
var width=0.
var pitch=0.
var size=23
var gold="c59459"
var ivory="ede1ca"
var objective
var pin
var distance
var help
var action_bg
var sub_bg
var status
var pin_text
var ash="b3a697"
func _ready():
	serif.font_names=["Georgia","Times New Roman","DejaVu Serif"]
	plain.font_names=["Segoe UI","Arial","DejaVu Sans"]
	add_child(root)
	root.size=Vector2(1280,720)
	root.mouse_filter=Control.MOUSE_FILTER_IGNORE
	post.shader=preload("res://shaders/analog.gdshader")
	var world=rect(0,0,1280,720,"ffffff",root)
	world.material=post
	for a in [hud,panel]:
		root.add_child(a)
		a.size=root.size
		a.mouse_filter=Control.MOUSE_FILTER_IGNORE
	objective=wash(29,25,738,87,"0a0909dc",hud,0.,.34)
	rect(29,25,4,87,"e5ad68",hud)
	status=label("ЗОРИЛГО",51,30,583,25,15,"f9c581",hud)
	task=label("",51,54,704,50,23,"fff5de",hud)
	task.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	task.add_theme_constant_override("line_spacing",-2)
	marker=label("",919,29,325,36,19,"fbedd6",hud)
	marker.horizontal_alignment=2
	shadow(marker)
	help=label("",35,660,570,35,17,"f5dfc1",hud)
	shadow(help)
	pin=Control.new()
	hud.add_child(pin)
	var diamond=rect(-7,-7,14,14,"ffcd77",pin)
	diamond.pivot_offset=Vector2(7,7)
	diamond.rotation=PI/4
	var core=rect(-4,-4,8,8,"241507",pin)
	core.pivot_offset=Vector2(4,4)
	core.rotation=PI/4
	pin_text=label("",-85,13,170,28,17,ivory,pin)
	pin_text.horizontal_alignment=1
	shadow(pin_text)
	pin.hide()
	center=label("•",620,339,40,40,19,"fff6da",hud)
	center.horizontal_alignment=1
	shadow(center)
	action_bg=wash(365,427,550,49,"0b0908ed",hud)
	prompt=label("",215,427,850,49,22,"fff0d5",hud)
	prompt.horizontal_alignment=1
	sub_bg=wash(111,526,1058,148,"090807db",hud)
	subtitle=label("",134,524,1012,150,23,ivory,hud)
	subtitle.horizontal_alignment=1
	subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_constant_override("line_spacing",-2)
	action_bg.hide()
	sub_bg.hide()
func shadow(l):
	l.add_theme_constant_override("outline_size",5)
	l.add_theme_color_override("font_outline_color",Color("090605dc"))
func wash(px,py,w,h,col,parent=panel,paper=0.,fade=0.):
	var r=rect(px,py,w,h,"ffffff",parent)
	r.material=ShaderMaterial.new()
	r.material.shader=preload("res://shaders/wash.gdshader")
	r.material.set_shader_parameter("ink",Color(col))
	r.material.set_shader_parameter("paper",paper)
	r.material.set_shader_parameter("fade",fade)
	return r
func frame_hud(key,show_pin,cam,point,highlight=false,journal_key="Tab"):
	objective.visible=task.text!=""
	status.visible=objective.visible
	status.text="ЗОРИЛГО      ·      [ "+key+" ]  ЧИГЛЭЛ ХАРАХ"
	help.text=key+"   Чиглэл харах      ·      "+journal_key+"   Тэмдэглэл"
	help.visible=subtitle.text==""
	action_bg.visible=prompt.text!=""
	var w=prompt.get_theme_font("font").get_string_size(prompt.text,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x+52.
	action_bg.size.x=w
	action_bg.position.x=640.-w*.5
	center.modulate=Color("ffd487") if action_bg.visible else Color.WHITE
	pin.visible=show_pin
	if pin.visible:
		var local=cam.to_local(point)
		var uv=cam.unproject_position(point) if local.z<-.01 else Vector2(-1. if local.x<0 else 1281.,360.)
		var arrow="◀  " if uv.x<55 else ("  ▶" if uv.x>1225 else "")
		pin.visible=highlight or uv.distance_to(Vector2(640,360))>45
		pin.position=uv.clamp(Vector2(61,143),Vector2(1219,604))
		pin_text.text=arrow+("%.1f м"%cam.global_position.distance_to(point) if highlight else "")
func rect(px,py,w,h,col,parent=panel):
	var r=ColorRect.new()
	r.color=Color(col)
	r.position=Vector2(px,py)
	r.size=Vector2(w,h)
	r.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(r)
	return r
func label(s,px,py,w,h,fs,col,parent=panel,book=false):
	var l=Label.new()
	if h==0 or h==150: l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	l.text=s
	l.position=Vector2(px,py)
	l.size=Vector2(w,h)
	l.vertical_alignment=1
	l.add_theme_font_override("font",serif if book else plain)
	l.add_theme_font_size_override("font_size",int(fs))
	l.add_theme_color_override("font_color",Color(col))
	l.add_theme_color_override("font_shadow_color",Color("050304b9"))
	l.add_theme_constant_override("shadow_offset_y",2)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l
func clear(kind):
	generation+=1
	layout=kind
	for child in panel.get_children():
		panel.remove_child(child)
		child.queue_free()
	entries.clear()
	selected=-1
	hud.visible=kind=="play"
	post.set_shader_parameter("menu",1. if kind=="title" else 0.)
	post.set_shader_parameter("eye",1. if kind=="visitor" else 0.)
	post.set_shader_parameter("talk",1. if kind=="visitor" else 0.)
	post.set_shader_parameter("bars",0.)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if hud.visible or kind=="inspect" else Input.MOUSE_MODE_VISIBLE
func main(saved):
	clear("title")
	wash(0,0,720,720,"0a08084f",panel,0.,1.)
	label("У Л А А Н Б А А Т А Р      /      2 0 0 7",83,48,545,29,15,"dbb17e")
	label("MIDNIGHT",74,80,645,87,85,"eddec8",panel,true)
	label("WHISPERS",93,155,640,91,85,"eddec8",panel,true)
	label("Ш Ө Н Ө   Д У Н Д Ы Н   Я Р И А",95,251,555,42,21,"dcb88c",panel,true)
	rect(84,310,66,2,"bf5c3e")
	rect(151,310,320,1,"af896e77")
	x=84
	width=333
	pitch=45
	row=343
	for a in [["Шинээр эхлэх","new"],["Үргэлжлүүлэх","load"],["Шөнүүд","nights"],["Тохиргоо","settings"],["Бүтээгчид","credits"],["Гарах","exit"]]:
		option(a[0],a[1],a[1]!="load" or saved)
	label("НЭГДҮГЭЭР ШӨНӨ     /     ГУРАВ ДАХЬ ТОГШИЛТ",88,654,570,33,15,"cead89")
	label("v0.2.0",1175,663,80,30,15,"b2a490")
func card(kind,title,body="",tag="Ш Ө Н Ө   Д У Н Д Ы Н   Я Р И А"):
	clear(kind)
	var journal=kind=="journal"
	var narrow=kind=="visitor"
	var left=664 if narrow else 72
	var w=595 if narrow else 852
	if not narrow:
		rect(0,0,1280,720,"05060988")
		wash(0,0,1140,720,"070607e8",panel,0.,1.)
	if journal:
		wash(left-6,44,w+7,634,"4e251b")
		wash(left,39,w,635,"e0c89f",panel,1.)
		rect(left+23,45,1,620,"96412972")
	elif narrow:
		wash(left,30,w,660,"0b0908db")
	else:
		rect(left+8,42,3,628,"c3965a69")
	x=left+34 if narrow else left+48
	width=w-73 if narrow else w-84
	rect(x,101,width,1,"97683eaa")
	rect(x,100,49,3,"bd7545")
	var eyebrow=label(tag,x,54,width,37,15,gold if not journal else "673725")
	var title_label=label(title,x,111,width,60,37 if narrow else 41,ivory if not journal else "372014",panel,true)
	if journal:
		for l in [eyebrow,title_label]: l.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	var note=label(body,x,185,width,0,(min(size,23) if kind in ["ending","credits","restart","fuse"] else size) if not journal else 20,"d8cbba" if not journal else "33241b")
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.size=Vector2(width,0)
	if narrow: note.add_theme_font_size_override("font_size",min(size,24))
	if journal: note.add_theme_color_override("font_shadow_color",Color.TRANSPARENT)
	row=338 if body!="" else 195
	pitch=41
	return note
func option(caption,key,enabled=true):
	var b=Button.new()
	b.text="   "+caption
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode=Control.FOCUS_NONE
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.position=Vector2(x,row)
	b.size=Vector2(width,pitch-2)
	b.disabled=not enabled
	b.add_theme_font_override("font",serif if layout=="title" else plain)
	b.add_theme_font_size_override("font_size",27 if layout=="title" else (19 if pitch<37 else 22))
	b.add_theme_color_override("font_color",Color("352219" if layout=="journal" else "d0bda8"))
	b.add_theme_color_override("font_hover_color",Color("fff0d9"))
	b.add_theme_color_override("font_disabled_color",Color("827468"))
	for state in ["normal","disabled","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,StyleBoxEmpty.new())
	var id=entries.size()
	var epoch=generation
	panel.add_child(b)
	entries.append([b,key])
	if enabled:
		b.pressed.connect(func():
			if generation!=epoch: return
			var local=b.get_local_mouse_position().x-b.size.x
			if key.begins_with("opt_") and local>=-333 and local<=-180:
				picked.emit("setbar|"+key.substr(4)+"|"+str(clampf((local+324.)/135.,0.,1.)))
			elif key.begins_with("opt_") and local>=-180 and local< -90:
				picked.emit("lower|"+key)
			elif key in ["tune","gain"] and local< -b.size.x*.5:
				picked.emit("lower|"+key)
			else: picked.emit(key))
		b.mouse_entered.connect(func():
			if generation==epoch: choose(id))
		if selected<0: choose(id)
	row+=pitch
	return b
func choose(i):
	if i<0 or i>=entries.size() or entries[i][0].disabled: return
	selected=i
	for n in entries.size():
		var b=entries[n][0]
		var style=StyleBoxFlat.new()
		style.bg_color=Color("813323c9") if n==selected else Color("100c0b11")
		style.border_width_left=3
		style.border_width_bottom=1 if layout not in ["title","journal"] else 0
		style.border_color=Color("e2aa64") if n==selected else (Color("c0a67923") if layout not in ["title","journal"] else Color.TRANSPARENT)
		for state in ["normal","hover","pressed"]: b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_color",Color("fff0dc" if n==selected else ("352219" if layout=="journal" else "d0bda8")))
func nav(dir):
	if entries.is_empty(): return
	for i in range(1,entries.size()+1):
		var next=posmod(selected+i*dir,entries.size())
		if not entries[next][0].disabled:
			choose(next)
			return
func accept():
	if selected>=0: picked.emit(entries[selected][1])
func caption(value):
	sub_bg.visible=value!=""
	subtitle.text=value
	subtitle.size=Vector2(1014,150)
	subtitle.add_theme_font_size_override("font_size",size)
	subtitle.add_theme_constant_override("outline_size",3)
	var height1=clampf(subtitle.get_line_count()*(size+10.)+19.,56.,169.)
	sub_bg.size.y=height1
	sub_bg.position.y=599.-height1*.5
	subtitle.add_theme_color_override("font_outline_color",Color("080709e0"))
func tune(s,desc):
	card("radio","Радио",desc,"FM      /      88 — 108 МГц")
	var a=x
	wash(a,298,width,71,"362c20",panel,1.)
	for i in range(101):
		var u=a+20+i*(width-40)/100.
		rect(u,310,1,19 if i%5==0 else 8,"e0bb7c")
		if i%10==0: label(str(88+int(i/5)),u-9,333,41,24,15,"e4c394")
	rect(a+19+(s.freq-88)*(width-40)/20.,296,3,77,"d65732")
	row=390
	option(("◀     %d.0 MHz     ▶" % s.freq)+"          A / D   ·   Долгион тааруулах","tune")
	option("Радионы дуу     %d %%        ◀   /   ▶"%roundi(s.volume*100),"gain")
	option("Унтраах" if s.on else "Асаах","toggle")
	option("Сонсох","listen",s.on)
	option("Буцах","back")

func setting(name1,key,show,value):
	var py=row
	var btn=option(name1,"opt_"+key)
	btn.add_theme_font_size_override("font_size",18)
	var amount=0.
	var meter=not value is bool
	if meter:
		match key:
			"quality": amount=value/2.
			"sensitivity": amount=(value-.2)/2.8
			"size": amount=(value-17.)/13.
			"light": amount=(value-.65)/.95
			_: amount=value
		for i in range(16):
			rect(x+width-327+i*9,py+12,6,6,"d1a262" if i<roundi(16.*amount) else "463932")
	var current=label("‹     "+show+"     ›",x+width-170,py,160,pitch-1,17,"fde8c3")
	current.horizontal_alignment=1
