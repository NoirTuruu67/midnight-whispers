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
	center=label("·",619,337,42,40,30,ivory,hud)
	center.horizontal_alignment=1
	task=label("",34,26,1000,46,19,"e3cfaf",hud)
	prompt=label("",230,416,820,48,23,ivory,hud)
	prompt.horizontal_alignment=1
	marker=label("",870,28,370,33,17,"e3cfaf",hud)
	marker.horizontal_alignment=2
	subtitle=label("",133,536,1014,150,23,ivory,hud)
	subtitle.horizontal_alignment=1
	subtitle.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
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
	post.set_shader_parameter("eye",.76 if kind=="visitor" else 0.)
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if hud.visible else Input.MOUSE_MODE_VISIBLE
func main(saved):
	clear("title")
	label("MIDNIGHT",78,55,650,96,92,"d8c3b4",panel,true)
	label("WHISPERS",112,136,650,96,91,"d8c3b4",panel,true)
	label("Ш Ө Н Ө   Д У Н Д Ы Н   Я Р И А",119,240,670,42,22,"cba788",panel,true)
	rect(101,309,53,2,"a74030")
	rect(155,309,291,1,"9c775360")
	x=98
	width=333
	pitch=45
	row=343
	for a in [["Шинээр эхлэх","new"],["Үргэлжлүүлэх","load"],["Шөнүүд","nights"],["Тохиргоо","settings"],["Бүтээгчид","credits"],["Гарах","exit"]]:
		option(a[0],a[1],a[1]!="load" or saved)
	label("01     /     07                                      96.0  MHz",102,659,491,26,14,"ad9380")
func card(kind,title,body="",tag="Ш Ө Н Ө   Д У Н Д Ы Н   Я Р И А"):
	clear(kind)
	var journal=kind=="journal"
	var narrow=kind=="visitor"
	var left=646 if narrow else 85
	var w=600 if narrow else 835
	rect(0,0,1280,720,"09070922" if narrow else "0707088a")
	rect(left,41,w,638,"0e0c0bf1" if not journal else "c6b38fff")
	x=left+35
	width=w-70
	rect(x,103,width,1,"946c4499")
	label(tag,x,57,width,39,15,gold if not journal else "673725")
	label(title,x,115,width,61,34 if narrow else 40,ivory if not journal else "372014",panel,true)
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
	b.text="  "+caption
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode=Control.FOCUS_NONE
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.position=Vector2(x,row)
	b.size=Vector2(width,pitch-2)
	b.disabled=not enabled
	b.add_theme_font_override("font",serif if layout=="title" else plain)
	b.add_theme_font_size_override("font_size",28 if layout=="title" else (18 if pitch<37 else 21))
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
			if generation==epoch: picked.emit(key))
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
		style.bg_color=Color("78231cca") if n==selected else Color.TRANSPARENT
		style.border_width_left=2
		style.border_color=Color("c27048") if n==selected else Color.TRANSPARENT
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
	subtitle.text=value
	subtitle.size=Vector2(1014,150)
	subtitle.add_theme_font_size_override("font_size",size)
	subtitle.add_theme_constant_override("outline_size",6)
	subtitle.add_theme_color_override("font_outline_color",Color("080709e0"))
func tune(s,desc):
	card("radio","Хүлээн авагч",desc,"БҮХ ДОЛГИОНЫ РАДИО     /     FM")
	var a=x
	rect(a,298,width,71,"30281e")
	for i in range(101):
		var u=a+20+i*(width-40)/100.
		rect(u,310,1,19 if i%5==0 else 8,"e0bb7c")
		if i%10==0: label(str(88+int(i/5)),u-9,333,41,24,15,"e4c394")
	rect(a+19+(s.freq-88)*(width-40)/20.,296,3,77,"d65732")
	row=390
	option(("◀     %d.0 MHz     ▶" % s.freq)+"          A / D   ·   Давтамж","tune")
	option("Дууны хүч     %d %%        ◀   /   ▶"%roundi(s.volume*100),"gain")
	option("Унтраах" if s.on else "Асаах","toggle")
	option("Сонсох","listen",s.on)
	option("Буцах","back")
