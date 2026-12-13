extends "res://scripts/build.gd"
signal contact(kind)
const MOODS={
	"neutral":[0.,0.,0.,0.],"happy":[.17,.78,-.28,.91],"fear":[.84,-.33,.97,-.13],
	"anger":[-.87,-.56,-.19,.32],"sad":[.47,-.77,-.38,-.61],"suspicion":[-.52,.03,-.58,0.],
	"confused":[.68,-.34,-.09,.18],"nervous":[.39,-.12,.28,.24],"disgust":[-.42,-.61,-.7,.84],
	"forced":[-.25,.79,.41,.02],"empty":[0.,-.08,.26,-.36],"wrong":[.92,1.,.97,-.6]}
var face=ShaderMaterial.new()
var chest=Node3D.new()
var skull=Node3D.new()
var arms=[]
var legs=[]
var behavior={"trust":0,"nerves":.25,"fear":.03,"mood":"neutral","eye_contact":0.0,"identity":"witness","action":"idle"}
var pose=Vector4.ZERO
var watching=false
var pointer=Vector2.ZERO
var gaze=Vector2.ZERO
var blink_in=1.7
var elapsed=0.
var spoken=0.
var moving=false
var frozen=false
var lip=0.
var target=Vector3.ZERO
var animation=AnimationPlayer.new()
func _ready():
	visible=false
	rotation.y=PI
	face.shader=preload("res://shaders/expression.gdshader")
	face.set_shader_parameter("skin",atlas)
	add_child(chest)
	chest.position.y=.87
	chest.add_child(skull)
	skull.position.y=.745
	var wool="34312c"
	var coat="394043"
	texture("fur",4,"64534a",Vector2(4,8))
	oval(at(0,.29,0),at(.548,.602,.37),coat,chest)
	cyl(at(0,.035,0),.296,.55,coat,.231,chest).scale.z=.68
	cyl(at(0,.12,0),.283,.078,"493326",.282,chest).scale.z=.72
	cyl(at(0,.554,0),.12,.112,"503629",.105,chest)
	for j in range(4):
		oval(at(.061,.48-.095*j,.181),at(.024,.027,.017),"927449",chest)
	for j in range(3):
		var fold=cyl(at(0,.496+j*.036,.023),.196-.018*j,.068,"fur",.19-.019*j,chest)
		fold.scale.z=.87
		fold.rotation.z=.106 if j==1 else -.072
		var trim=TorusMesh.new()
		trim.outer_radius=.199-.018*j
		trim.inner_radius=trim.outer_radius-.035
		var band=mesh_at(chest,trim,fold.position+Vector3.UP*.029,"fur")
		band.scale.z=.88
		band.rotation.z=fold.rotation.z
	rod(at(.033,.09,.196),at(.033,.494,.167),.005,"24201e",chest)
	for s in [-1,1]:
		oval(at(.16*s,.42,0),at(.288,.221,.301),coat,chest).rotation.z=-s*.31
		var arm=Node3D.new()
		chest.add_child(arm)
		arm.position=at(.239*s,.488,0)
		arms.append(arm)
		oval(at(.026*s,-.18,0),at(.19,.501,.206),coat,arm)
		rod(at(.027*s,-.31,0),at(.011*s,-.576,.11),.077,coat,arm)
		oval(at(0,-.63,.134),at(.109,.18,.125),wool,arm)
		var leg=Node3D.new()
		add_child(leg)
		legs.append(leg)
		leg.position=at(.126*s,.866,0)
		cyl(at(0,-.383,0),.083,.77,"2a2626",.112,leg)
		cyl(at(0,-.617,0),.09,.366,"231d1b",.112,leg)
		oval(at(0,-.773,.055),at(.195,.175,.326),"241d17",leg)
		oval(at(.091*s,.014,.023),at(.039,.074,.036),"915e40",skull)
		oval(at(.102*s,.038,-.021),at(.062,.196,.164),"fur",skull)
	oval(at(0,.02,-.028),at(.199,.276,.185),"382b25",skull)
	cyl(at(0,.147,-.009),.128,.103,"fur",.115,skull)
	oval(at(0,.191,-.006),at(.232,.081,.235),wool,skull)
	oval(at(0,.124,.07),at(.239,.097,.121),"fur",skull)
	make_face()
	# A keyed knuckle stroke with a contact cue at the peak.
	add_child(animation)
	var lib=AnimationLibrary.new()
	var a=Animation.new()
	a.length=.88
	a.add_track(Animation.TYPE_VALUE)
	a.track_set_path(0,NodePath(str(get_path_to(arms[0]))+":rotation:x"))
	for key in [[0.,0.],[.39,-1.26],[.55,-1.63],[.64,-1.39],[.88,0.]]:
		a.track_insert_key(0,key[0],key[1])
	lib.add_animation("knock",a)
	animation.add_animation_library("",lib)
