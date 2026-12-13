extends RefCounted
var elapsed=0.
var shot=""
var length=0.
var title
var sub
var track
func begin(g,id):
	if not g.opt.motion: return
	shot=id
	elapsed=0.
	length={"opening":6.8,"arrive":5.12,"out":3.75,"final":3.13}[shot]
	g.lens.current=true
	g.ui.hud.visible=false
	g.ui.post.set_shader_parameter("bars",.087)
	g.ui.post.set_shader_parameter("eye",1. if shot=="out" else 0.)
	track=g.ui.label("Space    Алгасах" if shot=="opening" else "",1074,657,200,54,16,"cebc9d")
	title=g.ui.label("",87,448,1130,71,49,"fff0d2",g.ui.panel,true)
	sub=g.ui.label("",90,416,1100,32,18,"fcbd75")
	for l in [title,sub]: g.ui.shadow(l)
	if shot=="opening":
		title.text="Гурав дахь тогшилт"
		sub.text="Н Э Г Д Ү Г Э Э Р   Ш Ө Н Ө      /      УЛААНБААТАР     •     2007.01.13"
	if shot=="arrive": sub.text="Цасан дээр хэн нэгний хөлийн чимээ ойртлоо."
	tick(g,0.)
func finish(g):
	if shot=="": return
	for l in [title,sub,track]:
		if is_instance_valid(l): l.queue_free()
	shot=""
	g.ui.post.set_shader_parameter("bars",0.)
	g.ui.post.set_shader_parameter("eye",0.)
	g.ui.post.set_shader_parameter("flash",0.)
	g.ui.hud.visible=g.ui.layout=="play"
	g.p.cam.current=true
	g.show_task=9.
func frame(g,from,to,fov):
	g.lens.global_position=from
	g.lens.look_at(to)
	g.lens.fov=fov
func tick(g,d):
	elapsed+=d
	var t=clamp(elapsed/length,0.,1.)
	var u=smoothstep(0.,1.,t)
	var opacity=smoothstep(.04,.19,t)*(1.-smoothstep(.77,.97,t))
	sub.modulate.a=opacity
	title.modulate.a=opacity
	match shot:
		"opening":
			if t<.46:
				frame(g,Vector3(-4.25+u*4.,1.79,10.58),Vector3(-.39,1.72,4.54),51.-6.*u)
			else:
				frame(g,Vector3(-1.92+u*1.92,1.53,10.8-u*1.3),Vector3(0,1.55,4.56),52.+u*10.)
			g.ui.post.set_shader_parameter("flash",maxf(1.-smoothstep(0.,.13,t),1.-smoothstep(.0,.048,abs(t-.46))))
		"arrive":
			if t<.27:
				frame(g,Vector3(-.51,.996,-2.314),Vector3(-1.11,1.08,-2.884),34.-u*12.)
			else:
				var target=g.visitor.global_position+Vector3.UP*1.37
				frame(g,Vector3(2.212,1.549,4.421),target,64.-23.*u)
			g.ui.post.set_shader_parameter("flash",1.-smoothstep(.0,.041,abs(t-.27)))
		"out": frame(g,Vector3(0,1.571,4.731),Vector3(0,1.425,7.1),69.+u*12.)
		"final":
			frame(g,Vector3(-4.71,1.35,-2.613-u*.49),Vector3(-4.73,1.27,-4.416),66.-24.*u)
			g.ui.post.set_shader_parameter("flash",smoothstep(.52,.98,t))
	if t>=1.: finish(g)