func make_face():
	var st=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(27):
		for i in range(24):
			for v in [Vector2(0,0),Vector2(1,0),Vector2(0,1),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var uv=(Vector2(i,j)+v)/Vector2(24,27)
				var x=uv.x*2-1
				var y=uv.y
				var z=.038+.063*sqrt(max(0,1-x*x))-.037*pow(abs(y-.5)*2,3)
				z+=.033*exp(-x*x*49-pow(abs(y-.486)*8,2))+.013*exp(-x*x*77-pow(abs(y-.34)*5,2))
				z-=.009*exp(-pow(abs(abs(x)-.37)*5,2)-pow(abs(y-.27)*15,2))
				st.set_uv(uv)
				st.add_vertex(at(x*.105*(1-.28*smoothstep(.58,1.,y)),.103-y*.237,z))
	st.generate_normals()
	mesh_at(skull,st.commit(),Vector3.ZERO,face)
func speak(emotion,duration):
	behavior.mood=emotion
	behavior.nerves=clamp(.26-behavior.trust*.08+behavior.fear,0.,1.)
	spoken=duration
	behavior.action="talk"
	blink_in=duration+.52 if emotion in ["forced","empty","wrong"] else randf_range(.4,2.4)
func travel(start,finish,duration,action):
	visible=true
	position=start
	behavior.action=action
	moving=true
	var t=create_tween()
	t.tween_property(self,"position",finish,duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_callback(func():
		moving=false
		behavior.action="idle"
		if action=="leave": visible=false
		if action=="arrive":
			animation.play("knock")
			contact.emit("cloth")
	)
func _process(d):
	if not visible or frozen: return
	var last=elapsed
	elapsed+=d
	spoken=max(0.,spoken-d)
	blink_in-=d
	if blink_in<-.16: blink_in=randf_range(1.9,5.4)-behavior.nerves
	if animation.is_playing():
		var time=animation.current_animation_position
		if time>=.55 and time-d<.55: contact.emit("knock")
	var m=MOODS[behavior.mood]
	pose=pose.lerp(Vector4(m[0],m[1],m[2],m[3]),1.-exp(-d*5.))
	var look=to_local(target)-at(0,1.59,0)
	behavior.eye_contact+=d
	if behavior.eye_contact>4.5: behavior.eye_contact=0.
	var away=behavior.eye_contact>3.6 and behavior.mood not in ["forced","wrong","empty"]
	var offset=.026 if away else clamp(look.x*.036,-.02,.02)
	var desired=Vector2(offset+sin(elapsed*21)*behavior.nerves*.003,clamp(-look.y*.009,-.01,.01))
	if watching:
		desired=pointer*Vector2(.034,.016)
	gaze=gaze.lerp(desired,1.-exp(-d*10.))
	face.set_shader_parameter("expression",pose)
	face.set_shader_parameter("blink",max(0.,1.-abs(blink_in+.08)/.08))
	face.set_shader_parameter("gaze",gaze)
	face.set_shader_parameter("jaw",lip if spoken>0 and behavior.mood!="wrong" else 0.)
	var breath=sin(elapsed*1.91) if behavior.mood!="empty" else 0.
	var stride=sin(elapsed*6.8) if moving else 0.
	if moving and int(elapsed*6.8/PI)!=int(last*6.8/PI): contact.emit("step")
	chest.position.y=.865+breath*.007+abs(stride)*.022
	chest.rotation.x=.055+.048*pose.z+behavior.nerves*.009*sin(elapsed*37)
	skull.rotation=at(-.063+sin(elapsed*4.2)*.021+lip*.047,gaze.x*(2.1 if watching else 6.),.025+pose.x*.099)
	for i in range(2):
		var s=i*2-1
		legs[i].rotation.x=s*stride*.399
		if i==1 or not animation.is_playing():
			arms[i].rotation.x=-s*stride*.28-.14-behavior.nerves*.14*sin(elapsed*2.45)
		arms[i].rotation.z=s*(.047+.02*breath)
